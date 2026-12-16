CREATE OR REPLACE PACKAGE pkg_aprv_common_setran
  IS
-- Purpose: Xử lý logic duyệt trans dưới DB thay vì trong source với những giao dịch setran mới
--
-- Version: v1.1.0
-- MODIFICATION HISTORY
-- Duongvv      12.08.2025    bsung hàm xly check pbc2
-- Hungnd       13.11.2025    Sửa PROC_APPRV_2356_TRANS, đoạn insert gd 2356 bị ngược loại giao dịch
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

    PROCEDURE PROC_APPRV_2356_TRANS(
        P_TRANID IN NUMBER,
        P_APPROVED_BY IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );

    PROCEDURE PROC_EDIT_2356_TRANS(
        P_TRANID             IN  NUMBER,
        P_APPROVED_BY        IN  VARCHAR2,
        P_TXDATE             IN  VARCHAR2,
        P_BUSDATE            IN  VARCHAR2,
        P_TXTYPE             IN  VARCHAR2,
        P_AFACCTID           IN  VARCHAR2,
        P_VSDREFNUMBER       IN  VARCHAR2,
        P_SECID              IN  VARCHAR2,
        P_QUANTITY           IN  VARCHAR2,
        P_RESQUANTITY        IN  VARCHAR2,
        P_COSPRICE           IN  VARCHAR2,
        P_FIRMID             IN  VARCHAR2,
        P_CO_AFACCTNO        IN  VARCHAR2,
        P_CO_AFNAME          IN  VARCHAR2,
        P_CORESSPONDINGCODE  IN  VARCHAR2,
        P_SIDRE              IN  VARCHAR2,
        P_PCODRE             IN  VARCHAR2,
        P_TXDESC             IN  VARCHAR2,
        P_DETAIL             IN  VARCHAR2,
        P_RETURN             OUT NUMBER,
        P_RETURN_ERROR       OUT VARCHAR2
   );

   PROCEDURE PRC_CHECK_DETAIL_2224
    (
        P_TRANID IN NUMBER,
        P_RETURN OUT  NUMBER
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_aprv_common_setran
IS

   PROCEDURE PROC_APPRV_2356_TRANS(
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
     v_txtype VARCHAR2(20);
     v_quantity NUMBER DEFAULT 0;
     v_restrictedqtty NUMBER DEFAULT 0;
   BEGIN
        pkg_log.logmsg('PROC_APPRV_2356_TRANS TRACE P_TRANID: ' || P_TRANID || ', P_APPROVED_BY: ' || P_APPROVED_BY);
        SELECT COUNT(1) INTO v_count FROM setran se WHERE se.tranid = P_TRANID;
        IF v_count = 0 THEN
            p_return := -1;
            p_return_error := 'Không tìm thấy giao dịch gốc';
            RETURN;
        END IF;

        SELECT se.status, REGEXP_SUBSTR(se.txtype, '[^|]+', 1, 2) INTO v_status, v_txtype FROM setran se WHERE se.tranid = p_tranid AND se.deleted = 0;
        IF v_status <> '1' THEN
            p_return := -1;
            p_return_error := 'Trạng thái giao dịch không hợp lệ!';
            RETURN;
        END IF;

        SELECT PARAMVALUE INTO v_consvsd FROM SYSPARAMS WHERE PARAMNAME='CONNVSDSTS';

        IF v_consvsd = 'N' THEN
            UPDATE setran se SET se.status = '2', se.approved_by = P_APPROVED_BY, se.approved_date = SYSDATE WHERE se.tranid = p_tranid AND se.deleted = 0;
            -- Thực hiện update số dư luôn, bổ sung sau
        ELSIF v_consvsd = 'Y' THEN
            UPDATE setran se SET se.status = '11', se.approved_by = P_APPROVED_BY, se.approved_date = SYSDATE WHERE se.tranid = p_tranid AND se.deleted = 0;

            INSERT INTO krx_receive_case(
                TRANID, TXDATE, REFAUTOID, TLTXCD, REFTRANID, BUSDATE, STATUS, RECID, MODECODE,
                SYMBOL, ISIN, AFACCTNO, REFAFACCTNO, QUANTITY, DENOMINATION, AMOUNT, BICCODE,
                REFBICCODE, PCOD, PCODRE, REASON, DELETED, METHOD_TRANS, ATTACHCA
            )
            SELECT
                krx_rev_case_seq.NEXTVAL, SYSDATE, '0', '2356', P_TRANID, f_busdate(), '1', se.secid AS recid, 'SE',
                s.symbol, s.isincode, af.afacctno, se.co_afacctno AS refafacctno, se.quantity, 0 AS denomination, se.quantity AS amount, '' AS biccode,
                '' AS refbiccode, '' AS pcod, se.pcodre AS pcodre, '' AS reason, 0 AS deleted,
                CASE WHEN v_txtype = '13' THEN 'N'
                WHEN v_txtype = '12' THEN 'Y' END AS method_trans,
                '' AS attachca
            FROM setran se
            LEFT JOIN securities s ON s.secid = se.secid
            LEFT JOIN afmast af ON af.afacctid = se.afacctid
            WHERE se.tranid = p_tranid AND se.deleted = 0 AND se.status = '11';
        END IF;

        p_return := 0;
        p_return_error := 'Duyệt thành công!';
        COMMIT;
        RETURN;
   EXCEPTION WHEN OTHERS THEN
        p_return := -1;
        p_return_error := 'Lỗi không xác định!';
        PKG_LOG.LOGMSG('PROC_APPRV_2356_TRANS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' || SUBSTR(SQLERRM,1,500)) ;
        ROLLBACK;
        RETURN;
   END;

   PROCEDURE PROC_EDIT_2356_TRANS(
        P_TRANID             IN  NUMBER,
        P_APPROVED_BY        IN  VARCHAR2,
        P_TXDATE             IN  VARCHAR2,
        P_BUSDATE            IN  VARCHAR2,
        P_TXTYPE             IN  VARCHAR2,
        P_AFACCTID           IN  VARCHAR2,
        P_VSDREFNUMBER       IN  VARCHAR2,
        P_SECID              IN  VARCHAR2,
        P_QUANTITY           IN  VARCHAR2,
        P_RESQUANTITY        IN  VARCHAR2,
        P_COSPRICE           IN  VARCHAR2,
        P_FIRMID             IN  VARCHAR2,
        P_CO_AFACCTNO        IN  VARCHAR2,
        P_CO_AFNAME          IN  VARCHAR2,
        P_CORESSPONDINGCODE  IN  VARCHAR2,
        P_SIDRE              IN  VARCHAR2,
        P_PCODRE             IN  VARCHAR2,
        P_TXDESC             IN  VARCHAR2,
        P_DETAIL             IN  VARCHAR2,
        P_RETURN             OUT NUMBER,
        P_RETURN_ERROR       OUT VARCHAR2
   )
   IS
        v_count NUMBER DEFAULT 0;
        v_tranid NUMBER DEFAULT 0;
   BEGIN
        SELECT COUNT(1) INTO v_count FROM setran se WHERE se.tranid = p_tranid AND se.deleted = 0;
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
        ELSIF v_count = 1 THEN -- Tìm thấy thì tạo setran mới, áp dụng thay đổi vào gd mới, xoá gd cũ đi
            SELECT setran_seq.NEXTVAL INTO v_tranid FROM dual;

            INSERT INTO setran (
                tranid, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, BRID2, TLID,
                CHKGRPID, CHKID, RSKID, OFFID, OVRRQS, IBT, AFACCTID, CO_AFACCTID, SEACCTID,
                CO_SEACCTID, SECID, SYMBOL, TXTYPE, QUANTITY, RESTRICTEDQTTY, VOTINGREFQTTY,
                DIVIDENDREFQTTY, RETURNREFQTTY, OTHERREFQTTY, AMOUNT, COSTPRICE, FEEAMT, FIRMID,
                AFACCTNO, CO_AFACCTNO, CO_AFACCTNAME, DETAIL, REFTRANID, TXDESC, DELETED, CREATED_BY,
                CREATED_DATE, MODIFIED_BY, MODIFIED_DATE, NOI_NHAN_PHONG_TOA, DATECONTRACT, CONNECTVSD,
                VSDLOCATION, CTCK_REQUEST, BROKER_REQUEST, PHONE_BROKER, CODE_STORE, UP_DEPOSITORY, DOW_DEPOSITORY,
                TOTAL_AMOUNT, CONTRACT, CASHACCOUNT, TAXPAYER, QTTY_DOW, COLLATERAL_MANAGER, MORTGAGE_RECIPIENT,
                PURCHASE_WAREHOUSE, APPROVED_DATE, APPROVED_BY, TRANSFER_WITH_RIGHT, FROM_TYPE, REFNUM_CTCK, TAX_AMOUNT,
                SIDRE, PCODRE, CHAR01, IS_REV_VSD, CORRESPOND_CODE
                )
            SELECT
                v_tranid, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, BRID2, TLID,
                CHKGRPID, CHKID, RSKID, OFFID, OVRRQS, IBT, AFACCTID, CO_AFACCTID, SEACCTID,
                CO_SEACCTID, SECID, SYMBOL, TXTYPE, QUANTITY, RESTRICTEDQTTY, VOTINGREFQTTY,
                DIVIDENDREFQTTY, RETURNREFQTTY, OTHERREFQTTY, AMOUNT, COSTPRICE, FEEAMT, FIRMID,
                AFACCTNO, CO_AFACCTNO, CO_AFACCTNAME, DETAIL, REFTRANID, TXDESC, DELETED, CREATED_BY,
                CREATED_DATE, MODIFIED_BY, MODIFIED_DATE, NOI_NHAN_PHONG_TOA, DATECONTRACT, CONNECTVSD,
                VSDLOCATION, CTCK_REQUEST, BROKER_REQUEST, PHONE_BROKER, CODE_STORE, UP_DEPOSITORY, DOW_DEPOSITORY,
                TOTAL_AMOUNT, CONTRACT, CASHACCOUNT, TAXPAYER, QTTY_DOW, COLLATERAL_MANAGER, MORTGAGE_RECIPIENT,
                PURCHASE_WAREHOUSE, APPROVED_DATE, APPROVED_BY, TRANSFER_WITH_RIGHT, FROM_TYPE, REFNUM_CTCK, TAX_AMOUNT,
                SIDRE, PCODRE, CHAR01, IS_REV_VSD, CORRESPOND_CODE
            FROM SETRAN SE WHERE se.tranid = P_TRANID;

            UPDATE setran se SET
                -- se.txdate = TO_DATE(P_TXDATE, 'YYYYMMDD'),
                -- se.busdate = TO_DATE(P_BUSDATE, 'YYYYMMDD'),
                se.txtype = P_TXTYPE,
                se.afacctid = afacctid,
                se.afacctno = (SELECT af.afacctno FROM afmast af WHERE af.afacctid = P_AFACCTID),
                se.noi_nhan_phong_toa = P_VSDREFNUMBER,
                se.secid = P_SECID,
                se.quantity = TO_NUMBER(P_QUANTITY),
                se.restrictedqtty = TO_NUMBER(P_RESQUANTITY),
                se.costprice = TO_NUMBER(P_COSPRICE),
                se.firmid = P_FIRMID,
                se.co_afacctno = P_CO_AFACCTNO,
                se.co_afacctname = P_CO_AFNAME,
                se.correspond_code = P_CORESSPONDINGCODE,
                se.sidre = P_SIDRE,
                se.pcodre = P_PCODRE,
                se.txdesc = P_TXDESC,
                se.detail = P_DETAIL,
                se.approved_by = P_APPROVED_BY,
                se.status = 1
            WHERE se.tranid = v_tranid;

            UPDATE setran se SET se.deleted = 1 WHERE se.tranid = P_TRANID;
            UPDATE setrana se SET se.deleted = 1 WHERE se.reftranid = P_TRANID;
        END IF;

        P_RETURN := 1;
        P_RETURN_ERROR := 'Sửa thành công';
        COMMIT;
   EXCEPTION WHEN OTHERS THEN
        p_return := -1;
        p_return_error := 'Lỗi không xác định!';
        PKG_LOG.LOGMSG('PROC_EDIT_2356_TRANS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' || SUBSTR(SQLERRM,1,500)) ;
        ROLLBACK;
        RETURN;
   END;

   PROCEDURE PRC_CHECK_DETAIL_2224
    (
        P_TRANID IN NUMBER,
        P_RETURN OUT  NUMBER
    )
   IS
        V_COUNT NUMBER := 0;
        V_DETAIL VARCHAR(1 char) := 'N';
        V_TLTXCD VARCHAR2(10);
        V_AFACCTNO VARCHAR2(20);
   BEGIN
        SELECT DETAIL,TLTXCD INTO V_DETAIL,V_TLTXCD FROM SETRAN WHERE TRANID = P_TRANID AND DELETED = 0;
        IF (V_TLTXCD = '2224') THEN
            IF V_DETAIL = 'Y' THEN
                SELECT COUNT(*) INTO V_COUNT FROM SETRANDTL WHERE TRANID = P_TRANID AND DELETED = 0;
                IF V_COUNT = 0  THEN
                    P_RETURN := -1;
                    RETURN;
                ELSE
                    P_RETURN := 0;
                    RETURN;
                END IF;
            ELSIF (V_DETAIL = 'N') THEN
                SELECT AFACCTNO INTO V_AFACCTNO FROM SETRAN WHERE TRANID = P_TRANID AND DELETED = 0;
                SELECT COUNT(0) INTO V_COUNT FROM AFMAST WHERE AFACCTNO LIKE '%' || V_AFACCTNO || '%' AND DELETED = 0;
                IF(V_COUNT > 1) THEN
                    P_RETURN := -1;
                    RETURN;
                ELSE
                    P_RETURN := 0;
                    RETURN;
                END IF;
            END IF;
        ELSIF (V_TLTXCD = '2227') THEN
            IF V_DETAIL = 'Y' THEN
                SELECT COUNT(*) INTO V_COUNT FROM SETRANDTL WHERE TRANID = P_TRANID AND DELETED = 0;
                IF V_COUNT = 0  THEN
                    P_RETURN := -1;
                    RETURN;
                ELSE
                    P_RETURN := 0;
                    RETURN;
                END IF;
            ELSIF (V_DETAIL = 'N') THEN
                SELECT AFACCTNO INTO V_AFACCTNO FROM SETRAN WHERE TRANID = P_TRANID AND DELETED = 0;
                SELECT COUNT(0) INTO V_COUNT FROM AFMAST WHERE AFACCTNO LIKE '%' || V_AFACCTNO || '%' AND DELETED = 0;
                IF(V_COUNT > 1) THEN
                    P_RETURN := -1;
                    RETURN;
                ELSE
                    P_RETURN := 0;
                    RETURN;
                END IF;
            ELSE
                P_RETURN := 0;
                RETURN;
            END IF;
        END IF;

   EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
   END;
   -- Enter further code below as specified in the Package spec.
END;
/
