CREATE OR REPLACE PROCEDURE OWNERSHIP_RATIO_DAILY_MONITORING (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   P_VALUE_DATE            IN       DATE,
   P_OTHERISSUER_ID           IN       NUMBER
)
IS
--
-- BAO CAO Don xin dang ky ma so giao dich chung khoan
-- Handx   22/09/2011  CREATED
--
   V_STROPTION        VARCHAR2 (50);         -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID          VARCHAR2 (40);
   V_VALUE_DATE_1     DATE;
   V_COUNT             NUMBER := 0;
BEGIN

   V_VALUE_DATE_1 := P_VALUE_DATE - 1;
   BEGIN
    WHILE TRUE LOOP
        SELECT COUNT(0) INTO V_COUNT FROM calendars a WHERE a.busday = 'Y' AND  a.CLDRTYPE = '01' AND TO_DATE(a.cldrdate, 'DD/MM/YYYY')
         = V_VALUE_DATE_1;
        IF V_COUNT > 0 THEN
            PKG_LOG.LOGMSG('V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
            EXIT;
        ELSE
            V_VALUE_DATE_1 := V_VALUE_DATE_1 - 1;
        END IF;
    END LOOP;
   END;


   -- GET REPORT'S PARAMETERS
      -- END OF GETTING REPORT'S PARAMETERS
   -- GET REPORT'S DATA
  -- IF (I_AFACCTID <> 'ALL')
  -- THEN

      OPEN PV_REFCURSOR
       FOR
                SELECT * FROM (

SELECT * FROM (
        -- DỮ LIỆU NGÀY VALUE DATE
SELECT SE.SECID, SE.AFACCTID, (SELECT otherissuers.ABBREVIATION_NAME FROM otherissuers WHERE otherissuers.id = 81) AS ABBREVIATION_NAME,
        (SELECT otherissuers.eng_name FROM otherissuers WHERE otherissuers.id = P_OTHERISSUER_ID) AS eng_name,
        AFNAME, TRADINGCODE, ISINCODE, SYMBOL, NAME, TRADEQTTY + ODBLOCKQTTY + TRANSFERQTTY + MOR_WAIT_TRAN + MOR_WAIT_PEND + MORQTTYPEND + SECUREDQTTY + NETTINGQTTY + WITHDRAWQTTY + LISTINGQTTY +  RELISTINGQTTY + MORTAGEQTTY +
BLOCKEDQTTY + RESTRICTEDQTTY + MOR_RE_WAIT_TRAN + MOR_RE_WAIT_PEND AS QUANTITY, CIRCULATIONQTTY AS OTS,
CASE
          WHEN CIRCULATIONQTTY = 0 THEN 0
          ELSE (TRADEQTTY + ODBLOCKQTTY + TRANSFERQTTY + MOR_WAIT_TRAN + MOR_WAIT_PEND + MORQTTYPEND + SECUREDQTTY + NETTINGQTTY + WITHDRAWQTTY + LISTINGQTTY +  RELISTINGQTTY + MORTAGEQTTY +
BLOCKEDQTTY + RESTRICTEDQTTY + MOR_RE_WAIT_TRAN + MOR_RE_WAIT_PEND)/CIRCULATIONQTTY
       END AS VALUE_DATE

 FROM (
    SELECT TO_DATE('9999-01-01', 'YYYY-MM-DD') AS HISTDATE, SE.*
    FROM SEMAST SE
    UNION ALL
    SELECT * FROM SEMAST_HIST) SE

    JOIN (
        SELECT * FROM AFMAST AF
        WHERE AF.STATUS = 2 AND AF.DELETED = 0
    ) AF ON SE.AFACCTID = AF.AFACCTID

    JOIN (
        SELECT A.HISTDATE AS SEC_HISTDATE, a.secid, a.symbol, a.name, a.type, a.issuerid, a.form,
       a.parvalue, a.issuedqtty, a.circulationqtty, a.fundqtty,
       a.listedqtty, a.marketid, a.typeofbond, a.issuedate, a.terms,
       a.statedcoupon, a.frequency, a.notes, a.deleted, a.created_by,
       a.created_date, a.modified_by, a.modified_date, a.ccycd, a.money,
       a.depositedvsd, a.allowt0, a.vote, a.allowt1t2, a.isincode,
       a.typeofvsd, a.ngaychotds, a.ngaythanhtoanlai, a.ngaytbtraichu,
       a.ngaythongbaotcph, a.bond_note01, a.bond_note02, a.bond_note03,
       a.bond_songaytinhlai, a.bond_note01_en, a.bond_note02_en,
       a.bond_note03_en, a.expire_type, a.first_rate, a.margin_rate,
       a.coupon_type, a.coupon_rate, a.reset_date, a.action_date,
       a.pay_date, a.accrued_type, a.round_accrued, a.round_price,
       a.round_yield, a.expire_catype, a.expire_date,
       a.coupon_frequency, a.pay_first_date, a.morgate_value, a.status,
       a.x_dayreportdate, a.x_dayreportlistdate, a.real_expire_date,
       a.is_calc_extent_date, a.extent_rate, a.numofprid_firstrate,
       a.bondheader, a.bondlenght, a.bankagency, a.basic_rate_code,
       a.avg_price_week, a.iscollateral, a.cata_symbol, a.hold_qtty,
       a.lastdate_fiin, a.lastby_fiin, a.createdate_fiin,
       a.createby_fiin FROM (
        SELECT TO_DATE('9999-01-01', 'YYYY-MM-DD') AS HISTDATE, SE.* FROM SECURITIES SE
        UNION ALL
        SELECT * FROM securities_hist
       ) A
    ) SEC ON SE.HISTDATE = SEC.SEC_HISTDATE  AND se.secid = sec.secid

    WHERE se.histdate = P_VALUE_DATE and af.CIFNO in (select cifno from cfmast CF where CF.idamc = P_OTHERISSUER_ID)

) -- end dữ liệu ngày value date
A LEFT JOIN
( -- DỮ LIỆU NGÀY VALUE DATE - 1
    SELECT SE.SECID, SE.AFACCTID, TRADEQTTY + ODBLOCKQTTY + TRANSFERQTTY + MOR_WAIT_TRAN + MOR_WAIT_PEND + MORQTTYPEND + SECUREDQTTY + NETTINGQTTY + WITHDRAWQTTY + LISTINGQTTY +  RELISTINGQTTY + MORTAGEQTTY +
BLOCKEDQTTY + RESTRICTEDQTTY + MOR_RE_WAIT_TRAN + MOR_RE_WAIT_PEND AS QUANTITY_1,
    CIRCULATIONQTTY AS OTS_1,
CASE
          WHEN CIRCULATIONQTTY = 0 THEN 0
          ELSE (TRADEQTTY + ODBLOCKQTTY + TRANSFERQTTY + MOR_WAIT_TRAN + MOR_WAIT_PEND + MORQTTYPEND + SECUREDQTTY + NETTINGQTTY + WITHDRAWQTTY + LISTINGQTTY +  RELISTINGQTTY + MORTAGEQTTY +
BLOCKEDQTTY + RESTRICTEDQTTY + MOR_RE_WAIT_TRAN + MOR_RE_WAIT_PEND)/CIRCULATIONQTTY
       END AS VALUE_DATE_1

 FROM (
    SELECT TO_DATE('9999-01-01', 'YYYY-MM-DD') AS HISTDATE, SE.*
    FROM SEMAST SE
    UNION ALL
    SELECT * FROM SEMAST_HIST) SE

    JOIN (
        SELECT * FROM AFMAST AF
        WHERE AF.STATUS = 2 AND AF.DELETED = 0
    ) AF ON SE.AFACCTID = AF.AFACCTID

    JOIN (
        SELECT A.HISTDATE AS SEC_HISTDATE, a.secid, a.symbol, a.name, a.type, a.issuerid, a.form,
       a.parvalue, a.issuedqtty, a.circulationqtty, a.fundqtty,
       a.listedqtty, a.marketid, a.typeofbond, a.issuedate, a.terms,
       a.statedcoupon, a.frequency, a.notes, a.deleted, a.created_by,
       a.created_date, a.modified_by, a.modified_date, a.ccycd, a.money,
       a.depositedvsd, a.allowt0, a.vote, a.allowt1t2, a.isincode,
       a.typeofvsd, a.ngaychotds, a.ngaythanhtoanlai, a.ngaytbtraichu,
       a.ngaythongbaotcph, a.bond_note01, a.bond_note02, a.bond_note03,
       a.bond_songaytinhlai, a.bond_note01_en, a.bond_note02_en,
       a.bond_note03_en, a.expire_type, a.first_rate, a.margin_rate,
       a.coupon_type, a.coupon_rate, a.reset_date, a.action_date,
       a.pay_date, a.accrued_type, a.round_accrued, a.round_price,
       a.round_yield, a.expire_catype, a.expire_date,
       a.coupon_frequency, a.pay_first_date, a.morgate_value, a.status,
       a.x_dayreportdate, a.x_dayreportlistdate, a.real_expire_date,
       a.is_calc_extent_date, a.extent_rate, a.numofprid_firstrate,
       a.bondheader, a.bondlenght, a.bankagency, a.basic_rate_code,
       a.avg_price_week, a.iscollateral, a.cata_symbol, a.hold_qtty,
       a.lastdate_fiin, a.lastby_fiin, a.createdate_fiin,
       a.createby_fiin FROM (
        SELECT TO_DATE('9999-01-01', 'YYYY-MM-DD') AS HISTDATE, SE.* FROM SECURITIES SE
        UNION ALL
        SELECT * FROM securities_hist
       ) A
    ) SEC ON SE.HISTDATE = SEC.SEC_HISTDATE  AND se.secid = sec.secid

    WHERE se.histdate = V_VALUE_DATE_1 and af.CIFNO in (select cifno from cfmast CF where CF.idamc = P_OTHERISSUER_ID)
     -- end dữ liệu ngày value date - 1
 ) B ON A.SECID = B.SECID AND A.AFACCTID = B.AFACCTID

);

 EXCEPTION
   WHEN OTHERS
   THEN
      RAISE;
END;
/
