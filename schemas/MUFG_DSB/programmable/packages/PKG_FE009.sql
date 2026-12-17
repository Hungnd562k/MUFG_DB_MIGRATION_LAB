CREATE OR REPLACE PACKAGE                                                             pkg_fe009
  IS
  c_round_number NUMBER := 2;

  PROCEDURE TOTAL
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_01
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_02
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_03
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_04
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_05
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE proc_05_1
 (
    pv_refcursor   IN OUT pkg_report.ref_cursor,
   opt            IN     VARCHAR2,
   brid           IN     VARCHAR2,
   p_afacctno     IN     VARCHAR2,
   p_txmonth      IN     VARCHAR2
   );

 PROCEDURE PROC_06
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

 PROCEDURE PROC_07
 (
  PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

  PROCEDURE PROC_HEADER
 (
    PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );

   PROCEDURE PROC_FOOTER
 (
    PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
  OPT            IN       VARCHAR2,
  BRID           IN       VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR2
 );


    PROCEDURE TOTAL_FOOTER (pv_refcursor   IN OUT pkg_report.ref_cursor,
                     opt            IN     VARCHAR2,
                     brid           IN     VARCHAR2,
                     p_afacctno     IN     VARCHAR2,
                     p_txmonth      IN     VARCHAR2);

          PROCEDURE total_FOOTER_1 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                     opt            IN     VARCHAR2,
                     brid           IN     VARCHAR2,
                     p_afacctno     IN     VARCHAR2,
                     p_txmonth      IN     VARCHAR2);

END;
/

CREATE OR REPLACE PACKAGE BODY                   pkg_fe009
 /* Formatted on 3/17/2023 3:27:07 PM (QP5 v5.336) */ IS

-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY PKG_TD_SIGN_XML.PROC_GET_DATA_TO_SIGN
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- LinhPH      20250724   Thêm địa chỉ ngân hàng tiếng Anh và tiếng Việt
    PROCEDURE TOTAL (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE                    NUMBER;
        V_FROMDATE                         DATE;
        V_TODATE                           DATE;
        V_BUSDATE                          DATE := F_BUSDATE;
        V_COUNT                            NUMBER;
        V_SELLRATE                         NUMBER := 0;
        V_BUYRATE                          NUMBER := 0;
        V_DUE_DATE                         DATE;
        V_SUM_SAFE_CUSTODY_CHARGE_USD      NUMBER;
        V_SUM_SAFE_CUSTODY_CHARGE_CURRENCY VARCHAR2 (32000);
        V_EMP_REFCUR                       SYS_REFCURSOR;
        V_ACCOUNT_CURRENCY                 VARCHAR2(20);
        V_TOTAL_FEE                        NUMBER DEFAULT 0;
        V_TONG_PHI                         NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI                 NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI_BANG_CHU        VARCHAR2(200);
        V_PHI_LUKY_CK                      NUMBER DEFAULT 0;
        V_PHI_BQ_THEO_UQ                   NUMBER DEFAULT 0;
        V_PHI_DK_MSGD                      NUMBER DEFAULT 0;
        V_PHI_GV_VSDC                      NUMBER DEFAULT 0;
        V_PHI_KHAC                         NUMBER DEFAULT 0;
        V_LOAN_FEE                         NUMBER DEFAULT 0;
        V_PHI_GD_CK                        NUMBER DEFAULT 0;
        V_PHI_SUA_LOI                      NUMBER DEFAULT 0;
        V_LOAI_THU_PHI                     VARCHAR2(20);
        V_FEEBANKACCOUNT                   VARCHAR2(50);
        V_FEEBANKACCOUNT_CURRENCY          VARCHAR2(10);
        V_CHECK_BUG                        VARCHAR2(100);
        V_CHECK_NUMBER                     NUMBER;
        V_COUNT_DAY                        NUMBER := 0;
        V_FEE_COLLECTION_DAY               VARCHAR2(5);
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009_TEMP: TOTAL');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
        SELECT NVL(FEE_COLLECTION_DAY, '10')    || '/' INTO V_FEE_COLLECTION_DAY  FROM   AFMAST
        WHERE  AFACCTNO = P_AFACCTNO;
        V_DUE_DATE := TO_DATE (V_FEE_COLLECTION_DAY   || P_TXMONTH, 'DD/MM/YYYY');

        --v_due_date := func_get_trading_date (v_due_date, '01');
        V_DUE_DATE := ADD_MONTHS(V_DUE_DATE, 1);
        WHILE V_COUNT_DAY = 0 LOOP
            SELECT
                COUNT(*) INTO V_COUNT_DAY    FROM   CALENDARS     WHERE
                CLDRDATE = V_DUE_DATE    AND CLDRTYPE = '01'    AND BUSDAY = 'Y';
            IF V_COUNT_DAY = 0 THEN
                V_DUE_DATE:=V_DUE_DATE+1;
            END IF;
        END LOOP;

        SELECT
            ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY  FROM  DUAL;
        DBMS_OUTPUT.PUT_LINE('11'
                             ||V_DUE_DATE );





       SELECT NVL(A.FEE_BANKACCOUNT, A.CASHACCOUNT),
       NVL(B.CURRENCY, 'VND')
      INTO V_FEEBANKACCOUNT, V_FEEBANKACCOUNT_CURRENCY
      FROM AFMAST A  LEFT JOIN API_ACCOUNT_BALANCE B
           ON NVL(A.FEE_BANKACCOUNT, A.CASHACCOUNT) = B.ACCOUNTNUMBER
     WHERE A.AFACCTNO = P_AFACCTNO;

        -- TINH THEO LOAI THU PHI
        V_LOAI_THU_PHI:= 'SAME';

            PKG_LOG.LOGMSG ('PKG_FE009_TEMP: V_FROMDATE:' || V_FROMDATE || ',V_TODATE:'|| V_TODATE || 'P_AFACCTNO:'||P_AFACCTNO);

           SELECT COUNT(0) INTO V_COUNT FROM V_FEETRAN_PAYMENT A
                 LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
           WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
             AND A.AFACCTNO = P_AFACCTNO;


        IF V_COUNT > 0 THEN
    OPEN PV_REFCURSOR FOR
        SELECT
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL') AS BANK_FULLNAME_VI,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL_EN') AS BANK_FULLNAME_EN,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') AS BANK_SHORT_NAME,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'EMAIL_PHONG_LUUKY') AS EMAIL_LUUKY,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_ADDRESS') AS BANK_ADDRESS,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_PHONE') AS BANK_PHONE,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_FAX') AS BANK_FAX,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_SWIFT') AS BANK_SWIFT,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_WEBSITE') AS BANK_WEBSITE,
            AA.*,
            V_LOAN_FEE AS LOAN_FEE,
            CASE
                WHEN AA.CURRENCY = 'VND' THEN ROUND(AA.TONG_PHI_ORG)
                ELSE AA.TONG_PHI_ORG
            END AS TONG_PHI,
            CASE
                WHEN AA.CURRENCY = 'VND' THEN F_NUMBERTOCHAR(TO_CHAR(ROUND(AA.TONG_PHI_ORG)))
                ELSE F_NUMBERTOCHAR_USD(TO_CHAR(ROUND(AA.TONG_PHI_ORG, 2)), AA.CURRENCY)
            END AS TONG_PHI_BANG_CHU,
            CASE
                WHEN V_LOAI_THU_PHI = 'SAME' THEN 0
                ELSE V_TONG_PHI_QUY_DOI
            END AS TONG_PHI_QUY_DOI,
            CASE
                WHEN V_LOAI_THU_PHI = 'SAME' THEN ''
                ELSE V_TONG_PHI_QUY_DOI_BANG_CHU
            END AS TONG_PHI_QUY_DOI_BANG_CHU,
            CASE
                WHEN V_LOAI_THU_PHI = 'SAME' THEN ''
                ELSE V_FEEBANKACCOUNT_CURRENCY
            END AS TONG_PHI_QUY_DOI_CURRENCY,
            CASE
                WHEN V_LOAI_THU_PHI = 'SAME' THEN ''
                ELSE V_FEEBANKACCOUNT_CURRENCY
            END AS TONG_PHI_QUY_DOI_BANG_CHU_CURRENCY
        FROM (
            SELECT V_DUE_DATE AS DUE_DATE, A.*
            FROM (
                SELECT A.*,
                       (PHI_GD_CK + PHI_SUA_LOI + PHI_LUKY_CK + PHI_BQ_THEO_UQ + PHI_DK_MSGD + PHI_GV_VSDC + PHI_KHAC + V_LOAN_FEE) AS TONG_PHI_ORG
                FROM (
                    SELECT
                        AF.CIFNO, AF.AFNAME, A.AFACCTNO,
                        NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT) AS CASHACCOUNT,
                        A.CURRENCY,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '004' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GD_CK,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '805' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_SUA_LOI,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('890') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_LUKY_CK,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('806') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_BQ_THEO_UQ,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('802') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_DK_MSGD,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('002', '001') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GV_VSDC,
                        SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) NOT IN  ('004', '805', '890', '806', '802', '001', '002')  THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_KHAC
                    FROM V_FEETRAN_PAYMENT A
                         LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
                         LEFT JOIN (
                             SELECT AFMAST.AFACCTNO, A.*
                             FROM V_VAT_BY_CHARGECODE A
                                  INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                         ) B ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
                    WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      AND A.AFACCTNO = P_AFACCTNO
                    GROUP BY CIFNO, AFNAME, A.AFACCTNO, NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT), CURRENCY
                ) A
            ) A
        ) AA;
ELSE
    OPEN PV_REFCURSOR FOR
        SELECT
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL') AS BANK_FULLNAME_VI,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL_EN') AS BANK_FULLNAME_EN,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') AS BANK_SHORT_NAME,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'EMAIL_PHONG_LUUKY') AS EMAIL_LUUKY,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_ADDRESS') AS BANK_ADDRESS,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_PHONE') AS BANK_PHONE,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_FAX') AS BANK_FAX,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_SWIFT') AS BANK_SWIFT,
            F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_WEBSITE') AS BANK_WEBSITE,
            '' AS CIFNO, '' AS AFNAME, '' AS AFACCTNO, 0 AS PHI_GD_CK, 0 AS PHI_SUA_LOI,
            0 AS PHI_LUKY_CK, 0 AS PHI_BQ_THEO_UQ, 0 AS PHI_DK_MSGD, 0 AS PHI_GV_VSDC, 0 AS PHI_KHAC,
            0 AS LOAN_FEE, '' AS CURRENCY, F_BUSDATE AS DUE_DATE, 0 AS TONG_PHI,
            '' AS TONG_PHI_BANG_CHU, 0 AS CASHACCOUNT, 0 AS TONG_PHI_QUY_DOI,
            '' AS TONG_PHI_QUY_DOI_BANG_CHU, '' AS TONG_PHI_QUY_DOI_CURRENCY,
            '' AS TONG_PHI_QUY_DOI_BANG_CHU_CURRENCY
        FROM DUAL;
END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE TOTAL_FOOTER (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE                    NUMBER;
        V_FROMDATE                         DATE;
        V_TODATE                           DATE;
        V_BUSDATE                          DATE := F_BUSDATE;
        V_COUNT                            NUMBER;
        V_SELLRATE                         NUMBER := 0;
        V_BUYRATE                          NUMBER := 0;
        V_DUE_DATE                         DATE;
        V_SUM_SAFE_CUSTODY_CHARGE_USD      NUMBER;
        V_SUM_SAFE_CUSTODY_CHARGE_CURRENCY VARCHAR2 (32000);
        V_EMP_REFCUR                       SYS_REFCURSOR;
        V_ACCOUNT_CURRENCY                 VARCHAR2(20);
        V_TOTAL_FEE                        NUMBER DEFAULT 0;
        V_TONG_PHI                         NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI                 NUMBER DEFAULT 0;
        V_PHI_LUKY_CK                      NUMBER DEFAULT 0;
        V_PHI_BQ_THEO_UQ                   NUMBER DEFAULT 0;
        V_PHI_DK_MSGD                      NUMBER DEFAULT 0;
        V_PHI_GV_VSDC                      NUMBER DEFAULT 0;
        V_PHI_KHAC                         NUMBER DEFAULT 0;
        V_LOAN_FEE                         NUMBER DEFAULT 0;
        V_PHI_GD_CK                        NUMBER DEFAULT 0;
        V_PHI_SUA_LOI                      NUMBER DEFAULT 0;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: total_FOOTER');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
        V_DUE_DATE := TO_DATE ('10/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_DUE_DATE := FUNC_GET_TRADING_DATE (V_DUE_DATE, '01');
        SELECT
            ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY
        FROM
            DUAL;
        PKG_LOG.LOGMSG ('PKG_FE009: v_todate'
                        || V_TODATE);





        --read from proc 01
        PKG_FE009.PROC_01(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE       VARCHAR2(100);
            V_AFACCTNO     VARCHAR2(200);
            V_API_CURRENCY VARCHAR2(100);
            V_CURRENCY     VARCHAR2(100);
            V_MARKETVALUE  NUMBER;
            V_AUC_VALUE    NUMBER;
            V_FEEVALUE_USD NUMBER;
            V_FEEVALUE_VND NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_AFACCTNO, V_API_CURRENCY, V_CURRENCY, V_MARKETVALUE, V_AUC_VALUE, V_FEEVALUE_USD, V_FEEVALUE_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                IF V_ACCOUNT_CURRENCY = 'USD' THEN
                    V_TONG_PHI := V_TONG_PHI + NVL(V_FEEVALUE_USD, 0);
                ELSE
                    V_TONG_PHI := V_TONG_PHI + NVL(V_FEEVALUE_VND, 0);
                END IF;


                --V_PHI_LUKY_CK := V_PHI_LUKY_CK + NVL(V_auc_value, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_AUC_VALUE = '
                           || V_AUC_VALUE);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 02
        PKG_FE009.PROC_02(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_AFACCTNO                 VARCHAR2(200);
            V_TXDATE                   DATE;
            V_SETTLEDATE               DATE;
            V_ORDERID                  NUMBER;
            V_ODTYPE                   VARCHAR2(200);
            V_SYMBOL                   VARCHAR2(100);
            V_FEEAMT                   NUMBER;
            V_PHISUALOI                NUMBER;
            V_PHI_SUA_LOI              NUMBER;
            V_PHI_SUA_LOI_QUY_DOI_VND  NUMBER;
            V_PHI_SUA_LOI_QUY_DOI_USD  NUMBER;
            V_CURRENCY                 VARCHAR2(100);
            V_PHI_GD_CK                NUMBER;
            V_PHI_GD_CK_QUY_DOI_USD    NUMBER;
            V_PHI_GD_CK_QUY_DOI_VND    NUMBER;
            V_PHI_SUA_LOI_CHUA_QUY_DOI NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_AFACCTNO, V_TXDATE, V_SETTLEDATE, V_ORDERID, V_ODTYPE, V_SYMBOL, V_FEEAMT, V_PHISUALOI, V_PHI_SUA_LOI, V_PHI_SUA_LOI_QUY_DOI_VND, V_PHI_SUA_LOI_QUY_DOI_USD, V_CURRENCY, V_PHI_GD_CK, V_PHI_GD_CK_QUY_DOI_USD, V_PHI_GD_CK_QUY_DOI_VND, V_PHI_SUA_LOI_CHUA_QUY_DOI;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI_SUA_LOI, 0) + NVL(V_PHI_GD_CK, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_VND, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_SUA_LOI_QUY_DOI_VND, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_VND, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_02 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_02 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 03
        PKG_FE009.PROC_03(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_VND, 0) + NVL(V_PHI_QUY_DOI_USD, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_VND, 0) + NVL(V_PHI_QUY_DOI_USD, 0);

                --V_PHI_BQ_THEO_UQ := V_PHI_BQ_THEO_UQ + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_03 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_03 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 04
        PKG_FE009.PROC_04(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_PHI_DK_MSGD := V_PHI_DK_MSGD + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_04 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_04 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 05
        PKG_FE009.PROC_05(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE     DATE;
            V_CURRENCY   VARCHAR2(100);
            V_TXDESC     VARCHAR2(200);
            V_AMOUNT     NUMBER;
            V_CHARGECODE VARCHAR2(30);
            V_PHIQUYDOI  NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_CURRENCY, V_TXDESC, V_AMOUNT, V_CHARGECODE;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                IF V_CURRENCY = V_ACCOUNT_CURRENCY THEN
                    V_TONG_PHI := V_TONG_PHI + NVL(V_AMOUNT, 0);

                    --V_PHI_GV_VSDC := V_PHI_GV_VSDC + NVL(V_AMOUNT, 0);
                ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                    V_TONG_PHI := V_TONG_PHI + ROUND (NVL(V_AMOUNT, 0) / V_BUYRATE, 2);

                    --V_PHI_GV_VSDC := V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) / v_buyrate, 2);
                ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN
                    V_TONG_PHI := V_TONG_PHI + ROUND (NVL(V_AMOUNT, 0) * V_SELLRATE, 2);

                    -- V_PHI_GV_VSDC :=  V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) * v_SELLrate, 2);
                END IF;
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_05 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_05 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 06
        PKG_FE009.PROC_06(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_PHI_KHAC := V_PHI_KHAC + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_06 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_06 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 07
        PKG_FE009.PROC_07(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_AFACCTNO        VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_AFACCTNO, V_TXDATE, V_TXDESC, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_LOAN_FEE := V_LOAN_FEE + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_07 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_07 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'  || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;

        PKG_LOG.LOGMSG('PROC_TOTAL: TONG_PHI = '
                       || V_TONG_PHI
                       || ', TONG_PHI_QUY_DOI = '
                       || V_TONG_PHI_QUY_DOI );
         IF V_TONG_PHI > 0 THEN
            -- Ghi lại thông điệp log về tổng phí
            PKG_LOG.LOGMSG('TOTAL_FOOTER V_TONG_PHI = ' || V_TONG_PHI);

            -- Mở con trỏ với giá trị tổng phí đã được tính toán
            OPEN PV_REFCURSOR FOR
                SELECT
                    -- Nếu tiền tệ là 'VND', làm tròn tổng phí, nếu không, giữ nguyên
                    CASE
                        WHEN V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(V_TONG_PHI)
                        ELSE V_TONG_PHI
                    END AS TONG_PHI,
                    -- Tổng phí quy đổi
                    V_TONG_PHI_QUY_DOI AS TONG_PHI_QUY_DOI,
                    -- Tiền tệ của tài khoản
                    V_ACCOUNT_CURRENCY AS CURRENCY
                FROM DUAL;

        ELSE
            -- Nếu tổng phí nhỏ hơn hoặc bằng 0, mở con trỏ với các giá trị mặc định
            OPEN PV_REFCURSOR FOR
                SELECT
                    0 AS TONG_PHI,
                    0 AS TONG_PHI_QUY_DOI,
                    ' ' AS CURRENCY
                FROM DUAL;
        END IF;


    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE TOTAL_FOOTER_1 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE                    NUMBER;
        V_FROMDATE                         DATE;
        V_TODATE                           DATE;
        V_BUSDATE                          DATE := F_BUSDATE;
        V_COUNT                            NUMBER;
        V_SELLRATE                         NUMBER := 0;
        V_BUYRATE                          NUMBER := 0;
        V_DUE_DATE                         DATE;
        V_SUM_SAFE_CUSTODY_CHARGE_USD      NUMBER;
        V_SUM_SAFE_CUSTODY_CHARGE_CURRENCY VARCHAR2 (32000);
        V_EMP_REFCUR                       SYS_REFCURSOR;
        V_ACCOUNT_CURRENCY                 VARCHAR2(20);
        V_TOTAL_FEE                        NUMBER DEFAULT 0;
        V_TONG_PHI                         NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI                 NUMBER DEFAULT 0;
        V_PHI_LUKY_CK                      NUMBER DEFAULT 0;
        V_PHI_BQ_THEO_UQ                   NUMBER DEFAULT 0;
        V_PHI_DK_MSGD                      NUMBER DEFAULT 0;
        V_PHI_GV_VSDC                      NUMBER DEFAULT 0;
        V_PHI_KHAC                         NUMBER DEFAULT 0;
        V_LOAN_FEE                         NUMBER DEFAULT 0;
        V_PHI_GD_CK                        NUMBER DEFAULT 0;
        V_PHI_SUA_LOI                      NUMBER DEFAULT 0;
        V_COUNT_CHAR01                     NUMBER;
        V_FEEPAYTYPE                       VARCHAR2(10);
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: TOTAL');
         V_FROMDATE := TO_DATE('01/' || P_TXMONTH, 'DD/MM/YYYY');
            V_TODATE := LAST_DAY(V_FROMDATE);
            V_DUE_DATE := TO_DATE('10/' || P_TXMONTH, 'DD/MM/YYYY');
            V_DUE_DATE := FUNC_GET_TRADING_DATE(V_DUE_DATE, '01');

            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY
            FROM DUAL;




       SELECT COUNT(*) INTO V_COUNT_CHAR01
        FROM FEETRAN_PAYMENT A
        WHERE A.AFACCTNO = P_AFACCTNO
        AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
        AND A.CHAR01 = 'Y';

        --read from proc 01
        PKG_FE009.PROC_01(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE       VARCHAR2(100);
            V_AFACCTNO     VARCHAR2(200);
            V_API_CURRENCY VARCHAR2(100);
            V_CURRENCY     VARCHAR2(100);
            V_MARKETVALUE  NUMBER;
            V_AUC_VALUE    NUMBER;
            V_FEEVALUE_USD NUMBER;
            V_FEEVALUE_VND NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_AFACCTNO, V_API_CURRENCY, V_CURRENCY, V_MARKETVALUE, V_AUC_VALUE, V_FEEVALUE_USD, V_FEEVALUE_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                IF V_ACCOUNT_CURRENCY = 'USD' THEN
                    V_TONG_PHI := V_TONG_PHI + NVL(V_FEEVALUE_USD, 0);
                ELSE
                    V_TONG_PHI := V_TONG_PHI + NVL(V_FEEVALUE_VND, 0);
                END IF;


                --V_PHI_LUKY_CK := V_PHI_LUKY_CK + NVL(V_auc_value, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_AUC_VALUE = '
                           || V_AUC_VALUE);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 02
        PKG_FE009.PROC_02(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_AFACCTNO                 VARCHAR2(200);
            V_TXDATE                   DATE;
            V_SETTLEDATE               DATE;
            V_ORDERID                  NUMBER;
            V_ODTYPE                   VARCHAR2(200);
            V_SYMBOL                   VARCHAR2(100);
            V_FEEAMT                   NUMBER;
            V_PHISUALOI                NUMBER;
            V_PHI_SUA_LOI              NUMBER;
            V_PHI_SUA_LOI_QUY_DOI_VND  NUMBER;
            V_PHI_SUA_LOI_QUY_DOI_USD  NUMBER;
            V_CURRENCY                 VARCHAR2(100);
            V_PHI_GD_CK                NUMBER;
            V_PHI_GD_CK_QUY_DOI_USD    NUMBER;
            V_PHI_GD_CK_QUY_DOI_VND    NUMBER;
            V_PHI_SUA_LOI_CHUA_QUY_DOI NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_AFACCTNO, V_TXDATE, V_SETTLEDATE, V_ORDERID, V_ODTYPE, V_SYMBOL, V_FEEAMT, V_PHISUALOI, V_PHI_SUA_LOI, V_PHI_SUA_LOI_QUY_DOI_VND, V_PHI_SUA_LOI_QUY_DOI_USD, V_CURRENCY, V_PHI_GD_CK, V_PHI_GD_CK_QUY_DOI_USD, V_PHI_GD_CK_QUY_DOI_VND, V_PHI_SUA_LOI_CHUA_QUY_DOI;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI_SUA_LOI, 0) + NVL(V_PHI_GD_CK, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_VND, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_SUA_LOI_QUY_DOI_VND, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_VND, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_02 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_02 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 03
        PKG_FE009.PROC_03(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_VND, 0) + NVL(V_PHI_QUY_DOI_USD, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_VND, 0) + NVL(V_PHI_QUY_DOI_USD, 0);

                --V_PHI_BQ_THEO_UQ := V_PHI_BQ_THEO_UQ + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_03 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_03 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 04
        PKG_FE009.PROC_04(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_PHI_DK_MSGD := V_PHI_DK_MSGD + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_04 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_04 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 05
        PKG_FE009.PROC_05(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE     DATE;
            V_CURRENCY   VARCHAR2(100);
            V_TXDESC     VARCHAR2(200);
            V_AMOUNT     NUMBER;
            V_CHARGECODE VARCHAR2(30);
            V_PHIQUYDOI  NUMBER;
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_CURRENCY, V_TXDESC, V_AMOUNT, V_CHARGECODE;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                IF V_CURRENCY = V_ACCOUNT_CURRENCY THEN
                    V_TONG_PHI := V_TONG_PHI + NVL(V_AMOUNT, 0);

                    --V_PHI_GV_VSDC := V_PHI_GV_VSDC + NVL(V_AMOUNT, 0);
                ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                    V_TONG_PHI := V_TONG_PHI + ROUND (NVL(V_AMOUNT, 0) / V_BUYRATE, 2);

                    --V_PHI_GV_VSDC := V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) / v_buyrate, 2);
                ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN
                    V_TONG_PHI := V_TONG_PHI + ROUND (NVL(V_AMOUNT, 0) * V_SELLRATE, 2);

                    -- V_PHI_GV_VSDC :=  V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) * v_SELLrate, 2);
                END IF;
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_05 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_05 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 06
        PKG_FE009.PROC_06(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_TXDATE, V_TXDESC, V_ORDERID, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_PHI_KHAC := V_PHI_KHAC + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_06 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_06 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;


        --read from proc 07
        PKG_FE009.PROC_07(
            PV_REFCURSOR=> V_EMP_REFCUR,
            OPT=> OPT,
            BRID=> BRID,
            P_AFACCTNO=> P_AFACCTNO,
            P_TXMONTH=> P_TXMONTH
        );
        DECLARE
            V_TXDATE          DATE;
            V_TXDESC          VARCHAR2(3200);
            V_AFACCTNO        VARCHAR2(3200);
            V_ORDERID         NUMBER;
            V_AMOUNT          NUMBER;
            V_PHI             NUMBER;
            V_PHI_QUY_DOI_USD NUMBER;
            V_PHI_QUY_DOI_VND NUMBER;
            V_CURRENCY        VARCHAR2(100);
        BEGIN
            LOOP
                FETCH V_EMP_REFCUR INTO V_AFACCTNO, V_TXDATE, V_TXDESC, V_AMOUNT, V_CURRENCY, V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;
                EXIT WHEN V_EMP_REFCUR%NOTFOUND;
                V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);

                --V_LOAN_FEE := V_LOAN_FEE + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
            END LOOP;

            CLOSE V_EMP_REFCUR;
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_07 V_TONG_PHI = '
                           || V_TONG_PHI);
            PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_07 V_TONG_PHI_QUY_DOI = '
                           || V_TONG_PHI_QUY_DOI);
        EXCEPTION
            WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:'
                               || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                  || ' CODE:'
                                  ||SQLCODE
                                  || ' SQLERRM:'
                                  ||SUBSTR(SQLERRM, 1, 500));
        END;

        PKG_LOG.LOGMSG('PROC_TOTAL_FOOTER_1: TONG_PHI = '
                       || V_TONG_PHI
                       || ', TONG_PHI_QUY_DOI = '
                       || V_TONG_PHI_QUY_DOI
                       || ', V_SELLRATE: '
                       || V_SELLRATE
                       ||' PHI QUY DOI: '
                       || V_TONG_PHI    );
            IF V_TONG_PHI > 0 THEN

                -- PKG_LOG.LOGMSG('TOTAL_FOOTER_1 TONG_PHI_QUY_DOI =' || TONG_PHI_QUY_DOI);
                IF V_COUNT_CHAR01 > 0 THEN
                    SELECT DISTINCT(A.PAYFEETYPE) INTO V_FEEPAYTYPE
                    FROM FEETRAN_PAYMENT A
                    WHERE A.AFACCTNO = P_AFACCTNO
                    AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE;

                    IF V_FEEPAYTYPE = 'USD' THEN
                        OPEN PV_REFCURSOR FOR
                            SELECT
                                ROUND(V_TONG_PHI)                       AS TONG_PHI,
                                TO_CHAR(ROUND(V_TONG_PHI * V_SELLRATE)) AS TONG_PHI_QUY_DOI,
                                'VND'                                   AS CURRENCY
                            FROM DUAL;
                    ELSIF V_FEEPAYTYPE = 'DE' THEN
                        OPEN PV_REFCURSOR FOR
                            SELECT
                                V_TONG_PHI                                AS TONG_PHI,
                                TO_CHAR(ROUND(V_TONG_PHI / V_BUYRATE, 2)) AS TONG_PHI_QUY_DOI,
                                'USD'                                     AS CURRENCY
                            FROM DUAL;
                    END IF;
                ELSE
                    OPEN PV_REFCURSOR FOR
                        SELECT
                            0 AS TONG_PHI,
                            '-' AS TONG_PHI_QUY_DOI,
                            '-' AS CURRENCY
                        FROM DUAL;
                END IF;

            ELSE
                OPEN PV_REFCURSOR FOR
                    SELECT
                        0 AS TONG_PHI,
                        0 AS TONG_PHI_QUY_DOI,
                        ' ' CURRENCY
                    FROM DUAL;
            END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;



    --1. Phí luu ký/ Safe Custody Fee
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_AUC
    PROCEDURE PROC_01 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_COUNT            NUMBER;
        V_SELLRATE         NUMBER := 1;
        V_BUYRATE          NUMBER := 1;
        V_TXMONTH          VARCHAR2(50);
        V_MMYYYY           VARCHAR2(50);
        V_MIDDRATE         NUMBER;
        V_IN_MONTH_AUC     VARCHAR2(100);
        V_ICCFTYPE         VARCHAR2(100);
        V_AUC_VALUE        NUMBER;
        V_MARKETVALUE      NUMBER;
        V_TXDATE           VARCHAR2(100);
        V_CURRENCY         VARCHAR2(100);
        V_ACCOUNT_CURRENCY VARCHAR2(20);
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_01');
        V_FROMDATE := TO_DATE ('01/'  || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);



                SELECT SUBSTR(P_TXMONTH, 1, 2) || '/' || SUBSTR(P_TXMONTH, 3, 4) INTO V_TXMONTH FROM DUAL;
                SELECT SUBSTR(P_TXMONTH, 1, 2) || SUBSTR(P_TXMONTH, 3, 4) INTO V_MMYYYY FROM DUAL;


                SELECT COUNT(0) INTO V_COUNT FROM V_AUC_REPORT A WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO;
            PKG_LOG.LOGMSG ('PKG_FE009: PROC_01 V_COUNT:' || V_COUNT);
        IF V_COUNT > 0 THEN

            SELECT ICCFTYPE INTO V_ICCFTYPE
            FROM (
                SELECT A.AFACCTNO, A.CURRENCY, SUM(A.MARKETVALUE_VND) MARKETVALUE_VND, SUM(A.MARKETVALUE_USD) MARKETVALUE_USD
                FROM V_AUC_REPORT A
                WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO
                GROUP BY A.AFACCTNO, A.CURRENCY
            ) A
            LEFT JOIN (
                SELECT ICCFTYPE, SUM(AUC_VALUE_USD) AUC_VALUE_USD, SUM(AUC_VALUE_VND) AUC_VALUE_VND,
                       SUM(CASE WHEN FEEVALUE_USD = 0 THEN ROUND(FEEVALUE_VND / V_BUYRATE, 2) ELSE FEEVALUE_USD END) FEEVALUE_USD,
                       SUM(CASE WHEN FEEVALUE_VND = 0 THEN ROUND(FEEVALUE_USD * V_SELLRATE, 2) ELSE FEEVALUE_VND END) FEEVALUE_VND,
                       AFACCTNO
                FROM AUC_DESPOSIT_FEE A
                WHERE A.TXMONTH = V_MMYYYY AND A.AFACCTNO = P_AFACCTNO
                GROUP BY AFACCTNO, ICCFTYPE
            ) B ON A.AFACCTNO = B.AFACCTNO;



            PKG_LOG.LOGMSG('PKG_FE009.PROC_01: v_iccftype' || V_ICCFTYPE);

            IF V_ICCFTYPE = '891' THEN
                PKG_LOG.LOGMSG('PROC_01 v_iccftype = 891, V_COUNT > 0');
               SELECT A.CURRENCY  INTO V_CURRENCY
                FROM FEETRAN_PAYMENT A
                WHERE A.AFACCTNO = P_AFACCTNO
                  AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                  AND A.CHARGECODE = '890';

                SELECT TO_CHAR(A.TXDATE, 'DD/MM/YYYY') INTO V_TXDATE
                FROM FEETRAN_PAYMENT A
                WHERE A.AFACCTNO = P_AFACCTNO
                  AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                  AND A.CHARGECODE = '890';

                SELECT A.AMOUNT INTO V_AUC_VALUE
                FROM FEETRAN_PAYMENT A
                WHERE A.AFACCTNO = P_AFACCTNO
                  AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                  AND A.CHARGECODE = '890';

                SELECT SUM(A.DES_QUANTITY) INTO V_MARKETVALUE
                FROM V_FEE_AUC_DESPOSIT_TRANFER A
                WHERE A.AFACCTNO = P_AFACCTNO
                  AND A.TRADINGDATE BETWEEN V_FROMDATE AND V_TODATE;

                PKG_LOG.LOGMSG('PROC_01 v_iccftype = 891,  V_TXDATE: ' || V_TXDATE
                               || ', V_CURRENCY: ' || V_CURRENCY
                               || ', AFACCTNO: ' || P_AFACCTNO
                               || ', V_MARKETVALUE: ' || V_MARKETVALUE
                               || ', V_AUC_VALUE: ' || V_AUC_VALUE);

                OPEN PV_REFCURSOR FOR
                SELECT V_TXMONTH AS TXDATE, V_CURRENCY AS CURRENCY, P_AFACCTNO AS AFACCTNO,
                       V_MARKETVALUE AS MARKETVALUE, V_AUC_VALUE AS AUC_VALUE, 0 AS FEEVALUE_USD,
                       0 AS FEEVALUE_VND
                FROM DUAL;

            ELSE
                PKG_LOG.LOGMSG('PROC_01111 v_iccftype <> 891 V_COUNT > 0, v_txmonth:'
                               || V_TXMONTH
                               || 'V_MMYYYY:'
                               || V_MMYYYY
                               || 'p_afacctno:'
                               || P_AFACCTNO);
                SELECT
                    ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY
                FROM
                    DUAL;

                --V_CHARGECODE := FUNC_GET_CHARGECODE('004');
                V_IN_MONTH_AUC := TO_CHAR( V_TODATE, 'MM/YYYY');
                PKG_CAL_AUC_INFO.PROC_CAL_FOR_AUC_REPORT(
                    P_TXDATE=>V_TODATE,
                    P_FOREIGNRATE=> V_MIDDRATE,
                    P_STATUS=>2
                );
                PKG_CAL_AUC_INFO.PROC_CAL_FOR_AUC_DESPOSIT_FEE(
                    P_TXTMONTH=> V_IN_MONTH_AUC,
                    P_LASTDATE => V_TODATE,
                    P_STATUS=>2
                );
                DECLARE
                    V_COUNT_CHECK NUMBER;


                        BEGIN
                            -- Check the count of records
                            SELECT COUNT(0) INTO V_COUNT_CHECK
                            FROM V_AUC_REPORT A
                            WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO;

                            -- Log the check result
                            PKG_LOG.LOGMSG('pkg_fee_009.proc_01 p_txmonth:' || P_TXMONTH ||
                                           ', v_todate:' || V_TODATE || ', p_afacctno:' || P_AFACCTNO ||
                                           ', V_MMYYYY:' || V_MMYYYY || ', v_count_check:' || V_COUNT_CHECK);

                            -- Retrieve currency information
                            SELECT B.CCYCD INTO V_CURRENCY
                            FROM (
                                SELECT A.AFACCTNO, A.CURRENCY, SUM(A.MARKETVALUE_VND) MARKETVALUE_VND, SUM(A.MARKETVALUE_USD) MARKETVALUE_USD
                                FROM V_AUC_REPORT A
                                WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO
                                GROUP BY A.AFACCTNO, A.CURRENCY
                            ) A
                            LEFT JOIN (
                                SELECT SUM(AUC_VALUE_USD) AUC_VALUE_USD, SUM(AUC_VALUE_VND) AUC_VALUE_VND,
                                       SUM(CASE WHEN A.FEEVALUE_USD = 0 THEN ROUND(A.FEEVALUE_VND / V_BUYRATE, 2) ELSE A.FEEVALUE_USD END) AS FEEVALUE_USD,
                                       SUM(CASE WHEN A.FEEVALUE_VND = 0 THEN ROUND(A.FEEVALUE_USD * V_SELLRATE, 2) ELSE A.FEEVALUE_VND END) AS FEEVALUE_VND,
                                       AFACCTNO
                                FROM AUC_DESPOSIT_FEE A
                                WHERE A.TXMONTH = V_MMYYYY AND A.AFACCTNO = P_AFACCTNO
                                GROUP BY AFACCTNO
                            ) B ON A.AFACCTNO = B.AFACCTNO
                            INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.STATUS = 2 AND AF.DELETED = 0
                            INNER JOIN API_ACCOUNT_BALANCE API ON API.ACCOUNTNUMBER = NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT)
                            LEFT JOIN (
                                SELECT AFMAST.AFACCTNO, A.*
                                FROM V_VAT_BY_CHARGECODE A
                                INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                                WHERE A.ICCFTYPE = '890'
                            ) B ON A.AFACCTNO = B.AFACCTNO;


                EXCEPTION
                    WHEN OTHERS THEN
                        PKG_LOG.LOGMSG(' TRACE:'
                                       || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                          || ' CODE:'
                                          ||SQLCODE
                                          || ' SQLERRM:'
                                          ||SUBSTR(SQLERRM, 1, 500));
                        PKG_LOG.LOGMSG('error pkg_fee_009.proc_01 p_txmonth:'
                                       ||P_TXMONTH
                                       || ',v_todate:'
                                       ||V_TODATE
                                       || ',p_afacctno:'
                                       || P_AFACCTNO
                                       || ',V_MMYYYY:'
                                       || V_MMYYYY);
                        V_CURRENCY := 'VND';
                END;

                IF V_CURRENCY = '37' THEN
                    V_CURRENCY := 'USD';
                ELSE
                    V_CURRENCY := 'VND';
                END IF;

                PKG_LOG.LOGMSG('V_CURRENCY='
                               ||V_CURRENCY);
                 SELECT COUNT(*) INTO V_COUNT FROM (
                        SELECT COUNT(0)
                        FROM (
                            SELECT P_TXMONTH AS TXDATE, A.AFACCTNO, A.CURRENCY, MARKETVALUE_VND, MARKETVALUE_USD, FEEVALUE_USD, FEEVALUE_VND,
                                   AUC_VALUE_USD, AUC_VALUE_VND, API.CURRENCY AS API_CURRENCY
                            FROM (
                                SELECT A.AFACCTNO, A.CURRENCY, SUM(A.MARKETVALUE_VND) MARKETVALUE_VND, SUM(A.MARKETVALUE_USD) MARKETVALUE_USD
                                FROM V_AUC_REPORT A
                                WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO
                                GROUP BY A.AFACCTNO, A.CURRENCY
                            ) A
                            LEFT JOIN (
                                SELECT AUC_VALUE_USD, AUC_VALUE_VND, FEEVALUE_USD, FEEVALUE_VND, AFACCTNO
                                FROM (
                                    SELECT SUM(AUC_VALUE_USD) AUC_VALUE_USD, SUM(AUC_VALUE_VND) AUC_VALUE_VND,
                                           SUM(CASE WHEN A.FEEVALUE_USD = 0 THEN ROUND(A.FEEVALUE_VND / V_BUYRATE, 2) ELSE A.FEEVALUE_USD END) AS FEEVALUE_USD,
                                           SUM(CASE WHEN A.FEEVALUE_VND = 0 THEN ROUND(A.FEEVALUE_USD * V_SELLRATE, 2) ELSE A.FEEVALUE_VND END) AS FEEVALUE_VND,
                                           AFACCTNO
                                    FROM AUC_DESPOSIT_FEE A
                                    WHERE A.TXMONTH = V_MMYYYY AND A.AFACCTNO = P_AFACCTNO
                                    GROUP BY AFACCTNO
                                )
                            ) B ON A.AFACCTNO = B.AFACCTNO
                            INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.STATUS = 2 AND AF.DELETED = 0
                            INNER JOIN API_ACCOUNT_BALANCE API ON API.ACCOUNTNUMBER = NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT)
                        ) A
                        LEFT JOIN (
                            SELECT AFMAST.AFACCTNO, A.*
                            FROM V_VAT_BY_CHARGECODE A
                            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                            WHERE A.ICCFTYPE = '890'
                        ) B ON A.AFACCTNO = B.AFACCTNO
                        GROUP BY A.AFACCTNO, API_CURRENCY, V_CURRENCY
                    );


                IF V_COUNT > 0 THEN
                    OPEN PV_REFCURSOR FOR
                    SELECT * FROM (
                        SELECT NVL(V_TXMONTH, '-') AS TXDATE, A.AFACCTNO, API_CURRENCY AS API_CURRENCY, V_CURRENCY AS CURRENCY,
                               NVL(SUM(CASE WHEN V_CURRENCY = 'USD' THEN AUC_VALUE_USD ELSE AUC_VALUE_VND END), 0) AS MARKETVALUE,
                               CASE WHEN V_CURRENCY = 'VND' THEN ROUND(NVL(SUM(CASE WHEN V_CURRENCY = 'USD' THEN FEEVALUE_USD * ((100 + NVL(B.VAT, 0)) / 100) ELSE FEEVALUE_VND * ((100 + NVL(B.VAT, 0)) / 100) END), 0))
                                    ELSE NVL(SUM(CASE WHEN V_CURRENCY = 'USD' THEN FEEVALUE_USD * ((100 + NVL(B.VAT, 0)) / 100) ELSE FEEVALUE_VND * ((100 + NVL(B.VAT, 0)) / 100) END), 0)
                               END AS AUC_VALUE,
                               SUM(FEEVALUE_USD * ((100 + NVL(B.VAT, 0)) / 100)) AS FEEVALUE_USD,
                               SUM(FEEVALUE_VND * ((100 + NVL(B.VAT, 0)) / 100)) AS FEEVALUE_VND
                        FROM (
                            SELECT P_TXMONTH AS TXDATE, A.AFACCTNO, A.CURRENCY, MARKETVALUE_VND, MARKETVALUE_USD, FEEVALUE_USD, FEEVALUE_VND,
                                   AUC_VALUE_USD, AUC_VALUE_VND, API.CURRENCY AS API_CURRENCY
                            FROM (
                                SELECT A.AFACCTNO, A.CURRENCY, SUM(A.MARKETVALUE_VND) MARKETVALUE_VND, SUM(A.MARKETVALUE_USD) MARKETVALUE_USD
                                FROM V_AUC_REPORT A
                                WHERE A.TXDATE = V_TODATE AND A.AFACCTNO = P_AFACCTNO
                                GROUP BY A.AFACCTNO, A.CURRENCY
                            ) A
                            LEFT JOIN (
                                SELECT AUC_VALUE_USD, AUC_VALUE_VND, FEEVALUE_USD, FEEVALUE_VND, AFACCTNO
                                FROM (
                                    SELECT SUM(AUC_VALUE_USD) AUC_VALUE_USD, SUM(AUC_VALUE_VND) AUC_VALUE_VND,
                                           SUM(CASE WHEN A.FEEVALUE_USD = 0 THEN ROUND(A.FEEVALUE_VND / V_BUYRATE, 2) ELSE A.FEEVALUE_USD END) AS FEEVALUE_USD,
                                           SUM(CASE WHEN A.FEEVALUE_VND = 0 THEN ROUND(A.FEEVALUE_USD * V_SELLRATE, 2) ELSE A.FEEVALUE_VND END) AS FEEVALUE_VND,
                                           AFACCTNO
                                    FROM AUC_DESPOSIT_FEE A
                                    WHERE A.TXMONTH = V_MMYYYY AND A.AFACCTNO = P_AFACCTNO
                                    GROUP BY AFACCTNO
                                )
                            ) B ON A.AFACCTNO = B.AFACCTNO
                            INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.STATUS = 2 AND AF.DELETED = 0
                            INNER JOIN API_ACCOUNT_BALANCE API ON API.ACCOUNTNUMBER = NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT)
                        ) A
                        LEFT JOIN (
                            SELECT AFMAST.AFACCTNO, A.*
                            FROM V_VAT_BY_CHARGECODE A
                            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                            WHERE A.ICCFTYPE = '890'
                        ) B ON A.AFACCTNO = B.AFACCTNO
                        GROUP BY A.AFACCTNO, API_CURRENCY, V_CURRENCY
                    );

                ELSE
                    OPEN PV_REFCURSOR FOR
                        SELECT
                            NVL(V_TXMONTH, '-') AS TXDATE,
                            '-'                 AFACCTNO,
                            '-'                 AS API_CURRENCY,
                            '-'                 AS CURRENCY,
                            0 MARKETVALUE,
                            0 AUC_VALUE,
                            0 FEEVALUE_USD,
                            0 FEEVALUE_VND
                        FROM
                            DUAL;
                END IF;
            END IF;
        ELSE
            OPEN PV_REFCURSOR FOR
                SELECT
                    NULL AS TXDATE,
                    '-'  AFACCTNO,
                    '-'  CURRENCY,
                    0 MARKETVALUE,
                    0 AUC_VALUE,
                    0 FEEVALUE_USD,
                    0 FEEVALUE_VND
                FROM
                    DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --2. Phí giao d?ch ch?ng khoán và s?a l?i/ Transaction and Repair charges
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_TRADING_FEE
    PROCEDURE PROC_02 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_COUNT            NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_02');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
        SELECT COUNT (0) INTO V_COUNT FROM (
                SELECT A.AFACCTNO, A.TXDATE, A.SETTLEDATE, A.ORDERID, A.ODTYPE, A.SYMBOL,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(A.FEEAMT * ((100+NVL(B.VAT, 0))/100)) ELSE A.FEEAMT * ((100+NVL(B.VAT, 0))/100) END AS FEEAMT, PHISUALOI,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_SUA_LOI * ((100+NVL(B.VAT, 0))/100) END AS PHI_SUA_LOI,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_QUY_DOI_VND * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_SUA_LOI_QUY_DOI_VND * ((100+NVL(B.VAT, 0))/100) END AS PHI_SUA_LOI_QUY_DOI_VND,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_SUA_LOI_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) END AS PHI_SUA_LOI_QUY_DOI_USD,
                A.CCYCD, CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_GD_CK * ((100+NVL(B.VAT, 0))/100) END AS PHI_GD_CK,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_GD_CK_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) END AS PHI_GD_CK_QUY_DOI_USD,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK_QUY_DOI_VND * ((100+NVL(NVL(B.VAT, 0), 0))/100)) ELSE PHI_GD_CK_QUY_DOI_VND * ((100+NVL(NVL(B.VAT, 0), 0))/100) END AS PHI_GD_CK_QUY_DOI_VND,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_SUA_LOI_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100) END AS PHI_SUA_LOI_CHUA_QUY_DOI,
                CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100)) ELSE PHI_GD_CK_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100) END AS PHI_GD_CK_CHUA_QUY_DOI
                FROM (
                    SELECT A.AFACCTNO, A.TXDATE, A.BUSDATE SETTLEDATE,  nvl(OD.ORDERID,0) ORDERID , OD.ODTYPE, SEC.SYMBOL, A.FEEAMT, 0 PHISUALOI, 0 PHI_SUA_LOI, 0 PHI_SUA_LOI_QUY_DOI_VND,
                    0 PHI_SUA_LOI_QUY_DOI_USD, CURRENCIES.NAME AS CCYCD,
                    CASE WHEN CURRENCIES.NAME = V_ACCOUNT_CURRENCY THEN A.FEEAMT ELSE 0 END PHI_GD_CK,
                    CASE WHEN CURRENCIES.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(A.FEEAMT / V_BUYRATE, 2) ELSE 0 END PHI_GD_CK_QUY_DOI_USD,
                    CASE WHEN CURRENCIES.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(A.FEEAMT * V_SELLRATE, 2) ELSE 0 END PHI_GD_CK_QUY_DOI_VND,
                    0 PHI_SUA_LOI_CHUA_QUY_DOI, 0 PHI_GD_CK_CHUA_QUY_DOI
                    FROM V_FEETRAN A
                    INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0 AND AF.STATUS = 2
                    INNER JOIN V_ODMAST OD ON A.REFTRANID = OD.ORDERID
                    LEFT JOIN CURRENCIES ON A.CCYCD = CURRENCIES.CCYCD
                    INNER JOIN SECURITIES SEC ON OD.SECID = SEC.SECID
                    LEFT JOIN (
                        SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.ICCFTYPE = '004'
                    ) B ON A.AFACCTNO = B.AFACCTNO
                    WHERE A.TLTXCD = '6804' AND A.DELETED = 0 AND A.AFACCTNO = P_AFACCTNO AND A.BUSDATE BETWEEN V_FROMDATE AND V_TODATE AND B.ICCFTYPE = '004'
                    UNION ALL
                    SELECT A.AFACCTNO, A.TXDATE, A.TXDATE SETTLEDATE, NVL(A.TRANID,0) ORDERID, '' ODTYPE, '' SYMBOL, 0 FEEAMT, A.AMOUNT PHISUALOI,
                    CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END PHI_SUA_LOI,
                    CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / V_BUYRATE, 2) ELSE 0 END PHI_SUA_LOI_QUY_DOI_USD,
                    CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * V_SELLRATE, 2) ELSE 0 END PHI_SUA_LOI_QUY_DOI_VND,
                    A.CURRENCY AS CCYCD, 0 PHI_GD_CK, 0 PHI_GD_CK_QUY_DOI_USD, 0 PHI_GD_CK_QUY_DOI_VND, AMOUNT AS PHI_SUA_LOI_CHUA_QUY_DOI, 0 AS PHI_GD_CK_CHUA_QUY_DOI
                    FROM (
                        SELECT TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
                    ) A
                    WHERE A.CHARGECODE = '805' AND A.AFACCTNO = P_AFACCTNO AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                    UNION ALL
                    SELECT A.AFACCTNO, A.TXDATE, A.TXDATE SETTLEDATE, NVL(A.TRANID,0) ORDERID, '' ODTYPE, '' SYMBOL, A.AMOUNT FEEAMT, 0 PHISUALOI, 0 PHI_SUA_LOI, 0 PHI_SUA_LOI_QUY_DOI_USD,
                    0 PHI_SUA_LOI_QUY_DOI_VND, A.CURRENCY AS CCYCD,
                    CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END PHI_GD_CK,
                    CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / V_BUYRATE, 2) ELSE 0 END PHI_GD_CK_QUY_DOI_USD,
                    CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * V_SELLRATE, 2) ELSE 0 END PHI_GD_CK_QUY_DOI_VND,
                    0 AS PHI_SUA_LOI_CHUA_QUY_DOI, AMOUNT AS PHI_GD_CK_CHUA_QUY_DOI
                    FROM (
                        SELECT TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
                    ) A
                    WHERE A.CHARGECODE = '004' AND A.AFACCTNO = P_AFACCTNO AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                ) A
                LEFT JOIN (
                            SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.ICCFTYPE = '004'
                        ) B ON A.AFACCTNO = B.AFACCTNO
                        WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                    )
                  ;



        IF V_COUNT > 0 THEN
                PKG_LOG.LOGMSG('V_COUNT > 0');

                SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;



            OPEN PV_REFCURSOR FOR
                                 SELECT A.AFACCTNO, A.TXDATE, A.SETTLEDATE, A.ORDERID,
                                   CASE WHEN A.ODTYPE = 'S' THEN 'SELL'
                                        WHEN A.ODTYPE = 'B' THEN 'BUY'
                                        ELSE A.ODTYPE END AS ODTYPE,
                                   A.SYMBOL,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(A.FEEAMT * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE A.FEEAMT * ((100 + NVL(B.VAT, 0)) / 100) END AS FEEAMT,
                                   PHISUALOI,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_SUA_LOI * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_SUA_LOI,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_QUY_DOI_VND * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_SUA_LOI_QUY_DOI_VND * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_SUA_LOI_QUY_DOI_VND,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_QUY_DOI_USD * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_SUA_LOI_QUY_DOI_USD * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_SUA_LOI_QUY_DOI_USD,
                                   A.CCYCD,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_GD_CK * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_GD_CK,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK_QUY_DOI_USD * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_GD_CK_QUY_DOI_USD * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_GD_CK_QUY_DOI_USD,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_GD_CK_QUY_DOI_VND * ((100 + NVL(NVL(B.VAT, 0), 0)) / 100))
                                        ELSE PHI_GD_CK_QUY_DOI_VND * ((100 + NVL(NVL(B.VAT, 0), 0)) / 100) END AS PHI_GD_CK_QUY_DOI_VND,
                                   CASE WHEN A.CCYCD = 'VND' THEN ROUND(PHI_SUA_LOI_CHUA_QUY_DOI * ((100 + NVL(B.VAT, 0)) / 100))
                                        ELSE PHI_SUA_LOI_CHUA_QUY_DOI * ((100 + NVL(B.VAT, 0)) / 100) END AS PHI_SUA_LOI_CHUA_QUY_DOI

                                    FROM
                                        (
                                           SELECT A.AFACCTNO, A.TXDATE, A.BUSDATE AS SETTLEDATE, nvl(OD.ORDERID,0) ORDERID, OD.ODTYPE, SEC.SYMBOL, A.FEEAMT,
                           0 AS PHISUALOI, 0 AS PHI_SUA_LOI, 0 AS PHI_SUA_LOI_QUY_DOI_VND, 0 AS PHI_SUA_LOI_QUY_DOI_USD,
                           CURRENCIES.NAME AS CCYCD,
                           CASE WHEN CURRENCIES.NAME = V_ACCOUNT_CURRENCY THEN A.FEEAMT ELSE 0 END AS PHI_GD_CK,
                           CASE WHEN CURRENCIES.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(A.FEEAMT / V_BUYRATE, 2) ELSE 0 END AS PHI_GD_CK_QUY_DOI_USD,
                           CASE WHEN CURRENCIES.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(A.FEEAMT * V_SELLRATE, 2) ELSE 0 END AS PHI_GD_CK_QUY_DOI_VND,
                           0 AS PHI_SUA_LOI_CHUA_QUY_DOI
                    FROM V_FEETRAN A
                    INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0 AND AF.STATUS = 2
                    INNER JOIN V_ODMAST OD ON A.REFTRANID = OD.ORDERID
                    LEFT JOIN CURRENCIES ON A.CCYCD = CURRENCIES.CCYCD
                    INNER JOIN SECURITIES SEC ON OD.SECID = SEC.SECID
                    LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.ICCFTYPE = '004') B
                    ON A.AFACCTNO = B.AFACCTNO
                    WHERE A.TLTXCD = '6804' AND A.DELETED = 0 AND A.AFACCTNO = P_AFACCTNO AND A.BUSDATE BETWEEN V_FROMDATE AND V_TODATE AND B.ICCFTYPE = '004'
                    UNION ALL
                    SELECT A.AFACCTNO, A.TXDATE, A.TXDATE AS SETTLEDATE, NVL(A.TRANID,0) AS ORDERID, '' AS ODTYPE, '' AS SYMBOL,
                           0 AS FEEAMT, A.AMOUNT AS PHISUALOI,
                           CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END AS PHI_SUA_LOI,
                           CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / V_BUYRATE, 2) ELSE 0 END AS PHI_SUA_LOI_QUY_DOI_USD,
                           CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * V_SELLRATE, 2) ELSE 0 END AS PHI_SUA_LOI_QUY_DOI_VND,
                           A.CURRENCY AS CCYCD, 0 AS PHI_GD_CK, 0 AS PHI_GD_CK_QUY_DOI_USD, 0 AS PHI_GD_CK_QUY_DOI_VND, AMOUNT AS PHI_SUA_LOI_CHUA_QUY_DOI

                                   FROM (
                SELECT TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE
                FROM V_FEETRAN_EXT A
                WHERE STATUS = 'A' AND A.DELETED = 0
                UNION ALL
                SELECT TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE
                FROM V_FEETRAN_EXT_TMP A
            ) A
            WHERE A.CHARGECODE = '805' AND A.AFACCTNO = P_AFACCTNO AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
            UNION ALL
            SELECT A.AFACCTNO, A.TXDATE, A.TXDATE AS SETTLEDATE, nvl(A.TRANID,0) AS ORDERID, '' AS ODTYPE, '' AS SYMBOL,
                   A.AMOUNT AS FEEAMT, 0 AS PHISUALOI, 0 AS PHI_SUA_LOI, 0 AS PHI_SUA_LOI_QUY_DOI_USD,
                   0 AS PHI_SUA_LOI_QUY_DOI_VND, A.CURRENCY AS CCYCD,
                   CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END AS PHI_GD_CK,
                   CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / V_BUYRATE, 2) ELSE 0 END AS PHI_GD_CK_QUY_DOI_USD,
                   CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * V_SELLRATE, 2) ELSE 0 END AS PHI_GD_CK_QUY_DOI_VND,
                   0 AS PHI_SUA_LOI_CHUA_QUY_DOI
            FROM (
                SELECT TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE
                FROM V_FEETRAN_EXT A
                WHERE STATUS = 'A' AND A.DELETED = 0
            ) A
            WHERE A.CHARGECODE = '004' AND A.AFACCTNO = P_AFACCTNO AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
            ) A
            LEFT JOIN (
                SELECT AFMAST.AFACCTNO, A.*
                FROM V_VAT_BY_CHARGECODE A
                INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                WHERE A.ICCFTYPE = '004'
            ) B
            ON A.AFACCTNO = B.AFACCTNO
            ORDER BY TXDATE;

            PKG_LOG.LOGMSG ('END PROC_02');
        ELSE
            OPEN PV_REFCURSOR FOR
                SELECT
                    '-'  AS AFACCTNO,
                    NULL TXDATE,
                    NULL SETTLEDATE,
                    0 ORDERID,
                    '-'  ODTYPE,
                    '-'  SYMBOL,
                    0 FEEAMT,
                    0 PHISUALOI,
                    0 PHI_SUA_LOI,
                    0 PHI_SUA_LOI_QUY_DOI_VND,
                    0 PHI_SUA_LOI_QUY_DOI_USD,
                    '-'  CCYCD,
                    0 PHI_GD_CK,
                    0 PHI_GD_CK_QUY_DOI_USD,
                    0 PHI_GD_CK_QUY_DOI_VND,
                    0 AS PHI_SUA_LOI_CHUA_QUY_DOI
                FROM
                    DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --3. Phí bi?u quy?t theo ?y quy?n/ Proxy voting charges
    -- PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_BIEUQUYET_FEE
    PROCEDURE PROC_03 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_COUNT            NUMBER;
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_ACCOUNT_CURRENCY VARCHAR2(3200);
        V_TONG_PHI_QUY_DOI NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_03');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
         SELECT COUNT(0) INTO V_COUNT
            FROM (
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    TXDATE
                FROM V_FEETRAN_EXT A
                WHERE STATUS = 'A'
                    AND A.DELETED = 0
                UNION ALL
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    TXDATE
                FROM V_FEETRAN_EXT_TMP A
            ) A
            WHERE A.CHARGECODE = '806'
                AND A.AFACCTNO = P_AFACCTNO
                AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE;

         IF V_COUNT > 0 THEN


            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY
            FROM DUAL;

            OPEN PV_REFCURSOR FOR
                SELECT
                    NVL(A.TXDATE, '-') AS TXDATE,
                    A.TXDESC,
                    nvl(A.TRANID,0) AS ORDERID,
                    CASE
                        WHEN A.CURRENCY = 'VND' THEN
                            ROUND(A.AMOUNT * ((100 + NVL(B.VAT, 0)) / 100))
                        ELSE
                            A.AMOUNT * ((100 + NVL(B.VAT, 0)) / 100)
                    END AS AMOUNT,
                    A.CURRENCY,
                    CASE
                        WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN
                            ROUND(A.AMOUNT * ((100 + NVL(B.VAT, 0)) / 100))
                        ELSE
                            0
                    END AS PHI,
                    CASE
                        WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                            ROUND(A.AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) / V_BUYRATE, 2)
                        ELSE
                            0
                    END AS PHI_QUY_DOI_USD,
                    CASE
                        WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN
                            ROUND(A.AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) * V_SELLRATE, 2)
                        ELSE
                            0
                    END AS PHI_QUY_DOI_VND
                FROM (
                    SELECT
                        TRANID, TXDESC, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE,
                        CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
                    FROM V_FEETRAN_EXT A
                    WHERE STATUS = 'A'
                      AND A.DELETED = 0
                    UNION ALL
                    SELECT
                        TRANID, TXDESC, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE,
                        CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE, ICCFTYPE
                    FROM V_FEETRAN_EXT_TMP A
                ) A
                LEFT JOIN (
                    SELECT
                        AFMAST.AFACCTNO, A.*
                    FROM V_VAT_BY_CHARGECODE A
                    INNER JOIN AFMAST
                    ON A.ICCFID = AFMAST.ICCFID
                    WHERE A.ICCFTYPE = '806'
                ) B
                ON A.AFACCTNO = B.AFACCTNO
                WHERE A.ICCFTYPE = '806'
                  AND A.AFACCTNO = P_AFACCTNO
                  AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                ORDER BY TXDATE;

        ELSE
            PKG_LOG.LOGMSG('PKG_FE009: PROC_03 V_COUNT = 0');
            OPEN PV_REFCURSOR FOR
                SELECT
                    NULL AS TXDATE,
                    '-' AS TXDESC,
                    0 AS ORDERID,
                    0 AS AMOUNT,
                    '-' AS CURRENCY,
                    0 AS PHI,
                    0 AS PHI_QUY_DOI_USD,
                    0 AS PHI_QUY_DOI_VND
                FROM DUAL;
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --4. Phí dang ký mã s? giao d?ch ch?ng khoán/ STC application charge
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_TRADINGCODE
    PROCEDURE PROC_04 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_COUNT            NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_04');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
        SELECT
            COUNT (0) INTO V_COUNT
        FROM
            (
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    TXDATE
                FROM
                    V_FEETRAN_EXT     A
                WHERE
                    STATUS = 'A'
                    AND A.DELETED = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                UNION
                ALL
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    TXDATE
                FROM
                    V_FEETRAN_EXT_TMP A --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
            )                 A
        WHERE
            A.CHARGECODE = '802'
            AND A.AFACCTNO = P_AFACCTNO
            AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE;
         IF V_COUNT > 0 THEN
    PKG_LOG.LOGMSG('PROC_04 V_COUNT > 0');




    -- Lấy loại tiền tệ của tài khoản
    SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO)
    INTO V_ACCOUNT_CURRENCY
    FROM DUAL;

    -- Mở REF CURSOR cho dữ liệu giao dịch
    OPEN PV_REFCURSOR FOR
        SELECT
            A.TXDATE,
            A.TXDESC,
            nvl(A.TRANID,0) AS ORDERID,
            A.AMOUNT,
            A.CURRENCY,
            -- Tính phí
            CASE
                WHEN A.CURRENCY = 'VND' THEN
                    ROUND(
                        CASE
                            WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN
                                AMOUNT * ((100 + NVL(B.VAT, 0)) / 100)
                            ELSE 0
                        END
                    )
                ELSE
                    CASE
                        WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN
                            AMOUNT * ((100 + NVL(B.VAT, 0)) / 100)
                        ELSE 0
                    END
            END AS PHI,
            -- Tính phí quy đổi sang USD
            CASE
                WHEN A.CURRENCY = 'VND' THEN
                    ROUND(
                        CASE
                            WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY
                                 AND V_ACCOUNT_CURRENCY = 'USD' THEN
                                ROUND(AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) / V_BUYRATE, 2)
                            ELSE 0
                        END
                    )
                ELSE
                    CASE
                        WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY
                             AND V_ACCOUNT_CURRENCY = 'USD' THEN
                            ROUND(AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) / V_BUYRATE, 2)
                        ELSE 0
                    END
            END AS PHI_QUY_DOI_USD,
            -- Tính phí quy đổi sang VND
            CASE
                WHEN A.CURRENCY = 'VND' THEN
                    ROUND(
                        CASE
                            WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY
                                 AND V_ACCOUNT_CURRENCY = 'VND' THEN
                                ROUND(AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) * V_SELLRATE, 2)
                            ELSE 0
                        END
                    )
                ELSE
                    CASE
                        WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY
                             AND V_ACCOUNT_CURRENCY = 'VND' THEN
                            ROUND(AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) * V_SELLRATE, 2)
                        ELSE 0
                    END
            END AS PHI_QUY_DOI_VND
        FROM
            (
                SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE,
                       CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE
                FROM V_FEETRAN_EXT A
                WHERE STATUS = 'A' AND A.DELETED = 0
                UNION ALL
                SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE,
                       CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE
                FROM V_FEETRAN_EXT_TMP A
            ) A
        LEFT JOIN (
            SELECT AFMAST.AFACCTNO, A.*
            FROM V_VAT_BY_CHARGECODE A
            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
            WHERE A.ICCFTYPE = '802'
        ) B
        ON A.AFACCTNO = B.AFACCTNO
        WHERE A.CHARGECODE = '802'
          AND A.AFACCTNO = P_AFACCTNO
          AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
        ORDER BY TXDATE;

ELSE
    PKG_LOG.LOGMSG('PKG_FE009: PROC_04 V_COUNT = 0');
    OPEN PV_REFCURSOR FOR
        SELECT
            NULL AS TXDATE,
            '-' AS TXDESC,
            0 AS ORDERID,
            0 AS AMOUNT,
            '-' AS CURRENCY,
            0 AS PHI,
            0 AS PHI_QUY_DOI_USD,
            0 AS PHI_QUY_DOI_VND
        FROM DUAL;
END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --5. Phí d?ch v? luu ký VSDC/ VSDC fee charges
    PROCEDURE PROC_05 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_COUNT            NUMBER;
        V_COUNT_CHAR01     NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_05');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
        PKG_LOG.LOGMSG ('PKG_FE009: v_fromdate: '
                        || V_FROMDATE
                        || ' v_todate: '
                        || V_TODATE);
 /*SELECT COUNT(0) INTO V_COUNT
          FROM V_FEETRAN_EXT A
           WHERE A.CHARGECODE  IN ('002','001','001','001')
             AND A.DELETED = 0  AND  A.AFACCTNO = P_AFACCTNO
             AND A.TXDATE BETWEEN  V_FROMDATE  AND V_TODATE;*/
        SELECT
            COUNT (0) INTO V_COUNT
        FROM
            (
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    TODATE
                FROM
                    V_FEETRAN_EXT     A
                WHERE
                    STATUS = 'A'
                    AND A.DELETED = 0 --AND A.a.todate BETWEEN V_FROMDATE AND V_TODATE
                UNION
                ALL
                SELECT
                    AFACCTNO,
                    BANKACCOUNT,
                    PAYFEETYPE,
                    CHARGECODE,
                    CURRENCY,
                    AMOUNT,
                    VAT_AMOUNT,
                    A.TODATE
                FROM
                    V_FEETRAN_EXT_TMP A --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
            )                 A
        WHERE
            A.CHARGECODE IN ('002', '001')
            AND A.AFACCTNO = P_AFACCTNO
            AND A.TODATE BETWEEN V_FROMDATE AND V_TODATE;
        IF V_COUNT > 0 THEN
    PKG_LOG.LOGMSG('PKG_FE009: PROC_05 V_COUNT > 0');

    -- Lấy loại tiền tệ của tài khoản
    SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO)
    INTO V_ACCOUNT_CURRENCY
    FROM DUAL;


    -- Mở REF CURSOR cho dữ liệu giao dịch
    OPEN PV_REFCURSOR FOR
        SELECT
            A.TODATE AS TXDATE,
            A.CURRENCY,
            B.PARAMDESC AS TXDESC,
            CASE
                WHEN A.CURRENCY = 'VND' THEN
                    ROUND(COALESCE(SUM(A.AMOUNT), 0) * ((100 + COALESCE(C.VAT, 0)) / 100))
                ELSE
                    COALESCE(SUM(A.AMOUNT), 0) * ((100 + COALESCE(C.VAT, 0)) / 100)
            END AS AMOUNT,
            A.CHARGECODE
        FROM (
            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE,
                   CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, A.TODATE
            FROM V_FEETRAN_EXT A
            WHERE STATUS = 'A' AND A.DELETED = 0
            UNION ALL
            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE,
                   CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, A.TODATE
            FROM V_FEETRAN_EXT_TMP A
        ) A
        LEFT JOIN V_SYSPARAMS_FEETYPE B
        ON A.CHARGECODE = B.PARAMVALUE
        LEFT JOIN (
            SELECT AFMAST.AFACCTNO, A.*
            FROM V_VAT_BY_CHARGECODE A
            INNER JOIN AFMAST
            ON A.ICCFID = AFMAST.ICCFID
            WHERE A.ICCFTYPE IN ('002', '001')
        ) C
        ON A.AFACCTNO = C.AFACCTNO
        WHERE A.CHARGECODE IN ('002', '001')
          AND A.AFACCTNO = P_AFACCTNO
          AND A.TODATE BETWEEN V_FROMDATE AND V_TODATE
        GROUP BY A.TODATE, A.CURRENCY, B.PARAMDESC, A.CHARGECODE, C.VAT
        ORDER BY TXDATE;

ELSE
    PKG_LOG.LOGMSG('PKG_FE009: PROC_05 V_COUNT = 0');

    -- Trường hợp không có dữ liệu
    OPEN PV_REFCURSOR FOR
        SELECT
            '-' AS AFACCTNO,
            'NULL' AS TXDATE,
            '-' AS TXDESC,
            0 AS AMOUNT,
            '-' AS CURRENCY
        FROM DUAL;
END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --5. Phí d?ch v? luu ký VSDC/ VSDC fee charges
    PROCEDURE PROC_05_1 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_COUNT            NUMBER;
        V_COUNT_CHAR01     NUMBER;
        V_COUNT_CHAR01_BP  NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_05_1');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
 /*SELECT COUNT(0) INTO V_COUNT
          FROM V_FEETRAN_EXT A
           WHERE A.CHARGECODE  IN ('002','001','001','001')
             AND A.DELETED = 0  AND  A.AFACCTNO = P_AFACCTNO
             AND A.TXDATE BETWEEN  V_FROMDATE  AND V_TODATE;*/
        SELECT COUNT(0) INTO V_COUNT
            FROM (
                SELECT AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TODATE
                FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
                UNION ALL
                SELECT AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, A.TODATE
                FROM V_FEETRAN_EXT_TMP A
            ) A
            WHERE A.CHARGECODE IN ('002', '001')
            AND A.AFACCTNO = P_AFACCTNO
            AND A.TODATE BETWEEN V_FROMDATE AND V_TODATE;

        IF V_COUNT > 0 THEN
    PKG_LOG.LOGMSG('PKG_FE009: PROC_05_1 V_COUNT > 0');
    SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;




    SELECT COUNT(*) INTO V_COUNT_CHAR01_BP
    FROM FEETRAN_PAYMENT A
    WHERE A.AFACCTNO = P_AFACCTNO
    AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
    AND A.CHAR01 = 'Y';

    SELECT COUNT(*) INTO V_COUNT_CHAR01
    FROM FEETRAN_PAYMENT A
    WHERE A.AFACCTNO = P_AFACCTNO
    AND A.CHARGECODE LIKE 'VSSVSD%'
    AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
    AND A.CHAR01 = 'Y';

    PKG_LOG.LOGMSG('PKG_FE009_CHECK: V_COUNT_CHAR01_BP: ' || V_COUNT_CHAR01_BP || ', V_ACCOUNT_CURRENCY: ' || V_ACCOUNT_CURRENCY);

    IF V_COUNT_CHAR01_BP = 0 THEN -- LOAI TIEN TE CUA BIEU PHI LA VND
        IF V_ACCOUNT_CURRENCY = 'USD' THEN
    OPEN PV_REFCURSOR FOR
        SELECT '9999' AS PHI_QUY_DOI, 'USD' AS CURRENCY FROM (
            SELECT AF.CIFNO, AF.AFNAME, A.AFACCTNO, NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT) AS CASHACCOUNT, A.CURRENCY,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '004' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GD_CK,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '805' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_SUA_LOI,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('890') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_LUKY_CK,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('806') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_BQ_THEO_UQ,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('802') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_DK_MSGD,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('002', '001') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GV_VSDC,
                SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('812', '813', '811') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_KHAC
            FROM V_FEETRAN_PAYMENT A
            LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
            LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID) B
                ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
            WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE AND A.AFACCTNO = P_AFACCTNO
            GROUP BY CIFNO, AFNAME, A.AFACCTNO, NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT), A.CURRENCY
        ) A;

ELSIF V_ACCOUNT_CURRENCY = 'VND' THEN
    PKG_LOG.LOGMSG('PKG_FE009_CHECK: B2');
    OPEN PV_REFCURSOR FOR SELECT '0' AS PHI_QUY_DOI, '-' AS CURRENCY FROM DUAL;




ELSE  -- Trường hợp không phải là USD hay VND
    OPEN PV_REFCURSOR FOR
        SELECT
            '0' AS PHI_QUY_DOI,
            '-' AS CURRENCY
        FROM DUAL;
END IF;


            ELSE --LOAI TIEN TE BIEU PHI LA USD
                --SELECT COUNT(*) INTO V_COUNT_CHAR01 FROM FEETRAN_PAYMENT A WHERE A.afacctno = p_afacctno AND A.chargecode LIKE 'VSSVSD%' AND A.txdate between V_FROMDATE AND V_TODATE AND A.char01 = 'Y';
               IF V_ACCOUNT_CURRENCY = 'VND' THEN  -- Tài khoản thu phí VND và biểu phí thu USD
    pkg_log.logmsg('pkg_fe009_check: B3');

     OPEN PV_REFCURSOR FOR
    SELECT '9999' AS PHI_QUY_DOI,
        CASE WHEN SUM(AMOUNT / V_BUYRATE) IS NOT NULL THEN 'USD' ELSE '-' END AS CURRENCY
    FROM (
        SELECT A.TODATE AS TXDATE, A.CURRENCY, B.PARAMDESC AS TXDESC,
               NVL(SUM(A.AMOUNT) * ((100 + C.VAT) / 100), 0) AS AMOUNT, A.CHARGECODE
        FROM (
            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, A.TODATE
            FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
            UNION ALL
            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, A.TODATE
            FROM V_FEETRAN_EXT_TMP A
        ) A
        LEFT JOIN V_SYSPARAMS_FEETYPE B ON A.CHARGECODE = B.PARAMVALUE
        LEFT JOIN (
            SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
            WHERE A.ICCFTYPE IN ('002', '001')
        ) C ON A.AFACCTNO = C.AFACCTNO
        WHERE A.CHARGECODE IN ('002', '001')
            AND A.AFACCTNO = P_AFACCTNO
            AND A.TODATE BETWEEN V_FROMDATE AND V_TODATE
        GROUP BY A.TODATE, A.CURRENCY, B.PARAMDESC, A.CHARGECODE, C.VAT
        ORDER BY TXDATE
    );


        ELSE  -- Loại tiền biểu phí là USD và tài khoản thu phí USD
    pkg_log.logmsg('pkg_fe009_check: B4');

    OPEN PV_REFCURSOR FOR
    SELECT '9999' AS PHI_QUY_DOI, 'USD' AS CURRENCY
            FROM (
                SELECT AF.CIFNO, AF.AFNAME, A.AFACCTNO, NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT) AS CASHACCOUNT, A.CURRENCY,
                    -- Tổng hợp phí giao dịch chuyển khoản
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '004' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GD_CK,
                    -- Tổng hợp phí sửa lỗi
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) = '805' THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_SUA_LOI,
                    -- Tổng hợp phí lũy kế chuyển khoản
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('890') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_LUKY_CK,
                    -- Tổng hợp phí chuyển khoản theo ủy quyền
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('806') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_BQ_THEO_UQ,
                    -- Tổng hợp phí đăng ký mã giao dịch
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('802') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_DK_MSGD,
                    -- Tổng hợp phí giao dịch VSDC
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('002', '001') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_GV_VSDC,
                    -- Tổng hợp phí khác
                    SUM(CASE WHEN SUBSTR(A.ICCFTYPE, 0, 3) IN ('812', '813', '811') THEN AMOUNT * ((100 + NVL(B.VAT, 0)) / 100) ELSE 0 END) AS PHI_KHAC
                FROM V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
                LEFT JOIN (
                    SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                    INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                ) B ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
                WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                AND A.AFACCTNO = P_AFACCTNO
                GROUP BY CIFNO, AFNAME, A.AFACCTNO, NVL(AF.FEE_BANKACCOUNT, AF.CASHACCOUNT), A.CURRENCY
            ) A;

            END IF;

            END IF;
        ELSE
            PKG_LOG.LOGMSG ('PKG_FE009: PROC_05_1 V_COUNT = 0');
            pkg_log.logmsg('pkg_fe009_check: B5');
            OPEN PV_REFCURSOR FOR
                SELECT
                    '0' PHI_QUY_DOI,
                    '-' CURRENCY
 --0 PHI, 0 PHI_QUY_DOI
                FROM
                    DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( 'PROC_05_1 TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    --6. Phí kha´c
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_OTHER
    PROCEDURE PROC_06 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_BUYRATE          NUMBER := 1;
        V_SELLRATE         NUMBER := 1;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_COUNT            NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_06');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
                SELECT
                   COUNT(0) INTO V_COUNT
                FROM (
                    SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
                    FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
                    UNION ALL
                    SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
                    FROM V_FEETRAN_EXT_TMP A
                ) A LEFT JOIN (
                    SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                    INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                    WHERE A.ICCFTYPE NOT IN   ('004', '805', '890', '806', '802', '001', '002')
                ) B ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
                AND A.AFACCTNO = P_AFACCTNO WHERE
                 A.TXDATE BETWEEN V_FROMDATE AND V_TODATE;

         IF V_COUNT > 0 THEN
                PKG_LOG.LOGMSG ('PKG_FE009: PROC_06 V_COUNT > 0');
                SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;
                IF V_ACCOUNT_CURRENCY IS NULL THEN
                    V_ACCOUNT_CURRENCY := 'VND';
                END IF;
                --PKG_LOG.LOGMSG('V_SELLRATE: ' || V_SELLRATE);
                --PKG_LOG.LOGMSG('V_ACCOUNT_CURRENCY: ' || V_ACCOUNT_CURRENCY || ', V_BUYRATE: ' || V_BUYRATE || ', P_AFACCTNO: ' || P_AFACCTNO || ', V_FROMDATE: ' || V_FROMDATE || ', V_TODATE: ' || V_TODATE);
                OPEN PV_REFCURSOR FOR
--                     SELECT A.TXDATE, A.TXDESC, NVL(A.TRANID,0) ORDERID, ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) AS AMOUNT, A.CURRENCY,
--                         CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) ELSE 0 END)
--                         ELSE CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) ELSE 0 END END PHI,
--                         CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / V_BUYRATE, 2) ELSE 0 END)
--                         ELSE CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / V_BUYRATE, 2) ELSE 0 END END PHI_QUY_DOI_USD,
--                         CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * V_SELLRATE, 2) ELSE 0 END)
--                         ELSE CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * V_SELLRATE, 2) ELSE 0 END END PHI_QUY_DOI_VND
--                     FROM (
--                         SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
--                         FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
--                         UNION ALL
--                         SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
--                         FROM V_FEETRAN_EXT_TMP A
--                     ) A LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
--                     WHERE A.ICCFTYPE NOT IN   ('004', '805', '890', '806', '802', '001', '002') ) B
--                     ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
--
--                     WHERE  A.AFACCTNO = P_AFACCTNO AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
--                     ORDER BY TXDATE;

                        SELECT A.TXDATE, A.TXDESC, NVL(A.TRANID,0) ORDERID, ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) AS AMOUNT, A.CURRENCY,
                            CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) ELSE 0 END)
                            ELSE CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN ROUND((A.AMOUNT * ((100+NVL(B.VAT, 0))/100)), 2) ELSE 0 END END PHI,
                            CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / V_BUYRATE, 2) ELSE 0 END)
                            ELSE CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / V_BUYRATE, 2) ELSE 0 END END PHI_QUY_DOI_USD,
                            CASE WHEN A.CURRENCY = 'VND' THEN ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * V_SELLRATE, 2) ELSE 0 END)
                            ELSE CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * V_SELLRATE, 2) ELSE 0 END END PHI_QUY_DOI_VND
                        FROM (
                            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
                            FROM V_FEETRAN_EXT A WHERE STATUS = 'A' AND A.DELETED = 0
                            UNION ALL
                            SELECT TXDESC, TRANID, AFACCTNO, BANKACCOUNT, PAYFEETYPE, CHARGECODE, CURRENCY, AMOUNT, VAT_AMOUNT, TXDATE,ICCFTYPE
                            FROM V_FEETRAN_EXT_TMP A
                        ) A LEFT JOIN (
                            SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID
                            WHERE A.ICCFTYPE NOT IN   ('004', '805', '890', '806', '802', '001', '002')
                        ) B ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
                        AND A.AFACCTNO = P_AFACCTNO WHERE
                         A.TXDATE BETWEEN V_FROMDATE AND V_TODATE;
            ELSE
                PKG_LOG.LOGMSG ('PKG_FE009: PROC_06 V_COUNT = 0');
                OPEN PV_REFCURSOR FOR
                    SELECT NULL TXDATE, '-' TXDESC, 0 ORDERID, 0 AMOUNT, '-' CURRENCY, 0 PHI, 0 PHI_QUY_DOI_VND, 0 PHI_QUY_DOI_USD FROM DUAL;
            END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;


    -- NO PHI
    --PROCEDURE PROC_FEE_GET_DATA_NO_PHI
    PROCEDURE PROC_07 (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_ORVER_DUE_FEE    NUMBER;
        V_FROMDATE         DATE;
        V_TODATE           DATE;
        V_BUSDATE          DATE := F_BUSDATE;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_SELLRATE         NUMBER := 1;
        V_BUYRATE          NUMBER := 1;
        V_COUNT            NUMBER;
    BEGIN
        PKG_LOG.LOGMSG ('PKG_FE009: PROC_07');
        V_FROMDATE := TO_DATE ('01/'
                               || P_TXMONTH, 'DD/MM/YYYY');
        V_TODATE := LAST_DAY (V_FROMDATE);
       SELECT COUNT(0) INTO V_COUNT
        FROM FEETRAN_PAYMENT A
        WHERE A.STATUS = 'L'
            AND A.DELETED = 0
            AND A.AFACCTNO = P_AFACCTNO
            AND A.TXDATE < V_FROMDATE;


    SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY
    FROM DUAL;

  IF V_COUNT > 0 then

            OPEN PV_REFCURSOR FOR
                SELECT
                    A.AFACCTNO, TXDATE, TXDESC,
                    AMOUNT * (100 + NVL(B.VAT, 0)) / 100 AS AMOUNT,
                    A.CURRENCY,
                    CASE WHEN A.CURRENCY = 'VND' THEN
                        ROUND(CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN
                            AMOUNT * (100 + NVL(B.VAT, 0)) / 100 ELSE 0 END)
                    ELSE
                        CASE WHEN A.CURRENCY = V_ACCOUNT_CURRENCY THEN
                            AMOUNT * (100 + NVL(B.VAT, 0)) / 100 ELSE 0 END
                    END AS PHI,
                    CASE WHEN A.CURRENCY = 'VND' THEN
                        ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                            ROUND(AMOUNT * (100 + NVL(B.VAT, 0)) / 100 / V_BUYRATE, 2) ELSE 0 END)
                    ELSE
                        CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                            ROUND(AMOUNT * (100 + NVL(B.VAT, 0)) / 100 / V_BUYRATE, 2) ELSE 0 END
                    END AS PHI_QUY_DOI_USD,
                    CASE WHEN A.CURRENCY = 'VND' THEN
                        ROUND(CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN
                            ROUND(AMOUNT * (100 + NVL(B.VAT, 0)) / 100 * V_SELLRATE, 2) ELSE 0 END)
                    ELSE
                        CASE WHEN A.CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN
                            ROUND(AMOUNT * (100 + NVL(B.VAT, 0)) / 100 * V_SELLRATE, 2) ELSE 0 END
                    END AS PHI_QUY_DOI_VND
                FROM V_FEETRAN_PAYMENT A
                LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                           INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID) B
                ON A.AFACCTNO = B.AFACCTNO AND A.ICCFTYPE = B.ICCFTYPE
                WHERE A.DELETED = 0 AND A.AFACCTNO = P_AFACCTNO AND A.STATUS = 'L'
                    AND A.TXDATE < V_FROMDATE
                ORDER BY TXDATE;
        ELSE
            PKG_LOG.LOGMSG('PKG_FE009: PROC_07 V_COUNT = 0');
            OPEN PV_REFCURSOR FOR
                SELECT '-' AS AFACCTNO, NULL AS TXDATE, '-' AS TXDESC,
                       0 AS AMOUNT, '-' AS CURRENCY, 0 AS PHI, 0 AS PHI_QUY_DOI_USD,
                       0 AS PHI_QUY_DOI_VND FROM DUAL;
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE PROC_HEADER (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_AFNAME        VARCHAR2 (32000);
        V_ADDRESS       VARCHAR2 (32000);
        V_TXMONTH_MONTH VARCHAR2 (100);
        V_TXMONTH_YEAR  VARCHAR2 (100);
        V_BANK_ADDRESS  VARCHAR2 (32000);
        V_BANK_PHONE  VARCHAR2 (100);
        V_BANK_FAX  VARCHAR2 (100);
        V_BANK_SWIFT  VARCHAR2 (100);
        V_BANK_WEBSITE  VARCHAR2 (200);
    BEGIN
       PKG_LOG.LOGMSG('p_txmonth ' || P_TXMONTH);

            SELECT SUBSTR(P_TXMONTH, 1, 2) INTO V_TXMONTH_MONTH FROM DUAL;
            SELECT SUBSTR(P_TXMONTH, 3, 4) INTO V_TXMONTH_YEAR FROM DUAL;

            SELECT A.AFNAME, C.ADDRESS INTO V_AFNAME, V_ADDRESS
            FROM AFMAST A
            JOIN CFMAST C ON A.CIFNO = C.CIFNO
            WHERE AFACCTNO = P_AFACCTNO AND A.DELETED = 0;

            SELECT PARAMVALUE INTO V_BANK_ADDRESS FROM SYSPARAMS WHERE paramgrp = 'ONLINE' AND PARAMNAME = 'BANK_ADDRESS';
            SELECT PARAMVALUE INTO V_BANK_PHONE FROM SYSPARAMS WHERE paramgrp = 'ONLINE' AND PARAMNAME = 'BANK_PHONE';
            SELECT PARAMVALUE INTO V_BANK_FAX FROM SYSPARAMS WHERE paramgrp = 'ONLINE' AND PARAMNAME = 'BANK_FAX';
            SELECT PARAMVALUE INTO V_BANK_SWIFT FROM SYSPARAMS WHERE paramgrp = 'ONLINE' AND PARAMNAME = 'BANK_SWIFT';
            SELECT PARAMVALUE INTO V_BANK_WEBSITE FROM SYSPARAMS WHERE paramgrp = 'ONLINE' AND PARAMNAME = 'BANK_WEBSITE';

            PKG_LOG.LOGMSG('PROC_HEADER: B1');

            OPEN PV_REFCURSOR FOR
                SELECT
                    NVL(V_AFNAME, '-') AS V_AFNAME,
                    NVL(V_ADDRESS, '-') AS V_ADDRESS,
                    NVL(V_TXMONTH_MONTH, '-') AS V_TXMONTH_MONTH,
                    NVL(V_TXMONTH_YEAR, '-') AS V_TXMONTH_YEAR,
                    NVL(V_BANK_ADDRESS, '-') AS V_BANK_ADDRESS,
                    NVL(V_BANK_PHONE, '-') AS V_BANK_PHONE,
                    NVL(V_BANK_FAX, '-') AS V_BANK_FAX,
                    NVL(V_BANK_SWIFT, '-') AS V_BANK_SWIFT,
                    NVL(V_BANK_WEBSITE, '-') AS V_BANK_WEBSITE
                FROM DUAL;

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( 'PROC_HEADER TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE PROC_FOOTER (
        PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
        OPT IN VARCHAR2,
        BRID IN VARCHAR2,
        P_AFACCTNO IN VARCHAR2,
        P_TXMONTH IN VARCHAR2
    ) IS
        V_TXDATE        DATE;
        V_DAY           VARCHAR2 (32000);
        V_MONTH         VARCHAR2 (32000);
        V_YEAR          VARCHAR2 (32000);
        V_TXMONTH_MONTH VARCHAR2 (100);
        V_TXMONTH_YEAR  VARCHAR2 (100);
        V_CURRENT_DATE  VARCHAR2 (100);
        V_CURRENT_DAY   VARCHAR2 (100);
        V_CURRENT_MONTH VARCHAR2 (100);
        V_CURRENT_YEAR  VARCHAR2 (100);
        V_YET_BUY       NUMBER := 0;
        V_YET_SELL      NUMBER := 0;
        V_COUNT         NUMBER;
        V_FROMDATE      DATE;
        V_TODATE        DATE;
    BEGIN
        PKG_LOG.LOGMSG('FOOTER P_TXMONTH: ' || P_TXMONTH);

V_FROMDATE := TO_DATE('01/' || P_TXMONTH, 'DD/MM/YYYY');
V_TODATE := LAST_DAY(V_FROMDATE);




    -- Lấy ngày giao dịch cuối cùng trong tháng
    SELECT MAX(TXDATE) INTO V_TXDATE
    FROM (
        SELECT * FROM FEETRAN_PAYMENT WHERE AFACCTNO = P_AFACCTNO
        UNION ALL
        SELECT * FROM FEETRAN_PAYMENT_HIST
    )
    WHERE AFACCTNO = P_AFACCTNO
      AND TO_CHAR(TXDATE, 'MM') = SUBSTR(P_TXMONTH, 1, 2)
      AND TO_CHAR(TXDATE, 'YYYY') = SUBSTR(P_TXMONTH, 3, 4);

    -- Lấy tháng và năm từ P_TXMONTH
    SELECT SUBSTR(P_TXMONTH, 1, 2) INTO V_TXMONTH_MONTH FROM DUAL;
    SELECT SUBSTR(P_TXMONTH, 3, 4) INTO V_TXMONTH_YEAR FROM DUAL;

    PKG_LOG.LOGMSG('V_TXDATE: ' || V_TXDATE);

    -- Lấy ngày, tháng, năm từ V_TXDATE
    SELECT SUBSTR(TO_CHAR(V_TXDATE, 'DD-MM-YYYY'), 4, 2) INTO V_MONTH FROM DUAL;
    SELECT SUBSTR(TO_CHAR(V_TXDATE, 'DD-MM-YYYY'), 1, 2) INTO V_DAY FROM DUAL;
    SELECT SUBSTR(TO_CHAR(V_TXDATE, 'DD-MM-YYYY'), 7, 4) INTO V_YEAR FROM DUAL;

    -- Lấy ngày hiện tại
    SELECT TO_CHAR(F_BUSDATE, 'DD/MM/YYYY') INTO V_CURRENT_DATE FROM DUAL;
    SELECT SUBSTR(V_CURRENT_DATE, 4, 2) INTO V_CURRENT_MONTH FROM DUAL;
    SELECT SUBSTR(V_CURRENT_DATE, 1, 2) INTO V_CURRENT_DAY FROM DUAL;
    SELECT SUBSTR(V_CURRENT_DATE, 7, 4) INTO V_CURRENT_YEAR FROM DUAL;

    -- Mở con trỏ trả về kết quả
    OPEN PV_REFCURSOR FOR
        SELECT
            V_YET_SELL AS V_YET_SELL,
            V_YET_BUY AS V_YET_BUY,
            V_DAY AS V_DAY,
            V_MONTH AS V_MONTH,
            V_YEAR AS V_YEAR,
            V_TXMONTH_MONTH AS V_TXMONTH_MONTH,
            V_TXMONTH_YEAR AS V_TXMONTH_YEAR,
            V_CURRENT_DAY AS V_CURRENT_DAY,
            V_CURRENT_MONTH AS V_CURRENT_MONTH,
            V_CURRENT_YEAR AS V_CURRENT_YEAR
        FROM DUAL;

    PKG_LOG.LOGMSG(
        V_DAY || '/' || V_MONTH || '/' || V_YEAR || ' V_TXMONTH_MONTH/V_TXMONTH_YEAR ' ||
        V_TXMONTH_MONTH || '/' || V_TXMONTH_YEAR
    );

    EXCEPTION
        WHEN OTHERS THEN
            PKG_LOG.LOGMSG ( ' TRACE:'
                             || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500)
                                || ' CODE:'
                                || SQLCODE
                                || ' SQLERRM:'
                                || SUBSTR (SQLERRM, 1, 500));
    END;
END;
/
