CREATE OR REPLACE FORCE VIEW "VIEW_COMPARE_VSD_NEW_KRX" AS
(
(/* Formatted on 12/12/2012 17:13:45 (QP5 v5.126) */
SELECT DISTINCT
       AFACCTID AS AFACCTNO,
       FULLNAME AS AFNAME,
       SECID AS SYMBOL,
       (  NVL(TRADEQTTY, 0)
        + NVL(VOTINGREFQTTY, 0)
        + NVL(DIVIDENDREFQTTY, 0)
        + NVL(RETURNREFQTTY, 0)
        + NVL(OTHERREFQTTY, 0)
        + NVL(BLOCKEDQTTY, 0)
        + NVL(ODBLOCKQTTY, 0)
        + NVL(SECUREDQTTY, 0)
        + NVL(WITHDRAWQTTY, 0)
        + NVL(TRANSFERQTTY, 0)) AS GD,

       NVL(LISTINGQTTY, 0) AS CGD,

       NVL(MORTAGEQTTY, 0) AS CC,

       NVL(NETTINGQTTY, 0) AS CTT,

       NVL(RESTRICTEDQTTY, 0) AS HCCN,
       NVL(RELISTINGQTTY, 0) AS HCCN_PAUSE,
       NVL(BLOCKEDQTTY, 0) AS TG,

       ( (  NVL(TRADEQTTY, 0)
          + NVL(VOTINGREFQTTY, 0)
          + NVL(DIVIDENDREFQTTY, 0)
          + NVL(RETURNREFQTTY, 0)
          + NVL(OTHERREFQTTY, 0)
          + NVL(BLOCKEDQTTY, 0)
          + NVL(ODBLOCKQTTY, 0)
          + NVL(SECUREDQTTY, 0)
          + NVL(WITHDRAWQTTY, 0) 
          + NVL(TRANSFERQTTY, 0))
        + NVL(LISTINGQTTY, 0)
        + NVL(MORTAGEQTTY, 0)
        + NVL(NETTINGQTTY, 0)
        + NVL(RESTRICTEDQTTY, 0)
        + NVL(RELISTINGQTTY, 0)
        + NVL(BLOCKEDQTTY, 0)
       ) AS TOTAL_DSB,
       rightqtty,
       pending_cancel_balance
FROM (
    SELECT "HISTDATE", "AFACCTID", "FULLNAME", "BRID", "SECID", "SECNAME", "STATUS",
           "TRADEQTTY", "RESTRICTEDQTTY", "VOTINGREFQTTY", "DIVIDENDREFQTTY",
           "RETURNREFQTTY", "OTHERREFQTTY", "MORTAGEQTTY", "BLOCKEDQTTY",
           "ODBLOCKQTTY", "SECUREDQTTY", "WITHDRAWQTTY", "DEPOSITQTTY", "TRANSFERQTTY",
           "CAQTTY", "RIGHTQTTY", "LISTINGQTTY", "RELISTINGQTTY", "NETTINGQTTY", "RECEIVINGQTTY",
           "LOANQTTY", "CUSTODYQTTY", "KEEPINGQTTY", "ASSETVALUE", "COSTPRICE", "SEACCTID","PENDING_CANCEL_BALANCE"
    FROM (
        SELECT *
        FROM (
            SELECT TO_DATE(SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                   AF.AFACCTNO AS AFACCTID,
                   AF.AFNAME AS FULLNAME,
                   C.BRID,
                   SE.SYMBOL AS SECID,
                   SE.NAME AS SECNAME,
                   A.VN_CDCONTENT AS STATUS,
                   S.TRADEQTTY,
                   S.RESTRICTEDQTTY,
                   S.VOTINGREFQTTY,
                   S.DIVIDENDREFQTTY,
                   S.RETURNREFQTTY,
                   S.OTHERREFQTTY,
                   S.MORTAGEQTTY,
                   S.BLOCKEDQTTY,
                   S.ODBLOCKQTTY,
                   S.SECUREDQTTY,
                   S.WITHDRAWQTTY,
                   S.DEPOSITQTTY,
                   S.TRANSFERQTTY,
                   NVL(CA.QTTY, 0) AS CAQTTY,
                   NVL(ca.rightqtty, 0) rightqtty,
                   S.LISTINGQTTY,
                   S.RELISTINGQTTY,
                   S.NETTINGQTTY,
                   S.RECEIVINGQTTY,
                   S.LOANQTTY,
                   S.CUSTODYQTTY,
                   S.KEEPINGQTTY,
                   S.ASSETVALUE,
                   S.COSTPRICE,
                   S.SEACCTID,
                   s.pending_cancel_balance
            FROM SYSPARAMS SY,
                 SEMAST S,
                 ALLCODE A,
                 AFMAST AF,
                 SECURITIES SE,
                 CFMAST C,
                 (SELECT SUM(CA.QUANTITY) QTTY,
                         CA.AFACCTID,
                         (CASE
                             WHEN CM.CATYPE IN ('07', '08')
                             THEN CM.REFSECID
                             ELSE CM.SECID
                          END) AS SECID,
                         CA.TLTXCD,
                         cr.rightqtty
                  FROM CATRAN CA, CAMAST CM, (
                    SELECT cr.caid, cr.rightqtty FROM caright cr
                    INNER JOIN camast ca ON cr.caid = ca.caid
                    WHERE ca.catype = '06' AND ca.status = '03' AND cr.deleted = 0 AND ca.deleted = 0
                    AND f_busdate BETWEEN ca.trffromdate AND ca.actiondate
                  ) cr
                  WHERE CA.CAID = CM.CAID
                        AND ca.caid = cr.caid
                        AND CA.DELETED = 0
                        AND CM.DELETED = 0
                        AND CA.AFACCTID IS NOT NULL
                        AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                             OR (CM.STATUS = '09'
                                 AND CM.CAID NOT IN (SELECT CAID
                                                     FROM CATRAN
                                                     WHERE TLTXCD = '3301'
                                                           AND DELETED = 0
                                                           AND STATUS = 4)))
                        AND ((CM.CATYPE IN ('02', '03', '05')
                              AND CA.TLTXCD = '3311')
                             OR (CM.CATYPE IN ('06', '07')
                                 AND CA.TLTXCD = '3331')
                             OR (CM.CATYPE IN ('08')
                                 AND CA.TLTXCD = '3343'))
                  GROUP BY CA.AFACCTID,
                           CM.CATYPE,
                           CA.TLTXCD,
                           CM.SECID,
                           CM.REFSECID,
                           cm.status,
                           cr.rightqtty) CA
            WHERE S.DELETED = 0
                  AND C.CIFNO = AF.CIFNO
                  AND A.CDTYPE = 'AFMAST'
                  AND A.CDNAME = 'STATUS'
                  AND AF.STATUS = A.CDVAL
                  AND AF.aflevel = 1
                  AND SE.type IN ('001','002','011','013','041','033','021','031','101','111','112','121','122','131','132','141','142','262','272','282')
                  AND S.AFACCTID = AF.AFACCTID
                  AND S.SECID = SE.SECID
                  AND SY.PARAMGRP = 'SYSTEM'
                  AND SY.PARAMNAME = 'BUSDATE'
                  AND (S.SECID(+) = CA.SECID
                       AND S.AFACCTID(+) = CA.AFACCTID)
            UNION ALL
            SELECT TO_DATE(SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                   AF.AFACCTNO AS AFACCTID,
                   AF.AFNAME AS FULLNAME,
                   C.BRID,
                   SE.SYMBOL AS SECID,
                   SE.NAME AS SECNAME,
                   A.VN_CDCONTENT AS STATUS,
                   S.TRADEQTTY,
                   S.RESTRICTEDQTTY,
                   S.VOTINGREFQTTY,
                   S.DIVIDENDREFQTTY,
                   S.RETURNREFQTTY,
                   S.OTHERREFQTTY,
                   S.MORTAGEQTTY,
                   S.BLOCKEDQTTY,
                   S.ODBLOCKQTTY,
                   S.SECUREDQTTY,
                   S.WITHDRAWQTTY,
                   S.DEPOSITQTTY,
                   S.TRANSFERQTTY,
                   NVL(CA.QTTY, 0) AS CAQTTY,
                   NVL(ca.rightqtty, 0) rightqtty,
                   S.LISTINGQTTY,
                   S.RELISTINGQTTY,
                   S.NETTINGQTTY,
                   S.RECEIVINGQTTY,
                   S.LOANQTTY,
                   S.CUSTODYQTTY,
                   S.KEEPINGQTTY,
                   S.ASSETVALUE,
                   S.COSTPRICE,
                   S.SEACCTID,
                   s.pending_cancel_balance
            FROM SYSPARAMS SY,
                 SEMAST S,
                 ALLCODE A,
                 AFMAST AF,
                 SECURITIES SE,
                 CFMAST C,
                 (SELECT SUM(CA.QUANTITY) QTTY,
                         CA.AFACCTID,
                         (CASE
                             WHEN CM.CATYPE IN ('07', '08')
                             THEN CM.REFSECID
                             ELSE CM.SECID
                          END) AS SECID,
                         CA.TLTXCD,
                         cr.rightqtty
                  FROM CATRAN CA, CAMAST CM, (
                    SELECT cr.caid, cr.rightqtty FROM caright cr
                    INNER JOIN camast ca ON cr.caid = ca.caid
                    WHERE ca.catype = '06' AND ca.status = '03' AND cr.deleted = 0 AND ca.deleted = 0
                    AND f_busdate BETWEEN ca.trffromdate AND ca.actiondate
                  ) cr
                  WHERE CA.CAID = CM.CAID
                        AND ca.caid = cr.caid
                        AND CA.DELETED = 0
                        AND CM.DELETED = 0
                        AND CA.AFACCTID IS NOT NULL
                        AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                             OR (CM.STATUS = '09'
                                 AND CM.CAID NOT IN (SELECT CAID
                                                     FROM CATRAN
                                                     WHERE TLTXCD = '3301'
                                                           AND DELETED = 0
                                                           AND STATUS = 4)))
                        AND ((CM.CATYPE IN ('02', '03', '05')
                              AND CA.TLTXCD = '3311')
                             OR (CM.CATYPE IN ('06', '07')
                                 AND CA.TLTXCD = '3331')
                             OR (CM.CATYPE IN ('08')
                                 AND CA.TLTXCD = '3343'))
                  GROUP BY CA.AFACCTID,
                           CM.CATYPE,
                           CA.TLTXCD,
                           CM.SECID,
                           CM.REFSECID,
                           cm.status,
                           cr.rightqtty) CA
            WHERE S.DELETED = 0
                  AND C.CIFNO = AF.CIFNO
                  AND A.CDTYPE = 'AFMAST'
                  AND A.CDNAME = 'STATUS'
                  AND AF.STATUS = A.CDVAL
                  AND AF.AFLEVEL = 1
                  AND SE.type IN ('001','002','011','013','041','033','021','031','101','111','112','121','122','131','132','141','142','262','272','282')
                  AND S.AFACCTID = AF.AFACCTID
                  AND S.SECID = SE.SECID
                  AND SY.PARAMGRP = 'SYSTEM'
                  AND SY.PARAMNAME = 'BUSDATE'
                  AND (S.SECID = CA.SECID(+)
                       AND S.AFACCTID = CA.AFACCTID(+))
        )
        WHERE TRADEQTTY + RESTRICTEDQTTY + VOTINGREFQTTY + DIVIDENDREFQTTY + RETURNREFQTTY + OTHERREFQTTY + MORTAGEQTTY + BLOCKEDQTTY + SECUREDQTTY + WITHDRAWQTTY + TRANSFERQTTY + NETTINGQTTY + CAQTTY + LISTINGQTTY + RELISTINGQTTY + RECEIVINGQTTY + KEEPINGQTTY + ASSETVALUE + CUSTODYQTTY + ODBLOCKQTTY <> 0
    ) T
    WHERE T.HISTDATE = (SELECT TO_DATE(paramvalue, 'DD/MM/YYYY') FROM sysparams WHERE paramname = 'BUSDATE')
))
)
;
