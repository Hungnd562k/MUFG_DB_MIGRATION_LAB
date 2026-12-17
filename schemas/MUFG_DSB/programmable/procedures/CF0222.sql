CREATE OR REPLACE PROCEDURE CF0222 (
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
   V_COUNT     NUMBER:=0;
   V_SYMBOL VARCHAR2(50);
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
   pkg_log.logmsg('CF0222 TRACE: V_STROPTION: ' || V_STROPTION || ', V_STRBRID: ' || V_STRBRID || ', V_CIFNO' || V_CIFNO || ', AFACCTNO: ' || AFACCTNO || ', SECTYPE: ' || SECTYPE || ', TRADECODE: ' || TRADECODE || ', V_SYMBOL: ' || V_SYMBOL);
   BEGIN
      SELECT
         SUM(1) INTO V_COUNT
      FROM
         (
            SELECT
               AF.AFNAME    AFNAME,
               AF.AFACCTNO  AFACCTNO,
               SEC.SYMBOL   SYMBOL,
               SE.TRADEQTTY TRADEQTTY,
               I_DATE
            FROM
               AFMAST      AF,
               SEMAST      SE,
               SECURITIES  SEC,
               CFMAST      CF,
               AF_FIRMS    AFM,
               FIRMS       FR,
               (
                  SELECT
                     PARAMVALUE
                  FROM
                     SYSPARAMS
                  WHERE
                     PARAMGRP = 'SYSTEM'
                     AND PARAMNAME = 'BUSDATE'
               )           P
            WHERE
               AF.AFACCTID = SE.AFACCTID
               AND SE.SECID = SEC.SECID
               AND SE.TRADEQTTY <> 0
               AND AF.AFLEVEL = 1
               AND AF.CIFNO = CF.CIFNO
               AND AFM.AFACCTID = AF.AFACCTID
               AND FR.FIRMID = AFM.FIRMID
               AND CF.CIFNO LIKE V_CIFNO
               AND AF.AFACCTNO LIKE V_AFACCTNO
               AND SEC.TYPE LIKE V_SECTYPE
               AND SEC.TYPE <> '003'
               AND P.PARAMVALUE = I_DATE
               AND FR.TRADECODE LIKE V_TRADECODE
               AND sec.symbol LIKE V_SYMBOL
            UNION
            ALL
            SELECT
               AF.AFNAME    AFNAME,
               AF.AFACCTNO  AFACCTNO,
               SEC.SYMBOL   SYMBOL,
               SE.TRADEQTTY TRADEQTTY,
               I_DATE
            FROM
               AFMAST      AF,
               SEMAST_HIST SE,
               SECURITIES  SEC,
               CFMAST      CF,
               AF_FIRMS    AFM,
               FIRMS       FR
            WHERE
               AF.AFACCTID = SE.AFACCTID
               AND SE.SECID = SEC.SECID
               AND SE.TRADEQTTY <> 0
               AND AF.AFLEVEL = 1
               AND AF.CIFNO = CF.CIFNO
               AND AFM.AFACCTID = AF.AFACCTID
               AND FR.FIRMID = AFM.FIRMID
               AND CF.CIFNO LIKE V_CIFNO
               AND SEC.TYPE LIKE V_SECTYPE
               AND SEC.TYPE <> '003'
               AND AF.AFACCTNO LIKE V_AFACCTNO
               AND SE.HISTDATE = TO_DATE(I_DATE, 'DD/MM/YYYY')
               AND FR.TRADECODE LIKE V_TRADECODE
               AND sec.symbol LIKE V_SYMBOL
            ORDER BY
               SYMBOL,
               AFACCTNO
         )           ;
   EXCEPTION
      WHEN OTHERS THEN
         V_COUNT:=0;
   END;

   IF NVL(V_COUNT, 0) > 0 THEN
      OPEN PV_REFCURSOR FOR
         SELECT
            *
         FROM
            (
               SELECT
                  AF.AFNAME    AFNAME,
                  AF.AFACCTNO  AFACCTNO,
                  SEC.SYMBOL   SYMBOL,
                  SE.TRADEQTTY TRADEQTTY,
                  I_DATE
               FROM
                  AFMAST      AF,
                  SEMAST      SE,
                  SECURITIES  SEC,
                  CFMAST      CF,
                  AF_FIRMS    AFM,
                  FIRMS       FR,
                  (
                     SELECT
                        PARAMVALUE
                     FROM
                        SYSPARAMS
                     WHERE
                        PARAMGRP = 'SYSTEM'
                        AND PARAMNAME = 'BUSDATE'
                  )           P
               WHERE
                  AF.AFACCTID = SE.AFACCTID
                  AND SE.SECID = SEC.SECID
                  AND SE.TRADEQTTY <> 0
                  AND AF.AFLEVEL = 1
                  AND AF.CIFNO = CF.CIFNO
                  AND AFM.AFACCTID = AF.AFACCTID
                  AND FR.FIRMID = AFM.FIRMID
                  AND CF.CIFNO LIKE V_CIFNO
                  AND AF.AFACCTNO LIKE V_AFACCTNO
                  AND SEC.TYPE LIKE V_SECTYPE
                  AND SEC.TYPE <> '003'
                  AND P.PARAMVALUE = I_DATE
                  AND FR.TRADECODE LIKE V_TRADECODE
                  AND sec.symbol LIKE V_SYMBOL
               UNION
               ALL
               SELECT
                  AF.AFNAME    AFNAME,
                  AF.AFACCTNO  AFACCTNO,
                  SEC.SYMBOL   SYMBOL,
                  SE.TRADEQTTY TRADEQTTY,
                  I_DATE
               FROM
                  AFMAST      AF,
                  SEMAST_HIST SE,
                  SECURITIES  SEC,
                  CFMAST      CF,
                  AF_FIRMS    AFM,
                  FIRMS       FR
               WHERE
                  AF.AFACCTID = SE.AFACCTID
                  AND SE.SECID = SEC.SECID
                  AND SE.TRADEQTTY <> 0
                  AND AF.AFLEVEL = 1
                  AND AF.CIFNO = CF.CIFNO
                  AND AFM.AFACCTID = AF.AFACCTID
                  AND FR.FIRMID = AFM.FIRMID
                  AND CF.CIFNO LIKE V_CIFNO
                  AND SEC.TYPE LIKE V_SECTYPE
                  AND SEC.TYPE <> '003'
                  AND AF.AFACCTNO LIKE V_AFACCTNO
                  AND SE.HISTDATE = TO_DATE(I_DATE, 'DD/MM/YYYY')
                  AND FR.TRADECODE LIKE V_TRADECODE
                  AND sec.symbol LIKE V_SYMBOL
               ORDER BY
                  SYMBOL,
                  AFACCTNO
            )
         ORDER BY
            SYMBOL,
            AFACCTNO           ;
   ELSE
      OPEN PV_REFCURSOR FOR
         SELECT
            ''     AFACCTNO,
            '' SYMBOL,
            0 TRADEQTTY,
            I_DATE
         FROM
            DUAL;
   END IF;
EXCEPTION
   WHEN OTHERS THEN
      RAISE;
END;
/
