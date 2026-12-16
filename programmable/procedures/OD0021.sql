CREATE OR REPLACE PROCEDURE od0021 (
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
            SELECT T_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(AMOUNT, 0) ELSE 0 END AS CHO_THANH_TOAN,
            CASE WHEN S.settletype = 'RM' THEN AMOUNT ELSE 0 END AS CHO_NHAN_TIEN_MUA
            FROM STSCHD S
            INNER JOIN ODMAST O ON S.orgorderid = O.orderid
            INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
            where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT544_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY');
    ELSE
        OPEN PV_REFCURSOR FOR
            SELECT V_DATE AS T_DATE, S.afacctno, A.AFNAME, 0 AS SO_DU_VCB, CASE WHEN S.settletype = 'SM' THEN NVL(AMOUNT, 0) ELSE 0 END AS CHO_THANH_TOAN,
            CASE WHEN S.settletype = 'RM' THEN AMOUNT ELSE 0 END AS CHO_NHAN_TIEN_MUA
            FROM STSCHD S
            INNER JOIN ODMAST O ON S.orgorderid = O.orderid
            INNER JOIN AFMAST A ON S.afacctno = A.AFACCTNO
            where o.ordercmd not in (
                SELECT S.FLD11 FROM  STPLOGIN S
                WHERE  S.MTCODE = 'MT544_TPRL'
                ) AND S.txdate = TO_DATE(T_DATE, 'DD/MM/YYYY') and SUBSTR(s.afacctno, 1, 4) <>  PKG_COMMON.C_AF_FIX_TD;
    END IF;






EXCEPTION
   WHEN OTHERS
   THEN
   RAISE;
      RETURN;
END;
/
