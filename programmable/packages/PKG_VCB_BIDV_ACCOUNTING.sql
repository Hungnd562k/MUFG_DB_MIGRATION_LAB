CREATE OR REPLACE PACKAGE pkg_vcb_bidv_accounting
  IS
-- Purpose: Hạch toán tiền thanh toán BIDV, VCB
--
-- MODIFICATION HISTORY
-- Hungnd      07/10/2024    Hạch toán tiền thanh toán BIDV, VCB
-- ---------   ------  ------------------------------------------
EXTERNAL_TRANTYPE_SENT_BIDV_CITAD NUMBER := 1;-- TTBT cổ phiếu/TPDN nộp sang BIDV(citad)
EXTERNAL_TRANTYPE_REV_BIDV NUMBER := 2;-- TTBT cổ phiếu/TPDN nhận từ BIDV
EXTERNAL_TRANTYPE_SENT_VCB_CITAD NUMBER := 3;-- TT mua TPRL nộp sang TK tổng tại VCB(citad)
EXTERNAL_TRANTYPE_REV_INTEREST_BIDV NUMBER := 4;-- Nhận tiền cổ tức/trái tức từ BIDV
EXTERNAL_TRANTYPE_REV_INTEREST_VCB NUMBER := 5;-- Nhận tiền trái tức từ VCB

CA_TAX_COLLECTION_BANK VARCHAR2(10) := 'MUFG';
PROCEDURE PROC_GET_AMOUNT(
    P_TRANTYPE IN NUMBER,
    P_BUSINESS_TYPE IN NUMBER,
    P_TXDATE IN DATE,
    P_CAID IN NUMBER,
    P_AMOUNT OUT NUMBER
);

PROCEDURE PROC_INSERT_COMMON(
    P_TXDATE IN DATE,
    P_BUSDATE IN DATE,
    P_TRANTYPE IN NUMBER,
    P_BUSINESS_TYPE IN NUMBER,
    P_REF_TRANID IN NUMBER,
    P_DSB_AMOUNT IN NUMBER,
    P_AMOUNT IN NUMBER,
    P_RECV_ACC IN VARCHAR2,
    P_RECV_BANK IN VARCHAR2,
    P_BENEFICIARY IN VARCHAR2,
    P_CREATED_BY IN VARCHAR2,
    P_CREATED_DATE IN DATE,
    P_TRANID IN OUT NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_INSERT_ACCOUNTING_DETAILS(
    P_DECR_ACCOUNT IN VARCHAR2,
    P_DECR_ACCNAME IN VARCHAR2,
    P_INCR_ACCOUNT IN VARCHAR2,
    P_INCR_ACCNAME IN VARCHAR2,
    P_AMOUNT IN NUMBER,
    P_DESC IN VARCHAR2,
    P_CREATED_BY IN VARCHAR2,
    P_CREATED_DATE IN DATE,
    P_MASTER_TRANID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_INSERT_REF_ACCOUNTING_DETAILS(
    P_MASTER_TRANID IN NUMBER,
    P_TRAN_TYPE IN NUMBER,
    P_BUSINESS_TYPE IN VARCHAR2,
    P_CAID IN NUMBER,
    P_TXDATE IN DATE,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_DELETE_TRAN_BY_ID(
    P_TRANID IN NUMBER,
    P_MODIFIED_BY IN VARCHAR2,
    P_MODIFIED_DATE IN DATE,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_APPROVE_TRAN(
    P_TRANID IN NUMBER,
    P_MODIFIED_BY IN VARCHAR2,
    P_MODIFIED_DATE IN DATE,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_REJECT_TRAN(
    P_TRANID IN NUMBER,
    P_MODIFIED_BY IN VARCHAR2,
    P_MODIFIED_DATE IN DATE,
    P_RETURN OUT NUMBER,
    P_RETURN_MESSAGE OUT VARCHAR2
);

PROCEDURE PROC_GET_ALL_TRAN(
    P_TRANID  IN NUMBER,
    P_CUR_1   OUT PKG_COMMON.TCURSOR,
    P_CUR_2   OUT PKG_COMMON.TCURSOR
);

PROCEDURE PROC_DELETE_OLD_ACCOUNTING_TRANS(
    P_MASTER_ID IN DECIMAL,
    P_RETURN OUT DECIMAL,
    P_RETURN_MESSAGE OUT VARCHAR2
);

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_vcb_bidv_accounting
IS
-- Purpose: Hạch toán tiền thanh toán BIDV, VCB
--
-- MODIFICATION HISTORY
-- Hungnd      07/10/2024    Hạch toán tiền thanh toán BIDV, VCB
-- Version 04_20250729_01
-- Purpose:  check logic đối với catype in ( 14, 28)  and TAXCOLLECTPLACE='HDB' ---> Sum giá trị tiền trước thuế , còn lại logic cũ số tiền sau thuế case bản nhà: caid = 2726869
-- Link bug: https://qlda.navisoft.com.vn/browse/HDBDSB-1874
-- ---------   ------  ------------------------------------------

    PROCEDURE PROC_GET_AMOUNT(
        P_TRANTYPE IN NUMBER,
        P_BUSINESS_TYPE IN NUMBER,
        P_TXDATE IN DATE,
        P_CAID IN NUMBER,
        P_AMOUNT OUT NUMBER
    )
    IS
        V_AMOUNT NUMBER DEFAULT 0;
        V_AFACCTNO_PREFIX VARCHAR2(10);
        V_CATYPE VARCHAR2(10);
        V_TAXCOLLECTPLACE VARCHAR2(50); -- Nơi thu thuế
        V_TAXAMT NUMBER DEFAULT 0;
        -- SETTLETYPE SM: Chuyển tiền mua, RM: Nhận tiền bán
    BEGIN
        IF P_BUSINESS_TYPE = 1 THEN -- Trong nước
            V_AFACCTNO_PREFIX := PKG_COMMON.C_AF_FIX_TN;
        ELSIF P_BUSINESS_TYPE = 2 THEN -- Nước ngoài
            V_AFACCTNO_PREFIX := PKG_COMMON.C_AF_FIX_NN;
        END IF;

/*      1    TTBT cổ phiếu/TPDN nộp sang BIDV (citad)
        2    TTBT cổ phiếu/TPDN nhận từ BIDV

        3    TT mua TPRL nộp sang TK tổng tại VCB (citad)
        4    Nhận tiền cổ tức/trái tức từ BIDV
        5    Nhận tiền trái tức từ VCB*/

        pkg_log.logmsg('@@@ PROC_GET_AMOUNT TRACE: P_TRANTYPE: ' || P_TRANTYPE || ', P_TXDATE: ' || P_TXDATE || ', P_CAID: ' || P_CAID || ',V_AFACCTNO_PREFIX:' || V_AFACCTNO_PREFIX);
        IF P_TRANTYPE = EXTERNAL_TRANTYPE_SENT_BIDV_CITAD THEN -- TTBT cổ phiếu/TPDN nộp sang BIDV (citad)
            SELECT GREATEST(SUM(CASE WHEN A.SETTLETYPE = 'SM' THEN A.send_amount ELSE 0 END) - SUM(CASE WHEN a.SETTLETYPE = 'RM' THEN a.receive_amount ELSE 0 END), 0) INTO V_AMOUNT
            FROM (
                SELECT a.afacctno, 
                    -- Sửa đổi logic tính số tiền hệ thống khi có giao dịch NPF 06.02.2026:
                    -- Số tiền hệ thống = Sum(amount SM) - Sum(amount RM)
                    -- Chiều SM(phát sinh sửa đổi): 
                    -- Nếu là gd NPF(KH là tổ chức nước ngoài) sửa thay vì tính full giá trị lệnh -> chỉ tính holdamountT0 + holdamount T1 - phí giao dịch - phí môi giới (nếu thu hộ)
                    -- Nếu ko phải NPF -> giữ nguyên lấy full giá trị lệnh
                    -- Chiều RM tính nguyên giá trị lệnh
                    case when a.settletype = 'SM' and af.ciftype <> '001' then nvl(od.holdamountt0 + od.holdamountt1 - od.feerecord - decode(od.npf_tfee,'Y',od.feeamt, 0), 0)
                        when a.settletype = 'SM' and af.cifno = '001' then nvl(a.amount, 0)
                        else 0
                    end as send_amount,
                    decode(a.settletype,'RM', nvl(a.amount, 0)) receive_amount,
                    a.SETTLEDATE, a.SETTLETYPE
                FROM STSCHD a
                INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                inner join odmast od on od.orderid = a.orgorderid
                inner join afmast af on af.afacctno = od.afacctno
                WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'N'
                AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                    AND a.deleted = 0
                    and trunc(a.settledate) = trunc(p_txdate)
                    and substr(a.afacctno,1,4) = v_afacctno_prefix and length(a.afacctno) = 10
            ) A;
        ELSIF P_TRANTYPE = EXTERNAL_TRANTYPE_REV_BIDV THEN -- TTBT cổ phiếu/TPDN nhận từ BIDV
            SELECT GREATEST(SUM(CASE WHEN A.SETTLETYPE = 'RM' THEN A.AMOUNT ELSE 0 END) - SUM(CASE WHEN a.SETTLETYPE = 'SM' THEN a.AMOUNT ELSE 0 END), 0) INTO V_AMOUNT
            FROM (
                SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE  FROM STSCHD a
                INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'N'
                AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                 AND a.deleted = 0
            ) A WHERE TRUNC(A.SETTLEDATE) = TRUNC(P_TXDATE)
                AND SUBSTR(a.afacctno, 1, 4) = V_AFACCTNO_PREFIX  AND LENGTH (a.afacctno) = 10;
        ELSIF P_TRANTYPE = EXTERNAL_TRANTYPE_SENT_VCB_CITAD THEN -- TT mua TPRL nộp sang TK tổng tại VCB (citad)
        IF  NVL( P_CAID ,0) > 0 THEN
            SELECT AMOUNT INTO V_AMOUNT FROM V_STSCHD A WHERE A.STSCHDID = P_CAID;
        ELSE

           SELECT GREATEST(SUM(CASE WHEN A.SETTLETYPE = 'SM' THEN A.AMOUNT ELSE 0 END) - SUM(CASE WHEN a.SETTLETYPE = 'RM' THEN a.AMOUNT ELSE 0 END), 0) INTO V_AMOUNT
            FROM (
                SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE  FROM STSCHD a
                INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'Y'
                AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                 AND a.deleted = 0
            ) A WHERE TRUNC(A.SETTLEDATE) = TRUNC(P_TXDATE)  AND LENGTH (a.afacctno) = 10  ;

        END IF;



        ELSIF P_TRANTYPE IN (EXTERNAL_TRANTYPE_REV_INTEREST_BIDV , EXTERNAL_TRANTYPE_REV_INTEREST_VCB  ) THEN -- Nhận tiền cổ tức/trái tức từ VCB hoặc bidv
             /*SELECT    SUM(a.amount - case when  nvl(camast.TAXCOLLECTPLACE ,'abcxyz') IN ( 'TCPH', CA_TAX_COLLECTION_BANK ) then
              nvl(a.taxamt,0) else 0 end) AS amount
             into V_AMOUNT
             FROM catran a
             INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
             INNER JOIN afmast ON a.AFACCTNO = afmast.AFACCTNO
             INNER JOIN securities s ON s.secid = a.secid
             LEFT JOIN ( SELECT * FROM ALLCODE  WHERE CDTYPE = 'CAMAST' AND CDNAME = 'CATYPE' ) AL1 ON CAMAST.CATYPE = AL1.CDVAL
             WHERE a.deleted = 0    AND A.amount > 0 and a.tltxcd = '3311'
             AND afmast.AFLEVEL = 1
             and a.caid = P_CAID;*/

             -- Hungnd 29.07.2025: sửa logic tính số tiền hệ thống, số tiền thực hiện với catype in (14, 28), nơi thu thuế HDB
             SELECT SUM(a.amount), ca.catype, ca.taxcollectplace, SUM(a.taxamt) INTO V_AMOUNT, V_CATYPE, V_TAXCOLLECTPLACE, V_TAXAMT
             FROM catran a
             INNER JOIN CAMAST ca ON A.CAID = ca.CAID
             INNER JOIN afmast af ON a.AFACCTNO = af.AFACCTNO
             INNER JOIN securities s ON s.secid = a.secid
             LEFT JOIN ( SELECT * FROM ALLCODE  WHERE CDTYPE = 'CAMAST' AND CDNAME = 'CATYPE' ) AL1 ON CA.CATYPE = AL1.CDVAL
             WHERE a.deleted = 0    AND A.amount > 0 and a.tltxcd = '3311'
             AND af.AFLEVEL = 1
             and a.caid = P_CAID
             GROUP BY ca.catype, ca.taxcollectplace;

             IF V_TAXCOLLECTPLACE = CA_TAX_COLLECTION_BANK AND V_CATYPE IN (14, 28) THEN
                V_AMOUNT := V_AMOUNT;
             ELSE
                V_AMOUNT := V_AMOUNT - V_TAXAMT;
             END IF;
        END IF;

        P_AMOUNT := NVL(V_AMOUNT, 0);
        pkg_log.logmsg('@@@ PROC_GET_AMOUNT TRACE: P_AMOUNT: ' || P_AMOUNT);
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_AMOUNT := -1;
        RETURN;
    END;

    PROCEDURE PROC_INSERT_COMMON(
        P_TXDATE IN DATE,
        P_BUSDATE IN DATE,
        P_TRANTYPE IN NUMBER,
        P_BUSINESS_TYPE IN NUMBER,
        P_REF_TRANID IN NUMBER,
        P_DSB_AMOUNT IN NUMBER,
        P_AMOUNT IN NUMBER,
        P_RECV_ACC IN VARCHAR2,
        P_RECV_BANK IN VARCHAR2,
        P_BENEFICIARY IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        P_CREATED_DATE IN DATE,
        P_TRANID IN OUT NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_tranid NUMBER;
        v_count NUMBER DEFAULT 0;
        v_BUSINESS_TYPE NUMBER DEFAULT 0;
    BEGIN
        -- Begin validate
        IF P_TRANID <> 0 THEN -- update giao dịch
            SELECT COUNT(1) INTO v_count FROM od_payment_external a WHERE a.tranid = P_TRANID AND a.deleted = 0 AND a.status = 1;
            IF v_count = 0 THEN
                P_RETURN := -1;
                P_RETURN_MESSAGE := 'Không tìm thấy giao dịch';
                RETURN;
            END IF;
        END IF;

        IF P_REF_TRANID IS NOT NULL THEN
            SELECT COUNT(1) INTO v_count FROM camast ca WHERE ca.caid = v_tranid AND ca.deleted = 0;
            IF v_count = 0 THEN
                P_RETURN := -1;
                P_RETURN_MESSAGE := 'Không tìm thấy quyền liên quan';
            END IF;
        END IF;
        -- End validate
       v_BUSINESS_TYPE := P_BUSINESS_TYPE;
       IF  P_TRANTYPE   IN (EXTERNAL_TRANTYPE_REV_INTEREST_BIDV, EXTERNAL_TRANTYPE_REV_INTEREST_VCB,EXTERNAL_TRANTYPE_SENT_VCB_CITAD) THEN
         v_BUSINESS_TYPE := 0;
       END IF;
        IF P_TRANID <> 0 THEN
            v_tranid := P_TRANID;

            UPDATE od_payment_external a
                SET
                    txdate = P_TXDATE,
                    tran_type = P_TRANTYPE,
                    business_type = v_BUSINESS_TYPE,
                    ref_tranid = P_REF_TRANID,
                    amount = P_AMOUNT,
                    modified_by = P_CREATED_BY,
                    modified_date = P_CREATED_DATE
            WHERE a.tranid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        ELSE
            SELECT vcb_bidv_accounting.NEXTVAL INTO v_tranid FROM dual;

            INSERT INTO od_payment_external(txdate, busdate, tran_type, business_type, ref_tranid, dsb_amount, amount, recv_acc, recv_bank, beneficiary, created_by, created_date, tranid)
            VALUES(P_TXDATE, P_BUSDATE, P_TRANTYPE, v_BUSINESS_TYPE, P_REF_TRANID, P_DSB_AMOUNT, P_AMOUNT, P_RECV_ACC, P_RECV_BANK, P_BENEFICIARY, P_CREATED_BY, P_CREATED_DATE, v_tranid);
        END IF;

        P_TRANID := v_tranid;
        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Lưu thành công!';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_TRANID := 0;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
        RETURN;
    END PROC_INSERT_COMMON;

    PROCEDURE PROC_INSERT_ACCOUNTING_DETAILS(
        P_DECR_ACCOUNT IN VARCHAR2,
        P_DECR_ACCNAME IN VARCHAR2,
        P_INCR_ACCOUNT IN VARCHAR2,
        P_INCR_ACCNAME IN VARCHAR2,
        P_AMOUNT IN NUMBER,
        P_DESC IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        P_CREATED_DATE IN DATE,
        P_MASTER_TRANID IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_tranid NUMBER;
        v_deleted NUMBER DEFAULT 0;
        v_status NUMBER DEFAULT 1;
    BEGIN

        SELECT vcb_bidv_accounting_detail.NEXTVAL INTO v_tranid FROM dual;

        INSERT INTO od_payment_external_detail(tranid, masterid, decre_account, decre_accname, incr_account, incr_accname, amount, description, created_by, created_date, status, deleted)
        VALUES(v_tranid, P_MASTER_TRANID, P_DECR_ACCOUNT, P_DECR_ACCNAME, P_INCR_ACCOUNT, P_INCR_ACCNAME, P_AMOUNT, P_DESC, P_CREATED_BY, P_CREATED_DATE, v_status, v_deleted);

        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Lưu thành công!';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_INSERT_ACCOUNTING_DETAILS;

    PROCEDURE PROC_INSERT_REF_ACCOUNTING_DETAILS(
        P_MASTER_TRANID IN NUMBER,
        P_TRAN_TYPE IN NUMBER,
        P_BUSINESS_TYPE IN VARCHAR2,
        P_CAID IN NUMBER,
        P_TXDATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_tablename VARCHAR2(100);
        V_AFACCTNO_PREFIX VARCHAR2(50);
    BEGIN
        IF P_BUSINESS_TYPE = 1 THEN -- Trong nước
            V_AFACCTNO_PREFIX := PKG_COMMON.C_AF_FIX_TN;
        ELSIF P_BUSINESS_TYPE = 2 THEN -- Nước ngoài
            V_AFACCTNO_PREFIX := PKG_COMMON.C_AF_FIX_NN;
        END IF;

        IF P_TRAN_TYPE = 1 THEN
            v_tablename := 'STSCHD';
            INSERT INTO od_payment_external_ref_trans(masterid, tablename, afacttno, amount, settledate, settletype, status, deleted, reftranid)
            SELECT P_MASTER_TRANID, V_TABLENAME, afacctno, amount, SETTLEDATE, SETTLETYPE, 1, 0,  stschdid FROM (
               SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE, a.stschdid  FROM STSCHD a
                INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'N'
                AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                 AND a.deleted = 0
            ) A WHERE TRUNC(A.SETTLEDATE) = TRUNC(P_TXDATE)
                AND SUBSTR(a.afacctno, 1, 4) = V_AFACCTNO_PREFIX   AND LENGTH (a.afacctno) = 10;


        ELSIF P_TRAN_TYPE = 2 THEN
            v_tablename := 'STSCHD';
            INSERT INTO od_payment_external_ref_trans(masterid, tablename, afacttno, amount, settledate, settletype, status, deleted, reftranid)
            SELECT P_MASTER_TRANID, V_TABLENAME, afacctno, amount, SETTLEDATE, SETTLETYPE, 1, 0,  stschdid FROM (
               SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE, a.stschdid  FROM STSCHD a
                INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'N'
                AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                 AND a.deleted = 0
            ) A WHERE TRUNC(A.SETTLEDATE) = TRUNC(P_TXDATE)
                AND SUBSTR(a.afacctno, 1, 4) = V_AFACCTNO_PREFIX  AND LENGTH (a.afacctno) = 10;
        ELSIF P_TRAN_TYPE = 3 THEN
            v_tablename := 'STSCHD';
            IF NVL(P_CAID,0)  > 0 THEN
               INSERT INTO od_payment_external_ref_trans(masterid, tablename, afacttno, amount, settledate, settletype, status, deleted, reftranid)
                SELECT P_MASTER_TRANID, V_TABLENAME, afacctno, amount, SETTLEDATE, SETTLETYPE, 1, 0,  stschdid FROM (
                   SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE, a.stschdid  FROM STSCHD a
                    INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                    INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                    WHERE    a.deleted = 0
                ) A WHERE  stschdid = P_CAID  AND LENGTH (a.afacctno) = 10;

            ELSE
                INSERT INTO od_payment_external_ref_trans(masterid, tablename, afacttno, amount, settledate, settletype, status, deleted, reftranid)
                SELECT P_MASTER_TRANID, V_TABLENAME, afacctno, amount, SETTLEDATE, SETTLETYPE, 1, 0,  stschdid FROM (
                   SELECT a.afacctno, a.AMOUNT, a.SETTLEDATE, a.SETTLETYPE, a.stschdid  FROM STSCHD a
                    INNER JOIN SECURITIES b ON a.SYMBOL = b.SYMBOL
                    INNER JOIN MARKETS ON b.MARKETID = MARKETS.MARKET_ID
                    WHERE  nvl(b.INDIVIDUAL_BONDS,'N') = 'Y'
                    AND MARKETS.MARKET_CODE <>  'TPCP_CB'
                     AND a.deleted = 0
                ) A WHERE TRUNC(A.SETTLEDATE) = TRUNC(P_TXDATE)
                    AND SUBSTR(a.afacctno, 1, 4) = V_AFACCTNO_PREFIX  AND LENGTH (a.afacctno) = 10;
            END IF;


        ELSIF P_TRAN_TYPE IN (4,5) THEN
            v_tablename := 'CATRAN';
            INSERT INTO od_payment_external_ref_trans(masterid, tablename, afacttno, amount, settledate, settletype, status, deleted, reftranid)
           SELECT  P_MASTER_TRANID, v_tablename, a.afacctno, a.AMT, null, '', 1, 0, a.AUTOID FROM caschd a
             INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
             WHERE a.deleted = 0 AND A.CAID = P_CAID  AND LENGTH (a.afacctno) = 10
            ;
        END IF;


        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Lưu thành công!';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_INSERT_REF_ACCOUNTING_DETAILS;

    PROCEDURE PROC_DELETE_TRAN_BY_ID(
        P_TRANID IN NUMBER,
        P_MODIFIED_BY IN VARCHAR2,
        P_MODIFIED_DATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_check_status VARCHAR2(10);
    BEGIN
        -- Begin validate
        SELECT COUNT(1) INTO v_count FROM od_payment_external a WHERE a.tranid = P_TRANID AND a.status = '1' AND a.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy giao dịch';
            RETURN;
        END IF;

        SELECT COUNT(1) INTO v_count FROM od_payment_external_detail a WHERE a.masterid = P_TRANID AND a.status = '1' AND a.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy bút toán';
            RETURN;
        END IF;
        -- End validate

        -- Begin delete
        UPDATE od_payment_external a SET a.deleted = 1 WHERE a.tranid = P_TRANID;
        UPDATE od_payment_external_detail a SET a.deleted = 1 WHERE a.masterid = P_TRANID;
        UPDATE od_payment_external_ref_trans a SET a.deleted = 1 WHERE a.masterid = P_TRANID;
        -- End delete

        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Xoá giao dịch thành công';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_DELETE_TRAN_BY_ID;

    PROCEDURE PROC_REJECT_TRAN(
        P_TRANID IN NUMBER,
        P_MODIFIED_BY IN VARCHAR2,
        P_MODIFIED_DATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_check_status VARCHAR2(10);
    BEGIN
        -- Begin validate
        SELECT COUNT(1) INTO v_count FROM od_payment_external a WHERE a.tranid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy giao dịch';
        END IF;
        SELECT COUNT(1) INTO v_count FROM od_payment_external_detail a WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy bút toán';
        END IF;
        -- End validate

        -- Begin reject
        UPDATE od_payment_external a SET a.status = 4 WHERE a.tranid = P_TRANID;
        UPDATE od_payment_external_detail a SET a.status = 4 WHERE a.masterid = P_TRANID;
        UPDATE od_payment_external_ref_trans a SET a.status = 4 WHERE a.masterid = P_TRANID;
        -- End reject

        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Từ chối giao dịch thành công';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_REJECT_TRAN;

    PROCEDURE PROC_APPROVE_TRAN(
        P_TRANID IN NUMBER,
        P_MODIFIED_BY IN VARCHAR2,
        P_MODIFIED_DATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_check_status VARCHAR2(10);
    BEGIN
        pkg_log.logmsg('PROC_APPROVE_TRAN TRACE: P_TRANID: ' || P_TRANID);
        -- Begin validate
        SELECT COUNT(1) INTO v_count FROM od_payment_external a WHERE a.tranid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy giao dịch';
        END IF;
        SELECT COUNT(1) INTO v_count FROM od_payment_external_detail a WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy bút toán';
        END IF;
        -- End validate

        -- Begin approve
        UPDATE od_payment_external a SET a.status = 2, a.approved_by = P_MODIFIED_BY, a.approved_date = sysdate WHERE a.tranid = P_TRANID;
        UPDATE od_payment_external_detail a SET a.status = 2, a.approved_by = P_MODIFIED_BY, a.approved_date = sysdate WHERE a.masterid = P_TRANID;
        UPDATE od_payment_external_ref_trans a SET a.status = 2 WHERE a.masterid = P_TRANID;
        -- End approve

        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Duyệt giao dịch thành công';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_APPROVE_TRAN;

    PROCEDURE PROC_GET_ALL_TRAN(
        P_TRANID  IN NUMBER,
        P_CUR_1   OUT PKG_COMMON.TCURSOR,
        P_CUR_2   OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        OPEN P_CUR_1 FOR
        SELECT * FROM od_payment_external a
        WHERE A.tranid = P_TRANID AND a.deleted = 0;

        OPEN P_CUR_2 FOR
        SELECT a.tranid, a.masterid, a.decre_account AS DECR_ACCOUNT, a.decre_accname AS DECR_ACCNAME, a.incr_account AS INCR_ACCOUNT, a.incr_accname AS INCR_ACCNAME, a.amount, a.description
        FROM od_payment_external_detail a
        WHERE a.masterid = P_TRANID AND a.deleted = 0;
    END PROC_GET_ALL_TRAN;

    -- Dùng để xoá bút toán cũ cho hành động sửa giao dịch, xoá luôn cả giao dịch trace nữa
    PROCEDURE PROC_DELETE_OLD_ACCOUNTING_TRANS(
        P_MASTER_ID IN DECIMAL,
        P_RETURN OUT DECIMAL,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
    BEGIN
        UPDATE od_payment_external_detail a SET a.deleted = 1 WHERE a.masterid = P_MASTER_ID;
        UPDATE od_payment_external_ref_trans a SET a.deleted = 1 WHERE a.masterid = P_MASTER_ID;
        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Xoá bút toán thành công';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định!';
    END PROC_DELETE_OLD_ACCOUNTING_TRANS;
END;
/
