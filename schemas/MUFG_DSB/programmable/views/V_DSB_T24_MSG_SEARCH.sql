CREATE OR REPLACE FORCE VIEW "V_DSB_T24_MSG_SEARCH" AS
SELECT AA."APINAME",AA."TRANSDATE",AA."CCYCD",AA."BRID",AA."TRANSTIME",AA."TRANSDESC",AA."AMOUNT",AA."ORGTRANSNUM",AA."MODCODE",AA."TRANID",AA."BANKSRCACCOUNT",AA."BANKDSCACCOUNT",AA."REFERENNUMBER",AA."FTNUMBER",AA."TRANSSTATUS",AA."CREATED_DATE_T24",AA."MSGID",AA."ERRORT24",AA."REFERENCENUMBER",AA."FEE0ACCNUMBER",AA."FEE0TYPE",AA."FEE0CODE",AA."FEE0AMOUNT",AA."FEE1ACCNUMBER",AA."FEE1TYPE",AA."FEE1CODE",AA."FEE1AMOUNT",AA."DSBMODCODE",AA."MODCODE_TEXT",AA."TXDATE",AA."REFTRANID",AA."DSBTRANID",AA."AFACCTNO",AA."SYMBOL",AA."CREATED_BY",AA."MODIFIED_BY",AA."IS_REVERT",AA."FEE_BANKACCOUNT",AA."CASHACCOUNT",AA."CASHACCOUNT_LEVEL1",AA."FEE_BANKACCOUNT_LEVEL1",
API_ACC1.currency CASHACCOUNT_CURRENCY  ,
API_ACC2.currency FEE_BANKACCOUNT_CURRENCY,
API_ACC3.currency CASHACCOUNT_LEVEL1_CURRENCY,
API_ACC4.currency FEE_BANKACCOUNT_LEVEL1_CURRENCY,
CASE WHEN AA.MODCODE IN ('FEE', 'PAYLOANFEE') THEN COALESCE(fee_bankaccount_LEVEL1, CASHACCOUNT_LEVEL1, FEE_BANKACCOUNT, CASHACCOUNT )
ELSE COALESCE(CASHACCOUNT_LEVEL1, CASHACCOUNT )
END BANKACCOUNT_PAY
FROM (

SELECT  API.apiname, API."TRANSDATE", API.CCYCD,API.BRID, API."TRANSTIME",API."TRANSDESC",API."AMOUNT",API."ORGTRANSNUM",API."MODCODE",API."TRANID",API."BANKSRCACCOUNT",API."BANKDSCACCOUNT",API."REFERENNUMBER",
 nvl(API.FTNUMBER, API.transactionId ) FTNUMBER,
API."TRANSSTATUS", TO_DATE(API.CREATED_DATE_T24 , 'dd/MM/yyyy') AS CREATED_DATE_T24,API."MSGID",API."ERRORT24",API."REFERENCENUMBER",API."FEE0ACCNUMBER",API."FEE0TYPE",API."FEE0CODE",API."FEE0AMOUNT",API."FEE1ACCNUMBER",API."FEE1TYPE",
API."FEE1CODE",API."FEE1AMOUNT", TRAN."DSBMODCODE",TRAN."MODCODE_TEXT",TRAN."TXDATE",TRAN."REFTRANID",TRAN."DSBTRANID",TRAN."AFACCTNO",TRAN."SYMBOL",TRAN."CREATED_BY",TRAN."MODIFIED_BY",
API.IS_REVERT, fee_bankaccount,
  CASHACCOUNT,
CASHACCOUNT_LEVEL1, fee_bankaccount_LEVEL1
 FROM (
     
    SELECT A.*, B.* FROM (
    SELECT  nvl( CCYCD , 'VND') CCYCD, BRID, TRANSDATE, TRANSTIME, TRANSDESC, AMOUNT, ORGTRANSNUM, SUBSTR(ORGTRANSNUM, 0,SPLITINDEX -1  ) MODCODE,  SUBSTR(ORGTRANSNUM, SPLITINDEX + 1, LENGTHORG ) TRANID ,
     BANKSRCACCOUNT,  BANKDSCACCOUNT,
    TRANSNUM AS REFERENNUMBER , CHAR30 AS FTNUMBER, CASE WHEN TRANSSTATUS = '5' THEN 'SUCCESS' ELSE 'ERROR' END    TRANSSTATUS,
    IS_REVERT
     FROM (
    SELECT  TRANSDATE, CCYCD, TRANSTIME, TRANSDESC,
           TRANSSTATUS, AMOUNT, SRCACCOUNT, BANKSRCACCOUNT,
           DSCACCOUNT, BANKDSCACCOUNT, ORGTRANSNUM,INSTR(ORGTRANSNUM, '|') SPLITINDEX, LENGTH(ORGTRANSNUM) LENGTHORG, TRANSNUM,
            CHAR29, CHAR30 , CHAR05  BRID, NVL(CHAR28, 'N') IS_REVERT
           FROM TLLOGBANKOUT
    UNION ALL
    SELECT TRANSDATE, CCYCD, TRANSTIME, TRANSDESC,
           TRANSSTATUS, AMOUNT, SRCACCOUNT, BANKSRCACCOUNT,
           DSCACCOUNT, BANKDSCACCOUNT, ORGTRANSNUM, INSTR(ORGTRANSNUM, '|') SPLITINDEX, LENGTH(ORGTRANSNUM) LENGTHORG, TRANSNUM,
           CHAR29, CHAR30,  CHAR05  BRID, NVL(CHAR28, 'N') IS_REVERT
           FROM TLLOGBANKOUTHIST
    ) A
    ) A  LEFT JOIN

     (
     
    SELECT * FROM (
    SELECT apiname,  TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,    a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
        a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount   ,
          a.JSON_REVCONTENT.transactionId  transactionId
        from api_messages a where apiname ='C_CASATOCASA'
      union all
      select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
       a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount ,
          a.JSON_REVCONTENT.transactionId  transactionId
       from api_messages_hist a where apiname ='C_CASATOCASA'
          UNION ALL
       SELECT  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,    a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
        a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount,
          a.JSON_REVCONTENT.transactionId  transactionId
        from api_messages a where apiname ='C_TRANFERINTERNALBANK'
      union all
      select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
       a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount,
          a.JSON_REVCONTENT.transactionId  transactionId
       from api_messages_hist a where apiname ='C_TRANFERINTERNALBANK'
       
       UNION ALL
        select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.transactionId IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
       a.json_sentcontent.referenceNumber as referenceNumber,'' as fee0accNumber,
         '' as fee0type,  '' as fee0code,
        '' as fee0amount,
         '' as fee1accNumber,
         '' as fee1type,  '' as fee1code,
        '' as fee1amount ,
         a.JSON_REVCONTENT.transactionId transactionId
       from api_messages a where apiname ='C_CHARGECOLLECTION'
       
       UNION ALL
        select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.transactionId IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
       a.json_sentcontent.referenceNumber as referenceNumber,'' as fee0accNumber,
         '' as fee0type,  '' as fee0code,
        '' as fee0amount,
         '' as fee1accNumber,
         '' as fee1type,  '' as fee1code,
        '' as fee1amount,
         a.JSON_REVCONTENT.transactionId transactionId
       from api_messages_hist a where apiname ='C_CHARGECOLLECTION'
       
        UNION ALL
        select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.transactionId IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24,
       a.json_sentcontent.referenceNumber as referenceNumber,'' as fee0accNumber,
         '' as fee0type,  '' as fee0code,
        '' as fee0amount,
         '' as fee1accNumber,
         '' as fee1type,  '' as fee1code,
        '' as fee1amount,
         a.JSON_REVCONTENT.transactionId transactionId
       from api_messages_ext a where apiname ='C_THUCHIENNOPRUTTIEN'
       
       
       ORDER BY MSGID desc
    )
     ) B ON A.REFERENNUMBER = B.referenceNumber
     )
     API LEFT  JOIN
     (
          SELECT MODCODE DSBMODCODE,
          CASE WHEN  MODCODE = 'CA' THEN 'THUC HIEN QUYEN'
               WHEN  MODCODE = 'GL' THEN 'GL CUOI NGAY'
               WHEN  MODCODE = 'OD' THEN 'THANH TOAN'
               WHEN  MODCODE = 'ODCITAD' THEN 'THANH TOAN CITAD'
               WHEN  MODCODE = 'FEE' THEN 'PHI'
               WHEN  MODCODE = 'PAYLOANFEE' THEN 'NO PHI'
               WHEN  MODCODE = 'GLLOANFEE' THEN 'SINH NO PHI'
               WHEN  MODCODE = 'SE' THEN 'LUU KY'
               WHEN  MODCODE = 'CI' THEN 'TIEN'
               ELSE 'OTHER'
               END MODCODE_TEXT ,
                TXDATE,  REFTRANID ,
          TO_CHAR(TRANID) DSBTRANID, A.AFACCTNO , A.SYMBOL, A.CREATED_BY,  A.MODIFIED_BY , AF.CASHACCOUNT, AF.fee_bankaccount, AFLVEL1.CASHACCOUNT CASHACCOUNT_LEVEL1, AFLVEL1.fee_bankaccount fee_bankaccount_LEVEL1 FROM (
     SELECT 'OD' MODCODE,SETTLEDATE TXDATE, TO_CHAR(STSCHDID)  AS TRANID, AFACCTNO , SYMBOL, CREATED_BY,  MODIFIED_BY,   0 REFTRANID  FROM STSCHD WHERE DELETED = 0
     UNION ALL
     SELECT 'OD' MODCODE, SETTLEDATE TXDATE, TO_CHAR(STSCHDID) AS TRANID, AFACCTNO , SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID  FROM STSCHD_HIST WHERE DELETED = 0
     UNION ALL
     SELECT 'CA' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CATRAN WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL
     SELECT 'CA' MODCODE, TXDATE,TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CATRANA WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL
     SELECT 'GL' MODCODE, TXDATE, TO_CHAR(TRANID) TRANID, B.AFACCTNO, A.SYMBOL, 'SYS' CREATED_BY, 'SYS'  MODIFIED_BY, REFTRANID  FROM VPB_DAYEND_OGL A LEFT JOIN AFMAST B ON A.AFACCTID = B.AFACCTID WHERE A.STATUS = 'A'
     UNION ALL
     SELECT 'GL' MODCODE, TXDATE, TO_CHAR(TRANID) TRANID, B.AFACCTNO, A.SYMBOL, 'SYS' CREATED_BY, 'SYS'  MODIFIED_BY, REFTRANID  FROM VPB_DAYEND_OGL_HIST A  LEFT JOIN AFMAST B ON A.AFACCTID = B.AFACCTID WHERE A.STATUS = 'A'
     UNION ALL
     SELECT  'ODCITAD' MODCODE, A.TXDATE, A.IDENTIFY_ID TRANID, OD.AFACCTNO, OD.SYMBOL, OD.CREATED_BY, OD.MODIFIED_BY, 0 REFTRANID FROM TPCP_THUCHIENHTHANHTOAN A INNER JOIN ODMAST OD ON OD.ORDERID = A.ORDERID WHERE A.DELETED = 0
     UNION ALL
     SELECT  'ODCITAD' MODCODE, A.TXDATE, A.IDENTIFY_ID TRANID, OD.AFACCTNO, OD.SYMBOL, OD.CREATED_BY, OD.MODIFIED_BY , 0 REFTRANID  FROM TPCP_THUCHIENHTHANHTOAN_HIST A INNER JOIN ODMAST_HIST OD ON OD.ORDERID = A.ORDERID WHERE A.DELETED = 0
    
     UNION ALL
      SELECT 'SE' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM SETRAN WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL
      SELECT 'SE' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM SETRANA WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
      UNION ALL
      SELECT 'CI' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO,'' SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CITRAN WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL
      SELECT 'CI' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO,'' SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CITRANA WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     
     UNION ALL
     SELECT  CASE WHEN  A.TLTXCD = '6103' THEN 'FEE' WHEN  A.TLTXCD = '6811' THEN 'PAYLOANFEE'   WHEN  A.TLTXCD = '6812' THEN 'GLLOANFEE' ELSE 'OTHER'   END  MODCODE,
      A.TXDATE, TO_CHAR(A.ID) TRANID, A.AFACCTNO, '' SYMBOL,
     A.CREATED_BY, '' MODIFIED_BY, TO_NUMBER(A.REFTRANID) REFTRANID  FROM   BANKTRANSFER A WHERE A.DELETED = 0
     
      UNION ALL
     SELECT  CASE WHEN  A.TLTXCD = '6103' THEN 'FEE' WHEN  A.TLTXCD = '6811' THEN 'PAYLOANFEE'   WHEN  A.TLTXCD = '6812' THEN 'GLLOANFEE'  ELSE 'OTHER'  END  MODCODE,
      A.TXDATE, TO_CHAR(A.ID) TRANID, A.AFACCTNO, '' SYMBOL,
     A.CREATED_BY, '' MODIFIED_BY, TO_NUMBER(A.REFTRANID) REFTRANID  FROM   banktransfer_hist A WHERE A.DELETED = 0

     UNION ALL
     SELECT  A.TYPE_VCB   MODCODE,
      A.TXDATE, TO_CHAR(A.TRANID) TRANID, A.AFACCTNO, '' SYMBOL,
     A.CREATED_BY, '' MODIFIED_BY, TO_NUMBER(A.RESULTCODE) REFTRANID  FROM   nop_rut_nhtt_vcb A WHERE A.DELETED = 0
       ) A LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0 AND AF.STATUS = 2
       LEFT JOIN AFMAST AFLVEL1 ON AF.refafacctid =  AFLVEL1.AFACCTID
         ) TRAN ON API.TRANID = TRAN.DSBTRANID AND API.MODCODE = TRAN.DSBMODCODE
     WHERE 1 = 1 AND TRAN.DSBMODCODE NOT IN ('EXP_REV')
     ORDER BY  MSGID DESC
 ) AA LEFT JOIN api_account_balance API_ACC1 ON AA.CASHACCOUNT = API_ACC1.accountnumber
 LEFT JOIN api_account_balance API_ACC2 ON AA.FEE_BANKACCOUNT = API_ACC2.accountnumber
 LEFT JOIN api_account_balance API_ACC3 ON AA.CASHACCOUNT_LEVEL1 = API_ACC3.accountnumber
 LEFT JOIN api_account_balance API_ACC4 ON AA.FEE_BANKACCOUNT_LEVEL1 = API_ACC4.accountnumber
;
