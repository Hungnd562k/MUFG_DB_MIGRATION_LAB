CREATE OR REPLACE FORCE VIEW "V_SETTCI_APRV" AS
SELECT s."STSCHDID",
       s."SEACCTID",
       s."SYMBOL",
       s."SETTLETYPE",
       s."AFACCTID",
       s."AFACCTNO",
       s."FIRMID",
       s."CIACCTID",
       s."TXDATE",
       s."CLEARDAY",
       s."AMOUNT",
       s."QUANTITY",
       s."SETTLEDATE",
       s."TAX",
       s."FEERECORD",
       s."TFEE",
       s."STATUS",
       s."NORD",
       s."BANKACCOUNT",
       s."SECTYPE_NAME",
       s."INDIVIDUAL_BONDS",
       s.settletype || ':' || a.vn_cdcontent typetext,
       a1.vn_cdcontent nord_text,
       af.afname fullname,
       f.shortname,
       (CASE
            WHEN s.settletype = 'SM'
            THEN
                (s.amount + s.tax + s.tfee + s.feerecord)
            WHEN s.settletype = 'RM'
            THEN
                (s.amount - s.tax - s.tfee - s.feerecord)
            ELSE
                0
        END) realamount,
       s.orderid,
       s.settledqtty
FROM (SELECT stschdid,
             0   AS seacctid,
             t.symbol,
             t.settletype,
             t.afacctid,
             t.afacctno,
             od.firmid,
             t.ciacctid,
             t.txdate,
             t.clearday,
             SUM (t.amount) amount,
             SUM (t.quantity) quantity,
             t.settledate,
             SUM (t.tax) tax,
             SUM (od.feerecord) feerecord,
             SUM (t.tfee) tfee,
             t.status,
             t.nord,
             c.bankaccount,
             CASE
                 WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                 WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                 ELSE 'CPNY/CCQ'
             END AS sectype_name,
             se.individual_bonds,
             od.orderid,
             SUM(t.settledqtty) AS settledqtty
      FROM stschd t,
           cimast c,
           securities se,
           markets ma,
           odmast od
      WHERE     t.status = 'P'
            AND t.settletype IN ('SM', 'RM')
            AND t.deleted = 0
            AND c.deleted = 0
            AND t.ciacctid = c.ciacctid(+)
            AND t.secid = se.secid
            AND se.marketid = ma.market_id
            AND t.orgorderid = od.orderid
      GROUP BY t.stschdid,
               t.symbol,
               t.settletype,
               t.afacctid,
               t.afacctno,
               od.firmid,
               t.ciacctid,
               t.txdate,
               t.clearday,
               t.settledate,
               t.status,
               t.nord,
               c.bankaccount,
               od.orderid,
               CASE
                   WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                   WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                   ELSE 'CPNY/CCQ'
               END,
               se.individual_bonds) s,
     allcode a,
     allcode a1,
     afmast af,
     cfmast cf,
     firms f
WHERE     af.cifno = cf.cifno
      AND a.cdtype = 'STSCHD'
      AND a.cdname = 'SETTYPE'
      AND a1.cdtype = 'ODMAST'
      AND a1.cdname = 'NORD'
      AND s.afacctid = af.afacctid
      AND (   NVL (s.individual_bonds, 'N') = 'N'
           OR (    NVL (s.individual_bonds, 'N') = 'Y'
               AND LENGTH (s.afacctno) > 10))
      AND s.settletype = a.cdval(+)
      AND s.nord = a1.cdval(+)
      AND s.firmid = f.firmid(+)
UNION
SELECT s."STSCHDID",
       s."SEACCTID",
       s."SYMBOL",
       s."SETTLETYPE",
       s."AFACCTID",
       s."AFACCTNO",
       s."FIRMID",
       s."CIACCTID",
       s."TXDATE",
       s."CLEARDAY",
       s."AMOUNT",
       s."QUANTITY",
       s."SETTLEDATE",
       s."TAX",
       s."FEERECORD",
       s."TFEE",
       s."STATUS",
       s."NORD",
       s."BANKACCOUNT",
       s."SECTYPE_NAME",
       s."INDIVIDUAL_BONDS",
       s.settletype || ':' || a.vn_cdcontent typetext,
       a1.vn_cdcontent nord_text,
       af.afname fullname,
       f.shortname,
       (CASE
            WHEN s.settletype = 'SM'
            THEN
                (s.amount + s.tax + s.tfee + s.feerecord)
            WHEN s.settletype = 'RM'
            THEN
                (s.amount - s.tax - s.tfee - s.feerecord)
            ELSE
                0
        END) realamount,
       s.orderid,
       s.settledqtty
FROM (SELECT stschdid,
             0   AS seacctid,
             t.symbol,
             t.settletype,
             t.afacctid,
             t.afacctno,
             od.firmid,
             t.ciacctid,
             t.txdate,
             t.clearday,
             SUM (t.amount) amount,
             SUM (t.quantity) quantity,
             t.settledate,
             SUM (t.tax) tax,
             SUM (od.feerecord) feerecord,
             SUM (t.tfee) tfee,
             t.status,
             t.nord,
             c.bankaccount,
             CASE
                 WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                 WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                 ELSE 'CPNY/CCQ'
             END AS sectype_name,
             se.individual_bonds,
             od.orderid,
             SUM(t.settledqtty) AS settledqtty
      FROM stschd t,
           cimast c,
           securities se,
           markets ma,
           odmast od
      WHERE     t.status = 'P'
            AND t.settletype IN ('SM', 'RM')
            AND t.deleted = 0
            AND c.deleted = 0
            AND t.ciacctid = c.ciacctid(+)
            AND t.secid = se.secid
            AND se.marketid = ma.market_id
            AND t.orgorderid = od.orderid
      GROUP BY t.stschdid,
               t.symbol,
               t.settletype,
               t.afacctid,
               t.afacctno,
               od.firmid,
               t.ciacctid,
               t.txdate,
               t.clearday,
               t.settledate,
               t.status,
               t.nord,
               c.bankaccount,
               od.orderid,
               CASE
                   WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                   WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                   ELSE 'CPNY/CCQ'
               END,
               se.individual_bonds) s,
     allcode a,
     allcode a1,
     (SELECT *
      FROM afmast af
      WHERE     af.aflevel = 1
            AND af.afacctid NOT IN
                    (SELECT DISTINCT af.refafacctid
                     FROM afmast af
                     WHERE af.aflevel = 2 AND af.refafacctid IS NOT NULL)) af,
     cfmast cf,
     firms f
WHERE     af.cifno = cf.cifno
      AND a.cdtype = 'STSCHD'
      AND a.cdname = 'SETTYPE'
      AND a1.cdtype = 'ODMAST'
      AND a1.cdname = 'NORD'
      AND s.afacctid = af.afacctid
      AND (   NVL (s.individual_bonds, 'N') = 'N'
           OR (NVL (s.individual_bonds, 'N') = 'Y'))
      AND s.settletype = a.cdval(+)
      AND s.nord = a1.cdval(+)
      AND s.firmid = f.firmid(+)
UNION
SELECT s."STSCHDID",
       s."SEACCTID",
       s."SYMBOL",
       s."SETTLETYPE",
       s."AFACCTID",
       s."AFACCTNO",
       s."FIRMID",
       s."CIACCTID",
       s."TXDATE",
       s."CLEARDAY",
       s."AMOUNT",
       s."QUANTITY",
       s."SETTLEDATE",
       s."TAX",
       s."FEERECORD",
       s."TFEE",
       s."STATUS",
       s."NORD",
       s."BANKACCOUNT",
       s."SECTYPE_NAME",
       s."INDIVIDUAL_BONDS",
       s.settletype || ':' || a.vn_cdcontent typetext,
       a1.vn_cdcontent nord_text,
       af.afname fullname,
       f.shortname,
       (CASE
            WHEN s.settletype = 'SM' THEN (s.amount + s.tax + s.feerecord)
            WHEN s.settletype = 'RM' THEN (s.amount - s.tax - s.feerecord)
            ELSE 0
        END) realamount,
       s.orderid,
       s.settledqtty
FROM (SELECT stschdid,
             t.seacctid,
             t.symbol,
             t.settletype,
             t.afacctid,
             t.afacctno,
             od.firmid,
             t.ciacctid,
             t.txdate,
             t.clearday,
             SUM (t.amount) amount,
             SUM (t.quantity) quantity,
             t.settledate,
             SUM (t.tax) tax,
             SUM (od.feerecord) feerecord,
             SUM (t.tfee) tfee,
             t.status,
             t.nord,
             c.bankaccount,
             CASE
                 WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                 WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                 ELSE 'CPNY/CCQ'
             END AS sectype_name,
             se.individual_bonds,
             od.orderid,
             SUM(t.settledqtty) AS settledqtty
      FROM stschd t,
           cimast c,
           securities se,
           markets ma,
           odmast od
      WHERE     t.status = 'P'
            AND t.settletype IN ('SS', 'RS')
            AND t.deleted = 0
            AND c.deleted = 0
            AND t.ciacctid = c.ciacctid(+)
            AND t.secid = se.secid
            AND se.marketid = ma.market_id
            AND t.orgorderid = od.orderid
      GROUP BY stschdid,
               t.symbol,
               t.settletype,
               t.afacctid,
               t.afacctno,
               od.firmid,
               t.seacctid,
               t.ciacctid,
               t.txdate,
               t.clearday,
               t.settledate,
               t.status,
               t.nord,
               c.bankaccount,
               od.orderid,
               t.seacctid,
               t.symbol,
               CASE
                   WHEN ma.market_code = 'TPCP_CB' THEN 'TPCP_CB'
                   WHEN se.individual_bonds = 'Y' THEN 'TPRL'
                   ELSE 'CPNY/CCQ'
               END,
               se.individual_bonds) s,
     allcode a,
     allcode a1,
     afmast af,
     cfmast cf,
     firms f
WHERE     af.cifno = cf.cifno
      AND a.cdtype = 'STSCHD'
      AND a.cdname = 'SETTYPE'
      AND a1.cdtype = 'ODMAST'
      AND a1.cdname = 'NORD'
      AND s.afacctid = af.afacctid
      AND (   NVL (s.individual_bonds, 'N') = 'N'
           OR (NVL (s.individual_bonds, 'N') = 'Y'))
      AND s.settletype = a.cdval(+)
      AND s.nord = a1.cdval(+)
      AND s.firmid = f.firmid(+)
-- Lấy thêm orderid nữa để join bên ngoài
-- Lấy thêm cột settledqtty (số ck thực tế thanh)
-- Sửa thay rfee -> feerecord (phí giao dịch)
;
