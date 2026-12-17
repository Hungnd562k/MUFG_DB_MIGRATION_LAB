CREATE OR REPLACE PROCEDURE                             se0013 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   SYMBOL         IN       VARCHAR2,
   F_DATE         IN       VARCHAR2,
   T_DATE         IN       VARCHAR2
)
IS

-- ---------   ------  -------------------------------------------
   V_STROPTION     VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);                 -- USED WHEN V_NUMOPTION > 0
   V_STRSYMBOL     VARCHAR2 (20);

BEGIN
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;
IF (SYMBOL<>'ALL')
THEN
    V_STRSYMBOL :=SYMBOL;
ELSE
   V_STRSYMBOL:='%%';
END IF;

   OPEN PV_REFCURSOR
       FOR
            SELECT   T.TLTXCD, T.STATUS, S.SYMBOL, S.NAME, S.PARVALUE, BP.BRNAME,T.QUANTITY QTTY
            FROM  SECURITIES S, SETRAN T, BRGRP BP
            WHERE
                BP.BRID=T.BRID
                AND T.SECID=S.SECID
                --AND F.FIRMID=AF.FIRMID
                AND T.TLTXCD = '2211'
                AND T.STATUS = '2'
                AND T.BRID LIKE V_STRBRID
                AND S.SYMBOL LIKE V_STRSYMBOL
                AND T.TXDATE <= TO_DATE (F_DATE, 'DD/MM/YYYY')
                AND T.TXDATE >= TO_DATE (T_DATE, 'DD/MM/YYYY')
            UNION ALL
                SELECT   T.TLTXCD, T.STATUS, S.SYMBOL, S.NAME, S.PARVALUE, BP.BRNAME,T.QUANTITY QTTY
            FROM  SECURITIES S, SETRANA T, BRGRP BP
            WHERE
                BP.BRID=T.BRID
                AND T.SECID=S.SECID
                --AND F.FIRMID=AF.FIRMID
                AND T.TLTXCD = '2211'
                AND T.STATUS = '2'
                AND T.BRID LIKE V_STRBRID
                AND S.SYMBOL LIKE V_STRSYMBOL
                AND T.TXDATE <= TO_DATE (F_DATE, 'DD/MM/YYYY')
                AND T.TXDATE >= TO_DATE (T_DATE, 'DD/MM/YYYY')
            GROUP BY  S.SYMBOL,T.TLTXCD, T.STATUS, S.NAME, S.PARVALUE, BP.BRNAME,T.QUANTITY
           ;
EXCEPTION
     WHEN OTHERS
   THEN
  RAISE;
END;
/
