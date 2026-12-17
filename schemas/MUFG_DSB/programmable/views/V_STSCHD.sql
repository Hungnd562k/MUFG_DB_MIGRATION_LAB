CREATE OR REPLACE FORCE VIEW "V_STSCHD" AS
SELECT a.stschdid, a.settletype, a.orgorderid, a.afacctid, a.afacctno,
               a.seacctid, a.ciacctid, a.secid, a.symbol, a.txdate, a.clearcd,
               a.clearday, a.amount, a.quantity, a.aamt, a.aqtty, a.intamt,
               a.paidamt, a.paidintamt, a.status, a.deleted, a.created_by,
               a.created_date, a.modified_by, a.modified_date, a.settledate,
               a.tax, a.rfee, a.tfee, a.nord, a.ccycd,
                case when settletype = 'SM' THEN 'SM-Purchase for buying transaction'
                     when settletype = 'RM' THEN 'RM-Receive payment from sale transaction'
                ELSE settletype
                 END TLTXCD_EXT
          FROM stschd a
union all 

  SELECT a.stschdid, a.settletype, a.orgorderid, a.afacctid, a.afacctno,
               a.seacctid, a.ciacctid, a.secid, a.symbol, a.txdate, a.clearcd,
               a.clearday, a.amount, a.quantity, a.aamt, a.aqtty, a.intamt,
               a.paidamt, a.paidintamt, a.status, a.deleted, a.created_by,
               a.created_date, a.modified_by, a.modified_date, a.settledate,
               a.tax, a.rfee, a.tfee, a.nord, a.ccycd,
               case when settletype = 'SM' THEN 'SM-Purchase for buying transaction'
                     when settletype = 'RM' THEN 'RM-Receive payment from sale transaction'
                ELSE settletype
                 END TLTXCD_EXT
          FROM STSCHD_HIST a
;
