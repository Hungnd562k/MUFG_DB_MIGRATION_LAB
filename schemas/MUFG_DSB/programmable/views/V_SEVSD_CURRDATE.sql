CREATE OR REPLACE FORCE VIEW "V_SEVSD_CURRDATE" AS
SELECT DISTINCT
    afacctno, afname, symbol,
    (NVL(tradeqtty, 0) + NVL(votingrefqtty, 0) + NVL(dividendrefqtty, 0) + NVL(returnrefqtty, 0) + NVL(otherrefqtty, 0) + NVL(blockedqtty, 0) + NVL(odblockqtty, 0) + NVL(securedqtty, 0) + NVL(withdrawqtty, 0) + NVL(transferqtty, 0)) as gd,
    NVL(listingqtty, 0) as cgd,
    NVL(mortageqtty, 0) as cc,
    NVL(nettingqtty, 0) as ctt,
    NVL(restrictedqtty, 0) as hccn,
    NVL(relistingqtty, 0) as hccn_pause,
    NVL(blockedqtty, 0) as tg,
    (
        NVL(tradeqtty, 0) + NVL(votingrefqtty, 0) + NVL(dividendrefqtty, 0) + NVL(returnrefqtty, 0) + NVL(otherrefqtty, 0)
        + NVL(blockedqtty, 0) + NVL(odblockqtty, 0) + NVL(securedqtty, 0) + NVL(withdrawqtty, 0) + NVL(transferqtty, 0)
        + NVL(listingqtty, 0) + NVL(mortageqtty, 0) + NVL(nettingqtty, 0) + NVL(restrictedqtty, 0) + NVL(relistingqtty, 0) + NVL(blockedqtty, 0)
        + NVL(rightqtty, 0) + NVL(pending_cancel_balance, 0)
    ) as total_dsb,
    rightqtty, pending_cancel_balance
FROM (
        SELECT * FROM (
        WITH cte AS (
            SELECT NVL(SUM(cat.quantity), 0) qtty, cat.afacctid,
                CASE WHEN ca.catype IN ('07', '08') THEN ca.refsecid ELSE ca.secid END AS secid, NVL( car.rightqtty, 0) AS rightqtty 
            FROM catran cat
            LEFT JOIN camast ca ON cat.caid = ca.caid
            LEFT JOIN (
                SELECT cr.caid, cr.rightqtty FROM caright cr
                INNER JOIN camast ca ON cr.caid = ca.caid
                WHERE ca.catype = '06' AND ca.status = '03' AND cr.deleted = 0 AND ca.deleted = 0
                AND f_busdate BETWEEN ca.trffromdate AND ca.actiondate
            ) car ON ca.caid = car.caid
            AND cat.deleted = 0 AND ca.deleted = 0
            AND cat.afacctid IS NOT NULL
            AND (ca.status NOT IN ('08', '10', '11', '09') OR (ca.status = '09' AND ca.caid NOT IN (SELECT ca.caid FROM catran ca WHERE ca.tltxcd = '3301' AND ca.deleted = 0 AND ca.status = 4)))
            AND ((ca.catype IN ('02', '03', '05') AND cat.tltxcd = '3311') OR (ca.catype IN ('06','07') AND cat.tltxcd = '3331') OR (ca.catype = '08' AND cat.tltxcd = '3343'))
            GROUP BY cat.afacctid, ca.catype, cat.tltxcd, ca.secid, ca.refsecid, ca.status, car.rightqtty
        ),
        cte1 AS (
            SELECT af.afacctid, car.* FROM caright car
            INNER JOIN camast ca ON car.caid = ca.caid AND ca.deleted = 0
            LEFT JOIN afmast af ON af.afacctno = car.afacctno
            WHERE car.deleted = 0 AND ca.catype = '06' AND ca.status = '03'
            AND f_busdate BETWEEN ca.trffromdate AND ca.actiondate
        )
        SELECT 
            f_busdate AS histdate, af.afacctno, af.afname, cf.brid, s.symbol, s.NAME AS secname, a.vn_cdcontent AS status, se.tradeqtty,
            se.restrictedqtty, se.votingrefqtty, se.dividendrefqtty, se.returnrefqtty, se.otherrefqtty, se.mortageqtty, se.blockedqtty, se.odblockqtty, se.securedqtty,
            se.withdrawqtty, se.depositqtty, se.transferqtty, NVL(cte.qtty, 0) AS caqtty, NVL(cte1.rightqtty, 0) AS rightqtty, se.listingqtty, se.relistingqtty, se.nettingqtty, se.receivingqtty, se.loanqtty,
            se.custodyqtty, se.keepingqtty, se.assetvalue, se.costprice, se.seacctid, se.pending_cancel_balance 
        FROM semast se
            LEFT JOIN afmast af ON se.afacctid = af.afacctid AND af.aflevel = 1
            LEFT JOIN cfmast cf ON af.cifno = cf.cifno
            INNER JOIN securities s ON se.secid = s.secid AND s.TYPE IN ('001','002','011','013','041','033','021','031','101','111','112','121','122','131','132','141','142','262','272','282') AND NVL(s.individual_bonds,'N') <> 'Y'
            LEFT JOIN allcode a ON a.cdtype = 'AFMAST' AND a.cdname = 'STATUS' AND af.status = a.cdval
            LEFT JOIN cte ON se.secid = cte.secid AND se.afacctid = cte.afacctid
            LEFT JOIN cte1 ON cte1.secid = se.secid AND cte1.afacctid = se.afacctid
        WHERE 0=0
            AND se.deleted = 0
            AND af.deleted = 0
            AND af.deleted = 0
            AND s.deleted = 0
    ) a WHERE a.tradeqtty + a.restrictedqtty + a.votingrefqtty + a.dividendrefqtty + a.returnrefqtty + a.otherrefqtty + a.mortageqtty + a.blockedqtty + a.securedqtty + a.withdrawqtty + a.transferqtty + a.nettingqtty + a.caqtty + a.listingqtty + a.relistingqtty + a.receivingqtty + a.keepingqtty + a.assetvalue + a.custodyqtty + a.odblockqtty <> 0
)
-- Version: 20250718.01
-- Hungnd: Lọc chỉ lấy mã krx
;
