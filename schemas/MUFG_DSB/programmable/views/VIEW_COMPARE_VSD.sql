CREATE OR REPLACE FORCE VIEW "VIEW_COMPARE_VSD" AS
select AFACCTID AFACCTNO,
       FULLNAME AFNAME,
       SECID SYMBOL,
       (  NVL (TRADEQTTY, 0)
        + NVL (VOTINGREFQTTY, 0)
        + NVL (DIVIDENDREFQTTY, 0)
        + NVL (RETURNREFQTTY, 0)
        + NVL (OTHERREFQTTY, 0)
        + NVL (BLOCKEDQTTY, 0)
        + NVL (ODBLOCKQTTY, 0)
        + NVL (SECUREDQTTY, 0)
        + NVL (WITHDRAWQTTY, 0)
        + NVL (TRANSFERQTTY, 0))
          GD,

          (NVL (LISTINGQTTY, 0)
        + NVL (RELISTINGQTTY, 0))
          CGD,

          (NVL (MORTAGEQTTY, 0)) CC,

           NVL (NETTINGQTTY, 0) CTT,

           (NVL (RESTRICTEDQTTY, 0)) HCCN
from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID"
  FROM (SELECT *
          FROM (SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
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
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0
                               AND CM.DELETED = 0
                               --AF.AFLEVEL = 1
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.aflevel = 1
                      AND SE.type in ('001','002','011','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID(+) = CA.SECID
                            AND S.AFACCTID(+) = CA.AFACCTID)
                UNION
                SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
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
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0

                               AND CM.DELETED = 0
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.AFLEVEL = 1
                      AND SE.type in ('001','002','011','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID = CA.SECID(+)
                            AND S.AFACCTID = CA.AFACCTID(+))
                UNION
                SELECT S.HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       0 ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       S.CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SEMAST_HIST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                                              AND AF.AFLEVEL = 1
                                             AND SE.type in ('001','002','011','013','041','033','021','031')
                       AND AF.STATUS = A.CDVAL
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID)
         WHERE   TRADEQTTY
               + RESTRICTEDQTTY
               + VOTINGREFQTTY
               + DIVIDENDREFQTTY
               + RETURNREFQTTY
               + OTHERREFQTTY
               + MORTAGEQTTY
               + BLOCKEDQTTY
               + SECUREDQTTY
               + WITHDRAWQTTY
               + TRANSFERQTTY
               + NETTINGQTTY
               + CAQTTY
               + LISTINGQTTY
               + RELISTINGQTTY
               + RECEIVINGQTTY
               + KEEPINGQTTY
               + ASSETVALUE
               + CUSTODYQTTY
               + ODBLOCKQTTY <> 0) T
 WHERE 0 = 0 AND T.HISTDATE = ( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )
)
;
