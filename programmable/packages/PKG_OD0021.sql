CREATE OR REPLACE PACKAGE pkg_OD0021
  IS
  c_round_number NUMBER := 2;

  PROCEDURE OD0021
 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
 );

 PROCEDURE PROC_TXDATE_1
 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
 );

 PROCEDURE PROC_TXDATE_2
 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
 );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_OD0021
/* Formatted on 3/17/2023 3:27:07 PM (QP5 v5.336) */
IS
    --PROCEDURE PROC_FEE_GET_DATA_TOTAL
    --P_AFACCTNO  so tai khoan luu ky
    --P_TXMONTH: 10/2024

    --tra ra 1 cot TEMP_NAME TRA RA MAU BAO CAO LA LOAI NAO(USD-USD, VND-VND, USD-VND)
   PROCEDURE od0021 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
   )
    IS
            V_STROPTION    VARCHAR2 (10);
                     -- A: ALL; B: BRANCH; S: SUB-BRANCH
            V_STRBRID      VARCHAR2 (10 char);
            V_BUSDATE DATE := F_BUSDATE;

            V_DATE VARCHAR2(10);

    BEGIN
    PKG_LOG.LOGMSG('OD0021: T_DATE ' || T_DATE);

    --SELECT TO_CHAR(TO_DATE(SUBSTR(T_DATE, 1, 2) || '/' || SUBSTR(T_DATE, 3, 2) || '/' || SUBSTR(T_DATE, 5), 'DD/MM/YYYY'), 'DD/MM/YYYY') INTO V_DATE FROM DUAL;

    IF P_TUDOANH = 'Y' THEN
        OPEN PV_REFCURSOR FOR
            select t_date, afacctno, afname, sum(SO_DU_VCB) AS SO_DU_VCB, SUM(CHO_THANH_TOAN) AS CHO_THANH_TOAN, SUM(CHO_NHAN_TIEN_MUA) AS CHO_NHAN_TIEN_MUA FROM (

                /*SELECT T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(AMOUNT, 0) ELSE 0 END AS CHO_THANH_TOAN,
                CASE WHEN S.settletype = 'RM' THEN AMOUNT ELSE 0 END AS CHO_NHAN_TIEN_MUA
                FROM STSCHD S
                LEFT JOIN ODMAST O ON S.orgorderid = O.orderid
                LEFT JOIN AFMAST A ON S.afacctno = A.AFACCTNO
                where o.orderno not in (
                SELECT o.orderno FROM ODMAST O
                JOIN STPLOGIN S
                ON O.orderno = S.FLD13 AND S.MTCODE = 'MT544'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') AND a.individual_bond_trading='Y'*/

                SELECT 1 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'RS' THEN NVL(S.AMOUNT, 0) + NVL(S.TFEE, 0) ELSE 0 END AS CHO_THANH_TOAN,
                0 AS CHO_NHAN_TIEN_MUA
                FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'RS' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
                where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN   S WHERE  S.MTCODE = 'MT544_TPRL')
                 AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) = PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0

                UNION ALL

                    -- CHO NHAN TIEN MUA
                SELECT /*A.*, O.*, S.*,*/0 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, 0 AS CHO_THANH_TOAN,
                CASE WHEN S.settletype = 'SS' THEN NVL(S.AMOUNT,0) - NVL(S.TFEE, 0) - NVL(S.TAX, 0) ELSE 0 END AS CHO_NHAN_TIEN_MUA
                FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'SS' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
               where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT546_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) =PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0


            ) GROUP BY T_DATE, AFACCTNO, AFNAME

            UNION ALL
            select t_date, afacctno, afname, sum(SO_DU_VCB) AS SO_DU_VCB, SUM(CHO_THANH_TOAN) AS CHO_THANH_TOAN, SUM(CHO_NHAN_TIEN_MUA) AS CHO_NHAN_TIEN_MUA FROM (
                SELECT 1 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(S.AMOUNT, 0) + NVL(S.TFEE, 0) ELSE 0 END AS CHO_THANH_TOAN,
                0 AS CHO_NHAN_TIEN_MUA
               FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'SM' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
                where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN   S WHERE  S.MTCODE = 'MT544_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) <> PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0

                UNION ALL
                    -- CHO NHAN TIEN MUA
                SELECT /*A.*, O.*, S.*,*/0 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, 0 AS CHO_THANH_TOAN,
                CASE WHEN S.settletype = 'RM' THEN NVL(S.AMOUNT,0) - NVL(S.TFEE, 0) - NVL(S.TAX, 0) ELSE 0 END AS CHO_NHAN_TIEN_MUA
                FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'RM' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
               where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT546_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) <> PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0
            ) GROUP BY T_DATE, AFACCTNO, AFNAME;
    ELSE
        OPEN PV_REFCURSOR FOR
            select t_date, afacctno, afname, sum(SO_DU_VCB) AS SO_DU_VCB, SUM(CHO_THANH_TOAN) AS CHO_THANH_TOAN, SUM(CHO_NHAN_TIEN_MUA) AS CHO_NHAN_TIEN_MUA FROM (
                SELECT 1 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(S.AMOUNT, 0) + NVL(S.TFEE, 0) ELSE 0 END AS CHO_THANH_TOAN,
                0 AS CHO_NHAN_TIEN_MUA
               FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'SM' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
                where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN   S WHERE  S.MTCODE = 'MT544_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) <> PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0

                UNION ALL
                    -- CHO NHAN TIEN MUA
                SELECT /*A.*, O.*, S.*,*/0 AS CHO_THANH_TOAN_1, T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, 0 AS CHO_THANH_TOAN,
                CASE WHEN S.settletype = 'RM' THEN NVL(S.AMOUNT,0) - NVL(S.TFEE, 0) - NVL(S.TAX, 0) ELSE 0 END AS CHO_NHAN_TIEN_MUA
                FROM
                (
                    select f_busdate as histdate,s.* from stschd s WHERE S.SETTLETYPE = 'RM' AND S.STATUS in ('N', 'P')

                ) s
                INNER JOIN ODMAST O ON S.orgorderid = O.orderid
                INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
               where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT546_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) <> PKG_COMMON.C_AF_FIX_TD AND a.individual_bond_trading='Y' AND A.DELETED = 0 AND O.DELETED = 0 AND S.DELETED = 0
            ) GROUP BY T_DATE, AFACCTNO, AFNAME;

            --and SUBSTR(s.afacctno, 1, 4) <> PKG_COMMON.C_AF_FIX_TD
    END IF;


EXCEPTION
   WHEN OTHERS
   THEN
   RAISE;
      RETURN;
END;

PROCEDURE PROC_TXDATE_1 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
   )
    IS
            V_STROPTION    VARCHAR2 (10);
                     -- A: ALL; B: BRANCH; S: SUB-BRANCH
            V_STRBRID      VARCHAR2 (10 char);
            V_BUSDATE DATE := F_BUSDATE;

            V_DATE VARCHAR2(10);

    BEGIN
    PKG_LOG.LOGMSG('OD0021: T_DATE ' || T_DATE);

    --SELECT TO_CHAR(TO_DATE(SUBSTR(T_DATE, 1, 2) || '/' || SUBSTR(T_DATE, 3, 2) || '/' || SUBSTR(T_DATE, 5), 'DD/MM/YYYY'), 'DD/MM/YYYY') INTO V_DATE FROM DUAL;

        OPEN PV_REFCURSOR FOR
            SELECT T_DATE AS T_DATE FROM DUAL;

        EXCEPTION
           WHEN OTHERS
           THEN
           RAISE;
              RETURN;
        END;

        PROCEDURE PROC_TXDATE_2 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    T_DATE IN VARCHAR2,
    P_TUDOANH IN VARCHAR2
   )
    IS
            V_STROPTION    VARCHAR2 (10);
                     -- A: ALL; B: BRANCH; S: SUB-BRANCH
            V_STRBRID      VARCHAR2 (10 char);
            V_BUSDATE DATE := F_BUSDATE;

            V_DATE VARCHAR2(10);

    BEGIN
    PKG_LOG.LOGMSG('OD0021: T_DATE ' || T_DATE);

    --SELECT TO_CHAR(TO_DATE(SUBSTR(T_DATE, 1, 2) || '/' || SUBSTR(T_DATE, 3, 2) || '/' || SUBSTR(T_DATE, 5), 'DD/MM/YYYY'), 'DD/MM/YYYY') INTO V_DATE FROM DUAL;

        OPEN PV_REFCURSOR FOR
            SELECT T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(AMOUNT, 0) ELSE 0 END AS CHO_THANH_TOAN,
            CASE WHEN S.settletype = 'RM' THEN AMOUNT ELSE 0 END AS CHO_NHAN_TIEN_MUA
            FROM STSCHD S
            INNER  JOIN ODMAST O ON S.orgorderid = O.orderid
            INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
            where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT544_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') AND S.SETTLETYPE = 'RM' AND S.STATUS in ('N', 'P');

        EXCEPTION
           WHEN OTHERS
           THEN
           RAISE;
              RETURN;
        END;

END;
/
