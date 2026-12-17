CREATE OR REPLACE PROCEDURE               se0073_4 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   AFACCTNO       IN       VARCHAR2,
   --AFACCTNO2      IN       VARCHAR2,
   P_VALUE_DATE         IN       VARCHAR2
)
IS

-- ---------   ------  ------------------------------------------------
   V_STROPTION     VARCHAR2 (50);    -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);    -- USED WHEN V_NUMOPTION > 0
   V_AFACCTNO      VARCHAR2 (16);
   V_COUNT NUMBER DEFAULT 0;
   V_LEVEL NUMBER DEFAULT 0;

BEGIN
    PKG_LOG.LOGMSG('SE0073_4: AFACCTNO ' || AFACCTNO || ', P_VALUE_DATE: ' || P_VALUE_DATE );


              V_AFACCTNO := AFACCTNO;

       SELECT COUNT(*) INTO V_COUNT FROM AFMAST A WHERE A.afacctno = V_AFACCTNO AND A.deleted = 0;
       SELECT A.aflevel INTO V_LEVEL FROM  AFMAST A WHERE A.afacctno = V_AFACCTNO AND A.deleted = 0;

       IF V_COUNT > 0 then
        PKG_LOG.LOGMSG('SE0073_4: V_COUNT > 0');
        IF V_LEVEL = 1 THEN -- THONG TIN TKC1
         OPEN PV_REFCURSOR
         FOR
        -- SE
         SELECT DISTINCT A.AFNAME FULLNAME, TO_CHAR(C.IDCARDNO) AS IDCARDNO, TO_CHAR(C.IDCARDDATE,'DD/MM/YYYY') IDCARDDATE, C.IDCARDISSUER, TO_CHAR(C.PHONE) AS PHONE, C.ADDRESS, TO_CHAR(A.CASHACCOUNT) AS AFACCTID
        FROM (

        SELECT SE.SECID, SE.HISTDATE, SE.afacctid, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
        SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty) AS COLLATERALS, SE.restrictedqtty AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
        FROM SEMAST_HIST SE
        UNION ALL
        SELECT SE.SECID, F_BUSDATE AS HISTDATE, SE.AFACCTID, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
        SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty) AS COLLATERALS, SE.restrictedqtty AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
        FROM SEMAST SE

        ) SE
        JOIN AFMAST A ON SE.afacctid = A.afacctid
        JOIN CFMAST C ON A.cifno = C.CIFNO
        JOIN SECURITIES SEC ON SEC.SECID = SE.SECID

        WHERE A.deleted = 0 AND A.AFACCTNO = V_AFACCTNO AND SE.HISTDATE = TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY');

        else
        --THONG TIN TKC2
        OPEN PV_REFCURSOR
         FOR
        SELECT DISTINCT A.AFNAME FULLNAME, TO_CHAR(A.IDCARDNO) AS IDCARDNO, TO_CHAR(C.IDCARDDATE,'DD/MM/YYYY') IDCARDDATE, C.IDCARDISSUER, '' AS PHONE, C.ADDRESS, TO_CHAR(A.CASHACCOUNT) AS AFACCTID
        FROM (

        SELECT SE.SECID, SE.HISTDATE, SE.afacctid, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
        SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty) AS COLLATERALS, SE.restrictedqtty AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
        FROM SEMAST_HIST SE
        UNION ALL
        SELECT SE.SECID, F_BUSDATE AS HISTDATE, SE.AFACCTID, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
        SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty) AS COLLATERALS, SE.restrictedqtty AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
        FROM SEMAST SE

        ) SE
        JOIN AFMAST A ON SE.afacctid = A.afacctid
        JOIN cfmastdtl C ON A.cfdtlid =  C.cfdtlid
        JOIN SECURITIES SEC ON SEC.SECID = SE.SECID
        WHERE A.deleted = 0 AND A.AFACCTNO = V_AFACCTNO AND SE.HISTDATE = TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY');
        END IF;

        ELSE
        PKG_LOG.LOGMSG('SE0073_4: V_COUNT = 0');
          OPEN PV_REFCURSOR FOR SELECT '_' FULLNAME, '_' IDCARDNO, '_' IDCARDDATE, '_' IDCARDISSUER, '_' PHONE, '_' ADDRESS, '_' AFACCTID FROM DUAL;
        END IF;

EXCEPTION
     WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG('SE0073_4 EXCEPTION: ');
   RAISE;
END;
/
