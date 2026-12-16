CREATE OR REPLACE PROCEDURE proc_aprv_3311_ext(
    P_TRANID IN NUMBER,
    P_APPROVED_BY IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT varchar2
)
IS
    --
    -- directory of SQL Navigator
    --
    -- Purpose: Duyệt chốt danh sách phân bổ nhà đầu tư, update thêm số dư chờ huỷ
    --
    -- MODIFICATION HISTORY
    -- Hungnd      13.05.2025    Comments
    -- ---------   ------  -------------------------------------------
    -- Declare program variables as shown above
    v_count NUMBER DEFAULT 0;
    v_caid NUMBER DEFAULT 0;
    v_secid NUMBER;
    v_is_bond VARCHAR2(10) DEFAULT 'N';
    v_rightrate VARCHAR2(20);
    v_tu NUMBER DEFAULT 1;
    v_mau NUMBER DEFAULT 1;

    v_sysdate VARCHAR2(20);
    v_reportdate VARCHAR2(20); -- Ngày đăng ký cuối cùng

    v_tradeqtty NUMBER DEFAULT 0;
    v_restrictedqtty NUMBER DEFAULT 0;
    v_listingqtty NUMBER DEFAULT 0;
    v_relistingqtty NUMBER DEFAULT 0;

    v_pending_cancel_balance NUMBER DEFAULT 0;

    v_ca_tranid NUMBER;
BEGIN
    SELECT COUNT(1) INTO v_count FROM catran ca WHERE ca.tranid = p_tranid AND ca.status = 8 AND ca.deleted = 0; -- 45420M
    IF v_count = 0 THEN
        P_RETURN := -1;
        P_RETURN_ERROR := 'Không tìm thấy giao dịch';
        RETURN;
    END IF;

    SELECT TO_CHAR(f_busdate) INTO v_sysdate FROM dual;
    SELECT ca.caid, ca.secid INTO v_caid, v_secid FROM catran ca WHERE ca.tranid = p_tranid AND ca.status = 8 AND ca.deleted = 0;
    SELECT TO_CHAR(ca.reportdate) INTO v_reportdate FROM camast ca WHERE ca.caid = v_caid;
    SELECT s.individual_bonds INTO v_is_bond FROM securities s WHERE s.secid = v_secid;
    -- Mã CK BONDS thì bỏ qua
    IF v_is_bond = 'Y' THEN
        RETURN;
    END IF;

    SELECT ca.rightrate INTO v_rightrate FROM camast ca WHERE ca.caid = v_caid AND ca.deleted = 0;
    IF v_rightrate IS NOT NULL THEN
        SELECT column_value INTO v_tu FROM (
            SELECT ROWNUM AS rn, column_value
            FROM TABLE(split_string(v_rightrate, ':'))
        ) WHERE rn = 1;

        SELECT column_value INTO v_mau FROM (
            SELECT ROWNUM AS rn, column_value
            FROM TABLE(split_string(v_rightrate, ':'))
        ) WHERE rn = 2;
    END IF;
    -- pkg_log.logmsg('@@@ v_tu: ' || v_tu || ', v_mau: ' || v_mau);
    IF v_reportdate = v_sysdate THEN
        RETURN;
    ELSIF TO_DATE(v_reportdate, 'dd-MON-RRRR') + 1 = TO_DATE(v_sysdate, 'dd-MON-RRRR') THEN -- Ngày chốt = ngày đkcc + 1
        FOR v_r IN (
            SELECT * FROM catran ca WHERE ca.tranid = p_tranid
        )
        LOOP
            -- pkg_log.logmsg('@@@ v_reportdate: ' || v_reportdate || ', v_r.afacctid: ' || v_r.afacctid || ', v_r.secid: ' || v_r.secid);
            SELECT
                NVL(se.tradeqtty, 0), NVL(se.restrictedqtty, 0), NVL(se.listingqtty, 0), NVL(se.relistingqtty, 0)
                INTO
                v_tradeqtty, v_restrictedqtty, v_listingqtty, v_relistingqtty
            FROM semast_hist se
            WHERE 0=0
                AND se.histdate = v_reportdate
                AND se.afacctid = v_r.afacctid
                AND se.secid = v_r.secid;

            v_tradeqtty := FLOOR(v_tradeqtty * v_mau / v_tu);
            v_restrictedqtty := FLOOR(v_restrictedqtty * v_mau / v_tu);
            v_listingqtty := FLOOR(v_listingqtty * v_mau / v_tu);
            v_relistingqtty := FLOOR(v_relistingqtty * v_mau / v_tu);

            v_pending_cancel_balance := CEIL(v_tradeqtty * v_mau / v_tu) + CEIL(v_restrictedqtty * v_mau / v_tu) + ceil(v_listingqtty * v_mau / v_tu) + CEIL(v_relistingqtty * v_mau / v_tu);

            SELECT ca_distribute_hist_seq.NEXTVAL INTO v_ca_tranid FROM dual;
            INSERT INTO ca_distribute_hist(
                tranid, ca_tranid,
                tradeqtty, restrictedqtty, listingqtty, relistingqtty,
                pending_cancel_balance
            )
            VALUES (
                v_ca_tranid, P_TRANID,
                CEIL(v_tradeqtty * v_mau / v_tu) /*tradeqtty*/, CEIL(v_restrictedqtty * v_mau / v_tu) /*restrictedqtty*/, CEIL(v_listingqtty * v_mau / v_tu) /*listingqtty*/, CEIL(v_relistingqtty * v_mau / v_tu) /*relistingqtty*/,
                CEIL(v_tradeqtty * v_mau / v_tu) + CEIL(v_restrictedqtty * v_mau / v_tu) + CEIL(v_listingqtty * v_mau / v_tu) + CEIL(v_relistingqtty * v_mau / v_tu) /*pending_cancel_balance*/
            );

            UPDATE semast se SET
                se.tradeqtty = se.tradeqtty - v_tradeqtty,
                se.restrictedqtty = se.restrictedqtty - v_restrictedqtty,
                se.listingqtty = se.listingqtty - v_listingqtty,
                se.relistingqtty = se.relistingqtty - v_relistingqtty,
                se.pending_cancel_balance = se.pending_cancel_balance + v_pending_cancel_balance
            WHERE se.afacctid = v_r.afacctid AND se.secid = v_r.secid;
        END LOOP;
    END IF;

    P_RETURN := 0;
    P_RETURN_ERROR := 'Oke';
    RETURN;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL('PROC_APRV_3311_EXT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN:=-1;
END; -- Procedure
/
