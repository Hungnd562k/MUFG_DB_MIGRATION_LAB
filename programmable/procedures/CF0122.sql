CREATE OR REPLACE PROCEDURE CF0122 (
   PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   I_DATE IN VARCHAR2,
   CIFNO IN VARCHAR2,
   AFACCTNO IN VARCHAR2,
   SECTYPE IN VARCHAR2,
   SYMBOL IN VARCHAR2,
   TRADECODE IN VARCHAR2
) IS
   V_STROPTION VARCHAR2 (50); -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID   VARCHAR2 (40);
   V_CIFNO     VARCHAR2(10);
   V_AFACCTNO  VARCHAR2(10);
   V_SECTYPE   VARCHAR2(10);
   V_TRADECODE VARCHAR2(10);
    V_SYMBOL VARCHAR2(10);
BEGIN
   V_STROPTION := OPT;
   IF (V_STROPTION <> 'A') OR (BRID <> 'ALL') THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF (AFACCTNO <> 'ALL') THEN
      V_AFACCTNO := AFACCTNO;
   ELSE
      V_AFACCTNO := '%%';
   END IF;

   IF (SECTYPE <> 'ALL') THEN
      V_SECTYPE := SECTYPE;
   ELSE
      V_SECTYPE := '%%';
   END IF;

   IF (SYMBOL <> 'ALL') THEN
      V_SYMBOL := SYMBOL;
   ELSE
      V_SYMBOL := '%%';
   END IF;

   V_CIFNO := CIFNO;
   V_TRADECODE := TRADECODE;
   pkg_log.logmsg('CF0122 TRACE: V_STROPTION: ' || V_STROPTION || ', V_STRBRID: ' || V_STRBRID || ', V_CIFNO' || V_CIFNO || ', AFACCTNO: ' || AFACCTNO || ', SECTYPE: ' || SECTYPE || ', TRADECODE: ' || TRADECODE);
   OPEN PV_REFCURSOR FOR
      SELECT
         *
      FROM
         (
            SELECT
               AF.AFACCTNO            AFACCTNO,
               AF.AFNAME              AFNAME,
               CI.BANKACCOUNT         BANKACCOUNT,
               NVL(CI.ODRBLOCKAMT, 0) TRADEAMT,
               CF.FULLNAME,
               CF.DORF,
               I_DATE                 I_DATE,
               V_CIFNO                CIFNO,
               CR.NAME                CRRNAME,
               ( SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE') HISTDATE,
               FR.FIRMNAME
            FROM
               AFMAST      AF,
               CIMAST      CI,
               CFMAST      CF,
               CURRENCIES  CR,
               AF_FIRMS    AFM,
               FIRMS       FR
            WHERE
               AF.AFACCTID = CI.AFACCTID
               AND AF.CIFNO = CF.CIFNO
               AND AF.AFLEVEL = 1
               AND CI.CCYCD = '00'
               AND CI.CCYCD = CR.CCYCD
               AND AFM.AFACCTID = AF.AFACCTID
               AND FR.FIRMID = AFM.FIRMID
               AND CF.BRID LIKE V_STRBRID
               AND CF.CIFNO LIKE V_CIFNO
               AND AF.AFACCTNO LIKE V_AFACCTNO
               AND FR.TRADECODE LIKE V_TRADECODE
            UNION
            ALL
            SELECT
               AF.AFACCTNO            AFACCTNO,
               AF.AFNAME              AFNAME,
               CI.BANKACCOUNT         BANKACCOUNT,
               NVL(CI.ODRBLOCKAMT, 0) TRADEAMT,
               CF.FULLNAME,
               CF.DORF,
               I_DATE                 I_DATE,
               V_CIFNO                CIFNO,
               CR.NAME                CRRNAME,
               CI.HISTDATE            HISTDATE,
               FR.FIRMNAME
            FROM
               AFMAST      AF,
               CIMAST_HIST CI,
               CFMAST      CF,
               CURRENCIES  CR,
               AF_FIRMS    AFM,
               FIRMS       FR
            WHERE
               AF.AFACCTID = CI.AFACCTID
               AND AF.CIFNO = CF.CIFNO
               AND AF.AFLEVEL = 1
               AND CI.CCYCD = '00'
               AND CI.CCYCD = CR.CCYCD
               AND AFM.AFACCTID = AF.AFACCTID
               AND FR.FIRMID = AFM.FIRMID
               AND CF.BRID LIKE V_STRBRID
               AND CF.CIFNO LIKE V_CIFNO
               AND AF.AFACCTNO LIKE V_AFACCTNO
               AND FR.TRADECODE LIKE V_TRADECODE
         )D
      WHERE
         D.HISTDATE = TO_DATE(I_DATE, 'DD/MM/YYYY')
      ORDER BY
         AFACCTNO;
EXCEPTION
   WHEN OTHERS THEN
      RAISE;
END;
/
