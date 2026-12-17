CREATE OR REPLACE PROCEDURE se0073 (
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


BEGIN
    PKG_LOG.LOGMSG('SE0073: AFACCTNO ' || AFACCTNO || ', P_VALUE_DATE: ' || P_VALUE_DATE );



              V_AFACCTNO := AFACCTNO;

           --SELECT COUNT(*) FROM AFMAST A WHERE A.afacctno = V_AFACCTNO AND A.deleted = 0;
           SELECT COUNT(*) INTO V_COUNT FROM AFMAST A WHERE A.afacctno = V_AFACCTNO AND A.deleted = 0;

           IF V_COUNT > 0 then
            PKG_LOG.LOGMSG('SE0073: V_COUNT > 0');

             OPEN PV_REFCURSOR
             FOR
            -- SE
             SELECT * FROM (

             SELECT TO_CHAR(se.histdate, 'DD/MM/YYYY') AS HISTDATE, C.FULLNAME, TO_CHAR(C.IDCARDNO) AS IDCARNO, C.IDCARDDATE, C.IDCARDISSUER, TO_CHAR(C.PHONE) AS PHONE, C.ADDRESS, TO_CHAR(A.AFACCTID) AS AFACCTID, SEC.SYMBOL, SEC.NAME,
            SE.AWAIT_DELIVERY, SE.AWAIT_1_TRADE, SE.COLLATERALS, SE.BLOCK_UNITS, SE.UNIT_AVAILABLE
            FROM (

            SELECT SE.SECID, SE.HISTDATE, SE.afacctid, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
            SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty + SE.mortageqtty) AS COLLATERALS, (SE.restrictedqtty + SE.RELISTINGQTTY) AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
            FROM SEMAST_HIST SE
            UNION ALL
            SELECT SE.SECID, F_BUSDATE AS HISTDATE, SE.AFACCTID, (SE.transferqtty + SE.mor_wait_tran + SE.mor_wait_pend + SE.securedqtty + SE.nettingqtty + SE.withdrawqtty) AS AWAIT_DELIVERY,
            SE.LISTINGQTTY AS AWAIT_1_TRADE, (SE.blockedqtty + SE.odblockqtty + SE.mortageqtty) AS COLLATERALS, (SE.restrictedqtty + SE.RELISTINGQTTY) AS BLOCK_UNITS, SE.tradeqtty AS UNIT_AVAILABLE
            FROM SEMAST SE

            ) SE
            JOIN AFMAST A ON SE.afacctid = A.afacctid
            JOIN CFMAST C ON A.cifno = C.CIFNO
            JOIN SECURITIES SEC ON SEC.SECID = SE.SECID

            WHERE A.deleted = 0 AND A.AFACCTNO = V_AFACCTNO AND SE.HISTDATE = TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY')

             ) A WHERE (A.AWAIT_DELIVERY + A.AWAIT_1_TRADE + A.COLLATERALS + A.BLOCK_UNITS + A.UNIT_AVAILABLE) > 0;

            --20230523_LINHPH_Thêm SE.mortageqtty vào COLLATERALS theo yêu cầu
         ELSE
        PKG_LOG.LOGMSG('SE0073: V_COUNT = 0');
          OPEN PV_REFCURSOR FOR SELECT ' ' HISTDATE, ' ' FULLNAME, ' ' IDCARDNO, ' ' IDCARDDATE, ' ' IDCARDISSUER, ' ' PHONE,
          ' ' ADDRESS, ' ' AFACCTID, ' ' SYMBOL, ' ' NAME, 0 AWAIT_DELIVERY, 0 AWAIT_1_TRADE, 0 COLLATERALS, 0 BLOCK_UNITS, 0 UNIT_AVAILABLE
          FROM DUAL;
        END IF;



EXCEPTION
     WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG('SE0073 EXCEPTION: ');
   RAISE;
END;
/
