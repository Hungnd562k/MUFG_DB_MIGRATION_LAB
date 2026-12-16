CREATE OR REPLACE FORCE VIEW "V_MNODMASTONLINE" AS
SELECT TXDATE,
       ORDERID,
       ODMAST.AFACCTID AFACCTID,
       ODMAST.AFACCTNO AFACCTNO,
       ODTYPE,
       SECID,
       SYMBOL,
       ORDERPRICE,
       ORDERQTTY,
       EXECQTTY,
       EXECAMT,
       FEEACR,
       (CASE
           WHEN NVL ( (SELECT COUNT (1)
                         FROM mnorderonline
                        WHERE ORDERID = ODMAST.ORDERID), 0
                ) > 0
           THEN
              'Y'
           ELSE
              'N'
        END)
          STATUS
  FROM odmast, (SELECT afacctid
                  FROM afmast
                 WHERE aflevel = 1 AND deleted = 0) af
 WHERE ODMAST.AFACCTID = AF.AFACCTID AND FEEACR > 0
;
