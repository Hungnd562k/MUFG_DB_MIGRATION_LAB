CREATE OR REPLACE PACKAGE pkg_aprv_common_catran
  IS
-- Purpose: Xử lý logic duyệt trans dưới DB thay vì trong source với những giao dịch setran mới
--
-- MODIFICATION HISTORY
-- Hungnd      18.04.2025    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

    PROCEDURE PROC_APPRV_3350_TRANS(
        P_TRANID IN NUMBER,
        P_APPROVED_BY IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );

    PROCEDURE PROC_EDIT_3350_TRANS(
        P_TRANID            IN  VARCHAR2,
        P_APPROVED_BY       IN  VARCHAR2,
        P_TXDATE            IN  VARCHAR2,
        P_BUSDATE           IN  VARCHAR2,
        P_TRFFROMDATE       IN  VARCHAR2,
        P_TRFTODATE         IN  VARCHAR2,
        P_AFACCTID          IN  VARCHAR2,
        P_CAID              IN  VARCHAR2,
        P_SECID             IN  VARCHAR2,
        P_QUANTITY          IN  VARCHAR2,
        P_FIRMID            IN  VARCHAR2,
        P_CO_AFNAME         IN  VARCHAR2,
        P_CO_AFACCTNO       IN  VARCHAR2,
        P_CO_ADDRESS        IN  VARCHAR2,
        P_TXDESC            IN  VARCHAR2,
        P_DETAIL            IN  VARCHAR2,
        P_SIDRE             IN  VARCHAR2,
        P_PCODRE            IN  VARCHAR2,
        P_MATCHING_CODE     IN  VARCHAR2,
        P_RETURN            OUT NUMBER,
        P_RETURN_ERROR      OUT VARCHAR2
   );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_aprv_common_catran
IS
-- Purpose: Xử lý insert đúng dữ liệu vào krx_receive_case
--
-- MODIFICATION HISTORY
-- Hungnd      30.05.2025    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE PROC_APPRV_3350_TRANS(
        P_TRANID IN NUMBER,
        P_APPROVED_BY IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
      -- Enter the procedure variables here. As shown below
     v_count NUMBER DEFAULT 0;
     v_status VARCHAR2(10);
     v_consvsd VARCHAR2(10);
   BEGIN
        pkg_log.logmsg('PROC_APPRV_3350_TRANS TRACE P_TRANID: ' || P_TRANID || ', P_APPROVED_BY: ' || P_APPROVED_BY);
        SELECT COUNT(1) INTO v_count FROM catran ca WHERE ca.tranid = P_TRANID;
        IF v_count = 0 THEN
            p_return := -1;
            p_return_error := 'Không tìm thấy giao dịch gốc';
            RETURN;
        END IF;

        SELECT ca.status INTO v_status FROM catran ca WHERE ca.tranid = p_tranid AND ca.deleted = 0;
        IF v_status <> '1' THEN
            p_return := -1;
            p_return_error := 'Trạng thái giao dịch không hợp lệ!';
            RETURN;
        END IF;

        SELECT PARAMVALUE INTO v_consvsd FROM SYSPARAMS WHERE PARAMNAME='CONNVSDSTS';

        IF v_consvsd = 'N' THEN
            UPDATE catran ca SET ca.status = '2', ca.modified_by = P_APPROVED_BY, ca.modified_date = SYSDATE WHERE ca.tranid = p_tranid AND ca.deleted = 0;
            -- Thực hiện update số dư luôn, bổ sung sau
        ELSIF v_consvsd = 'Y' THEN
            UPDATE catran ca SET ca.status = '11', ca.modified_by = P_APPROVED_BY, ca.modified_date = SYSDATE WHERE ca.tranid = p_tranid AND ca.deleted = 0;

            INSERT INTO krx_receive_case(
                TRANID, TXDATE, REFAUTOID, TLTXCD, REFTRANID, BUSDATE, STATUS, RECID, MODECODE,
                SYMBOL, ISIN, AFACCTNO, REFAFACCTNO, QUANTITY, DENOMINATION, AMOUNT, BICCODE,
                REFBICCODE, PCOD, PCODRE, REASON, DELETED, METHOD_TRANS, ATTACHCA
            )
            SELECT
                krx_rev_case_seq.NEXTVAL, SYSDATE, '0', '3350', P_TRANID, f_busdate(), '1', ca.secid AS recid, 'CA',
                s.symbol, ca1.isinright, af.afacctno, ca.co_afacctno AS refafacctno, ca.quantity, 0 AS denomination, ca.quantity AS amount, '' AS biccode,
                f.biccode AS refbiccode, ca.pcodre AS pcod, krx.pcod AS pcodre, '' AS reason, 0 AS deleted,
                'Y' AS method_trans,
                ca.caid AS attachca
            FROM catran ca
            INNER JOIN camast ca1 ON ca.caid = ca1.caid
            LEFT JOIN securities s ON s.secid = ca.secid
            LEFT JOIN afmast af ON af.afacctid = ca.afacctid
            LEFT JOIN firms f ON f.firmid = ca.co_firm
            LEFT JOIN krx_vsd_afconfirm krx ON krx.cifno = af.cifno
            WHERE ca.tranid = p_tranid AND ca.deleted = 0 AND ca.status = '11';
        END IF;

        p_return := 0;
        p_return_error := 'Duyệt thành công!';
        COMMIT;
        RETURN;
   EXCEPTION WHEN OTHERS THEN
        p_return := -1;
        p_return_error := 'Lỗi không xác định!';
        PKG_LOG.LOGMSG('PROC_APPRV_3350_TRANS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' || SUBSTR(SQLERRM,1,500)) ;
        ROLLBACK;
        RETURN;
   END;

   PROCEDURE PROC_EDIT_3350_TRANS(
        P_TRANID            IN  VARCHAR2,
        P_APPROVED_BY       IN  VARCHAR2,
        P_TXDATE            IN  VARCHAR2,
        P_BUSDATE           IN  VARCHAR2,
        P_TRFFROMDATE       IN  VARCHAR2,
        P_TRFTODATE         IN  VARCHAR2,
        P_AFACCTID          IN  VARCHAR2,
        P_CAID              IN  VARCHAR2,
        P_SECID             IN  VARCHAR2,
        P_QUANTITY          IN  VARCHAR2,
        P_FIRMID            IN  VARCHAR2,
        P_CO_AFNAME         IN  VARCHAR2,
        P_CO_AFACCTNO       IN  VARCHAR2,
        P_CO_ADDRESS        IN  VARCHAR2,
        P_TXDESC            IN  VARCHAR2,
        P_DETAIL            IN  VARCHAR2,
        P_SIDRE             IN  VARCHAR2,
        P_PCODRE            IN  VARCHAR2,
        P_MATCHING_CODE     IN  VARCHAR2,
        P_RETURN            OUT NUMBER,
        P_RETURN_ERROR      OUT VARCHAR2
   )
   IS
        v_count NUMBER DEFAULT 0;
        v_tranid NUMBER DEFAULT 0;
   BEGIN
        SELECT COUNT(1) INTO v_count FROM catran ca WHERE ca.tranid = p_tranid AND ca.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy giao dịch gốc!';
            RETURN;
        END IF;

        SELECT COUNT(1) INTO v_count FROM krx_stplogout s WHERE s.txnum = P_TRANID;
        IF v_count = 0 THEN
            P_RETURN := 0;
            P_RETURN_ERROR := 'Không thấy gd điện, quay về luồng sửa bình thường';
            RETURN;
        ELSIF v_count = 1 THEN -- Tìm thấy thì tạo catran mới, áp dụng thay đổi vào gd mới, xoá gd cũ đi
            SELECT catran_seq.NEXTVAL INTO v_tranid FROM dual;

            INSERT INTO catran
            SELECT
                v_tranid, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, BRID2, TLID,
                CHKGRPID, CHKID, RSKID, OFFID, OVRRQS, IBT, CAID, CASID, CARID, AFACCTNO,
                AFACCTID, REFAFACCTID, CIACCTID, SEACCTID, SECID, REFSECID, SYMBOL, EXERIGHTQTTY,
                QUANTITY, AMOUNT, RETAILAMT, TAXAMT, REPORTQTTY, ACTIONDATE, TRFFROMDATE, TRFTODATE,
                REGDUEDATE, CO_FIRM, CO_AFNAME, CO_IDCODE, CO_IDDATE, CO_IDPLACE, CO_AFACCTNO, CO_ADDRESS,
                CA_STATUS, CA_DELETED, DETAIL, REFTRANID, TXDESC, DELETED, CREATED_BY, CREATED_DATE, MODIFIED_BY,
                MODIFIED_DATE, LASTDATE, REPORTDATE, RIGHTQTTY, PAYTAX, PAYMONEY, TS_SEACCTID, OWNCODE, TD_TRANID,
                VIA, CHAR01, CHAR02, CHAR03, CHAR04, CHAR05, NUM01, NUM02, NUM03, NUM04, NUM05, TYPECANCEL, SETTLEMENT_DATE,
                RETAILAMT_ODD_SHARES, SIDRE, PCODRE, CHAR06, CHAR07, CHAR08, CHAR09, MATCHING_CODE
            FROM catran CA WHERE ca.tranid = P_TRANID;

            UPDATE catran ca SET
                -- ca.txdate = TO_DATE(P_TXDATE, 'YYYYMMDD'),
                -- ca.busdate = TO_DATE(P_BUSDATE, 'YYYYMMDD'),
                -- ca.trffromdate = TO_DATE(P_TRFFROMDATE, 'YYYYMMDD'),
                -- ca.tfrtodate = TO_DATE(P_TRFTODATE, 'YYYYMMDD'),
                ca.afacctid          = P_AFACCTID,
                ca.afacctno          = (SELECT af.afacctno FROM afmast af WHERE af.afacctid = P_AFACCTID),
                ca.caid              = P_CAID,
                ca.secid             = P_SECID,
                ca.quantity          = TO_NUMBER(P_QUANTITY),
                ca.co_firm           = P_FIRMID,
                ca.co_afacctno       = P_CO_AFACCTNO,
                ca.co_afname         = P_CO_AFNAME,
                ca.co_address        = P_CO_ADDRESS,
                ca.matching_code     = P_MATCHING_CODE,
                ca.sidre             = P_SIDRE,
                ca.pcodre            = P_PCODRE,
                ca.txdesc            = P_TXDESC,
                ca.detail            = P_DETAIL,
                ca.modified_by       = P_APPROVED_BY,
                ca.status            = 1
            WHERE ca.tranid = v_tranid;

            UPDATE catran ca SET ca.deleted = 1 WHERE ca.tranid = P_TRANID;
            UPDATE catrana ca SET ca.deleted = 1 WHERE ca.reftranid = P_TRANID;
        END IF;

        P_RETURN := 1;
        P_RETURN_ERROR := 'Sửa thành công';
        COMMIT;
   EXCEPTION WHEN OTHERS THEN
        p_return := -1;
        p_return_error := 'Lỗi không xác định!';
        PKG_LOG.LOGMSG('PROC_EDIT_3350_TRANS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' || SUBSTR(SQLERRM,1,500)) ;
        ROLLBACK;
        RETURN;
   END;
   -- Enter further code below as specified in the Package spec.
END;
/
