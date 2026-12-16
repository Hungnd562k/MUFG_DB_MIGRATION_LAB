CREATE OR REPLACE PROCEDURE               cf0031 (
   PV_REFCURSOR   OUT   PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
    BRID IN VARCHAR2,
   P_OTHERISSUER_ID           IN       VARCHAR2,
   P_VALUE_DATE            IN       varchar2
)
IS
--
-- BAO CAO Don xin dang ky ma so giao dich chung khoan
-- Handx   22/09/2011  CREATED
--
   V_STROPTION        VARCHAR2 (50);         -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID          VARCHAR2 (40);
   V_VALUE_DATE         DATE;
   V_VALUE_DATE_1     DATE;
   V_COUNT             NUMBER := 0;
   V_DATE               DATE := f_busdate;
   V_OTHERISSUERS_ID    NUMBER := 0;
BEGIN

    PKG_LOG.LOGMSG('CF0031');
    PKG_LOG.LOGMSG('P_OTHERISSUER_ID: ' || P_OTHERISSUER_ID);
    PKG_LOG.LOGMSG('P_VALUE_DATE: .' || P_VALUE_DATE || '.');
    --V_VALUE_DATE_1 := TO_CHAR((TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY') - 1), 'DD/MM/YYYY');
    V_VALUE_DATE  := TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY');
    V_VALUE_DATE_1 := TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY') - 1;
   PKG_LOG.LOGMSG('V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
   PKG_LOG.LOGMSG('V_VALUE_DATE = ' || V_VALUE_DATE);

   SELECT COUNT(0) INTO V_COUNT FROM otherissuers WHERE UPPER(otherissuers.FULLNAME) = UPPER(TRIM(P_OTHERISSUER_ID));
   IF V_COUNT > 0 THEN
       SELECT ID INTO V_OTHERISSUERS_ID FROM otherissuers WHERE UPPER(otherissuers.FULLNAME) = UPPER(TRIM(P_OTHERISSUER_ID));
       PKG_LOG.LOGMSG('V_OTHERISSUERS_ID = ' || V_OTHERISSUERS_ID);
       BEGIN
        WHILE TRUE LOOP
            SELECT COUNT(0) INTO V_COUNT FROM calendars A;
            IF V_COUNT > 0 THEN
                SELECT COUNT(0) INTO V_COUNT FROM calendars a WHERE a.busday = 'Y' AND  a.CLDRTYPE = '01' AND a.cldrdate
                 = V_VALUE_DATE_1;
                 PKG_LOG.LOGMSG('V_COUNT: ' || V_COUNT);
                IF V_COUNT > 0 THEN
                    PKG_LOG.LOGMSG('V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
                    EXIT;
                ELSE
                    V_VALUE_DATE_1 := V_VALUE_DATE_1 - 1;
                    PKG_LOG.LOGMSG('V_COUNT = 0, V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
                END IF;
            ELSE
                PKG_LOG.LOGMSG('BẢNG CALENDAR TRẮNG DATA');
                EXIT;
            END IF;
        END LOOP;
       END;

       -- GET REPORT'S PARAMETERS
          -- END OF GETTING REPORT'S PARAMETERS
       -- GET REPORT'S DATA
      -- IF (I_AFACCTID <> 'ALL')
      -- THEN

      SELECT COUNT(0) INTO V_COUNT FROM (
              SELECT ROWNUM, A.*
          FROM (SELECT
                       afacctid,
                       abbreviation_name,
                       eng_name,
                       afname,
                       tradingcode,
                       isincode,
                       symbol,
                       name,
                       NVL (quantity, 0) AS quantity,
                       NVL (ots, 0) AS ots,
                       NVL (value_date, 0) AS value_date,
                       NVL (quantity_1, 0) AS quantity_1,
                       NVL (ots_1, 0) AS ots_1,
                       NVL (value_date_1, 0) AS value_date_1,
                       NVL (ABS(VALUE_DATE - value_date_1), 0) AS DELTA_CHANGE
                  FROM (-- DỮ LIỆU NGÀY VALUE DATE
                        SELECT se.secid,
                               se.afacctid,
                               (SELECT otherissuers.abbreviation_name
                                  FROM otherissuers
                                 WHERE ID = V_OTHERISSUERS_ID)
                                   AS abbreviation_name,
                               (SELECT otherissuers.eng_name
                                  FROM otherissuers
                                 WHERE ID = V_OTHERISSUERS_ID)
                                   AS eng_name,
                               afname,
                               tradingcode,
                               isincode,
                               symbol,
                               name,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity,
                               circulationqtty AS ots,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                        15
                                         )
                               END
                                   AS value_date
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID)) -- end dữ liệu ngày value date
                       a
                       LEFT JOIN
                       (                                 -- DỮ LIỆU NGÀY VALUE DATE - 1
                        SELECT se.secid AS secid_date_1,
                               se.afacctid AS afacctid_date_1,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity_1,
                               circulationqtty AS ots_1,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                            15
                                         )
                               END
                                   AS value_date_1
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date_1
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID )-- end dữ liệu ngày value date - 1
                       ) b
                           ON     a.secid = b.secid_date_1
                              AND a.afacctid = b.afacctid_date_1) A WHERE QUANTITY > 0 OR QUANTITY_1 > 0
      );
      pkg_log.logmsg('cf0031 v_count DỮ LIỆU  ' || V_COUNT);
      IF v_count > 0 THEN

                /* Formatted on 17-Feb-2023 10:44:51 (QP5 v5.276) */
        OPEN pv_refcursor
                       FOR

        SELECT ROWNUM, A.* FROM (SELECT V_VALUE_DATE_1 AS PREV_DATE, V_VALUE_DATE AS CUR_DATE, A.*
          FROM (SELECT
                       afacctid,
                       abbreviation_name,
                       eng_name,
                       afname,
                       tradingcode,
                       isincode,
                       symbol,
                       name,
                       NVL (quantity, 0) AS quantity,
                       NVL (ots, 0) AS ots,
                       NVL (value_date, 0) AS value_date,
                       NVL (quantity_1, 0) AS quantity_1,
                       NVL (ots_1, 0) AS ots_1,
                       NVL (value_date_1, 0) AS value_date_1,
                       NVL (ABS(VALUE_DATE - value_date_1), 0) AS DELTA_CHANGE
                  FROM (-- DỮ LIỆU NGÀY VALUE DATE
                        SELECT se.secid,
                               se.afacctid,
                               (SELECT otherissuers.abbreviation_name
                                  FROM otherissuers
                                 WHERE ID = V_OTHERISSUERS_ID)
                                   AS abbreviation_name,
                               (SELECT otherissuers.eng_name
                                  FROM otherissuers
                                 WHERE ID = V_OTHERISSUERS_ID)
                                   AS eng_name,
                               afname,
                               tradingcode,
                               isincode,
                               symbol,
                               name,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity,
                               circulationqtty AS ots,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                        15
                                         )
                               END
                                   AS value_date
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID)) -- end dữ liệu ngày value date
                       a
                       LEFT JOIN
                       (                                 -- DỮ LIỆU NGÀY VALUE DATE - 1
                        SELECT se.secid AS secid_date_1,
                               se.afacctid AS afacctid_date_1,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity_1,
                               circulationqtty AS ots_1,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                        15
                                         )
                               END
                                   AS value_date_1
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date_1
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID)-- end dữ liệu ngày value date - 1
                       ) b
                           ON     a.secid = b.secid_date_1
                              AND a.afacctid = b.afacctid_date_1) A WHERE QUANTITY > 0 OR QUANTITY_1 > 0
                              ORDER BY AFNAME) A
                              ;

            ---------------XÓA DATA BẢNG DATA_BC_CDL THEO AMCID VÀ VALUE_DATE----------------------

            DELETE FROM DATA_BC_CDL A WHERE A.AMCID = V_OTHERISSUERS_ID AND A.CUR_DATE = V_VALUE_DATE;

            ------THÊM DATA VÀO BẢNG DATA_BC_CDL--------------------------

            INSERT INTO DATA_BC_CDL A (a.cur_date, a.prev_date, a.amcid, a.amc_name, a.amc_engname,
           a.afacctid, a.afacctno, a.afname, a.stc, a.isin, a.symbol,
           a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
           a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
           a.deltachange, a.percent_deltachange)
           SELECT V_VALUE_DATE , V_VALUE_DATE_1, V_OTHERISSUERS_ID, abbreviation_name, eng_name,
           afacctid, AFACCTNO, AFNAME, TRADINGCODE, ISINCODE, SYMBOL,
           NAME, QUANTITY, OTS, VALUE_DATE, VALUE_DATE*100,
           QUANTITY_1, OTS_1, VALUE_DATE_1, VALUE_DATE_1*100,
           VALUE_DATE - VALUE_DATE_1, (VALUE_DATE - VALUE_DATE_1)*100
          FROM (SELECT
                       afacctid,
                       AFACCTNO,
                       abbreviation_name,
                       eng_name,
                       afname,
                       tradingcode,
                       isincode,
                       symbol,
                       name,
                       NVL (quantity, 0) AS quantity,
                       NVL (ots, 0) AS ots,
                       NVL (value_date, 0) AS value_date,
                       NVL (quantity_1, 0) AS quantity_1,
                       NVL (ots_1, 0) AS ots_1,
                       NVL (value_date_1, 0) AS value_date_1
                  FROM (-- DỮ LIỆU NGÀY VALUE DATE
                        SELECT
                                se.secid,
                                AFACCTNO,
                               se.afacctid,
                               (SELECT otherissuers.abbreviation_name
                                  FROM otherissuers
                                 WHERE otherissuers.id = V_OTHERISSUERS_ID)
                                   AS abbreviation_name,
                               (SELECT otherissuers.eng_name
                                  FROM otherissuers
                                 WHERE otherissuers.id = V_OTHERISSUERS_ID)
                                   AS eng_name,
                               afname,
                               tradingcode,
                               isincode,
                               symbol,
                               name,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity,
                               circulationqtty AS ots,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                        15
                                         )
                               END
                                   AS value_date
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID)) -- end dữ liệu ngày value date
                       a
                       LEFT JOIN
                       (                                 -- DỮ LIỆU NGÀY VALUE DATE - 1
                        SELECT se.secid AS secid_date_1,
                               se.afacctid AS afacctid_date_1,
                                 tradeqtty
                               + odblockqtty
                               + transferqtty
                               + mor_wait_tran
                               + mor_wait_pend
                               + morqttypend
                               + securedqtty
                               + nettingqtty
                               + withdrawqtty
                               + listingqtty
                               + relistingqtty
                               + mortageqtty
                               + blockedqtty
                               + restrictedqtty
                               + mor_re_wait_tran
                               + mor_re_wait_pend
                                   AS quantity_1,
                               circulationqtty AS ots_1,
                               CASE
                                   WHEN circulationqtty = 0
                                   THEN
                                       0
                                   ELSE
                                         ROUND(
                                            (  tradeqtty
                                          + odblockqtty
                                          + transferqtty
                                          + mor_wait_tran
                                          + mor_wait_pend
                                          + morqttypend
                                          + securedqtty
                                          + nettingqtty
                                          + withdrawqtty
                                          + listingqtty
                                          + relistingqtty
                                          + mortageqtty
                                          + blockedqtty
                                          + restrictedqtty
                                          + mor_re_wait_tran
                                          + mor_re_wait_pend)
                                       / circulationqtty,
                                        15
                                         )
                               END
                                   AS value_date_1
                          FROM (SELECT v_date AS histdate, se.*
                                  FROM semast se
                                UNION ALL
                                SELECT * FROM semast_hist) se
                               JOIN (SELECT *
                                       FROM afmast af
                                      WHERE af.status = 2 AND af.deleted = 0) af
                                   ON se.afacctid = af.afacctid
                               JOIN (SELECT a.histdate AS sec_histdate,
                                            a.secid,
                                            a.symbol,
                                            a.name,
                                            a.TYPE,
                                            a.issuerid,
                                            a.form,
                                            a.parvalue,
                                            a.issuedqtty,
                                            a.circulationqtty,
                                            a.fundqtty,
                                            a.listedqtty,
                                            a.marketid,
                                            a.typeofbond,
                                            a.issuedate,
                                            a.terms,
                                            a.statedcoupon,
                                            a.frequency,
                                            a.notes,
                                            a.deleted,
                                            a.created_by,
                                            a.created_date,
                                            a.modified_by,
                                            a.modified_date,
                                            a.ccycd,
                                            a.money,
                                            a.depositedvsd,
                                            a.allowt0,
                                            a.vote,
                                            a.allowt1t2,
                                            a.isincode,
                                            a.typeofvsd,
                                            a.ngaychotds,
                                            a.ngaythanhtoanlai,
                                            a.ngaytbtraichu,
                                            a.ngaythongbaotcph,
                                            a.bond_note01,
                                            a.bond_note02,
                                            a.bond_note03,
                                            a.bond_songaytinhlai,
                                            a.bond_note01_en,
                                            a.bond_note02_en,
                                            a.bond_note03_en,
                                            a.expire_type,
                                            a.first_rate,
                                            a.margin_rate,
                                            a.coupon_type,
                                            a.coupon_rate,
                                            a.reset_date,
                                            a.action_date,
                                            a.pay_date,
                                            a.accrued_type,
                                            a.round_accrued,
                                            a.round_price,
                                            a.round_yield,
                                            a.expire_catype,
                                            a.expire_date,
                                            a.coupon_frequency,
                                            a.pay_first_date,
                                            a.morgate_value,
                                            a.status,
                                            a.x_dayreportdate,
                                            a.x_dayreportlistdate,
                                            a.real_expire_date,
                                            a.is_calc_extent_date,
                                            a.extent_rate,
                                            a.numofprid_firstrate,
                                            a.bondheader,
                                            a.bondlenght,
                                            a.bankagency,
                                            a.basic_rate_code,
                                            a.avg_price_week,
                                            a.iscollateral,
                                            a.cata_symbol,
                                            a.hold_qtty,
                                            a.lastdate_fiin,
                                            a.lastby_fiin,
                                            a.createdate_fiin,
                                            a.createby_fiin
                                       FROM (SELECT v_date AS histdate, se.*
                                               FROM securities se
                                             UNION ALL
                                             SELECT * FROM securities_hist) a) sec
                                   ON     se.histdate = sec.sec_histdate
                                      AND se.secid = sec.secid
                         WHERE     se.histdate = v_value_date_1
                               AND af.cifno IN (SELECT cifno
                                                  FROM cfmast cf
                                                 WHERE cf.idamc = V_OTHERISSUERS_ID)-- end dữ liệu ngày value date - 1
                       ) b
                           ON     a.secid = b.secid_date_1
                              AND a.afacctid = b.afacctid_date_1) A WHERE QUANTITY > 0 OR QUANTITY_1 > 0;

      ELSE
        pkg_log.logmsg('cf0031 v_count < 0');
        OPEN PV_REFCURSOR FOR SELECT ROWNUM,
                       '' afacctid,
                       '' abbreviation_name,
                       '' eng_name,
                       '' afname,
                       '' tradingcode,
                       '' isincode,
                       '' symbol,
                       '' name,
                       0 AS quantity,
                       0 AS ots,
                       0 AS value_date,
                       0 AS quantity_1,
                       0 AS ots_1,
                       0 AS value_date_1 FROM DUAL;

      END IF;
   ELSE
        pkg_log.LOGMSG('CF0031 Không tồn tại tên AMC nhập vào!');
   END IF;


 EXCEPTION
   WHEN OTHERS
   THEN
      RAISE;
END;
/
