CREATE OR REPLACE PACKAGE pkg_batch_fee_email
  IS


  /*
--

-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- HungTD   03/06/2025,sua cach lay data phi ky so


*/


  c_round_number NUMBER := 2;

 PROCEDURE PROC_FEE_SET_DATA_TO_SIGN
 (
  P_RETURN IN OUT NUMBER
 );


 PROCEDURE PROC_EMAIL_SIGN_UPDATE
 (
  P_RETURN IN OUT NUMBER,
  P_TRANID IN NUMBER,
  P_REF_TABLE IN VARCHAR2,
  P_STATUS IN VARCHAR2,
  P_HTML_FILE IN VARCHAR2,
  P_XML_FILE IN VARCHAR2,
  P_USER_ID IN VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_BANKACCOUNT IN VARCHAR2,
  P_TRADINGCODE IN VARCHAR2,
  P_EMAIL IN VARCHAR2,
  P_CIFNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR,
  P_AMOUNT IN NUMBER,
  P_HTML_CONTENT IN CLOB,
  P_AMOUNT_CURRENCY IN VARCHAR2
 );
  PROCEDURE PROC_FEE_GET_DATA_EMAIL
 (
  P_RETURN IN OUT NUMBER,
  P_CURSOR OUT PKG_COMMON.TCURSOR,
  P_CURSOR_DETAIL OUT  PKG_COMMON.TCURSOR
 );

 PROCEDURE PROC_GET_FEE_EDIT_SEND_EMAIL
(
 P_TRANID IN NUMBER,
 P_CURSOR OUT PKG_COMMON.TCURSOR
);

PROCEDURE PROC_EMAIL_LOAN_FEE
(
  P_RETURN IN OUT NUMBER,
  P_USER_ID IN VARCHAR2,
  P_BANKTRANSFER_ID IN VARCHAR2
);


END;
/

CREATE OR REPLACE PACKAGE BODY pkg_batch_fee_email
IS


 PROCEDURE PROC_FEE_SET_DATA_TO_SIGN
 (
  P_RETURN IN OUT NUMBER
 )
 IS
 V_BUSDATE DATE := F_BUSDATE;
 V_MAX_FEEDATE DATE;
 V_COUNT NUMBER;

 strStartTime VARCHAR2(30);
 strStopTime VARCHAR2(30);
 V_NEXTDATE DATE;
 V_LASTDATE DATE;
 V_FISTDATE VARCHAR2(20);

 BEGIN
    P_RETURN := 0;

     SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
   SELECT TO_DATE(A.PARAMVALUE, 'DD/MM/YYYY') INTO  V_NEXTDATE FROM SYSPARAMS A WHERE A.PARAMNAME = 'NEXTDATE';
  V_LASTDATE :=  LAST_DAY(V_BUSDATE);
   V_FISTDATE := '01/' ||  TO_CHAR(V_BUSDATE, 'MM/YYYY') ;
   IF LAST_DAY(V_NEXTDATE) <=  V_LASTDATE THEN
   -- NEU KHONG PHAI CUOI THANG THI BO QUA LUON
         SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'BATCH_FEE_OFM_EMAIL', 'C', strStartTime, strStopTime);
        P_RETURN := 0;
      RETURN ;
   END IF;

   SELECT COUNT(0) INTO V_COUNT FROM BATCHSTS A WHERE A.BCHDATE = V_BUSDATE AND A.BCHMDL = 'BATCH_FEE_OFM_EMAIL';
   IF V_COUNT > 0 THEN
      P_RETURN := 0;
      RETURN;
   END IF;


    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
    SELECT COUNT(0) INTO V_COUNT FROM BATCHSTS A WHERE A.BCHDATE = V_BUSDATE AND A.BCHMDL = 'BATCH_FEE_OFM_EMAIL';
   IF V_COUNT > 0 THEN
      P_RETURN := 0;
      RETURN;
   END IF;


    SELECT NVL(MAX(A.TXDATE), V_BUSDATE - 1 ) INTO V_MAX_FEEDATE FROM FEETRAN_PAYMENT A WHERE A.STATUS = 'N' AND A.DELETED = 0  AND NVL(A.NUM07,0) = 0;

    IF V_BUSDATE <= V_MAX_FEEDATE THEN
    -- NEU CO DL MOI THI MOI LAY
        UPDATE  FEETRAN_PAYMENT A SET A.NUM07 = 1
        WHERE   A.DELETED = 0 AND A.STATUS = 'N' AND A.TXDATE = V_MAX_FEEDATE AND NVL(A.NUM07,0) = 0 ;
      ELSE
      --   KHONG CO DU LIEU
        P_RETURN := -2;
    END IF;

    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

     INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
     VALUES ( V_BUSDATE , 'BATCH_FEE_OFM_EMAIL', 'C', strStartTime, strStopTime);

  EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 END;


 PROCEDURE PROC_FEE_GET_DATA_EMAIL_OLD
 (
  P_RETURN IN OUT NUMBER,
  P_CURSOR OUT PKG_COMMON.TCURSOR,
  P_CURSOR_DETAIL OUT  PKG_COMMON.TCURSOR
 )
 IS
 V_BUSDATE DATE := F_BUSDATE;
 V_MAX_FEEDATE DATE;
 BEGIN
    P_RETURN := 0;
    SELECT NVL(MAX(A.TXDATE), V_BUSDATE - 1 ) INTO V_MAX_FEEDATE FROM FEETRAN_PAYMENT A WHERE A.STATUS = 'N' AND A.DELETED = 0 ;

    IF V_BUSDATE <= V_MAX_FEEDATE THEN
    -- NEU CO DL MOI THI MOI LAY
       P_RETURN := 0;
       OPEN P_CURSOR FOR SELECT A.AFACCTNO || '_' ||   TO_CHAR(MAX(TXDATE),'MMYYYY' ) AS  TRANID,    TO_CHAR(MAX(TXDATE),'MMYYYY' ) TXMONTH, A.AFACCTNO, AFMAST.AFNAME, CFMAST.EMAIL,
       CFMAST.CIFNO, AFMAST.TRADINGCODE, A.BANKACCOUNT, A.CURRENCY,
        SUM(AMOUNT) AMOUNT FROM FEETRAN_PAYMENT A
        INNER JOIN AFMAST ON A.AFACCTNO = AFMAST.AFACCTNO AND AFMAST.DELETED = 0
        INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0
        WHERE A.DELETED = 0 AND A.STATUS = 'N' AND A.TXDATE = V_MAX_FEEDATE AND NVL(A.NUM07,0) = 1
         GROUP BY A.AFACCTNO, AFMAST.AFACCTNO, AFMAST.AFNAME,CFMAST.EMAIL, CFMAST.CIFNO, AFMAST.TRADINGCODE,
         A.BANKACCOUNT, A.CURRENCY;

      OPEN P_CURSOR_DETAIL FOR   SELECT  TRANID, A.AFACCTNO,  AMOUNT, A.CHARGECODE, A.TXDESC FROM FEETRAN_PAYMENT A
        WHERE A.DELETED = 0 AND A.STATUS = 'N' AND A.TXDATE = V_MAX_FEEDATE AND NVL(A.NUM07,0) = 1 ;
      ELSE
      --   KHONG CO DU LIEU
        P_RETURN := -2;
    END IF;

  EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 END;



 PROCEDURE PROC_EMAIL_SIGN_UPDATE
 (
  P_RETURN IN OUT NUMBER,
  P_TRANID IN NUMBER,
  P_REF_TABLE IN VARCHAR2,
  P_STATUS IN VARCHAR2,
  P_HTML_FILE IN VARCHAR2,
  P_XML_FILE IN VARCHAR2,
  P_USER_ID IN VARCHAR2,
  P_AFACCTNO IN VARCHAR2,
  P_BANKACCOUNT IN VARCHAR2,
  P_TRADINGCODE IN VARCHAR2,
  P_EMAIL IN VARCHAR2,
  P_CIFNO IN VARCHAR2,
  P_TXMONTH IN VARCHAR,
  P_AMOUNT IN NUMBER,
  P_HTML_CONTENT IN CLOB,
  P_AMOUNT_CURRENCY IN VARCHAR2
 )
 IS
 V_CURRENCY VARCHAR2(10) := 'VND';
 V_COUNT NUMBER;
 V_CONTENT VARCHAR2(4000);
 V_TITLE VARCHAR2(200);
 V_URL_DOWNLOAD VARCHAR2(500);
 V_URL_DOWNLOAD_XML VARCHAR2(500);
 V_URL_DOWNLOAD_HTML VARCHAR2(500);
 V_XML_PATCH VARCHAR2(500) ;
 V_FEE_COLLECTION_DAY VARCHAR2(20);
 V_DUEDATE VARCHAR2(20);
 BEGIN

 --SELECT TO_CHAR( MAX(TXDATE) + 1, 'MMYYYY' )  INTO  V_DATE_TMP FROM  FEETRAN_PAYMENT   A WHERE A.STATUS = 'N' AND NVL(A.DELETED,0) = 0;
 SELECT NVL(FEE_COLLECTION_DAY,'10')|| '/' INTO V_FEE_COLLECTION_DAY FROM AFMAST WHERE AFACCTNO = P_AFACCTNO;
 V_DUEDATE := V_FEE_COLLECTION_DAY|| P_TXMONTH;
 V_DUEDATE := TO_CHAR(f_get_busdate (ADD_MONTHS( TO_DATE(V_DUEDATE, 'DD/MM/YYYY'), 1) ), 'DD/MM/YYYY');

  PKG_LOG.LOGMSG('PROC_EMAIL_SIGN_UPDATE:P_TRANID: ' || P_TRANID || ',P_STATUS:' || P_STATUS || ' P_HTML_FILE:' || P_HTML_FILE || ',P_XML_FILE:' ||
  P_XML_FILE || ',P_EMAIL:' || P_EMAIL ||',P_AFACCTNO:'|| P_AFACCTNO || ',P_AMOUNT:' || P_AMOUNT );

  SELECT COUNT(0) INTO V_COUNT FROM API_ACCOUNT_BALANCE A WHERE A.ACCOUNTNUMBER =  P_BANKACCOUNT;

BEGIN

 SELECT A.CURRENCY INTO V_CURRENCY FROM API_ACCOUNT_BALANCE A WHERE A.ACCOUNTNUMBER =  P_BANKACCOUNT;
   EXCEPTION
       WHEN OTHERS  THEN
       V_CURRENCY := 'VND';
END;

 SELECT A.PARAMVALUE INTO V_URL_DOWNLOAD FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME IN ( 'API_DOMAIN' );

  V_URL_DOWNLOAD_XML := V_URL_DOWNLOAD || '/api/home/download_allfile?documentID=' || P_XML_FILE;
  V_URL_DOWNLOAD_HTML := V_URL_DOWNLOAD || '/api/home/download_allfile?documentID=' || P_HTML_FILE;
  P_RETURN := 0;

  SELECT COUNT(0) INTO V_COUNT FROM FEE_EMAIL_SIGN A WHERE A.TRANID = P_TRANID AND A.REF_TABLE_NAME = P_REF_TABLE;
  IF V_COUNT = 0 THEN
    INSERT INTO FEE_EMAIL_SIGN( TRANID,  REF_TABLE_NAME, HTML_FILE, XML_FILE, CREATED_DATE, STATUS, DELETED, CREATED_BY)
    VALUES (
     P_TRANID, P_REF_TABLE, P_HTML_FILE, P_XML_FILE, SYSDATE, P_STATUS, 0, P_USER_ID
    );
  ELSE
    UPDATE FEE_EMAIL_SIGN A SET   HTML_FILE = CASE WHEN  LENGTH(P_HTML_FILE) > 0 THEN P_HTML_FILE ELSE  HTML_FILE END ,
     XML_FILE =  CASE WHEN  LENGTH(P_XML_FILE) > 0 THEN P_XML_FILE ELSE  XML_FILE END ,
     A.MODIFIED_DATE = SYSDATE, STATUS = P_STATUS, MODIFIED_BY = P_USER_ID
    WHERE A.TRANID = P_TRANID AND A.REF_TABLE_NAME = P_REF_TABLE;


  END IF;

BEGIN
   UPDATE    FEETRAN_PAYMENT A SET A.NUM07 = 2
    WHERE   A.DELETED = 0 AND  NVL(A.NUM07,0) = 1 AND  A.AFACCTNO || '_' ||   TO_CHAR(TXDATE,'MMYYYY' ) =  P_TRANID ;

  EXCEPTION
       WHEN OTHERS  THEN

         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 END;

    -- THUC HIEN SINH DL VAO BANG EMAIL

    FOR VC IN (
     SELECT AF.AFACCTID, AF.AFNAME, CF.EMAIL, AF.CIFNO FROM AFMAST AF
     INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO AND CF.DELETED = 0
      WHERE AF.AFACCTNO =  P_AFACCTNO AND AF.DELETED = 0
    )
    LOOP

         V_TITLE := 'Thông báo thu phí Dịch vụ chứng khoán '|| F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') || '/' ||  F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') ||  ' Securities Services Fee Notice ' || P_TXMONTH ;

          V_CONTENT := '<!DOCTYPE html>
          <html lang="en">
          <head>
          <meta charset="UTF-8">
            <title'|| V_TITLE || '</title> ';
         V_CONTENT :=  V_CONTENT || '<body>';

         V_CONTENT :=   V_CONTENT || '<div>';
       V_CONTENT :=  V_CONTENT || '<style>  .total{   max-width: 900px;   text-align: justify;   }   .logo{ text-align: right;   } .logo img{ max-width:200px  </style>';
         V_CONTENT :=  V_CONTENT || '<div class="total">';
         V_CONTENT :=  V_CONTENT || '<div class="logo">';
         --V_CONTENT :=  V_CONTENT || '    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="">';
         V_CONTENT :=  V_CONTENT || '</div>';
         V_CONTENT :=  V_CONTENT || '<div class="content">';
         V_CONTENT :=  V_CONTENT || '<p> Kính thưa Quý khách, '|| vc.AFNAME || '</p> ';
         V_CONTENT :=  V_CONTENT || '<p> '||  F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL') ||' xin trân trọng gửi đến Quý khách Thông báo thu phí dịch vụ lưu ký chứng khoán tháng ' || P_TXMONTH || ' được đính kèm theo email này.</p> ';
         IF V_CURRENCY = 'VND' THEN
            V_CONTENT :=  V_CONTENT || '<p> Số tiền phí cần thanh toán: '|| TO_CHAR(P_AMOUNT, '9,999,999,9999,999,999,999')  || V_CURRENCY  ||' </p>';
          ELSE
            V_CONTENT :=  V_CONTENT || '<p> Số tiền phí cần thanh toán: '|| TO_CHAR(P_AMOUNT, '9,999,999,9999,999,999,999.00')  || V_CURRENCY  ||' </p>';
         END IF;

         V_CONTENT :=  V_CONTENT || ' <p> Hạn thanh toán: '|| V_DUEDATE ||'</p>';
         V_CONTENT :=  V_CONTENT || '<p>Thư điện tử này được gửi ra từ hệ thống tự động. Quý khách vui lòng không trả lời thư điện tử này. </p> ';
         V_CONTENT :=  V_CONTENT || ' <p> Trong trường hợp Quý khách có bất kỳ thắc mắc hoặc yêu cầu nào liên quan đến Thông báo thu phí này, vui lòng liên hệ với chúng tôi qua email '|| F_GETVALUES_SYSPARAM('CONFIG_TEMP', 'EMAIL_CUSTODY_BANK')  ||' để được hỗ trợ.</p>';
         V_CONTENT :=  V_CONTENT || ' <p> Trân trọng,</p>';
         V_CONTENT :=  V_CONTENT || ' <p>'||  F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_FULL') ||'</p>';
         V_CONTENT :=  V_CONTENT || ' </div>';
         V_CONTENT :=  V_CONTENT || ' <hr style="width: 100%; border-top: 2px solid black;">';
         V_CONTENT :=  V_CONTENT || ' <div class="content">';
         V_CONTENT :=  V_CONTENT || ' <p>Dear Valued Customer,  '|| vc.AFNAME || '</p> ';
         V_CONTENT :=  V_CONTENT || '<p>Your '|| F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') ||' Custody services fee notice for the month ' || P_TXMONTH || ' is available. Your e-notice is attached to this email.</p> ';
         IF V_CURRENCY = 'VND' THEN
            V_CONTENT :=  V_CONTENT || '<p> Fee amount: '||  TO_CHAR(P_AMOUNT,  '9,999,999,9999,999,999,999')  || V_CURRENCY ||' </p>';
          ELSE
            V_CONTENT :=  V_CONTENT || '<p> Fee amount: '||  TO_CHAR(P_AMOUNT,  '9,999,999,9999,999,999,999.00')  || V_CURRENCY ||' </p>';
         END IF;


         V_CONTENT :=  V_CONTENT || ' <p>Payment Due Date: '|| V_DUEDATE ||'</p> ';
         V_CONTENT :=  V_CONTENT || ' <p> This is an auto-generated email. Please do not reply to this email.</p>';
         V_CONTENT :=  V_CONTENT || '  <p> If you have any question or request relating to your e-notice, please contact us via '|| F_GETVALUES_SYSPARAM('CONFIG_TEMP', 'EMAIL_CUSTODY_BANK')  ||' for support.</p>';
         V_CONTENT :=  V_CONTENT || '   <p>Yours faithfully,</p>';
         V_CONTENT :=  V_CONTENT || '   <p>'|| F_GETVALUES_SYSPARAM('BANK_CONFIG', 'BANK_NAME_SHORT') ||'</p>';
         V_CONTENT :=  V_CONTENT || '  </div>
                                  </div>';
         V_CONTENT :=  V_CONTENT || '<div class="linkdownload">';
         V_CONTENT :=  V_CONTENT || ' <div class="file-attach" style="width:100%;float:left; margin:20px 0px">';
         V_CONTENT :=  V_CONTENT || '  <a href="'|| V_URL_DOWNLOAD_XML || '" target="_blank">  Download tệp xml đã ký số/ Download the signed XML file. </a> <br>';
         V_CONTENT :=  V_CONTENT || ' <a href="'||  V_URL_DOWNLOAD_HTML  ||'" target="_blank">  Download tệp html/ Download the html file. </a>';
         V_CONTENT :=  V_CONTENT || '</div>
                                   </div>
                                 </div>';
         V_CONTENT := V_CONTENT || '</div>';

        V_CONTENT := V_CONTENT || '</body></html>';
         IF LENGTH(VC.EMAIL) > 0 THEN
            PKG_LOG.LOGMSG('PROC_EMAIL_SIGN_UPDATE:GUI EMAIL P_TRANID:' || P_TRANID || ', P_STATUS:' || P_STATUS || ', EMAIL:'  || VC.EMAIL, 'FEE_SIGN' );

             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
              VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, VC.AFACCTID, VC.CIFNO, NULL, P_EMAIL , TRUNC(SYSDATE), 'FEE',V_CONTENT, 'N' ,NULL, V_TITLE) ;
        END IF;
    END LOOP;



   EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;



 PROCEDURE PROC_FEE_GET_DATA_EMAIL
 (
  P_RETURN IN OUT NUMBER,
  P_CURSOR OUT PKG_COMMON.TCURSOR,
  P_CURSOR_DETAIL OUT  PKG_COMMON.TCURSOR
 )
 IS
 V_BUSDATE DATE := F_BUSDATE;
 V_MAX_FEEDATE DATE;
 strStartTime VARCHAR2(30);
 strStopTime VARCHAR2(30);
 V_NEXTDATE DATE;
 V_LASTDATE DATE;
 V_FISTDATE VARCHAR2(20);
 V_COUNT NUMBER;
 BEGIN
    P_RETURN := 0;

/*     SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
   SELECT TO_DATE(A.PARAMVALUE, 'DD/MM/YYYY') INTO  V_NEXTDATE FROM SYSPARAMS A WHERE A.PARAMNAME = 'NEXTDATE';
  V_LASTDATE :=  LAST_DAY(V_BUSDATE);
   V_FISTDATE := '01/' ||  TO_CHAR(V_BUSDATE, 'MM/YYYY') ;
   IF LAST_DAY(V_NEXTDATE) <=  V_LASTDATE THEN
   -- NEU KHONG PHAI CUOI THANG THI BO QUA LUON
         SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'SEND_FEE_EMAIL_EOM', 'C', strStartTime, strStopTime);
        P_RETURN := 0;
      RETURN ;
   END IF;

   SELECT COUNT(0) INTO V_COUNT FROM BATCHSTS A WHERE A.BCHDATE = V_BUSDATE AND A.BCHMDL = 'SEND_FEE_EMAIL_EOM';
   IF V_COUNT > 0 THEN
      P_RETURN := 0;
      RETURN;
   END IF;*/

    SELECT TO_DATE(A.PARAMVALUE, 'DD/MM/YYYY') INTO  V_NEXTDATE FROM SYSPARAMS A WHERE A.PARAMNAME = 'NEXTDATE';
    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
    V_LASTDATE :=  LAST_DAY(V_BUSDATE);
    IF LAST_DAY(V_NEXTDATE) <=  V_LASTDATE THEN
        -- NEU KHONG PHAI CUOI THANG THI BO QUA LUON
        SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'BATCH_FEE_OFM_EMAIL_SEND', 'C', strStartTime, strStopTime);
        P_RETURN := 0;
        RETURN ;
   END IF;

    SELECT NVL(MAX(A.TXDATE), V_BUSDATE - 1 ) INTO V_MAX_FEEDATE FROM FEETRAN_PAYMENT A WHERE A.STATUS = 'N' AND A.DELETED = 0 ;

    IF V_BUSDATE <= V_MAX_FEEDATE   THEN
    -- NEU CO DL MOI THI MOI LAY
       P_RETURN := 0;
       OPEN P_CURSOR FOR  SELECT TO_CHAR(MAX(TXDATE),'MM/YYYY' ) TXMONTH_TEXT,  AFMAST.AFACCTID ||     TO_CHAR(MAX(TXDATE),'MMYYYY' ) AS  TRANID,    TO_CHAR(MAX(TXDATE),'MMYYYY' ) TXMONTH, A.AFACCTNO, AFMAST.AFNAME, CFMAST.EMAIL,
       CFMAST.CIFNO, AFMAST.TRADINGCODE, AFMAST.CASHACCOUNT BANKACCOUNT, A.CURRENCY,
        SUM(AMOUNT) AMOUNT FROM FEETRAN_PAYMENT A
        INNER JOIN AFMAST ON A.AFACCTNO = AFMAST.AFACCTNO AND AFMAST.DELETED = 0
        INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0
        WHERE A.DELETED = 0 AND A.STATUS = 'N' AND A.TXDATE = V_MAX_FEEDATE AND NVL(A.NUM07,0) = 1
         GROUP BY A.AFACCTNO, AFMAST.AFACCTNO, AFMAST.AFNAME,CFMAST.EMAIL, CFMAST.CIFNO, AFMAST.TRADINGCODE,
         AFMAST.CASHACCOUNT, A.CURRENCY, AFMAST.AFACCTID;

      OPEN P_CURSOR_DETAIL FOR   SELECT  TRANID, A.AFACCTNO,  AMOUNT, A.CHARGECODE, A.TXDESC FROM FEETRAN_PAYMENT A
        WHERE A.DELETED = 0 AND A.STATUS = 'N' AND A.TXDATE = V_MAX_FEEDATE AND NVL(A.NUM07,0) = 1 ;
      ELSE
      --   KHONG CO DU LIEU
      --20250603 hungtd sua neu khong co data thi bo qua
      --old p_return := 2;
      --new
         SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'BATCH_FEE_OFM_EMAIL_SEND', 'C', strStartTime, strStopTime);
        P_RETURN := 0;
        RETURN ;
        --end 20250603 hungtd sua neu khong co data thi bo qua
    END IF;
  EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
         PKG_LOG.LOGMSG('PROC_FEE_GET_DATA_EMAIL TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 END;





PROCEDURE PROC_GET_FEE_EDIT_SEND_EMAIL
(
 P_TRANID IN NUMBER,
 P_CURSOR OUT PKG_COMMON.TCURSOR
)
IS
V_TRANID NUMBER;
BEGIN
V_TRANID := SEQ_FEETRAN_PAYMENT.NEXTVAL;
  OPEN P_CURSOR FOR  SELECT V_TRANID TRANID, A.AFACCTNO, AFMAST.CIFNO, A.BANKACCOUNT, TO_CHAR(A.TXDATE, 'MM/YYYY') TXMONTH, CFMAST.EMAIL, AFMAST.AFNAME,
     AFMAST.TRADINGCODE, A.AMOUNT FROM FEETRAN_PAYMENT A
      INNER JOIN AFMAST  ON A.AFACCTNO = AFMAST.AFACCTNO AND AFMAST.DELETED = 0
  INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0   WHERE A.TRANID = P_TRANID;
EXCEPTION
       WHEN OTHERS  THEN
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 END;





PROCEDURE PROC_EMAIL_LOAN_FEE
(
  P_RETURN IN OUT NUMBER,
  P_USER_ID IN VARCHAR2,
  P_BANKTRANSFER_ID IN VARCHAR2

)
IS
V_COUNT NUMBER;
V_TOTAL_LOAN_FEE NUMBER;
V_TXDATE VARCHAR2(20);
V_TITLE VARCHAR2(500);
V_CONTENT CLOB;
BEGIN
P_RETURN := 0;
SELECT COUNT(0) INTO V_COUNT FROM BANKTRANSFER A INNER JOIN BANKTRANSFER_DETAIL B ON A.ID = B.TRANSFER_ID
WHERE A.DELETED = 0 AND A.STATUS = 'N' AND NVL(B.STATUS,'N') = 'N'
AND NVL(B.IS_LOAN_FEE , 'N') = 'Y' AND B.DELETED = 0
AND A.ID = P_BANKTRANSFER_ID;
IF V_COUNT = 0 THEN
  RETURN;
END IF;

SELECT SUM(B.AMOUNT)  INTO V_TOTAL_LOAN_FEE FROM BANKTRANSFER A INNER JOIN BANKTRANSFER_DETAIL B ON A.ID = B.TRANSFER_ID
WHERE A.DELETED = 0 AND A.STATUS = 'N' AND NVL(B.STATUS,'N') = 'N'
AND NVL(B.IS_LOAN_FEE , 'N') = 'Y' AND B.DELETED = 0
AND A.ID = P_BANKTRANSFER_ID;

FOR VC IN (
  SELECT CFMAST.BROKER_EMAIL, CFMAST.CIFNO, B.AFNAME, A.AFACCTNO, B.CASHACCOUNT, TO_CHAR( ADD_MONTHS( A.TXDATE, -1), 'MM/YYYY' ) TXMONTH  FROM BANKTRANSFER A
  INNER JOIN AFMAST B ON  A.AFACCTNO = B.AFACCTNO AND B.DELETED = 0
  INNER JOIN CFMAST ON B.CIFNO = CFMAST.CIFNO
  WHERE A.ID = P_BANKTRANSFER_ID
  AND CFMAST.BROKER_EMAIL IS NOT NULL
  AND NVL(A.IS_SENT_EMAIL_LOAN, 'N') = 'N'
)
LOOP
   V_TITLE := 'DSB:Thông Báo Nợ Phí Khách Hàng '|| vc.CIFNO;
   V_CONTENT := '
   <!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thông Báo Nợ Phí Khách Hàng</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f4;
            margin: 0;
            padding: 20px;
        }
        .email-container {
            max-width: 600px;
            margin: 0 auto;
            background-color: #ffffff;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
        }
        .email-header {
            font-size: 20px;
            font-weight: bold;
            color: #333333;
            margin-bottom: 20px;
        }
        .email-body {
            font-size: 16px;
            color: #555555;
            line-height: 1.6;
        }
        .email-body p {
            margin: 10px 0;
        }
        .highlight {
            font-weight: bold;
            color: #e74c3c;
        }
        .footer {
            margin-top: 20px;
            font-size: 12px;
            color: #999999;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="email-container">
        <div class="email-header">
            Thông Báo Nợ Phí Khách Hàng
        </div>
        <div class="email-body">
            <p>Chào anh/chị,</p>
            <p>Hệ thống xin thông báo rằng có khách hàng đang nợ phí với thông tin chi tiết như sau:</p>
            <p>Mã khách hàng: <span class="highlight">'|| VC.CIFNO ||'</span></p>
            <p>Tài khoản lưu ký: <span class="highlight">'|| VC.AFACCTNO ||'</span></p>
            <p>Tài khoản tiền: <span class="highlight">'|| VC.CASHACCOUNT ||'</span></p>
            <p>Tên khách hàng: <span class="highlight">'|| VC.AFNAME ||'</span></p>
            <p>Tháng thu phí: <span class="highlight">'|| VC.TXMONTH ||'</span></p>
            <p>Số phí cần thanh toán: <span class="highlight"> '||TO_CHAR(V_TOTAL_LOAN_FEE, '9,999,999,9999,999,999,999') ||' VND</span></p>
            <p>Giao dịch phí: <span class="highlight">'|| P_BANKTRANSFER_ID ||'</span></p>
            <p>Vui lòng kiểm tra và thực hiện các thủ tục cần thiết để liên hệ với khách hàng và thu hồi phí.</p>
            <p>Trân trọng,</p>
        </div>
        <div class="footer">
            Đây là email tự động, vui lòng không trả lời trực tiếp vào email này.
        </div>
    </div>
</body>
</html>
   ';

     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, null, VC.CIFNO, NULL, VC.BROKER_EMAIL , TRUNC(SYSDATE), 'LOAN_FEE',V_CONTENT, 'N' ,NULL, V_TITLE) ;

     UPDATE BANKTRANSFER A SET A.IS_SENT_EMAIL_LOAN = 'Y' WHERE A.ID = P_BANKTRANSFER_ID;
END LOOP;


EXCEPTION
       WHEN OTHERS  THEN
 P_RETURN := -1;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;








END;
/
