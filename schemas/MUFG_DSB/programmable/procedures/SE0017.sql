CREATE OR REPLACE PROCEDURE se0017 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   F_DATE         IN       VARCHAR2,
   T_DATE         IN       VARCHAR2,
   I_AFACCTNO     IN       VARCHAR2
)
IS
--
-- PURPOSE: BRIEFLY EXPLAIN THE FUNCTIONALITY OF THE PROCEDURE
-- Bang ke chung khoan cam co
-- MODIFICATION HISTORY
-- PERSON      DATE    COMMENTS
-- KHOANH    12/01/2012 CREATE
-- ---------   ------  -------------------------------------------
   V_STROPTION     VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);                 -- USED WHEN V_NUMOPTION > 0
   V_STRAFACCTNO   VARCHAR2 (20);
BEGIN
   V_STROPTION := OPT;

  -- IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
  IF (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF (I_AFACCTNO <> 'ALL')
    THEN
        V_STRAFACCTNO := I_AFACCTNO;
    ELSE
        V_STRAFACCTNO := '%%';
   END IF;

   OPEN PV_REFCURSOR
       FOR
         SELECT
            SYMBOL,
            SUM(QUANTITY) AS QUANTITY, MKCODE
        FROM (
                SELECT
                    (A2.VN_CDCONTENT || ' ' || A1.VN_CDCONTENT) SECTYPE,
                    ST.TXNUM TXNUM, ST.TXDATE TXDATE,ST.SYMBOL SYMBOL,( NVL(ST.QUANTITY,0) + NVL(ST.restrictedqtty , 0)) QUANTITY,
                    ST.TXDESC TXDESC, MK.MARKET_CODE MKCODE , MK.MARKET_ID MARKET_ID,SEC.PARVALUE, ST.AFACCTNO
                FROM
                    (SELECT * FROM v_SETRAN  ) ST , CFMAST CF , AFMAST AF , MARKETS MK , SECURITIES SEC ,
                    (SELECT * FROM ALLCODE WHERE CDTYPE = 'SETRAN' AND CDNAME = 'SECTYPE' ) A1 ,
                    (SELECT * FROM ALLCODE WHERE CDTYPE = 'SECURITIES' AND CDNAME = 'TYPECLD') A2
                WHERE
                    ST.tltxcd = '2231'
                    AND ST.STATUS IN (2, 11)
                    AND A1.CDVAL = ST.TXTYPE
                    AND ST.AFACCTNO = AF.AFACCTNO
                    AND AF.CIFNO = CF.CIFNO
                    AND SEC.MARKETID = MK.MARKET_ID
                    AND SEC.SECID = ST.SECID
                    AND SEC.type = A2.CDVAL
                    AND ST.TXDATE >= TO_DATE (F_DATE, 'DD/MM/YYYY')
                    AND ST.TXDATE <= TO_DATE (T_DATE, 'DD/MM/YYYY')
                    AND ST.AFACCTNO LIKE V_STRAFACCTNO
                    AND AF.DELETED = 0
                ORDER BY MK.MARKET_CODE, ST.SYMBOL
            )
        GROUP BY SYMBOL, MKCODE
 ;

EXCEPTION
     WHEN OTHERS
   THEN
  RAISE;
END;
/
