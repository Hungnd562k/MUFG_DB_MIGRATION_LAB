CREATE OR REPLACE FORCE VIEW "V_DSB_T24_MSG" AS
SELECT  API.apiname, API."TRANSDATE", API.CCYCD,API.BRID, API."TRANSTIME",API."TRANSDESC",API."AMOUNT",API."ORGTRANSNUM",API."MODCODE",API."TRANID",API."BANKSRCACCOUNT",API."BANKDSCACCOUNT",API."REFERENNUMBER",API."FTNUMBER",
API."TRANSSTATUS", API.CREATED_DATE_T24 AS CREATED_DATE_T24,API."MSGID",API."ERRORT24",API."REFERENCENUMBER",API."FEE0ACCNUMBER",API."FEE0TYPE",API."FEE0CODE",API."FEE0AMOUNT",API."FEE1ACCNUMBER",API."FEE1TYPE",
API."FEE1CODE",API."FEE1AMOUNT", TRAN."DSBMODCODE",TRAN."MODCODE_TEXT",TRAN."TXDATE",TRAN."REFTRANID",TRAN."DSBTRANID",TRAN."AFACCTNO",TRAN."SYMBOL",TRAN."CREATED_BY",TRAN."MODIFIED_BY",TRAN."CASHACCOUNT",
API.IS_REVERT, API.service, api.serviceChannel  FROM (
     
    SELECT A.*, B.* FROM (
    SELECT  nvl( CCYCD , 'VND') CCYCD, BRID, TRANSDATE, TRANSTIME, TRANSDESC, AMOUNT, ORGTRANSNUM, SUBSTR(ORGTRANSNUM, 0,SPLITINDEX -1  ) MODCODE,  SUBSTR(ORGTRANSNUM, SPLITINDEX + 1, LENGTHORG ) TRANID ,
     BANKSRCACCOUNT,  BANKDSCACCOUNT,
    TRANSNUM AS REFERENNUMBER , CHAR30 AS FTNUMBER, CASE WHEN TRANSSTATUS = '5' THEN 'SUCCESS' ELSE 'ERROR' END    TRANSSTATUS,
    IS_REVERT
     FROM (
    SELECT  TRANSDATE, CCYCD, TRANSTIME, TRANSDESC,
           TRANSSTATUS, AMOUNT, SRCACCOUNT, BANKSRCACCOUNT,
           DSCACCOUNT, BANKDSCACCOUNT, ORGTRANSNUM,INSTR(ORGTRANSNUM, '|') SPLITINDEX, LENGTH(ORGTRANSNUM) LENGTHORG, TRANSNUM,      
            CHAR29, CHAR30 , CHAR05  BRID,  NVL(CHAR28, 'N') IS_REVERT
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
         a.json_sentcontent.feeList[1].amount as fee1amount, a.json_sentcontent.service as service,  a.json_sentcontent.serviceChannel  as serviceChannel
        from api_messages a where apiname ='C_CASATOCASA'
      union all
      select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24, 
       a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount , a.json_sentcontent.service as service,  a.json_sentcontent.serviceChannel  as serviceChannel
       from api_messages_hist a where apiname ='C_CASATOCASA'
          UNION ALL
       SELECT  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,    a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24, 
        a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount   ,'' as service,  ''  as serviceChannel
        from api_messages a where apiname ='C_TRANFERINTERNALBANK'
      union all
      select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.referenceNumber IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24, 
       a.json_sentcontent.referenceNumber as referenceNumber,a.json_sentcontent.feeList[0].accNumber as fee0accNumber,
          a.json_sentcontent.feeList[0].type as fee0type,  a.json_sentcontent.feeList[0].code as fee0code,
         a.json_sentcontent.feeList[0].amount as fee0amount,
         a.json_sentcontent.feeList[1].accNumber as fee1accNumber,
          a.json_sentcontent.feeList[1].type as fee1type,  a.json_sentcontent.feeList[1].code as fee1code,
         a.json_sentcontent.feeList[1].amount as fee1amount  ,'' as service,  ''  as serviceChannel
       from api_messages_hist a where apiname ='C_TRANFERINTERNALBANK'
       
       UNION ALL 
        select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.transactionId IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24, 
       a.json_sentcontent.referenceNumber as referenceNumber,'' as fee0accNumber,
         '' as fee0type,  '' as fee0code,
        '' as fee0amount,
         '' as fee1accNumber,
         '' as fee1type,  '' as fee1code,
        '' as fee1amount  ,'' as service,  ''  as serviceChannel
       from api_messages a where apiname ='C_CHARGECOLLECTION'
       
       UNION ALL 
        select  apiname, TO_CHAR(a.created_date , 'dd/MM/yyyy') as created_date_t24,  a.MSGID, CASE WHEN a.JSON_REVCONTENT.transactionId IS NOT NULL THEN 'success' ELSE  a.JSON_REVCONTENT END errorT24, 
       a.json_sentcontent.referenceNumber as referenceNumber,'' as fee0accNumber,
         '' as fee0type,  '' as fee0code,
        '' as fee0amount,
         '' as fee1accNumber,
         '' as fee1type,  '' as fee1code,
        '' as fee1amount  ,'' as service,  ''  as serviceChannel
       from api_messages_hist a where apiname ='C_CHARGECOLLECTION'
       
       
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
               WHEN  MODCODE = 'SE' THEN 'LUU KY'
               WHEN  MODCODE = 'CI' THEN 'TIEN'           
               END MODCODE_TEXT ,              
                TXDATE,  REFTRANID ,
          TO_CHAR(TRANID) DSBTRANID, A.AFACCTNO , A.SYMBOL, A.CREATED_BY,  A.MODIFIED_BY , AF.CASHACCOUNT FROM ( 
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
     SELECT  CASE WHEN A.TLTXCD IN ('6811', '6103') THEN 'FEE' ELSE 'SA' END MODCODE, A.TXDATE, TO_CHAR(A.ID) TRANID, A.AFACCTNO, '' SYMBOL,
     A.CREATED_BY, '' MODIFIED_BY, TO_NUMBER(A.REFTRANID) REFTRANID  FROM   BANKTRANSFER A WHERE A.DELETED = 0
     
     
     UNION ALL 
      SELECT 'SE' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM SETRAN WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL 
      SELECT 'SE' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO, SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM SETRANA WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
      UNION ALL 
      SELECT 'CI' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO,'' SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CITRAN WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     UNION ALL 
      SELECT 'CI' MODCODE,TXDATE, TO_CHAR(TRANID) TRANID, AFACCTNO,'' SYMBOL, CREATED_BY,  MODIFIED_BY , 0 REFTRANID   FROM CITRANA WHERE DELETED = 0 AND AFACCTNO IS NOT NULL
     
     
     
      UNION ALL 
     SELECT  CASE WHEN A.TLTXCD IN ('6811', '6103') THEN 'FEE' ELSE 'SA' END MODCODE, A.TXDATE, TO_CHAR(A.ID) TRANID, A.AFACCTNO, '' SYMBOL,
     A.CREATED_BY, '' MODIFIED_BY, TO_NUMBER(A.REFTRANID) REFTRANID  FROM   BANKTRANSFER_HIST A WHERE A.DELETED = 0

       ) A LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0 AND AF.STATUS = 2
         ) TRAN ON API.TRANID = TRAN.DSBTRANID AND API.MODCODE = TRAN.DSBMODCODE
     WHERE 1 = 1  
     ORDER BY  MSGID DESC
;
