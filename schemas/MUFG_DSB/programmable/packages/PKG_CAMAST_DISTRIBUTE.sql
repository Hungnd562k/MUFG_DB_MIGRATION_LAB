CREATE OR REPLACE PACKAGE                   pkg_camast_distribute
  IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
-- Version 30.05.2025
-- Purpose: Chứa các thủ tục xử lý luồng duyệt chốt phân bổ có lưu thêm số dư chờ huỷ
--
-- MODIFICATION HISTORY
-- Hungnd      30.05.2025    Comments
-- Sửa parse date
-- Sửa bắn ra lỗi từ deferror
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   NOT_ENOUGH_BALANCE VARCHAR2(200) := 'Số dư không đủ để thực hiện giao dịch';
   UNEXPECTED_ERROR VARCHAR2(200) := 'Lỗi không xác định';
   MOR_BLOCK_BALANCE_EXIST VARCHAR2(200) := 'Tồn tại số dư cầm cố/ Phong toả tại ngày ĐKCC. Yêu cầu kiểm tra lại số dư';
   SUCCESS VARCHAR2(100) := 'Thành công';

    PROCEDURE proc_aprv_3311_ext(
        P_TRANID IN NUMBER,
        P_APPROVED_BY IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT varchar2
    );

    PROCEDURE proc_validate_ca_distribute(
        P_AFACCTNOS IN VARCHAR2, /*store các tài khoản validate*/
        P_SYMBOL IN VARCHAR2,
        P_STATUS_OUT OUT VARCHAR2, /*store các tài khoản không đủ điều kiện*/
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );

    PROCEDURE PROC_CANCEL_RIGHT(
        P_CAID IN DECIMAL,
        P_RETURN OUT DECIMAL,
        P_RETURN_ERROR OUT VARCHAR2
    );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_camast_distribute
IS
    PROCEDURE proc_aprv_3311_ext(
        P_TRANID IN NUMBER,
        P_APPROVED_BY IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT varchar2
    )
    IS
        -- Purpose: Duyệt chốt danh sách phân bổ nhà đầu tư, update thêm số dư chờ huỷ
        v_count NUMBER DEFAULT 0;

        v_caid NUMBER DEFAULT 0;
        v_catype VARCHAR2(10);
        v_secid NUMBER;
        v_is_bond VARCHAR2(10) DEFAULT 'N';
        v_rightrate VARCHAR2(20); -- Tỷ lệ quy đổi chứng khoán thành quyền
        v_convert_catype VARCHAR2(50);
        v_iorp VARCHAR2(10); -- Phân bổ lãi hay gốc trái phiếu
        v_buyright VARCHAR2(10);

        v_tu NUMBER DEFAULT 1;
        v_mau NUMBER DEFAULT 1;

        v_sysdate VARCHAR2(20);
        v_reportdate VARCHAR2(20); -- Ngày đăng ký cuối cùng

        v_tradeqtty NUMBER DEFAULT 0;
        v_restrictedqtty NUMBER DEFAULT 0;
        v_listingqtty NUMBER DEFAULT 0;
        v_relistingqtty NUMBER DEFAULT 0;

        v_pending_cancel_balance NUMBER DEFAULT 0;

        v_ca_hist_id NUMBER;

        v_from_histdate DATE;
        v_to_histdate DATE;
        v_is_workingday NUMBER DEFAULT -1;
    BEGIN
        pkg_log.LOGMSG('@@@ P_TRANID: ' || P_TRANID);
        SELECT COUNT(1) INTO v_count FROM catran ca WHERE ca.tranid = p_tranid AND ca.status = 8 AND ca.deleted = 0; -- 45420M
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy giao dịch';
            RETURN;
        END IF;

        SELECT TO_CHAR(f_busdate,'dd-MON-RRRR') INTO v_sysdate FROM dual;
        SELECT ca.caid, ca.secid INTO v_caid, v_secid FROM catran ca WHERE ca.tranid = p_tranid AND ca.status = 8 AND ca.deleted = 0;
        SELECT
            TO_CHAR(ca.reportdate,'dd-MON-RRRR'), ca.catype, ca.convertcatype, ca.iorp, ca.buyright
            INTO
            v_reportdate, v_catype, v_convert_catype, v_iorp, v_buyright
        FROM camast ca WHERE ca.caid = v_caid;
        SELECT s.individual_bonds INTO v_is_bond FROM securities s WHERE s.secid = v_secid;
        -- pkg_log.logmsg('@@@ DEBUG v_caid: ' || v_caid || ', v_catype: ' || v_catype || ', v_buyright: ' || v_buyright);
        IF v_catype = '05' THEN
            IF v_is_bond = 'Y' THEN
                P_RETURN := 0;
                P_RETURN_ERROR := '';
                RETURN;
            END IF;
        ELSIF v_catype = '08' THEN
            IF v_is_bond = 'Y' OR v_convert_catype <> 'Quyền hoán đổi' THEN
                P_RETURN := 0;
                P_RETURN_ERROR := '';
                RETURN;
            END IF;
        ELSIF v_catype = '09' THEN
            IF v_is_bond = 'Y' OR v_iorp <> 'B' THEN
                P_RETURN := 0;
                P_RETURN_ERROR := '';
                RETURN;
            END IF;
        ELSIF v_catype = '27' THEN
            IF v_buyright <> 'Y' THEN
                P_RETURN := 0;
                P_RETURN_ERROR := '';
                RETURN;
            END IF;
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
        pkg_log.logmsg('@@@ v_tu: ' || v_tu || ', v_mau: ' || v_mau);
        IF TO_DATE(v_reportdate, 'dd-MON-RRRR') = TO_DATE(v_sysdate, 'dd-MON-RRRR') THEN
            P_RETURN := -550056;
            P_RETURN_ERROR := 'Chốt danh sách phân bổ quyền cho NĐT phải là ngày ĐKCC + n';
            RETURN;
        ELSIF TO_DATE(v_reportdate, 'dd-MON-RRRR') + 1 = TO_DATE(v_sysdate, 'dd-MON-RRRR') THEN -- Ngày chốt (là ngày làm việc) = ngày đkcc + 1
            FOR v_r IN (
                SELECT * FROM catran ca WHERE ca.tranid = p_tranid
            )
            LOOP
                pkg_log.logmsg('@@@ v_reportdate: ' || v_reportdate || ', v_r.afacctid: ' || v_r.afacctid || ', v_r.secid: ' || v_r.secid);
                SELECT
                    NVL(se.tradeqtty, 0), NVL(se.restrictedqtty, 0), NVL(se.listingqtty, 0), NVL(se.relistingqtty, 0)
                    INTO
                    v_tradeqtty, v_restrictedqtty, v_listingqtty, v_relistingqtty
                FROM semast_hist se
                WHERE 0=0
                    AND se.histdate = TO_DATE(v_reportdate,'dd-MON-RRRR')
                    AND se.afacctid = v_r.afacctid
                    AND se.secid = v_r.secid;

                v_pending_cancel_balance := FLOOR(v_tradeqtty * v_mau / v_tu) + FLOOR(v_restrictedqtty * v_mau / v_tu) + FLOOR(v_listingqtty * v_mau / v_tu) + FLOOR(v_relistingqtty * v_mau / v_tu);

                SELECT ca_distribute_hist_seq.NEXTVAL INTO v_ca_hist_id FROM dual;
                INSERT INTO ca_distribute_hist(
                    tranid, caid, ca_tranid,
                    tradeqtty, restrictedqtty, listingqtty, relistingqtty,
                    pending_cancel_balance,
                    txdate, afacctid, secid
                )
                VALUES (
                    v_ca_hist_id, v_caid, P_TRANID,
                    FLOOR(v_tradeqtty * v_mau / v_tu) /*tradeqtty*/,
                    FLOOR(v_restrictedqtty * v_mau / v_tu) /*restrictedqtty*/,
                    FLOOR(v_listingqtty * v_mau / v_tu) /*listingqtty*/,
                    FLOOR(v_relistingqtty * v_mau / v_tu) /*relistingqtty*/,
                    v_pending_cancel_balance, /*pending_cancel_balance*/
                    f_busdate, v_r.afacctid, v_r.secid
                );
                 pkg_log.logmsg('@@@ update semast 1: ' + v_r.afacctid + '    ' +  v_r.secid);
                BEGIN
                    UPDATE semast se SET
                        se.tradeqtty = GREATEST(se.tradeqtty - FLOOR(v_tradeqtty * v_mau / v_tu), 0),
                        se.restrictedqtty = GREATEST(se.restrictedqtty - FLOOR(v_restrictedqtty * v_mau / v_tu), 0),
                        se.listingqtty = GREATEST(se.listingqtty - FLOOR(v_listingqtty * v_mau / v_tu), 0),
                        se.relistingqtty = GREATEST(se.relistingqtty - FLOOR(v_relistingqtty * v_mau / v_tu), 0),
                        se.pending_cancel_balance = se.pending_cancel_balance + v_pending_cancel_balance
                    WHERE se.afacctid = v_r.afacctid AND se.secid = v_r.secid;
                EXCEPTION WHEN OTHERS THEN
                    P_RETURN := -440082;
                    P_RETURN_ERROR := NOT_ENOUGH_BALANCE;
                    RETURN;
                END;
            END LOOP;
        ELSIF TO_DATE(v_reportdate, 'dd-MON-RRRR') + 1 < TO_DATE(v_sysdate, 'dd-MON-RRRR') THEN -- Duyệt chốt ngày ĐKCC + n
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

                v_pending_cancel_balance := FLOOR(v_tradeqtty * v_mau / v_tu) + FLOOR(v_restrictedqtty * v_mau / v_tu) + FLOOR(v_listingqtty * v_mau / v_tu) + FLOOR(v_relistingqtty * v_mau / v_tu);

                v_from_histdate := TO_DATE(v_reportdate);
                SELECT se.histdate INTO v_to_histdate
                FROM (
                    SELECT se.histdate
                    FROM semast_hist se
                    WHERE se.afacctid = v_r.afacctid
                      AND se.secid = v_r.secid
                      AND se.histdate > TO_DATE(v_reportdate,'dd-MON-RRRR')
                    ORDER BY se.histdate
                ) se
                WHERE ROWNUM = 1;

                SELECT ca_distribute_hist_seq.NEXTVAL INTO v_ca_hist_id FROM dual;
                INSERT INTO ca_distribute_hist(
                    tranid, caid, ca_tranid,
                    tradeqtty, restrictedqtty, listingqtty, relistingqtty,
                    pending_cancel_balance,
                    txdate, afacctid, secid
                )
                VALUES (
                    v_ca_hist_id, v_caid, P_TRANID,
                    FLOOR(v_tradeqtty * v_mau / v_tu) /*tradeqtty*/,
                    FLOOR(v_restrictedqtty * v_mau / v_tu) /*restrictedqtty*/,
                    FLOOR(v_listingqtty * v_mau / v_tu) /*listingqtty*/,
                    FLOOR(v_relistingqtty * v_mau / v_tu) /*relistingqtty*/,
                    v_pending_cancel_balance, /*pending_cancel_balance*/
                    f_busdate, v_r.afacctid, v_r.secid
                );

                BEGIN
                      pkg_log.logmsg('@@@ update semast2: ' + v_r.afacctid + '    ' +  v_r.secid);
                    UPDATE semast se SET
                        se.tradeqtty = GREATEST(se.tradeqtty - FLOOR(v_tradeqtty * v_mau / v_tu), 0),
                        se.restrictedqtty = GREATEST(se.restrictedqtty - FLOOR(v_restrictedqtty * v_mau / v_tu), 0),
                        se.listingqtty = GREATEST(se.listingqtty - FLOOR(v_listingqtty * v_mau / v_tu), 0),
                        se.relistingqtty = GREATEST(se.relistingqtty - FLOOR(v_relistingqtty * v_mau / v_tu), 0),
                        se.pending_cancel_balance = se.pending_cancel_balance + v_pending_cancel_balance
                    WHERE se.afacctid = v_r.afacctid AND se.secid = v_r.secid;

                    -- Nếu ngày duyệt (Ngày ĐKCC + 1) là ngày nghỉ thì phải nhảy qua ngày làm việc kế tiếp
                    WHILE v_is_workingday = -1
                    LOOP
                        SELECT COUNT(0) INTO V_COUNT FROM calendars a WHERE a.busday = 'Y' AND a.holiday = 'N' AND a.CLDRTYPE = '01' AND TRUNC(a.cldrdate) = TO_DATE(v_reportdate, 'dd/MM/RRRR') + 1;
                        IF v_count <> 0 THEN
                            v_is_workingday := 0;
                        ELSE
                            v_reportdate := TO_DATE(v_reportdate, 'dd/MM/RRRR') + 1;
                        END IF;
                    END LOOP;

                    UPDATE semast_hist se SET
                        se.tradeqtty = GREATEST(se.tradeqtty - FLOOR(v_tradeqtty * v_mau / v_tu), 0),
                        se.restrictedqtty = GREATEST(se.restrictedqtty - FLOOR(v_restrictedqtty * v_mau / v_tu), 0),
                        se.listingqtty = GREATEST(se.listingqtty - FLOOR(v_listingqtty * v_mau / v_tu), 0),
                        se.relistingqtty = GREATEST(se.relistingqtty - FLOOR(v_relistingqtty * v_mau / v_tu), 0),
                        se.pending_cancel_balance = se.pending_cancel_balance + v_pending_cancel_balance
                    WHERE se.afacctid = v_r.afacctid AND se.secid = v_r.secid AND se.histdate > TO_DATE(v_reportdate,'dd-MON-RRRR');
                EXCEPTION WHEN OTHERS THEN
                    pkg_log.logmsg('PROC_APRV_3311_EXT ' || v_r.afacctno || ' - ' || v_r.afacctid || ' NOT_ENOUGH_BALANCE');
                    P_RETURN := -440082;
                    P_RETURN_ERROR := NOT_ENOUGH_BALANCE;
                    RETURN;
                END;
            END LOOP;
        END IF;

        P_RETURN := 0;
        P_RETURN_ERROR := 'Oke';
        RETURN;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSGALL('PROC_APRV_3311_EXT TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        P_RETURN:=-1;
    END; -- Procedure

    -- Version 4.0.0515
    -- Purpose: Check các tài khoản phân bổ có đang tồn tại số dư cầm cố hay phong toả tại ngày ĐKCC không
    PROCEDURE proc_validate_ca_distribute(
        P_AFACCTNOS IN VARCHAR2, /*store các tài khoản validate*/
        P_SYMBOL IN VARCHAR2,
        P_STATUS_OUT OUT VARCHAR2, /*store các tài khoản không đủ điều kiện*/
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_check_sum NUMBER DEFAULT 0;
        v_flag VARCHAR2(5) DEFAULT 'Y'; -- Y: pass, N: ko pass
        v_afacctnos_not_pass VARCHAR2(1000);
    BEGIN
        -- pkg_log.logmsg('@@@ DEBUG PARAMS: P_AFACCTNOS: ' || P_AFACCTNOS || 'P_SYMBOL: ' || P_SYMBOL || ', P_STATUS_OUT: ' || P_STATUS_OUT);
        FOR v_r IN (
            SELECT * FROM (
                SELECT ROWNUM AS rn, column_value FROM TABLE(split(P_AFACCTNOS, ','))
            ) a
        )
        LOOP
            SELECT se.mortageqtty + se.blockedqtty INTO v_check_sum FROM semast se
            WHERE 0=0
                AND se.afacctid = (SELECT af.afacctid FROM afmast af WHERE af.afacctno = v_r.column_value)
                AND se.secid = (SELECT s.secid FROM securities s WHERE s.symbol = P_SYMBOL);

            IF v_check_sum > 0 THEN
                v_flag := 'N';
                IF v_afacctnos_not_pass IS NULL THEN
                    v_afacctnos_not_pass := v_r.column_value;
                ELSE
                    v_afacctnos_not_pass := v_afacctnos_not_pass || ',' || v_r.column_value;
                END IF;
            END IF;
        END LOOP;

        IF v_flag = 'N' THEN
            P_STATUS_OUT := v_afacctnos_not_pass;
            P_RETURN := -1;
            P_RETURN_ERROR := MOR_BLOCK_BALANCE_EXIST;
            RETURN;
        END IF;

        P_RETURN := 0;
        P_STATUS_OUT := '';
        P_RETURN_ERROR := SUCCESS;
        RETURN;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSGALL('PROC_VALIDATE_CA_DISTRIBUTE TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        P_RETURN := -1;
        P_RETURN_ERROR := UNEXPECTED_ERROR;
        RETURN;
    END; -- Procedure

    -- Rollback số dư chờ huỷ khi xoá đợt THQ
    PROCEDURE PROC_CANCEL_RIGHT(
        P_CAID IN DECIMAL,
        P_RETURN OUT DECIMAL,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_afacctid NUMBER;
        v_secid NUMBER;
    BEGIN
        --pkg_log.logmsg('@@@ DEBUG P_CAID: ' || P_CAID);
        P_RETURN := 0;
        SELECT COUNT(1) INTO v_count FROM ca_distribute_hist a WHERE a.caid = P_CAID;
        IF v_count = 0 THEN
            RETURN;
        END IF;

        FOR v_r IN (
            SELECT * FROM ca_distribute_hist a WHERE a.caid = P_CAID
        )
        LOOP
            SELECT ca.afacctid, ca.secid INTO v_afacctid, v_secid FROM catran ca WHERE ca.tranid = v_r.ca_tranid;
            --pkg_log.logmsg('@@@ DEBUG v_afacctid: ' || v_afacctid || ', v_secid: ' || v_secid || ', v_r.txdate: ' || v_r.txdate || ', v_r.from_histdate: ' || v_r.from_histdate);
            -- case update semast
            /*IF v_r.txdate IS NOT NULL AND TRUNC(v_r.txdate) = f_busdate THEN
                UPDATE semast se SET
                    se.pending_cancel_balance = se.pending_cancel_balance - v_r.pending_cancel_balance
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid;

                UPDATE semast se SET
                    se.tradeqtty = se.tradeqtty + v_r.tradeqtty,
                    se.restrictedqtty = se.restrictedqtty + v_r.restrictedqtty,
                    se.listingqtty = se.listingqtty + v_r.listingqtty,
                    se.relistingqtty = se.relistingqtty + v_r.relistingqtty
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid;
            ELSIF v_r.txdate IS NOT NULL AND TRUNC(v_r.txdate) < f_busdate THEN -- update semast_hist 1 bg
                UPDATE semast_hist se SET
                    se.pending_cancel_balance = se.pending_cancel_balance - v_r.pending_cancel_balance
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid AND se.histdate = v_r.txdate;

                UPDATE semast_hist se SET
                    se.tradeqtty = se.tradeqtty + v_r.tradeqtty,
                    se.restrictedqtty = se.restrictedqtty + v_r.restrictedqtty,
                    se.listingqtty = se.listingqtty + v_r.listingqtty,
                    se.relistingqtty = se.relistingqtty + v_r.relistingqtty
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid AND se.histdate = v_r.txdate;
            ELSIF (v_r.from_histdate IS NOT NULL AND v_r.to_histdate IS NOT NULL) THEN -- update semast_hist nhiều bg
                UPDATE semast_hist se SET
                    se.pending_cancel_balance = se.pending_cancel_balance - v_r.pending_cancel_balance
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid AND se.histdate > v_r.from_histdate;

                UPDATE semast_hist se SET
                    se.tradeqtty = se.tradeqtty + v_r.tradeqtty,
                    se.restrictedqtty = se.restrictedqtty + v_r.restrictedqtty,
                    se.listingqtty = se.listingqtty + v_r.listingqtty,
                    se.relistingqtty = se.relistingqtty + v_r.relistingqtty
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid AND se.histdate > v_r.from_histdate;
            END IF;*/

                -- Chỉ update semast hiện tại thôi
                UPDATE semast se SET
                    se.pending_cancel_balance = se.pending_cancel_balance - v_r.pending_cancel_balance,
                    se.tradeqtty = se.tradeqtty + v_r.tradeqtty,
                    se.restrictedqtty = se.restrictedqtty + v_r.restrictedqtty,
                    se.listingqtty = se.listingqtty + v_r.listingqtty,
                    se.relistingqtty = se.relistingqtty + v_r.relistingqtty
                WHERE se.afacctid = v_afacctid AND se.secid = v_secid;
        END LOOP;
        P_RETURN_ERROR := SUCCESS;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSGALL('PROC_CANCEL_RIGHT TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        P_RETURN := -1;
        P_RETURN_ERROR := UNEXPECTED_ERROR;
    END;
END;
/
