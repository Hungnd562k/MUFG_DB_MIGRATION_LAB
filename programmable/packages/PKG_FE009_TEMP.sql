CREATE OR REPLACE PACKAGE               PKG_FE009_TEMP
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

END;
/

CREATE OR REPLACE PACKAGE BODY PKG_FE009_TEMP
/* Formatted on 3/17/2023 3:27:07 PM (QP5 v5.336) */
IS
    --PROCEDURE PROC_FEE_GET_DATA_TOTAL
    --P_AFACCTNO  so tai khoan luu ky
    --P_TXMONTH: 10/2024

    --tra ra 1 cot TEMP_NAME TRA RA MAU BAO CAO LA LOAI NAO(USD-USD, VND-VND, USD-VND)
    PROCEDURE total (pv_refcursor   IN OUT pkg_report.ref_cursor,
                     opt            IN     VARCHAR2,
                     brid           IN     VARCHAR2,
                     p_afacctno     IN     VARCHAR2,
                     p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee                      NUMBER;
        v_fromdate                           DATE;
        v_todate                             DATE;
        v_busdate                            DATE := f_busdate;
        v_count                              NUMBER;
        v_sellrate                           NUMBER;
        v_buyrate                            NUMBER;
        v_due_date                           DATE;

        v_sum_safe_custody_charge_usd        NUMBER;
        v_sum_safe_custody_charge_currency   VARCHAR2 (32000);

        v_emp_refcur    SYS_REFCURSOR;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        v_total_fee NUMBER DEFAULT 0;
        V_TONG_PHI NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI_BANG_CHU VARCHAR2(200);
        V_PHI_LUKY_CK NUMBER DEFAULT 0;
        V_PHI_BQ_THEO_UQ NUMBER DEFAULT 0;
        V_PHI_DK_MSGD NUMBER DEFAULT 0;
        V_PHI_GV_VSDC NUMBER DEFAULT 0;
        V_PHI_KHAC NUMBER DEFAULT 0;
        V_LOAN_FEE NUMBER DEFAULT 0;
        V_PHI_GD_CK NUMBER DEFAULT 0;
        V_PHI_SUA_LOI NUMBER DEFAULT 0;

        V_LOAI_THU_PHI VARCHAR2(20);
        V_FEEBANKACCOUNT VARCHAR2(50);
        V_FEEBANKACCOUNT_CURRENCY VARCHAR2(10);


    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: TOTAL');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        v_due_date := TO_DATE ('10/' || p_txmonth, 'DD/MM/YYYY');
        v_due_date := func_get_trading_date (v_due_date, '01');

        SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;


        SELECT COUNT (0)
        INTO v_count
        FROM currency_rate a
        WHERE a.currency = 'USD';

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            INTO v_sellrate, v_buyrate
            FROM currency_rate a
            WHERE a.currency = 'USD';
        END IF;


        SELECT NVL(A.FEE_BANKACCOUNT, A.CASHACCOUNT),NVL( B.CURRENCY, 'VND')
         INTO V_FEEBANKACCOUNT, V_FEEBANKACCOUNT_CURRENCY
        FROM AFMAST A LEFT JOIN API_ACCOUNT_BALANCE B ON NVL(A.FEE_BANKACCOUNT, A.CASHACCOUNT) = B.ACCOUNTNUMBER
        WHERE A.AFACCTNO = p_afacctno;



        -- TINH THEO LOAI THU PHI
        V_LOAI_THU_PHI:= 'SAME';
        SELECT COUNT(0) INTO V_COUNT FROM
            V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.afacctno = AF.afacctno
                left join

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID ) b

                      on a.afacctno = b.afacctno

                WHERE A.TXDATE BETWEEN v_fromdate and v_todate
                AND A.afacctno = p_afacctno AND A.CURRENCY <> V_FEEBANKACCOUNT_CURRENCY;

      IF V_COUNT > 0 THEN
        V_LOAI_THU_PHI:= 'NOTSAME';

          SELECT NVL(SUM(A.AMOUNT),0) INTO V_TONG_PHI_QUY_DOI FROM
            V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.afacctno = AF.afacctno
                left join

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID ) b

                      on a.afacctno = b.afacctno

                WHERE A.TXDATE BETWEEN v_fromdate and v_todate
                AND A.afacctno = p_afacctno AND A.CURRENCY = V_FEEBANKACCOUNT_CURRENCY;

                V_TONG_PHI_QUY_DOI_BANG_CHU := f_numbertochar_USD(V_TONG_PHI_QUY_DOI, V_FEEBANKACCOUNT_CURRENCY);


      END IF;

     -- END TINH THEO LOAI THU PHI

        SELECT COUNT (*)
        INTO v_count
        FROM (
        select a.*from (
                select a.*,
                (phi_gd_ck + phi_sua_loi + PHI_LUKY_CK + PHI_BQ_THEO_UQ + PHI_DK_MSGD + PHI_GV_VSDC + phi_khac) AS TONG_PHI from (

                SELECT AF.CIFNO, AF.AFNAME, A.afacctno, NVL(AF.fee_bankaccount, AF.cashaccount) CASHACCOUNT, a.currency, A.CHARGECODE,
                SUM ( CASE WHEN a.chargecode = 'VSSTRANX' THEN amount ELSE 0 END) phi_gd_ck,
                SUM ( CASE WHEN a.chargecode = 'VSSREPAIR' THEN amount ELSE 0 END) phi_sua_loi,
                SUM ( CASE WHEN a.chargecode IN ('VSSSAFECUS') THEN amount ELSE 0 END) phi_luky_ck,
                SUM ( CASE WHEN a.chargecode IN ('VSSPROXY') THEN amount ELSE 0 END) phi_bq_theo_uq,
                SUM ( CASE WHEN a.chargecode IN ('VSSSTC') THEN amount ELSE 0 END) phi_dk_msgd,
                SUM (CASE WHEN a.chargecode IN ('VSSVSDTRX', 'VSSVSDCB', 'VSSVSDGB', 'VSSVSDEQ') THEN amount ELSE 0 END) phi_gv_vsdc,
                SUM ( CASE WHEN a.chargecode IN ('VSSADHOC') THEN amount ELSE 0 END) phi_khac,
                SUM ( CASE WHEN A.STATUS = 'L' THEN AMOUNT ELSE 0 END) loan_fee
                FROM V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.afacctno = AF.afacctno
                left join

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID ) b

                      on a.afacctno = b.afacctno

                WHERE A.TXDATE BETWEEN v_fromdate and v_todate
                AND A.afacctno = p_afacctno
                GROUP BY CIFNO, AFNAME, A.AFACCTNO, NVL(AF.fee_bankaccount, AF.cashaccount), currency, A.CHARGECODE
                ) a
            ) a

        );
        IF v_count > 0
        THEN
            OPEN pv_refcursor FOR

            SELECT AA.*,

             CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
               AA.TONG_PHI_ORG
             ELSE  V_TONG_PHI_QUY_DOI
             END  TONG_PHI ,

            CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
               F_NUMBERTOCHAR_USD(AA.TONG_PHI_ORG, AA.CURRENCY)
             ELSE  V_TONG_PHI_QUY_DOI_BANG_CHU
             END  TONG_PHI_BANG_CHU ,

             CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
                0
             ELSE  V_TONG_PHI_QUY_DOI
             END  TONG_PHI_QUY_DOI,


             CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
                ''
             ELSE  V_TONG_PHI_QUY_DOI_BANG_CHU
             END  TONG_PHI_QUY_DOI_BANG_CHU ,

             CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
               ''
             ELSE  V_FEEBANKACCOUNT_CURRENCY
             END  TONG_PHI_QUY_DOI_CURRENCY,

              CASE WHEN V_LOAI_THU_PHI = 'SAME' THEN
               ''
             ELSE  V_FEEBANKACCOUNT_CURRENCY
             END  TONG_PHI_QUY_DOI_BANG_CHU_CURRENCY


             FROM (

                select v_due_date AS DUE_DATE, a.*from (
                select a.*,
                (phi_gd_ck + phi_sua_loi + PHI_LUKY_CK + PHI_BQ_THEO_UQ + PHI_DK_MSGD + PHI_GV_VSDC + phi_khac) AS TONG_PHI_ORG

                from (

                SELECT AF.CIFNO, AF.AFNAME, A.afacctno, NVL(AF.fee_bankaccount, AF.cashaccount) CASHACCOUNT, a.currency,
                SUM ( CASE WHEN a.chargecode = 'VSSTRANX' THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_gd_ck,
                SUM ( CASE WHEN a.chargecode = 'VSSREPAIR' THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_sua_loi,
                SUM ( CASE WHEN a.chargecode IN ('VSSSAFECUS') THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_luky_ck,
                SUM ( CASE WHEN a.chargecode IN ('VSSPROXY') THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_bq_theo_uq,
                SUM ( CASE WHEN a.chargecode IN ('VSSSTC') THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_dk_msgd,
                SUM (CASE WHEN a.chargecode IN ('VSSVSDTRX', 'VSSVSDCB', 'VSSVSDGB', 'VSSVSDEQ') THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_gv_vsdc,
                SUM ( CASE WHEN a.chargecode IN ('VSSADHOC') THEN amount * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) phi_khac,
                SUM ( CASE WHEN A.STATUS = 'L' THEN AMOUNT * ((100+NVL(B.VAT, 0))/100) ELSE 0 END) loan_fee
                FROM V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.afacctno = AF.afacctno
                left join

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID) b

                      on a.afacctno = b.afacctno AND A.CHARGECODE = B.chargecode

                WHERE A.TXDATE BETWEEN v_fromdate and v_todate
                AND A.afacctno = p_afacctno
                GROUP BY CIFNO, AFNAME, A.AFACCTNO, NVL(AF.fee_bankaccount, AF.cashaccount), currency
                ) a
            ) a
            )
             AA ;


        ELSE
            OPEN pv_refcursor FOR
                SELECT ''  CIFNO,
                       ''  AFNAME,
                       ''  AFACCTNO,
                       0   PHI_GD_CK,
                       0   PHI_SUA_LOI,
                       0   PHI_LUKY_CK,
                       0   PHI_BQ_THEO_UQ,
                       0   PHI_DK_MSGD,
                       0   PHI_GV_VSDC,
                       0   PHI_KHAC,
                       0   LOAN_FEE,
                       ''  CURRENCY,
                       F_BUSDATE DUE_DATE,
                       0   TONG_PHI,
                       ''  TONG_PHI_BANG_CHU,
                       0   CASHACCOUNT,
                       0   TONG_PHI_QUY_DOI,
                       ''  TONG_PHI_QUY_DOI_BANG_CHU,

                        ''  TONG_PHI_QUY_DOI_CURRENCY,
                       ''  TONG_PHI_QUY_DOI_BANG_CHU_CURRENCY
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE total_FOOTER (pv_refcursor   IN OUT pkg_report.ref_cursor,
                     opt            IN     VARCHAR2,
                     brid           IN     VARCHAR2,
                     p_afacctno     IN     VARCHAR2,
                     p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee                      NUMBER;
        v_fromdate                           DATE;
        v_todate                             DATE;
        v_busdate                            DATE := f_busdate;
        v_count                              NUMBER;
        v_sellrate                           NUMBER;
        v_buyrate                            NUMBER;
        v_due_date                           DATE;

        v_sum_safe_custody_charge_usd        NUMBER;
        v_sum_safe_custody_charge_currency   VARCHAR2 (32000);

        v_emp_refcur    SYS_REFCURSOR;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        v_total_fee NUMBER DEFAULT 0;
        V_TONG_PHI NUMBER DEFAULT 0;
        V_TONG_PHI_QUY_DOI NUMBER DEFAULT 0;

        V_PHI_LUKY_CK NUMBER DEFAULT 0;
        V_PHI_BQ_THEO_UQ NUMBER DEFAULT 0;
        V_PHI_DK_MSGD NUMBER DEFAULT 0;
        V_PHI_GV_VSDC NUMBER DEFAULT 0;
        V_PHI_KHAC NUMBER DEFAULT 0;
        V_LOAN_FEE NUMBER DEFAULT 0;
        V_PHI_GD_CK NUMBER DEFAULT 0;
        V_PHI_SUA_LOI NUMBER DEFAULT 0;

    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: TOTAL');
        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        v_due_date := TO_DATE ('10/' || p_txmonth, 'DD/MM/YYYY');
        v_due_date := func_get_trading_date (v_due_date, '01');

        SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;


        SELECT COUNT (0)
        INTO v_count
        FROM currency_rate a
        WHERE a.currency = 'USD';

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            INTO v_sellrate, v_buyrate
            FROM currency_rate a
            WHERE a.currency = 'USD';
        END IF;

        --OPEN PV_REFCURSOR FOR SELECT A.AFACCTNO, A.CIFNO   FROM AFMAST A WHERE A.AFACCTNO = P_AFACCTNO;

        SELECT COUNT (*)
        INTO v_count
        FROM (SELECT 1
              FROM (SELECT a.*,
                           NVL (loan_fee, 0) loan_fee,
                           (  phi_gd_ck
                            + phi_sua_loi
                            + phi_luky_ck
                            + phi_bq_theo_uq
                            + phi_dk_msgd
                            + phi_gv_vsdc
                            + phi_khac) tong_phi,
                           CASE
                               WHEN a.currency = 'USD'
                               THEN
                                   ROUND (
                                         (  phi_gd_ck
                                          + phi_sua_loi
                                          + phi_luky_ck
                                          + phi_bq_theo_uq
                                          + phi_dk_msgd
                                          + phi_gv_vsdc
                                          + phi_khac)
                                       * v_sellrate)
                               ELSE
                                   (  phi_gd_ck
                                    + phi_sua_loi
                                    + phi_luky_ck
                                    + phi_bq_theo_uq
                                    + phi_dk_msgd
                                    + phi_gv_vsdc
                                    + phi_khac)
                           END tong_phi_quy_doi,
                           CASE
                               WHEN a.api_currency = 'USD'
                               THEN
                                   NVL (ROUND (loan_fee * v_sellrate), 0)
                               ELSE
                                   NVL (loan_fee, 0)
                           END loan_fee_quydoi
                    FROM (SELECT afacctno,
                                 afname,
                                 cifno,
                                 afacctno_fee,
                                 bankaccount,
                                 currency,
                                 api_currency,
                                 cashaccount,
                                 SUM (
                                     CASE
                                         WHEN chargecode = 'VSSTRANX'
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_gd_ck,
                                 SUM (
                                     CASE
                                         WHEN chargecode = 'VSSREPAIR'
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_sua_loi,
                                 SUM (
                                     CASE
                                         WHEN chargecode IN ('VSSSAFECUS')
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_luky_ck,
                                 SUM (
                                     CASE
                                         WHEN chargecode IN ('VSSPROXY')
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_bq_theo_uq,
                                 SUM (
                                     CASE
                                         WHEN chargecode IN ('VSSSTC')
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_dk_msgd,
                                 SUM (CASE
                                          WHEN chargecode IN ('VSSVSDTRX',
                                                              'VSSVSDCB',
                                                              'VSSVSDGB',
                                                              'VSSVSDEQ')
                                          THEN
                                              amount
                                          ELSE
                                              0
                                      END) phi_gv_vsdc,
                                 SUM (
                                     CASE
                                         WHEN chargecode IN ('VSSADHOC')
                                         THEN
                                             amount
                                         ELSE
                                             0
                                     END) phi_khac
                          FROM (SELECT a.*,
                                       CASE
                                           WHEN     currency_fee =
                                                    api.currency
                                                AND api.currency = 'VND'
                                           THEN
                                               a.amount_vnd
                                           WHEN     currency_fee =
                                                    api.currency
                                                AND api.currency = 'USD'
                                           THEN
                                               a.amount_usd
                                           WHEN     currency_fee <>
                                                    api.currency
                                                AND api.currency = 'USD'
                                           THEN
                                               -- VND -> USD
                                               ROUND (
                                                   a.amount_vnd / v_buyrate,
                                                   2)
                                           WHEN     currency_fee <>
                                                    api.currency
                                                AND api.currency = 'VND'
                                           THEN
                                               -- USD -> VND
                                               ROUND (
                                                   a.amount_vnd * v_sellrate,
                                                   2)
                                       END amount,
                                       api.currency,
                                       afname,
                                       cifno,
                                       NVL (af.fee_bankaccount,
                                            af.cashaccount) cashaccount,
                                       af.payfeetype,
                                       api.currency api_currency
                                FROM (SELECT currency_fee,
                                             afacctno,
                                             afacctno_fee,
                                             bankaccount,
                                             chargecode,
                                             SUM (
                                                 CASE
                                                     WHEN currency_fee =
                                                          'VND'
                                                     THEN
                                                         amount_temp
                                                     ELSE
                                                         0
                                                 END) amount_vnd,
                                             SUM (
                                                 CASE
                                                     WHEN currency_fee =
                                                          'USD'
                                                     THEN
                                                         amount_temp
                                                     ELSE
                                                         0
                                                 END) amount_usd,
                                             SUM (vat_amount) vat_amount,
                                             feename
                                      FROM (SELECT a.afacctno,
                                                   a.afacctno_fee,
                                                   a.bankaccount,
                                                   a.payfeetype,
                                                   a.chargecode,
                                                   a.amount amount_temp,
                                                   a.vat_amount,
                                                   a.currency currency_fee,
                                                   sys.paramdesc feename
                                            FROM (SELECT feeext.afacctno,
                                                         CASE
                                                             WHEN afmast.aflevel =
                                                                  1
                                                             THEN
                                                                 afmast.afacctno
                                                             ELSE
                                                                 aflv1.afacctno
                                                         END afacctno_fee,
                                                         feeext.bankaccount,
                                                         feeext.payfeetype,
                                                         feeext.chargecode,
                                                         feeext.currency,
                                                         feeext.amount,
                                                         feeext.vat_amount
                                                  FROM (SELECT afacctno,
                                                               bankaccount,
                                                               payfeetype,
                                                               chargecode,
                                                               currency,
                                                               amount,
                                                               vat_amount
                                                        FROM v_feetran_ext a
                                                        WHERE     status =
                                                                  'A'
                                                              AND a.deleted =
                                                                  0
                                                              AND a.txdate BETWEEN v_fromdate
                                                                               AND v_todate
                                                        UNION ALL
                                                        SELECT afacctno,
                                                               bankaccount,
                                                               payfeetype,
                                                               chargecode,
                                                               currency,
                                                               amount,
                                                               vat_amount
                                                        FROM v_feetran_ext_tmp
                                                             a
                                                        WHERE a.txdate BETWEEN v_fromdate
                                                                           AND v_todate)
                                                       feeext
                                                       INNER JOIN afmast
                                                           ON     feeext.afacctno =
                                                                  afmast.afacctno
                                                              AND afmast.status =
                                                                  2
                                                              AND afmast.deleted =
                                                                  0
                                                       LEFT JOIN afmast aflv1
                                                           ON afmast.refafacctid =
                                                              aflv1.afacctid)
                                                 a
                                                 LEFT JOIN
                                                 (SELECT paramvalue,
                                                         MAX (paramdesc) paramdesc
                                                  FROM sysparams a
                                                  WHERE a.paramgrp =
                                                        'ICCFTYPE'
                                                  GROUP BY paramvalue) sys
                                                     ON a.chargecode =
                                                        sys.paramvalue)
                                      GROUP BY afacctno,
                                               afacctno_fee,
                                               bankaccount,
                                               payfeetype,
                                               chargecode,
                                               feename,
                                               currency_fee) a
                                     INNER JOIN afmast af
                                         ON     a.afacctno_fee = af.afacctno
                                            AND af.deleted = 0
                                            AND af.status = 2
                                     INNER JOIN api_account_balance api
                                         ON api.accountnumber =
                                            NVL (af.fee_bankaccount,
                                                 af.cashaccount))
                          GROUP BY afacctno,
                                   afname,
                                   cifno,
                                   afacctno_fee,
                                   bankaccount,
                                   currency,
                                   api_currency,
                                   cashaccount) a
                         LEFT JOIN
                         (SELECT a.afacctno,
                                 a.currency,
                                 SUM (amount) loan_fee
                          FROM feetran_payment a
                          WHERE a.status = 'L' AND a.deleted = 0
                          GROUP BY afacctno, a.currency) l_fee
                             ON     a.afacctno = l_fee.afacctno
                                AND a.currency = l_fee.currency) aa
              WHERE aa.afacctno = p_afacctno);

        IF v_count > 0
        THEN

                /*SELECT AF.CIFNO, AF.AFNAME, A.afacctno, NVL(AF.fee_bankaccount, AF.cashaccount) CASHACCOUNT,
                SUM ( CASE WHEN chargecode = 'VSSTRANX' THEN amount ELSE 0 END) phi_gd_ck,
                SUM ( CASE WHEN chargecode = 'VSSREPAIR' THEN amount ELSE 0 END) phi_sua_loi,
                SUM ( CASE WHEN chargecode IN ('VSSSAFECUS') THEN amount ELSE 0 END) phi_luky_ck,
                SUM ( CASE WHEN chargecode IN ('VSSPROXY') THEN amount ELSE 0 END) phi_bq_theo_uq,
                SUM ( CASE WHEN chargecode IN ('VSSSTC') THEN amount ELSE 0 END) phi_dk_msgd,
                SUM (CASE WHEN chargecode IN ('VSSVSDTRX', 'VSSVSDCB', 'VSSVSDGB', 'VSSVSDEQ') THEN amount ELSE 0 END) phi_gv_vsdc,
                SUM ( CASE WHEN chargecode IN ('VSSADHOC') THEN amount ELSE 0 END) phi_khac,
                SUM (amount) loan_fee
                FROM V_FEETRAN_PAYMENT A
                LEFT JOIN AFMAST AF ON A.afacctno = AF.afacctno
                LEFT JOIN
                         (SELECT a.afacctno,
                                 a.currency,
                                 SUM (amount) loan_fee
                          FROM feetran_payment a
                          WHERE a.status = 'L' AND a.deleted = 0
                          GROUP BY afacctno, a.currency) l_fee
                             ON     a.afacctno = l_fee.afacctno
                             AND a.currency = l_fee.currency
                WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                AND A.afacctno = p_afacctno;*/



                         --read from proc 01

               PKG_FE009_TEMP.PROC_01(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate VARCHAR2(100);
                 V_AFACCTNO VARCHAR2(200);
                 v_API_currency VARCHAR2(100);
                 v_currency VARCHAR2(100);
                 V_marketvalue NUMBER;
                 V_auc_value NUMBER;
               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, V_AFACCTNO, v_API_currency, v_currency, V_marketvalue, V_auc_value;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                    IF V_ACCOUNT_CURRENCY <> v_currency THEN
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_auc_value, 0);
                    else
                        V_TONG_PHI := V_TONG_PHI + NVL(V_auc_value, 0);
                    END IF;

                        V_PHI_LUKY_CK := V_PHI_LUKY_CK + NVL(V_auc_value, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

                    PKG_LOG.LOGMSG('PROC_TOTAL: AFTER PROC_01 V_AUC_VALUE = ' || V_AUC_VALUE);

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

               --read from proc 02

               PKG_FE009_TEMP.PROC_02(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE
                 V_AFACCTNO VARCHAR2(200);
                 v_txdate DATE;
                 v_settledate DATE;
                 V_orderid NUMBER;
                 V_odtype VARCHAR2(200);
                 V_symbol VARCHAR2(100);
                 V_feeamt NUMBER;
                 V_phisualoi NUMBER;
                 V_PHI_SUA_LOI NUMBER;
                 V_PHI_SUA_LOI_QUY_DOI_VND  NUMBER;
                 V_PHI_SUA_LOI_QUY_DOI_USD  NUMBER;
                 v_currency VARCHAR2(100);
                 V_PHI_GD_CK  NUMBER;
                 V_PHI_GD_CK_QUY_DOI_USD  NUMBER;
                 V_PHI_GD_CK_QUY_DOI_VND NUMBER;
                 V_PHI_SUA_LOI_CHUA_QUY_DOI NUMBER;

               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO V_AFACCTNO, v_txdate, v_settledate, V_orderid, V_odtype, V_symbol, V_feeamt, V_phisualoi,
                    V_PHI_SUA_LOI, V_PHI_SUA_LOI_QUY_DOI_VND, V_PHI_SUA_LOI_QUY_DOI_USD, v_currency, V_PHI_GD_CK, V_PHI_GD_CK_QUY_DOI_USD, V_PHI_GD_CK_QUY_DOI_VND,
                    V_PHI_SUA_LOI_CHUA_QUY_DOI;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        V_TONG_PHI := V_TONG_PHI + NVL(V_PHI_SUA_LOI, 0) + NVL(V_PHI_GD_CK, 0);
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_SUA_LOI_QUY_DOI_VND, 0) + NVL(V_PHI_SUA_LOI_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_USD, 0) + NVL(V_PHI_GD_CK_QUY_DOI_VND, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

               --read from proc 03

               PKG_FE009_TEMP.PROC_03(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate DATE;
                 v_txdesc VARCHAR2(3200);
                 V_orderid NUMBER;
                 V_AMOUNT NUMBER;
                 V_PHI NUMBER;
                 V_PHI_QUY_DOI_USD NUMBER;
                 V_PHI_QUY_DOI_VND NUMBER;
                 v_currency VARCHAR2(100);


               BEGIN



                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, v_txdesc, V_orderid, V_AMOUNT, v_currency,
                    V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_VND, 0) + NVL(V_PHI_QUY_DOI_USD, 0);
                        --V_PHI_BQ_THEO_UQ := V_PHI_BQ_THEO_UQ + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

               --read from proc 04

               PKG_FE009_TEMP.PROC_04(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate DATE;
                 v_txdesc VARCHAR2(3200);
                 V_orderid NUMBER;
                 V_AMOUNT NUMBER;
                 V_PHI NUMBER;
                 V_PHI_QUY_DOI_USD NUMBER;
                 V_PHI_QUY_DOI_VND NUMBER;
                 v_currency VARCHAR2(100);




               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, v_txdesc, V_orderid, V_AMOUNT, v_currency,
                    V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                        --V_PHI_DK_MSGD := V_PHI_DK_MSGD + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

                --read from proc 05

               PKG_FE009_TEMP.PROC_05(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate DATE;
                 v_currency VARCHAR2(100);
                 v_txdesc VARCHAR2(200);
                 v_amount NUMBER ;
                 v_chargecode  VARCHAR2(30);
                 V_PHIQUYDOI NUMBER;

               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, v_currency, v_txdesc, v_amount, v_chargecode;
                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        IF V_CURRENCY = V_ACCOUNT_CURRENCY THEN
                            V_TONG_PHI := V_TONG_PHI + NVL(V_AMOUNT, 0);
                            --V_PHI_GV_VSDC := V_PHI_GV_VSDC + NVL(V_AMOUNT, 0);
                        ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN
                            V_TONG_PHI_QUY_DOI :=  V_TONG_PHI_QUY_DOI + ROUND (NVL(V_AMOUNT, 0) / v_buyrate, 2);
                            --V_PHI_GV_VSDC := V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) / v_buyrate, 2);
                        ELSIF V_CURRENCY <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' then
                            V_TONG_PHI_QUY_DOI :=  V_TONG_PHI_QUY_DOI + ROUND (NVL(V_AMOUNT, 0) * v_SELLrate, 2);
                           -- V_PHI_GV_VSDC :=  V_PHI_GV_VSDC + ROUND (NVL(V_AMOUNT, 0) * v_SELLrate, 2);
                        END IF;
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

               --read from proc 06

               PKG_FE009_TEMP.PROC_06(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate DATE;
                 v_txdesc VARCHAR2(3200);
                 V_orderid NUMBER;
                 V_AMOUNT NUMBER;
                 V_PHI NUMBER;
                 V_PHI_QUY_DOI_USD NUMBER;
                 V_PHI_QUY_DOI_VND NUMBER;
                 v_currency VARCHAR2(100);


               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, v_txdesc, V_orderid, V_AMOUNT, v_currency,
                    V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                        --V_PHI_KHAC := V_PHI_KHAC + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;

                --read from proc 07

               PKG_FE009_TEMP.PROC_07(PV_REFCURSOR=> v_emp_refcur, OPT=> OPT, BRID=> BRID, P_AFACCTNO=> P_AFACCTNO, P_TXMONTH=> P_TXMONTH);

               DECLARE

                 v_txdate DATE;
                 v_txdesc VARCHAR2(3200);
                 V_orderid NUMBER;
                 V_AMOUNT NUMBER;
                 V_PHI NUMBER;
                 V_PHI_QUY_DOI_USD NUMBER;
                 V_PHI_QUY_DOI_VND NUMBER;
                 v_currency VARCHAR2(100);


               BEGIN

                    LOOP
                    FETCH v_emp_refcur INTO v_txdate, v_txdesc, V_orderid, V_AMOUNT, v_currency,
                    V_PHI, V_PHI_QUY_DOI_USD, V_PHI_QUY_DOI_VND;


                    EXIT WHEN v_emp_refcur%NOTFOUND;
                        V_TONG_PHI := V_TONG_PHI + NVL(V_PHI, 0);
                        V_TONG_PHI_QUY_DOI := V_TONG_PHI_QUY_DOI + NVL(V_PHI_QUY_DOI_USD, 0) + NVL(V_PHI_QUY_DOI_VND, 0);
                        --V_LOAN_FEE := V_LOAN_FEE + NVL(V_PHI, 0) + NVL(V_PHI_QUY_DOI, 0);
                    END LOOP;
                    CLOSE v_emp_refcur;

               EXCEPTION WHEN OTHERS THEN
                   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
               END;


                PKG_LOG.LOGMSG('PROC_TOTAL: TONG_PHI = ' || V_TONG_PHI || ', TONG_PHI_QUY_DOI = ' || V_TONG_PHI_QUY_DOI );


                OPEN PV_REFCURSOR FOR
                    SELECT V_TONG_PHI AS TONG_PHI, V_TONG_PHI_QUY_DOI AS TONG_PHI_QUY_DOI, V_ACCOUNT_CURRENCY AS CURRENCY
                             FROM DUAL;
        ELSE
            OPEN pv_refcursor FOR
                SELECT 0 AS TONG_PHI, 0 AS TONG_PHI_QUY_DOI, ' ' CURRENCY
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE total_old (pv_refcursor   IN OUT pkg_report.ref_cursor,
                         opt            IN     VARCHAR2,
                         brid           IN     VARCHAR2,
                         p_afacctno     IN     VARCHAR2,
                         p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        v_count           NUMBER;
        v_sellrate        NUMBER;
        v_buyrate         NUMBER;
    BEGIN
        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);


        SELECT COUNT (0)
        INTO v_count
        FROM currency_rate a
        WHERE a.currency = 'USD';

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            INTO v_sellrate, v_buyrate
            FROM currency_rate a
            WHERE a.currency = 'USD';
        END IF;



        --OPEN PV_REFCURSOR FOR SELECT A.AFACCTNO, A.CIFNO   FROM AFMAST A WHERE A.AFACCTNO = P_AFACCTNO;

        OPEN pv_refcursor FOR
            SELECT aa.*,
                   f_numbertochar_usd (phi_gd_ck, currency)
                       phi_gd_ck_bang_chu,
                   f_numbertochar_usd (phi_sua_loi, currency)
                       phi_sua_loi_bang_chu,
                   f_numbertochar_usd (phi_luky_ck, currency)
                       phi_luky_ck_bang_chu,
                   f_numbertochar_usd (phi_bq_theo_uq, currency)
                       phi_bq_theo_uq_bang_chu,
                   f_numbertochar_usd (phi_dk_msgd, currency)
                       phi_dk_msgd_bang_chu,
                   f_numbertochar_usd (phi_gv_vsdc, currency)
                       phi_gv_vsdc_bang_chu,
                   f_numbertochar_usd (phi_khac, currency)
                       phi_khac_bang_chu,
                   f_numbertochar_usd (phi_gd_ck_quydoi)
                       phi_gd_ck_quydoi_bang_chu,
                   f_numbertochar_usd (phi_sua_loi_quydoi)
                       phi_sua_loi_quydoi_bang_chu,
                   f_numbertochar_usd (phi_luky_ck_quydoi)
                       phi_luky_ck_quydoi_bang_chu,
                   f_numbertochar_usd (phi_bq_theo_uq_quydoi)
                       phi_bq_theo_uq_quydoi_bang_chu,
                   f_numbertochar_usd (phi_dk_msgd_quydoi)
                       phi_dk_msgd_quydoi_bang_chu,
                   f_numbertochar_usd (phi_gv_vsdc_quydoi)
                       phi_gv_vsdc_quydoi_bang_chu,
                   f_numbertochar_usd (phi_khac_quydoi)
                       phi_khac_quydoi_bang_chu,
                   f_numbertochar_usd (phi_khac_quydoi)
                       phi_khac_quydoi_bang_chu,
                   f_numbertochar_usd (loan_fee, api_currency)
                       loan_fee_bang_chu,
                   f_numbertochar_usd (loan_fee_quydoi, api_currency)
                       loan_fee_quy_doi_bang_chu
            FROM (SELECT a.*,
                         loan_fee,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_gd_ck * v_sellrate)
                             ELSE
                                 phi_gd_ck
                         END phi_gd_ck_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_sua_loi * v_sellrate)
                             ELSE
                                 phi_sua_loi
                         END phi_sua_loi_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_luky_ck * v_sellrate)
                             ELSE
                                 phi_luky_ck
                         END phi_luky_ck_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_bq_theo_uq * v_sellrate)
                             ELSE
                                 phi_bq_theo_uq
                         END phi_bq_theo_uq_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_dk_msgd * v_sellrate)
                             ELSE
                                 phi_dk_msgd
                         END phi_dk_msgd_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_gv_vsdc * v_sellrate)
                             ELSE
                                 phi_gv_vsdc
                         END phi_gv_vsdc_quydoi,
                         CASE
                             WHEN a.currency = 'USD'
                             THEN
                                 ROUND (phi_khac * v_sellrate)
                             ELSE
                                 phi_khac
                         END phi_khac_quydoi,
                         CASE
                             WHEN a.api_currency = 'USD'
                             THEN
                                 NVL (ROUND (loan_fee * v_sellrate), 0)
                             ELSE
                                 NVL (loan_fee, 0)
                         END loan_fee_quydoi
                  FROM (SELECT afacctno,
                               afname,
                               cifno,
                               afacctno_fee,
                               bankaccount,
                               currency,
                               api_currency,
                               SUM (
                                   CASE
                                       WHEN chargecode = 'VSSTRANX'
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_gd_ck,
                               SUM (
                                   CASE
                                       WHEN chargecode = 'VSSREPAIR'
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_sua_loi,
                               SUM (
                                   CASE
                                       WHEN chargecode IN
                                                ('VSSVSDCB',
                                                 'VSSVSDGB',
                                                 'VSSVSDEQ')
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_luky_ck,
                               SUM (
                                   CASE
                                       WHEN chargecode IN ('VSSPROXY')
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_bq_theo_uq,
                               SUM (
                                   CASE
                                       WHEN chargecode IN ('VSSSTC')
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_dk_msgd,
                               SUM (
                                   CASE
                                       WHEN chargecode IN ('VSSSAFECUS')
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_gv_vsdc,
                               SUM (
                                   CASE
                                       WHEN chargecode IN ('VSSADHOC')
                                       THEN
                                           amount
                                       ELSE
                                           0
                                   END) phi_khac
                        FROM (SELECT a.*,
                                     afname,
                                     cifno,
                                     NVL (af.fee_bankaccount, af.cashaccount)
                                         cashaccount,
                                     af.payfeetype,
                                     api.currency
                                         api_currency
                              FROM (SELECT afacctno,
                                           afacctno_fee,
                                           bankaccount,
                                           chargecode,
                                           currency,
                                           SUM (amount) amount,
                                           SUM (vat_amount) vat_amount,
                                           feename
                                    FROM (SELECT a.*, sys.paramdesc feename
                                          FROM (SELECT feeext.afacctno,
                                                       CASE
                                                           WHEN afmast.aflevel =
                                                                1
                                                           THEN
                                                               afmast.afacctno
                                                           ELSE
                                                               aflv1.afacctno
                                                       END afacctno_fee,
                                                       feeext.bankaccount,
                                                       feeext.payfeetype,
                                                       feeext.chargecode,
                                                       feeext.currency,
                                                       feeext.amount,
                                                       feeext.vat_amount
                                                FROM (SELECT afacctno,
                                                             bankaccount,
                                                             payfeetype,
                                                             chargecode,
                                                             currency,
                                                             amount,
                                                             vat_amount
                                                      FROM v_feetran_ext a
                                                      WHERE     status = 'A'
                                                            AND a.deleted = 0
                                                            AND a.txdate BETWEEN v_fromdate
                                                                             AND v_todate
                                                      UNION ALL
                                                      SELECT afacctno,
                                                             bankaccount,
                                                             payfeetype,
                                                             chargecode,
                                                             currency,
                                                             amount,
                                                             vat_amount
                                                      FROM v_feetran_ext_tmp
                                                           a
                                                      WHERE a.txdate BETWEEN v_fromdate
                                                                         AND v_todate)
                                                     feeext
                                                     INNER JOIN afmast
                                                         ON     feeext.afacctno =
                                                                afmast.afacctno
                                                            AND afmast.status =
                                                                2
                                                            AND afmast.deleted =
                                                                0
                                                     LEFT JOIN afmast aflv1
                                                         ON afmast.refafacctid =
                                                            aflv1.afacctid) a
                                               LEFT JOIN
                                               (SELECT paramvalue,
                                                       MAX (paramdesc) paramdesc
                                                FROM sysparams a
                                                WHERE a.paramgrp = 'ICCFTYPE'
                                                GROUP BY paramvalue) sys
                                                   ON a.chargecode =
                                                      sys.paramvalue)
                                    GROUP BY afacctno,
                                             afacctno_fee,
                                             bankaccount,
                                             payfeetype,
                                             chargecode,
                                             currency,
                                             feename) a
                                   INNER JOIN afmast af
                                       ON     a.afacctno_fee = af.afacctno
                                          AND af.deleted = 0
                                          AND af.status = 2
                                   INNER JOIN api_account_balance api
                                       ON api.accountnumber =
                                          NVL (af.fee_bankaccount,
                                               af.cashaccount))
                        GROUP BY afacctno,
                                 afname,
                                 cifno,
                                 afacctno_fee,
                                 bankaccount,
                                 currency,
                                 api_currency) a
                       LEFT JOIN
                       (SELECT a.afacctno, a.currency, SUM (amount) loan_fee
                        FROM feetran_payment a
                        WHERE a.status = 'L' AND a.deleted = 0
                        GROUP BY afacctno, a.currency) l_fee
                           ON     a.afacctno = l_fee.afacctno
                              AND a.currency = l_fee.currency) aa;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    --1. Phí lưu ký/ Safe Custody Fee
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_AUC
    PROCEDURE proc_01 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        v_count           NUMBER;
        v_sellrate        NUMBER;
        v_buyrate         NUMBER;
        v_txmonth         varchar2(50);
        V_MIDDRATE          NUMBER;
        V_IN_MONTH_AUC      VARCHAR2(100);

        V_ACCOUNT_CURRENCY VARCHAR2(20);
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_01');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        SELECT SUBSTR(p_txmonth, 1, 2) || '/' || SUBSTR(p_txmonth, 3, 4) into v_txmonth FROM DUAL;


        SELECT COUNT (0)
        INTO v_count
        FROM v_auc_report a
        WHERE     a.txdate BETWEEN v_fromdate AND v_todate
              AND a.afacctno = p_afacctno;

        IF v_count > 0 THEN
        PKG_LOG.LOGMSG('PROC_01 V_COUNT > 0');

            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            INSERT INTO FEETRAN_EXT_TMP_HIST
                SELECT A.*  FROM FEETRAN_EXT_TMP  A;

            DELETE FROM FEETRAN_EXT_TMP;

             --V_CHARGECODE := FUNC_GET_CHARGECODE('004');

             V_IN_MONTH_AUC :=   TO_CHAR( V_TODATE, 'MM/YYYY');

             SELECT COUNT(0) INTO V_COUNT FROM CURRENCY_RATE A WHERE A.CURRENCY = 'USD';
             IF V_COUNT > 0 THEN
                     SELECT buyrate, sellrate, MIDDRATE
                    INTO v_sellrate, v_buyrate, V_MIDDRATE
                    FROM currency_rate a
                    WHERE a.currency = 'USD';
             END IF;

             INSERT INTO AUC_DESPOSIT_FEE_HIST   SELECT * FROM AUC_DESPOSIT_FEE WHERE STATUS = '2';
             INSERT INTO AUC_REPORT_HIST   SELECT * FROM AUC_REPORT;


             PKG_CAL_AUC_INFO.PROC_CAL_FOR_AUC_REPORT(P_TXDATE=>V_TODATE, P_FOREIGNRATE=> V_MIDDRATE, P_STATUS=>2);
             PKG_CAL_AUC_INFO.PROC_CAL_FOR_AUC_DESPOSIT_FEE(P_TXTMONTH=> V_IN_MONTH_AUC, P_LASTDATE => V_TODATE, P_STATUS=>2);

            OPEN pv_refcursor FOR
                SELECT P_TXMONTH AS txdate,
                       A.afacctno,
                       api_currency AS API_currency,
                       CURRENCY AS CURRENCY,
                       NVL (
                           SUM (
                               CASE
                                   WHEN api_currency = 'USD'
                                   THEN
                                       auc_value_usd
                                   ELSE
                                       auc_value_vnd
                               END),
                           0) marketvalue,
                       NVL (
                           SUM (
                               CASE
                                   WHEN api_currency = 'USD'
                                   THEN
                                       feevalue_usd * ((100+NVL(B.VAT, 0))/100)
                                   ELSE
                                       feevalue_vnd * ((100+NVL(B.VAT, 0))/100)
                               END),
                           0) auc_value
                FROM (SELECT p_txmonth AS txdate,
                             a.afacctno,
                             a.currency,
                             marketvalue_vnd,
                             marketvalue_usd,
                             feevalue_usd,
                             feevalue_vnd,
                             auc_value_usd,
                             auc_value_vnd,
                             api.currency AS api_currency
                      FROM (SELECT a.afacctno,
                                   a.currency,
                                   SUM (a.marketvalue_vnd) marketvalue_vnd,
                                   SUM (a.marketvalue_usd) marketvalue_usd
                            FROM v_auc_report a
                            WHERE     a.txdate BETWEEN v_fromdate
                                                   AND v_todate
                                  AND a.afacctno = p_afacctno
                            GROUP BY a.afacctno, a.currency) a
                           LEFT JOIN
                           (--  SELECT  SUM(AUC_VALUE_USD) AUC_VALUE_USD,  SUM(AUC_VALUE_VND) AUC_VALUE_VND, AFACCTNO FROM AUC_DESPOSIT_FEE A
                            --  WHERE  A.BUSDATE BETWEEN V_FROMDATE AND V_TODATE   AND A.AFACCTNO = P_AFACCTNO
                            --  GROUP BY AFACCTNO

                            SELECT auc_value_usd,
                                   auc_value_vnd,
                                   feevalue_usd,
                                   feevalue_vnd,
                                   afacctno
                            FROM (SELECT SUM (auc_value_usd)
                                             auc_value_usd,
                                         SUM (auc_value_vnd)
                                             auc_value_vnd,
                                         SUM(CASE WHEN a.FEEVALUE_USD = 0 THEN ROUND(a.feevalue_vnd / v_buyrate, 2) ELSE a.feevalue_usd END) AS feevalue_usd,
                                         SUM(CASE WHEN a.FEEVALUE_VND = 0 THEN ROUND(a.feevalue_usd * v_sellrate, 2) ELSE a.feevalue_vnd END) AS feevalue_vnd,
                                         afacctno
                                  FROM auc_desposit_fee a
                                  WHERE     a.busdate BETWEEN v_fromdate
                                                          AND v_todate
                                        AND a.afacctno = p_afacctno
                                  GROUP BY afacctno)
                            UNION ALL
                            SELECT 0   AS auc_value_usd,
                                   0   AS auc_value_vnd,
                                   feevalue_usd,
                                   feevalue_vnd,
                                   afacctno
                            FROM (SELECT /*SUM(CASE WHEN A.CURRENCY = 'USD' THEN  A.AMOUNT ELSE 0 END )AUC_VALUE_USD,*/
                                         SUM (
                                             CASE
                                                 WHEN a.currency = 'USD'
                                                 THEN
                                                     a.amount
                                                 ELSE
                                                     ROUND (
                                                         a.amount / v_buyrate,
                                                         2)
                                             END) feevalue_usd,
                                         SUM (
                                             CASE
                                                 WHEN a.currency = 'VND'
                                                 THEN
                                                     a.amount
                                                 ELSE
                                                     ROUND (
                                                           a.amount
                                                         * v_sellrate,
                                                         2)
                                             END) feevalue_vnd,
                                         afacctno
                                  FROM (SELECT tranid,
                                               afacctno,
                                               bankaccount,
                                               payfeetype,
                                               chargecode,
                                               currency,
                                               amount,
                                               vat_amount,
                                               txdate
                                        FROM v_feetran_ext a
                                        WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                        /*UNION ALL
                                          SELECT tranid,
                                                 afacctno,
                                                 bankaccount,
                                                 payfeetype,
                                                 chargecode,
                                                 currency,
                                                 amount,
                                                 vat_amount,
                                                 txdate
                                          FROM v_feetran_ext_tmp a    */                    ) a
                                  WHERE     a.chargecode = 'VSSSAFECUS'
                                        AND a.afacctno = p_afacctno
                                        AND a.txdate BETWEEN v_fromdate
                                                         AND v_todate
                                  GROUP BY afacctno)) b
                               ON a.afacctno = b.afacctno
                           INNER JOIN afmast af
                               ON     a.afacctno = af.afacctno
                                  AND af.status = 2
                                  AND af.deleted = 0
                           INNER JOIN api_account_balance api
                               ON api.accountnumber =
                                  NVL (af.fee_bankaccount, af.cashaccount)) A

                               LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                            INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSSAFECUS') b
		                    ON A.afacctno = B.AFACCTNO

                GROUP BY A.afacctno, api_currency, CURRENCY;
        ELSE
            PKG_LOG.LOGMSG('PROC_01 = 0');
            OPEN pv_refcursor FOR
                SELECT ''  AS txdate,
                       ''  afacctno,
                       ''  currency,
                       0   marketvalue,
                       0   auc_value
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;


    --2. Phí giao dịch chứng khoán và sửa lỗi/ Transaction and Repair charges
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_TRADING_FEE
    PROCEDURE proc_02 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_BUYRATE   NUMBER;
        V_SELLRATE  NUMBER;
        v_count           NUMBER;
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_02');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        SELECT COUNT (0)
        INTO v_count
        FROM ( SELECT A.AFACCTNO,a.txdate,
                    a.settledate,
                   A.orderid,
                   A.odtype,
                   A.symbol,
                   a.feeamt * ((100+NVL(B.VAT, 0))/100) AS FEEAMT,
                   phisualoi,
                   PHI_SUA_LOI * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI,
                   PHI_SUA_LOI_QUY_DOI_VND * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_QUY_DOI_VND,
                   PHI_SUA_LOI_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_QUY_DOI_USD,
                   A.CCYCD ,
                   PHI_GD_CK * ((100+NVL(B.VAT, 0))/100) AS PHI_GD_CK, PHI_GD_CK_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) AS PHI_GD_CK_QUY_DOI_USD, PHI_GD_CK_QUY_DOI_VND * ((100+NVL(NVL(B.VAT, 0), 0))/100) AS PHI_GD_CK_QUY_DOI_VND,
                   PHI_SUA_LOI_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_CHUA_QUY_DOI, PHI_GD_CK_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100) AS PHI_GD_CK_CHUA_QUY_DOI FROM (
                SELECT A.AFACCTNO,a.txdate,
                    a.busdate settledate,
                   od.orderid,
                   od.odtype,
                   sec.symbol,
                   a.feeamt,
                   0   phisualoi,
                   0   PHI_SUA_LOI,
                   0   PHI_SUA_LOI_QUY_DOI_VND,
                   0   PHI_SUA_LOI_QUY_DOI_USD,
                   currencies.NAME AS CCYCD,
                   CASE
                       WHEN currencies.NAME = V_ACCOUNT_CURRENCY THEN A.FEEAMT
                       ELSE 0
                   END PHI_GD_CK,
                   CASE
                       WHEN currencies.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(A.FEEAMT / v_buyrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_USD,
                   CASE
                       WHEN currencies.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(A.FEEAMT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_VND,
                   0 PHI_SUA_LOI_CHUA_QUY_DOI, 0 PHI_GD_CK_CHUA_QUY_DOI

                FROM v_feetran a
                     INNER JOIN afmast af
                         ON     a.afacctno = af.afacctno
                            AND af.deleted = 0
                            AND af.status = 2
                     INNER JOIN v_odmast od ON a.reftranid = od.orderid
                     LEFT JOIN currencies ON a.ccycd = currencies.ccycd
                     INNER JOIN securities sec ON od.secid = sec.secid
                     LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSTRANX') b
		            ON A.afacctno = B.AFACCTNO
                WHERE     a.tltxcd = '6804'
                      AND a.deleted = 0
                      AND a.afacctno = p_afacctno
                      AND a.busdate BETWEEN v_fromdate AND v_todate
                      AND B.CHARGECODE = 'VSSTRANX'
                UNION ALL
                SELECT A.AFACCTNO,a.txdate,
                   a.txdate settledate,
                   a.tranid orderid,
                   ''  odtype,
                   ''  symbol,
                   0   feeamt,
                   a.amount phisualoi,
                   CASE
                       WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT
                       ELSE 0
                   END PHI_SUA_LOI,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / v_buyrate, 2)
                       ELSE 0
                   END PHI_SUA_LOI_QUY_DOI_USD,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_SUA_LOI_QUY_DOI_VND,
                   a.currency AS CCYCD,
                   0 PHI_GD_CK, 0 PHI_GD_CK_QUY_DOI_USD, 0 PHI_GD_CK_QUY_DOI_VND, AMOUNT AS PHI_SUA_LOI_CHUA_QUY_DOI, 0 AS PHI_GD_CK_CHUA_QUY_DOI
                FROM (SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                WHERE     a.chargecode = 'VSSREPAIR'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate
                UNION ALL
                SELECT A.AFACCTNO,a.txdate,
                   a.txdate settledate,
                   a.tranid orderid,
                   ''  odtype,
                   ''  symbol,
                   A.AMOUNT   feeamt,
                   0 phisualoi,
                   0 PHI_SUA_LOI, 0 PHI_SUA_LOI_QUY_DOI_USD, 0 PHI_SUA_LOI_QUY_DOI_VND,
                   a.currency AS CCYCD,
                   CASE
                       WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT
                       ELSE 0
                   END PHI_GD_CK,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / v_buyrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_USD,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_VND, 0 AS PHI_SUA_LOI_CHUA_QUY_DOI, AMOUNT AS PHI_GD_CK_CHUA_QUY_DOI

                FROM (SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                WHERE     a.chargecode = 'VSSTRANX'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate

                ) A LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSTRANX') b
		            ON A.afacctno = B.AFACCTNO);

        IF v_count > 0
        THEN
             pkg_log.logmsg ('V_COUNT > 0');
            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            SELECT buyrate, sellrate
            	INTO v_sellrate, v_buyrate
            	FROM currency_rate a
            	WHERE a.currency = 'USD';

            OPEN pv_refcursor FOR
                SELECT A.AFACCTNO,a.txdate,
                    a.settledate,
                   A.orderid,
                   A.odtype,
                   A.symbol,
                   a.feeamt * ((100+NVL(B.VAT, 0))/100) AS FEEAMT,
                   phisualoi,
                   PHI_SUA_LOI * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI,
                   PHI_SUA_LOI_QUY_DOI_VND * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_QUY_DOI_VND,
                   PHI_SUA_LOI_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_QUY_DOI_USD,
                   A.CCYCD ,
                   PHI_GD_CK * ((100+NVL(B.VAT, 0))/100) AS PHI_GD_CK, PHI_GD_CK_QUY_DOI_USD * ((100+NVL(B.VAT, 0))/100) AS PHI_GD_CK_QUY_DOI_USD, PHI_GD_CK_QUY_DOI_VND * ((100+NVL(NVL(B.VAT, 0), 0))/100) AS PHI_GD_CK_QUY_DOI_VND,
                   PHI_SUA_LOI_CHUA_QUY_DOI * ((100+NVL(B.VAT, 0))/100) AS PHI_SUA_LOI_CHUA_QUY_DOI FROM (
                SELECT A.AFACCTNO,a.txdate,
                    a.busdate settledate,
                   od.orderid,
                   od.odtype,
                   sec.symbol,
                   a.feeamt,
                   0   phisualoi,
                   0   PHI_SUA_LOI,
                   0   PHI_SUA_LOI_QUY_DOI_VND,
                   0   PHI_SUA_LOI_QUY_DOI_USD,
                   currencies.NAME AS CCYCD,
                   CASE
                       WHEN currencies.NAME = V_ACCOUNT_CURRENCY THEN A.FEEAMT
                       ELSE 0
                   END PHI_GD_CK,
                   CASE
                       WHEN currencies.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(A.FEEAMT / v_buyrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_USD,
                   CASE
                       WHEN currencies.NAME <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(A.FEEAMT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_VND,
                   0 PHI_SUA_LOI_CHUA_QUY_DOI

                FROM v_feetran a
                     INNER JOIN afmast af
                         ON     a.afacctno = af.afacctno
                            AND af.deleted = 0
                            AND af.status = 2
                     INNER JOIN v_odmast od ON a.reftranid = od.orderid
                     LEFT JOIN currencies ON a.ccycd = currencies.ccycd
                     INNER JOIN securities sec ON od.secid = sec.secid
                     LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSTRANX') b
		            ON A.afacctno = B.AFACCTNO
                WHERE     a.tltxcd = '6804'
                      AND a.deleted = 0
                      AND a.afacctno = p_afacctno
                      AND a.busdate BETWEEN v_fromdate AND v_todate
                      AND B.CHARGECODE = 'VSSTRANX'
                UNION ALL
                SELECT A.AFACCTNO,a.txdate,
                   a.txdate settledate,
                   a.tranid orderid,
                   ''  odtype,
                   ''  symbol,
                   0   feeamt,
                   a.amount phisualoi,
                   CASE
                       WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT
                       ELSE 0
                   END PHI_SUA_LOI,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / v_buyrate, 2)
                       ELSE 0
                   END PHI_SUA_LOI_QUY_DOI_USD,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_SUA_LOI_QUY_DOI_VND,
                   a.currency AS CCYCD,
                   0 PHI_GD_CK, 0 PHI_GD_CK_QUY_DOI_USD, 0 PHI_GD_CK_QUY_DOI_VND, AMOUNT AS PHI_SUA_LOI_CHUA_QUY_DOI
                FROM (SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                WHERE     a.chargecode = 'VSSREPAIR'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate
                UNION ALL
                SELECT A.AFACCTNO,a.txdate,
                   a.txdate settledate,
                   a.tranid orderid,
                   ''  odtype,
                   ''  symbol,
                   A.AMOUNT   feeamt,
                   0 phisualoi,
                   0 PHI_SUA_LOI, 0 PHI_SUA_LOI_QUY_DOI_USD, 0 PHI_SUA_LOI_QUY_DOI_VND,
                   a.currency AS CCYCD,
                   CASE
                       WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT
                       ELSE 0
                   END PHI_GD_CK,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND(AMOUNT / v_buyrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_USD,
                   CASE
                       WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND(AMOUNT * v_SELLrate, 2)
                       ELSE 0
                   END PHI_GD_CK_QUY_DOI_VND, 0 AS PHI_SUA_LOI_CHUA_QUY_DOI

                FROM (SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                WHERE     a.chargecode = 'VSSTRANX'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate

                ) A LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSTRANX') b
		            ON A.afacctno = B.AFACCTNO;
                     pkg_log.logmsg ('END PROC_02');
        ELSE
            OPEN pv_refcursor FOR
                SELECT v_fromdate  txdate,
                       v_todate  settledate,
                       0 ORDERID,
                       ''  odtype,
                       ''  symbol,
                       0   feeamt,
                       0   phisualoi,
                       0   PHI_SUA_LOI,
                       0   PHI_SUA_LOI_QUY_DOI_VND,
                       0   PHI_SUA_LOI_QUY_DOI_USD,
                       ''  ccycd,
                       0 PHI_GD_CK, 0 PHI_GD_CK_QUY_DOI_USD, 0 PHI_GD_CK_QUY_DOI_VND,
                       0 AS PHI_SUA_LOI_CHUA_QUY_DOI


                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;


    --3. Phí biểu quyết theo ủy quyền/ Proxy voting charges
    -- PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_BIEUQUYET_FEE
    PROCEDURE proc_03 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        v_count           NUMBER;
        V_BUYRATE         NUMBER;
        V_SELLRATE        NUMBER;
        V_ACCOUNT_CURRENCY VARCHAR2(3200);
        V_TONG_PHI_QUY_DOI number;
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_03');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        SELECT COUNT (0)
        INTO v_count
        FROM (SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext a
              WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
              UNION ALL
              SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                      ) a
        WHERE     a.chargecode = 'VSSPROXY'
              AND a.afacctno = p_afacctno
              AND a.txdate BETWEEN v_fromdate AND v_todate;

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            INTO v_sellrate, v_buyrate
            FROM currency_rate a
            WHERE a.currency = 'USD';

            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            OPEN pv_refcursor FOR
                SELECT a.txdate,
                       a.txdesc,
                       a.tranid orderid,
                       a.amount,
                       a.currency,
                       (CASE WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END) PHI,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / v_buyrate, 2) ELSE 0 END) PHI_QUY_DOI_USD,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * v_SELLrate, 2) ELSE 0 END) PHI_QUY_DOI_VND
                FROM (SELECT tranid,
                             txdesc,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT tranid,
                             txdesc,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                      left join

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSPROXY') b

                      on a.afacctno = b.afacctno

                WHERE     a.chargecode = 'VSSPROXY'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate;
        ELSE
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_03 V_COUNT = 0');
            OPEN pv_refcursor FOR
                SELECT V_FROMDATE txdate,
                       ''  txdesc,
                       0  orderid,
                       0   amount,
                       ' '  currency,
                       0 PHI, 0 PHI_QUY_DOI_USD, 0 PHI_QUY_DOI_VND
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;



    --4. Phí đăng ký mã số giao dịch chứng khoán/ STC application charge
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_TRADINGCODE
    PROCEDURE proc_04 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_BUYRATE   NUMBER;
        V_SELLRATE  NUMBER;
        v_count           NUMBER;
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_04');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        SELECT COUNT (0)
        INTO v_count
        FROM (SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext a
              WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
              UNION ALL
              SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                      ) a
        WHERE     a.chargecode = 'VSSSTC'
              AND a.afacctno = p_afacctno
              AND a.txdate BETWEEN v_fromdate AND v_todate;

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            	INTO v_sellrate, v_buyrate
            	FROM currency_rate a
            	WHERE a.currency = 'USD';

            SELECT account_currency_check(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            OPEN pv_refcursor FOR
                SELECT a.txdate,
                       a.txdesc,
                       a.tranid orderid,
                       a.amount,
                       a.currency,
                       (CASE WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END) PHI,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / v_buyrate, 2) ELSE 0 END) PHI_QUY_DOI_USD,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * v_SELLrate, 2) ELSE 0 END) PHI_QUY_DOI_VND

                FROM (SELECT txdesc,
                             tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT txdesc,
                             tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a

                      LEFT JOIN

                      (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE = 'VSSSTC') b

                      ON A.afacctno = B.AFACCTNO

                WHERE     a.chargecode = 'VSSSTC'
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate;
        ELSE
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_04 V_COUNT = 0');

            OPEN pv_refcursor FOR
                SELECT ''  afacctno,
                       ''  txdate,
                       ''  txdesc,
                       0   amount,
                       ''  currency,
                       0 PHI, 0 PHI_QUY_DOI_USD, 0 PHI_QUY_DOI_VND
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    --5. Phí dịch vụ lưu ký VSDC/ VSDC fee charges
    PROCEDURE proc_05 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        V_BUYRATE          NUMBER;
        V_SELLRATE          NUMBER;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        v_count           NUMBER;

    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_05');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        /*SELECT COUNT(0) INTO V_COUNT
          FROM V_FEETRAN_EXT A
           WHERE A.CHARGECODE  IN ('VSSVSDTRX','VSSVSDCB','VSSVSDGB','VSSVSDEQ')
             AND A.DELETED = 0  AND  A.AFACCTNO = P_AFACCTNO
             AND A.TXDATE BETWEEN  V_FROMDATE  AND V_TODATE;*/


        SELECT COUNT (0)
        INTO v_count
        FROM (SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext a
              WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
              UNION ALL
              SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                      ) a
        WHERE     a.chargecode IN ('VSSVSDTRX',
                                   'VSSVSDCB',
                                   'VSSVSDGB',
                                   'VSSVSDEQ')
              AND a.afacctno = p_afacctno
              AND a.txdate BETWEEN v_fromdate AND v_todate;

        IF v_count > 0
        THEN
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_05 V_COUNT > 0');

            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            SELECT buyrate, sellrate
            	INTO v_sellrate, v_buyrate
            	FROM currency_rate a
            	WHERE a.currency = 'USD';

            OPEN pv_refcursor FOR
                SELECT a.txdate,
                       a.currency,
                       b.paramdesc txdesc,
                       SUM (a.amount) * ((100+C.VAT)/100) amount,
                       A.chargecode/*,
                       (CASE WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END) PHI,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT / v_buyrate, 2) ELSE 0 END) PHI_QUY_DOI,
                       (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * v_SELLrate, 2) ELSE 0 END) PHI_QUY_DOI*/
                FROM (SELECT afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                     LEFT JOIN v_sysparams_feetype b
                         ON a.chargecode = b.paramvalue

                     LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE IN( 'VSSVSDTRX',
                                           'VSSVSDCB',
                                           'VSSVSDGB',
                                           'VSSVSDEQ')) C
		                ON A.afacctno = C.AFACCTNO
                WHERE     a.chargecode IN ('VSSVSDTRX',
                                           'VSSVSDCB',
                                           'VSSVSDGB',
                                           'VSSVSDEQ')
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate
                GROUP BY a.txdate,
                         a.currency,
                         b.paramdesc,
                         A.chargecode;
        ELSE
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_05 V_COUNT = 0');

            OPEN pv_refcursor FOR
                SELECT ''  afacctno,
                       ''  txdate,
                       ''  txdesc,
                       0   amount,
                       ''  currency
                       --0 PHI, 0 PHI_QUY_DOI
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    --6. Phí khác
    --PROCEDURE PROC_FEE_GET_DATA_BY_TYPE_OTHER
    PROCEDURE proc_06 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        V_BUYRATE           NUMBER;
        V_SELLRATE          NUMBER;
        V_ACCOUNT_CURRENCY  VARCHAR2(20);
        v_count           NUMBER;
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_06');

        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);


        SELECT COUNT (0)
        INTO v_count
        FROM (SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext a
              WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
              UNION ALL
              SELECT afacctno,
                     bankaccount,
                     payfeetype,
                     chargecode,
                     currency,
                     amount,
                     vat_amount,
                     txdate
              FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                      ) a
        WHERE     a.chargecode NOT IN ('VSSSAFECUS',
                                       'VSSTRANX',
                                       'VSSREPAIR',
                                       'VSSPROXY',
                                       'VSSSTC',
                                       'VSSVSDTRX',
                                       'VSSVSDCB',
                                       'VSSVSDGB',
                                       'VSSVSDEQ')
              AND a.afacctno = p_afacctno
              AND a.txdate BETWEEN v_fromdate AND v_todate;


        IF v_count > 0
        THEN
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_06 V_COUNT > 0');

            SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            SELECT buyrate, sellrate
            	INTO v_sellrate, v_buyrate
            	FROM currency_rate a
            	WHERE a.currency = 'USD';

            OPEN pv_refcursor FOR
                SELECT a.txdate,
                       a.txdesc,
                       a.tranid orderid,
                       a.amount,
                       a.currency,
                       (CASE WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END) PHI,
                        (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / v_buyrate, 2) ELSE 0 END) PHI_QUY_DOI_USD,
                        (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * v_SELLrate, 2) ELSE 0 END) PHI_QUY_DOI_VND
                FROM (SELECT txdesc,
                             tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext a
                      WHERE status = 'A' AND a.deleted = 0 --AND A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                      UNION ALL
                      SELECT txdesc,
                             tranid,
                             afacctno,
                             bankaccount,
                             payfeetype,
                             chargecode,
                             currency,
                             amount,
                             vat_amount,
                             txdate
                      FROM v_feetran_ext_tmp a --WHERE A.TXDATE BETWEEN V_FROMDATE AND V_TODATE
                                              ) a
                      LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE  NOT IN ('VSSSAFECUS',
                                               'VSSTRANX',
                                               'VSSREPAIR',
                                               'VSSPROXY',
                                               'VSSSTC',
                                               'VSSVSDTRX',
                                               'VSSVSDCB',
                                               'VSSVSDGB',
                                               'VSSVSDEQ')) b
		            ON A.afacctno = B.AFACCTNO
                WHERE     a.chargecode NOT IN ('VSSSAFECUS',
                                               'VSSTRANX',
                                               'VSSREPAIR',
                                               'VSSPROXY',
                                               'VSSSTC',
                                               'VSSVSDTRX',
                                               'VSSVSDCB',
                                               'VSSVSDGB',
                                               'VSSVSDEQ')
                      AND a.afacctno = p_afacctno
                      AND a.txdate BETWEEN v_fromdate AND v_todate;
        ELSE
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_06 V_COUNT = 0');

            OPEN pv_refcursor FOR
                SELECT ''  afacctno,
                       ''  txdate,
                       ''  txdesc,
                       0   amount,
                       ''  currency,
                       0 PHI, 0 PHI_QUY_DOI_VND, 0 PHI_QUY_DOI_USD
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;


    -- NO PHI
    --PROCEDURE PROC_FEE_GET_DATA_NO_PHI
    PROCEDURE proc_07 (pv_refcursor   IN OUT pkg_report.ref_cursor,
                       opt            IN     VARCHAR2,
                       brid           IN     VARCHAR2,
                       p_afacctno     IN     VARCHAR2,
                       p_txmonth      IN     VARCHAR2)
    IS
        v_orver_due_fee   NUMBER;
        v_fromdate        DATE;
        v_todate          DATE;
        v_busdate         DATE := f_busdate;
        V_ACCOUNT_CURRENCY VARCHAR2(20);
        V_SELLRATE  NUMBER;
        V_BUYRATE   NUMBER;
        v_count           NUMBER;
    BEGIN
        pkg_log.logmsg ('PKG_FE009_TEMP: PROC_07');
        v_fromdate := TO_DATE ('01/' || p_txmonth, 'DD/MM/YYYY');
        v_todate := LAST_DAY (v_fromdate);

        SELECT COUNT (0)
        INTO v_count
        FROM feetran_payment a
        WHERE     a.status = 'L'
              AND a.deleted = 0
              AND a.chargecode NOT IN ('VSSSAFECUS',
                                       'VSSTRANX',
                                       'VSSREPAIR',
                                       'VSSPROXY',
                                       'VSSSTC',
                                       'VSSVSDTRX',
                                       'VSSVSDCB',
                                       'VSSVSDGB',
                                       'VSSVSDEQ')
              AND a.deleted = 0
              AND a.afacctno = p_afacctno
              AND a.status = 'L'
              AND a.txdate BETWEEN v_fromdate AND v_todate;

        IF v_count > 0
        THEN
            SELECT buyrate, sellrate
            	INTO v_sellrate, v_buyrate
            	FROM currency_rate a
            	WHERE a.currency = 'USD';

                SELECT ACCOUNT_CURRENCY_CHECK(P_AFACCTNO) INTO V_ACCOUNT_CURRENCY FROM DUAL;

            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_07 V_COUNT > 0');

            OPEN pv_refcursor FOR
                SELECT A.afacctno,
                       txdate,
                       txdesc,
                       amount,
                       currency,
                       (CASE WHEN A.currency = V_ACCOUNT_CURRENCY THEN AMOUNT ELSE 0 END) PHI,
                    (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'USD' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) / v_buyrate, 2) ELSE 0 END) PHI_QUY_DOI_USD,
                    (CASE WHEN A.currency <> V_ACCOUNT_CURRENCY AND V_ACCOUNT_CURRENCY = 'VND' THEN ROUND (AMOUNT * ((100+NVL(B.VAT, 0))/100) * v_SELLrate, 2) ELSE 0 END) PHI_QUY_DOI_VND
                FROM feetran_payment a
                LEFT JOIN (SELECT AFMAST.AFACCTNO, A.* FROM V_VAT_BY_CHARGECODE A
                      INNER JOIN AFMAST ON A.ICCFID = AFMAST.ICCFID WHERE A.CHARGECODE NOT IN ('VSSSAFECUS',
                                               'VSSTRANX',
                                               'VSSREPAIR',
                                               'VSSPROXY',
                                               'VSSSTC',
                                               'VSSVSDTRX',
                                               'VSSVSDCB',
                                               'VSSVSDGB',
                                               'VSSVSDEQ')) b
		                ON A.afacctno = B.AFACCTNO
                WHERE     a.status = 'L'
                      AND a.deleted = 0
                      AND a.chargecode NOT IN ('VSSSAFECUS',
                                               'VSSTRANX',
                                               'VSSREPAIR',
                                               'VSSPROXY',
                                               'VSSSTC',
                                               'VSSVSDTRX',
                                               'VSSVSDCB',
                                               'VSSVSDGB',
                                               'VSSVSDEQ')
                      AND a.deleted = 0
                      AND a.afacctno = p_afacctno
                      AND a.status = 'L'
                      AND a.txdate BETWEEN v_fromdate AND v_todate;
        ELSE
            pkg_log.logmsg ('PKG_FE009_TEMP: PROC_07 V_COUNT = 0');

            OPEN pv_refcursor FOR
                SELECT ''  afacctno,
                       ''  txdate,
                       ''  txdesc,
                       0   amount,
                       ''  currency,
                       0 PHI, 0 PHI_QUY_DOI_USD, 0 PHI_QUY_DOI_VND
                FROM DUAL;
        END IF;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;

    PROCEDURE proc_header (pv_refcursor   IN OUT pkg_report.ref_cursor,
                           opt            IN     VARCHAR2,
                           brid           IN     VARCHAR2,
                           p_afacctno     IN     VARCHAR2,
                           p_txmonth      IN     VARCHAR2)
    IS
        v_afname          VARCHAR2 (32000);
        v_address         VARCHAR2 (32000);
        v_txmonth_month   VARCHAR2 (100);
        v_txmonth_year    VARCHAR2 (100);
    BEGIN
        pkg_log.logmsg ('p_txmonth ' || p_txmonth);

        SELECT SUBSTR (p_txmonth, 1, 2) INTO v_txmonth_month FROM DUAL;

        SELECT SUBSTR (p_txmonth, 4, 4) INTO v_txmonth_year FROM DUAL;

        SELECT a.afname, c.address
        INTO v_afname, v_address
        FROM afmast a JOIN cfmast c ON a.cifno = c.cifno
        WHERE afacctno = p_afacctno;

        OPEN pv_refcursor FOR
            SELECT v_afname AS v_afname,
                   v_address AS v_address,
                   v_txmonth_month AS v_txmonth_month,
                   v_txmonth_year AS v_txmonth_year
            FROM DUAL;
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;


    PROCEDURE proc_footer (pv_refcursor   IN OUT pkg_report.ref_cursor,
                           opt            IN     VARCHAR2,
                           brid           IN     VARCHAR2,
                           p_afacctno     IN     VARCHAR2,
                           p_txmonth      IN     VARCHAR2)
    IS
        v_txdate          DATE;
        v_day             VARCHAR2 (32000);
        v_month           VARCHAR2 (32000);
        v_year            VARCHAR2 (32000);
        v_txmonth_month   VARCHAR2 (100);
        v_txmonth_year    VARCHAR2 (100);
    BEGIN
        PKG_LOG.LOGMSG('FOOTER P_TXMONTH: ' || p_txmonth);
        SELECT MAX (txdate)
        INTO v_txdate
        FROM (SELECT *
              FROM feetran_payment
              WHERE afacctno = p_afacctno
              UNION ALL
              SELECT * FROM feetran_payment_hist)
        WHERE     afacctno = p_afacctno
              AND TO_CHAR (txdate, 'MM') = SUBSTR (p_txmonth, 1, 2)
              AND TO_CHAR (txdate, 'YYYY') = SUBSTR (p_txmonth, 3, 4);

        SELECT SUBSTR (p_txmonth, 1, 2) INTO v_txmonth_month FROM DUAL;

        SELECT SUBSTR (p_txmonth, 4, 4) INTO v_txmonth_year FROM DUAL;

        pkg_log.logmsg ('V_TXDATE: ' || v_txdate);

        SELECT SUBSTR (TO_CHAR (v_txdate, 'DD-MM-YYYY'), 4, 2)
        INTO v_month
        FROM DUAL;

        SELECT SUBSTR (TO_CHAR (v_txdate, 'DD-MM-YYYY'), 1, 2)
        INTO v_day
        FROM DUAL;

        SELECT SUBSTR (TO_CHAR (v_txdate, 'DD-MM-YYYY'), 7, 4)
        INTO v_year
        FROM DUAL;

        /*
            SELECT TO_CHAR(V_TXDATE, 'MMM') INTO V_MONTH FROM dual;

            SELECT TO_CHAR(V_TXDATE, 'YYYY') INTO V_YEAR FROM dual;

            SELECT TO_CHAR(V_TXDATE, 'DD') INTO V_DAY FROM dual;
        */
        OPEN pv_refcursor FOR
            SELECT v_day AS v_day,
                   v_month AS v_month,
                   v_year AS v_year,
                   v_txmonth_month AS v_txmonth_month,
                   v_txmonth_year AS v_txmonth_year
            FROM DUAL;

        pkg_log.logmsg (
               v_day
            || '/'
            || v_month
            || '/'
            || v_year
            || ' V_TXMONTH_MONTH/V_TXMONTH_YEAR '
            || v_txmonth_month
            || '/'
            || v_txmonth_year);
    EXCEPTION
        WHEN OTHERS
        THEN
            pkg_log.logmsg (
                   ' TRACE:'
                || SUBSTR (DBMS_UTILITY.format_error_backtrace, 0, 500)
                || ' CODE:'
                || SQLCODE
                || ' SQLERRM:'
                || SUBSTR (SQLERRM, 1, 500));
    END;
END;
/
