CREATE OR REPLACE PACKAGE pkg_batch_camast
  IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
-- Version 20.05.2025
-- Purpose:
--
-- MODIFICATION HISTORY
-- Hungnd      20.05.2025    Sửa mail vpb thành hdb
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below
 PROCEDURE PROC_GET_3331_TO_HOLD
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_CURSOR OUT PKG_COMMON.TCURSOR
 );

 PROCEDURE PROC_UPDATE_PAYMENT_STATUS
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_TRANID IN NUMBER,
  P_STATUS IN VARCHAR2, -- A hold tien thanh cong, NE not enough, E thanh toan hold loi
  P_MSG_ERROR IN VARCHAR2
 ) ;

 PROCEDURE PROC_UPDATE_UNHOLD_TRANFER_STATUS_FAIL
 (
  P_RETURN IN OUT NUMBER,
  P_TRANID IN NUMBER
 );

 PROCEDURE PROC_GET_3331_TO_UNHOLD
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_CURSOR OUT PKG_COMMON.TCURSOR
 );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_batch_camast
IS


PROCEDURE PROC_GET_3331_TO_HOLD
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_CURSOR OUT PKG_COMMON.TCURSOR
 )
 IS
 V_BUSDATE DATE  := F_BUSDATE;
 V_COUNT NUMBER;
 strStartTime VARCHAR2(50);
 strStopTime  VARCHAR2(50);
 V_TRADEAMT NUMBER;
 BEGIN
   P_RETURN := 0;
    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;

   SELECT COUNT(0) INTO V_COUNT FROM BATCHSTS A WHERE A.BCHDATE = V_BUSDATE AND A.BCHMDL = 'CA_SECBUYING_HOLD_MONEY';
   IF V_COUNT > 0 THEN
      P_RETURN := 0;
      RETURN;
   END IF;



   SELECT COUNT(0) INTO V_COUNT FROM CATRAN A  INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
   WHERE A.TLTXCD = '3331' AND A.DELETED = 0
   AND A.STATUS IN('2', '11') AND FUNC_GET_TRADING_DATE( V_BUSDATE , 2, '01') = CAMAST.PAYMENTDUEDATE AND a.PAYMONEY = 'N';

   -- Hungnd_TODO: tam them doan nay de insert batchctl
   INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
    VALUES (V_BUSDATE, 'CA_SECBUYING_HOLD_MONEY', 'C', strStartTime, strStopTime);
    P_RETURN := 0;

   IF V_COUNT = 0 THEN
   -- neu khong co dl thi bo qua
        SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;
        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'CA_SECBUYING_HOLD_MONEY', 'C', strStartTime, strStopTime);
        P_RETURN := 0;
        RETURN ;
   END IF;

 OPEN P_CURSOR FOR
 SELECT A.*, CIMAST.TRADEAMT FROM (
 SELECT  A.TRANID,  A.AMOUNT, AF.AFACCTID, AF.AFACCTNO, AF.CASHACCOUNT, AF.AFLEVEL FROM CATRAN A
 INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
 INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
 LEFT JOIN (
 SELECT DISTINCT REFAFACCTID, 1 HASCHIL  FROM AFMAST WHERE DELETED = 0
 ) REFAFMAST ON AF.AFACCTID = REFAFMAST.REFAFACCTID
 WHERE A.TLTXCD = '3331' AND A.DELETED = 0
   AND A.STATUS IN('2', '11') AND FUNC_GET_TRADING_DATE( V_BUSDATE , 2, '01') = CAMAST.PAYMENTDUEDATE AND a.PAYMONEY = 'N'
   AND LENGTH(A.AFACCTNO) = 10  AND NVL(AF.CASHACCOUNT, 0) <> 0 AND NVL(REFAFMAST.HASCHIL, 0) =  0
   AND A.TRANID NOT IN (SELECT NVL(REFTRANID, 0) REFTRANID FROM CATRAN WHERE TLTXCD = '3331' AND DELETED = 0 AND PAYMONEY = 'A')

   UNION ALL

   SELECT   A.TRANID,   A.AMOUNT, AF.AFACCTID, AF.AFACCTNO, AF.CASHACCOUNT, AF.AFLEVEL  FROM CATRAN A
   INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
   INNER JOIN AFMAST AF_REF ON AF.REFAFACCTID = AF_REF.AFACCTID
   INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
 WHERE A.TLTXCD = '3331' AND A.DELETED = 0
   AND A.STATUS IN('2', '11') AND FUNC_GET_TRADING_DATE( V_BUSDATE , 2, '01') = CAMAST.PAYMENTDUEDATE AND a.PAYMONEY = 'N'
   AND LENGTH(A.AFACCTNO) > 10
   ) A INNER JOIN CIMAST ON A.AFACCTID = CIMAST.AFACCTID AND CIMAST.CCYCD = '00';

    EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;


 /*PROCEDURE PROC_UPDATE_PAYMENT_STATUS
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_TRANID IN NUMBER,
  P_STATUS IN VARCHAR2, -- A hold tien thanh cong, C unhold tien va transfer thanh cong, NE not enough, E thanh toan hold loi
  P_MSG_ERROR IN VARCHAR2

 )
 IS
 V_CONTENT VARCHAR2(4000);
 V_TITLE VARCHAR2(200);

 BEGIN

 P_RETURN := 0;

 PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS:P_TRANID:' || P_TRANID || ', P_STATUS:' || P_STATUS, 'CAMAST_3331' );

   IF P_STATUS IN ( 'A', 'C' ) THEN
       UPDATE CATRAN A SET A.PAYMONEY  = P_STATUS, A.MODIFIED_DATE = SYSDATE WHERE A.TRANID = P_TRANID;
   END IF;
  UPDATE CATRAN A SET A.CHAR01  = P_STATUS, A.CHAR02 = TO_CHAR( SYSDATE , 'dd/MM/yyyy hh24:mm:ss'),
  CHAR03 = SUBSTR(P_MSG_ERROR, 1, 99) WHERE A.TRANID = P_TRANID;
   IF P_STATUS = 'NE' THEN
   -- THIEU TIEN THI EMAIL THONG BAO

   FOR VC IN (
    SELECT A.AMOUNT, AFMAST.AFNAME, CFMAST.CIFNO, CFMAST.EMAIL, CAMAST.SECID, CAMAST.CANAME, CAMAST.ACTIONDATE,
    CIMAST.TRADEAMT, A.AMOUNT - CIMAST.TRADEAMT SOTIEN_CONTHIEU, SECURITIES.symbol
       FROM CATRAN A INNER JOIN AFMAST ON A.AFACCTNO = AFMAST.AFACCTNO
    AND AFMAST.DELETED = 0  INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO
    INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
    INNER JOIN SECURITIES ON CAMAST.SECID = SECURITIES.SECID
    INNER JOIN CIMAST ON AFMAST.AFACCTID =  CIMAST.AFACCTID
     WHERE A.TRANID = P_TRANID
   )
   LOOP
   -- GUI EMAIL
     V_TITLE := 'THONG BAO NOP BO SUNG TIEN THANH TOAN NOP TIEN MUA CK PHT';
     V_CONTENT := '<html>';
     V_CONTENT :=  V_CONTENT || '<h2> Kinh gui Ong/Ba  '|| vc.AFNAME ||' </h2>';
     V_CONTENT :=  V_CONTENT || '<span> De nghi Ong/Ba nop bo sung tien de thuc hien phong toa tien mua chugn khoan phat hanh them  </span> </br>';
     V_CONTENT :=  V_CONTENT || '<span> Dot thuc hien quyen: '|| VC.CANAME || ', ma chugn khoan:'|| vc.symbol ||', ngay thuc hien: ' ||TO_CHAR(vc.actiondate, 'dd/MM/yyyy') || ' </span> </br>';
     V_CONTENT :=  V_CONTENT || '<span> So tien trong tai khoan '|| VC.TRADEAMT || ', so tien can nop them <b> '|| vc.SOTIEN_CONTHIEU ||' </b> </span> </br>';

     V_CONTENT := V_CONTENT || '</html>';
     IF LENGTH(VC.EMAIL) > 0 THEN
        PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS:GUI EMAIL P_TRANID:' || P_TRANID || ', P_STATUS:' || P_STATUS || ', EMAIL:'  || VC.EMAIL, 'CAMAST_3331' );

         INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
          VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.CIFNO, NULL, VC.EMAIL, TRUNC(SYSDATE), NULL,V_CONTENT, 'N' ,NULL, V_TITLE) ;

     END IF;


   END LOOP;

   END IF;




  EXCEPTION
   WHEN OTHERS  THEN
     P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;*/

 PROCEDURE PROC_UPDATE_PAYMENT_STATUS
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_TRANID IN NUMBER,
  P_STATUS IN VARCHAR2, -- A hold tien thanh cong, C unhold tien va transfer thanh cong, NE not enough, E thanh toan hold loi
  P_MSG_ERROR IN VARCHAR2

 )
 IS
 V_CONTENT VARCHAR2(4000);
 V_TITLE VARCHAR2(200);
 V_EMAIL_CONTENT CLOB := '';
 V_EMAIL_TITLE VARCHAR2(500);
 V_COUNT NUMBER;
 V_AFLEVEL_1 VARCHAR2(20);
 V_REFAFACCTID NUMBER;
 V_AFLEVEL_CASHACCOUNT VARCHAR2(50);
 V_REFTRANID NUMBER;
 BEGIN

 P_RETURN := 0;


 PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS:P_TRANID:' || P_TRANID || ', P_STATUS:' || P_STATUS, 'CAMAST_3331' );

   IF P_STATUS IN ( 'A', 'C' ) THEN
       UPDATE CATRAN A SET A.PAYMONEY  = P_STATUS, A.MODIFIED_DATE = SYSDATE WHERE A.TRANID = P_TRANID;
       UPDATE CATRAN A SET A.PAYMONEY  = P_STATUS, A.MODIFIED_DATE = SYSDATE WHERE A.TRANID IN (SELECT REFTRANID FROM CATRAN WHERE TRANID = P_TRANID);
          IF P_STATUS = 'A' THEN
               FOR VC IN ( SELECT A.AMOUNT, A.AFACCTNO, AF.CASHACCOUNT, AF.AFLEVEL  FROM CATRAN A INNER JOIN AFMAST AF ON A.AFACCTID =  AF.AFACCTID
               WHERE A.TRANID  = P_TRANID )
               LOOP
                PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS_C:AFACCTNO:' || VC.AFACCTNO || ', AMOUNT:' || VC.AMOUNT || ', AFLEVEL:' || VC.AFLEVEL );
                 IF VC.AFLEVEL = 1 THEN
                    -- CAP 1
                     SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4444'  AND A.AFACCTNO = VC.AFACCTNO;
                     IF V_COUNT = 0 THEN
                        PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> VC.AFACCTNO, P_BANKACCOUNT=> VC.CASHACCOUNT,
                        P_TLTXCD=> '4444', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'TRADEAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'HOLD TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0,  P_REFTRANID => P_TRANID );
                     END IF;
                 ELSIF VC.AFLEVEL = 2 THEN
                    -- CAP 2
                   SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4445'  AND A.AFACCTNO = VC.AFACCTNO;

                   PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS_4444_AFLEVEL2_LV2:  VC.AFACCTNO:' ||  VC.AFACCTNO || ', VC.AMOUNT:' || VC.AMOUNT );
                    IF V_COUNT =  0 THEN
                         PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> VC.AFACCTNO, P_BANKACCOUNT=> VC.CASHACCOUNT,
                      P_TLTXCD=> '4444', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'TRADEAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'HOLD TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0, P_REFTRANID => P_TRANID);
                    END IF;
                   -- GHI GIAM CAP 1 TUONG UNG

                   V_REFTRANID := P_TRANID;
                   -- LAY RA GIAO DICH CATRAN CHA
                   SELECT NVL(A.reftranid, P_TRANID) INTO V_REFTRANID FROM CATRAN A WHERE A.TRANID = P_TRANID;

                   SELECT A.refafacctid INTO V_REFAFACCTID FROM AFMAST A WHERE A.afacctno = VC.afacctno AND A.deleted= 0 AND A.status  = 2;
                   SELECT A.afacctno, A.cashaccount INTO V_AFLEVEL_1, V_AFLEVEL_CASHACCOUNT FROM AFMAST A WHERE A.afacctid =  V_REFAFACCTID;

                   PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS_4444_AFLEVEL2_LV1:  VC.AFACCTNO:' ||  V_AFLEVEL_1 || ', VC.AMOUNT:' || VC.AMOUNT);
                   PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> V_AFLEVEL_1, P_BANKACCOUNT=> V_AFLEVEL_CASHACCOUNT,
                   P_TLTXCD=> '4444', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'TRADEAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'HOLD TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0, P_REFTRANID => V_REFTRANID);

                 END IF;
               END LOOP;
            ELSIF   P_STATUS = 'C' THEN
               FOR VC IN ( SELECT A.AMOUNT, A.AFACCTNO, AF.CASHACCOUNT, AF.AFLEVEL  FROM CATRAN A INNER JOIN AFMAST AF ON A.AFACCTID =  AF.AFACCTID
               WHERE A.TRANID  = P_TRANID )
               LOOP
                PKG_LOG.LOGMSG('PROC_UPDATE_PAYMENT_STATUS_A:AFACCTNO:' || VC.AFACCTNO || ', AMOUNT:' || VC.AMOUNT || ', AFLEVEL:' || VC.AFLEVEL );
                 IF VC.AFLEVEL = 1 THEN
                 -- CAP 1
                    SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4445'  AND A.AFACCTNO = VC.AFACCTNO;

                    IF V_COUNT =  0 THEN
                         PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> VC.AFACCTNO, P_BANKACCOUNT=> VC.CASHACCOUNT,
                      P_TLTXCD=> '4445', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'BUYSEC_BLOCKAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0, P_REFTRANID => P_TRANID);
                    END IF;
                 ELSE
                 -- CAP 2
                   SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4445'  AND A.AFACCTNO = VC.AFACCTNO;

                    IF V_COUNT =  0 THEN
                         PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> VC.AFACCTNO, P_BANKACCOUNT=> VC.CASHACCOUNT,
                      P_TLTXCD=> '4445', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'BUYSEC_BLOCKAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0, P_REFTRANID => P_TRANID);
                    END IF;
                   -- GHI GIAM CAP 1 TUONG UNG

                   V_REFTRANID := P_TRANID;
                   -- LAY RA GIAO DICH CATRAN CHA
                   SELECT NVL(A.reftranid, P_TRANID) INTO V_REFTRANID FROM CATRAN A WHERE A.TRANID = P_TRANID;

                  SELECT A.refafacctid INTO V_REFAFACCTID FROM AFMAST A WHERE A.afacctno = VC.afacctno AND A.deleted= 0 AND A.status  = 2;
                  SELECT A.afacctno, A.cashaccount INTO V_AFLEVEL_1, V_AFLEVEL_CASHACCOUNT FROM AFMAST A WHERE A.afacctid =  V_REFAFACCTID;

                  PKG_CITRAN.PROC_CREATE_CITRAN(P_RETURN=> P_RETURN, P_RETURN_ERROR=> P_RETURN_ERROR, P_AFACCTNO=> V_AFLEVEL_1, P_BANKACCOUNT=> V_AFLEVEL_CASHACCOUNT,
                      P_TLTXCD=> '4445', P_CORD=> 'D', P_AMOUNT=> VC.AMOUNT, P_COLNAME=> 'BUYSEC_BLOCKAMT', P_CREATED_BY=> F_GET_SYS_USER, P_TXDESC=> 'UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',P_CURRENCY => 'VND', P_CHECK_BALANCE => 0, P_REFTRANID => V_REFTRANID);

                 END IF;
               END LOOP;
            END IF;

   END IF;
      UPDATE CATRAN A SET A.CHAR01  = P_STATUS, A.CHAR02 = TO_CHAR( SYSDATE , 'dd/MM/yyyy hh24:mm:ss'),
      CHAR03 = SUBSTR(P_MSG_ERROR, 1, 99), A.CHAR04 = 'A' WHERE A.TRANID = P_TRANID;
      COMMIT;
   IF P_STATUS = 'NE' THEN
   -- THIEU TIEN THI EMAIL THONG BAO

   FOR VC IN (

SELECT DISTINCT A.SYMBOL,A.ISINCODE,A.EXSYMBOL,A.ISINRIGHT,A.REPORTDATE,A.CAID,A.RIGHTRATE,A.RTOSRATE,A.ROPARVALUE,A.TRFFROMDATE,A.REGDUEDATE
,A.PAYMENTDUEDATE,A.ACTIONDATE,
    A.CIFNO,A.AFNAME,A.AFACCTNO,A.CATYPENAME,
    A.REPORTQTTY,A.RIGHTQTTY, A.QUANTITY, A.AMOUNT, A.AFACCTID,A.email FROM (
SELECT CAR.SYMBOL,SEC.ISINCODE,CA.EXSYMBOL,CA.ISINRIGHT,
    CA.REPORTDATE,CAT.CAID,CA.RIGHTRATE,CA.RTOSRATE,CA.ROPARVALUE,
    CA.TRFFROMDATE,CA.REGDUEDATE ,CA.PAYMENTDUEDATE,CA.ACTIONDATE,
    AF.CIFNO,AF.AFNAME,CAT.AFACCTNO,v.CATYPENAME,
    CAR.REPORTQTTY,CAR.RIGHTQTTY, CAT.QUANTITY, CAT.AMOUNT, CAT.AFACCTID,cf.email
    FROM CATRAN CAT
    INNER JOIN CAMAST CA ON CAT.CAID = CA.CAID
    INNER JOIN SECURITIES SEC ON CAT.SECID = SEC.SECID
    INNER JOIN AFMAST AF ON CAT.AFACCTID = AF.AFACCTID
    INNER JOIN CARIGHT CAR ON CAT.CAID = CAR.CAID AND CAT.AFACCTNO = CAR.AFACCTNO
    INNER JOIN v_ca_distribute_email v on v.caid = CAT.caid
     INNER JOIN cfmast cf ON AF.CIFNO =  cf.CIFNO AND cf.DELETED = 0
    WHERE CAT.TLTXCD IN (3331) AND CAT.STATUS IN ('2', '11') AND cat.tranid = P_TRANID
    and (((func_minus_date(CA.PAYMENTDUEDATE,2) = TRUNC(f_busdate))) OR ((func_minus_date(CA.PAYMENTDUEDATE,1) = TRUNC(f_busdate))))) A
   )
   LOOP
   -- GUI EMAIL
     V_EMAIL_CONTENT := '<!DOCTYPE html>
     <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB35.QĐ-GDTC70.Thông báo TKTT không đủ số dư để chuyển tiền đặt mua CK</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
        }

        .w-50 {
            width: 50%;
        }
        .vpb-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="vpb-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||' &nbsp '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||' &nbsp  '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                  </div>
            </div>
            <hr>
            <div class="vpb-header-date">
               <span class="block"><i>Hà Nội, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="vpb-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO KHÔNG ĐỦ SỐ DƯ TIỀN ĐẶT MUA CHỨNG KHOÁN</h1>
                    <span class="title-sub">NOTICE OF INSUFFICIENT FUNDS FOR RIGHT SUBSCRIPTION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng hiện tại không đủ số dư VND để thực hiện chuyển tiền đặt mua chứng khoán theo sự kiện quyền dưới đây. Quý khách vui lòng nộp tiền đặt mua vào tài khoản sớm nhất để chúng tôi thực hiện chuyển tiền cho VSDC đúng hạn:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that currently, your cash account has insufficient VND balance to cover the subscription amount for the below event. Please URGENTLY process the funding ASAP for our subscription action with VSDC: </span>
        </div>
        <div class="vpb-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.CATYPENAME||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rightrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right exercise ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá phát hành:</span>
                                <span class="text-sub">Subscription price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Right subscription period:</span>
                            </td>
                            <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.trffromdate,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">'||TO_CHAR(VC.regduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right subscription:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.regduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Debit date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.paymentduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán đăng ký mua:</span>
                                <span class="text-sub">No. of new shares purchased:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.quantity, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Subscription amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.amount, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

     V_EMAIL_TITLE :=  'NOTICE OF INSUFFICIENT FUNDS FOR RIGHT SUBSCRIPTION_' || VC.symbol;

      FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
      LOOP
        INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
        VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB35',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;
      END LOOP;
   END LOOP;
    COMMIT;

   END IF;




  EXCEPTION
   WHEN OTHERS  THEN
     P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;

PROCEDURE PROC_UPDATE_UNHOLD_TRANFER_STATUS_FAIL
 (
  P_RETURN IN OUT NUMBER,
  P_TRANID IN NUMBER
 )
 IS
 V_COUNT NUMBER;
 V_AFLEVEL_1 VARCHAR2(20);
 V_REFAFACCTID NUMBER;
 V_AFLEVEL_CASHACCOUNT VARCHAR2(50);
 V_REFTRANID NUMBER;
 V_BUSDATE DATE := F_BUSDATE;
 V_CCYCD  VARCHAR2(10);
 V_CIACCTID NUMBER;
 V_CIACCTID_LV1 NUMBER;
 V_AFACCTID NUMBER;
 V_BRID VARCHAR2(10);
 V_BRID_LV1 VARCHAR2(10);
 BEGIN

 P_RETURN := 0;
 SELECT A.CCYCD INTO V_CCYCD FROM CURRENCIES A WHERE A.SHORTNAME = 'VND';

 FOR VC IN ( SELECT A.AMOUNT, A.AFACCTNO, AF.CASHACCOUNT, AF.AFLEVEL  FROM CATRAN A INNER JOIN AFMAST AF ON A.AFACCTID =  AF.AFACCTID
               WHERE A.TRANID  = P_TRANID )
 LOOP
    PKG_LOG.LOGMSG('PROC_UPDATE_UNHOLD_TRANFER_STATUS_FAIL:AFACCTNO:' || VC.AFACCTNO || ', AMOUNT:' || VC.AMOUNT || ', AFLEVEL:' || VC.AFLEVEL );
    SELECT  CIACCTID INTO  V_CIACCTID FROM CIMAST A WHERE A.AFACCTID =(SELECT AFACCTID FROM AFMAST WHERE AFACCTNO = VC.AFACCTNO AND DELETED = 0) AND A.CCYCD = '00';

    SELECT  A.CIACCTID, A.AFACCTID, CFMAST.BRID INTO V_CIACCTID, V_AFACCTID, V_BRID FROM CIMAST  A INNER JOIN AFMAST ON A.AFACCTID = AFMAST.AFACCTID
    INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0   WHERE AFMAST.AFACCTNO = VC.AFACCTNO
    AND a.DELETED = 0 AND AFMAST.DELETED = 0 AND CFMAST.DELETED = 0;
    IF VC.AFLEVEL = 1 THEN
        -- CAP 1
        SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4445'  AND A.AFACCTNO = VC.AFACCTNO;

        IF V_COUNT =  0 THEN
            INSERT INTO CITRAN( TRANID ,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,AFACCTID,
            CIACCTID, CCYCD, CCYNAME,AMOUNT, AFACCTNO,DETAIL,TXDESC,CREATED_BY,CREATED_DATE, REFTRANID  )
            VALUES(CITRAN_SEQ.NEXTVAL, V_BUSDATE,CITRAN_SEQ.NEXTVAL,'4445',V_BUSDATE,1,0, V_BRID, '0','0',V_AFACCTID,
            V_CIACCTID,V_CCYCD,'VND',  ABS( VC.AMOUNT),VC.AFACCTNO,'N','UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',F_GET_SYS_USER, SYSDATE , P_TRANID  );
        END IF;
    ELSE
        -- CAP 2
        SELECT COUNT(0) INTO V_COUNT FROM CITRAN A WHERE A.REFTRANID = P_TRANID AND A.TLTXCD = '4445'  AND A.AFACCTNO = VC.AFACCTNO;

        IF V_COUNT =  0 THEN
            INSERT INTO CITRAN( TRANID ,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,AFACCTID,
            CIACCTID, CCYCD, CCYNAME,AMOUNT, AFACCTNO,DETAIL,TXDESC,CREATED_BY,CREATED_DATE, REFTRANID  )
            VALUES(CITRAN_SEQ.NEXTVAL, V_BUSDATE,CITRAN_SEQ.NEXTVAL,'4445',V_BUSDATE,1,0, V_BRID, '0','0',V_AFACCTID,
            V_CIACCTID,V_CCYCD,'VND',  ABS( VC.AMOUNT),VC.AFACCTNO,'N','UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',F_GET_SYS_USER, SYSDATE , P_TRANID  );

            -- GHI GIAM CAP 1 TUONG UNG

            V_REFTRANID := P_TRANID;
            -- LAY RA GIAO DICH CATRAN CHA
            SELECT NVL(A.reftranid, P_TRANID) INTO V_REFTRANID FROM CATRAN A WHERE A.TRANID = P_TRANID;

            SELECT A.refafacctid INTO V_REFAFACCTID FROM AFMAST A WHERE A.afacctno = VC.afacctno AND A.deleted= 0 AND A.status  = 2;

            SELECT  AFMAST.AFACCTNO, A.CIACCTID, A.AFACCTID, CFMAST.BRID INTO V_AFLEVEL_1, V_CIACCTID_LV1, V_AFACCTID, V_BRID_LV1 FROM CIMAST  A INNER JOIN AFMAST ON A.AFACCTID = AFMAST.AFACCTID
            INNER JOIN CFMAST ON AFMAST.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0   WHERE AFMAST.AFACCTID =  V_REFAFACCTID
            AND a.DELETED = 0 AND AFMAST.DELETED = 0 AND CFMAST.DELETED = 0;

            INSERT INTO CITRAN( TRANID ,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,AFACCTID,
            CIACCTID, CCYCD, CCYNAME,AMOUNT, AFACCTNO,DETAIL,TXDESC,CREATED_BY,CREATED_DATE, REFTRANID  )
            VALUES(CITRAN_SEQ.NEXTVAL, V_BUSDATE,CITRAN_SEQ.NEXTVAL,'4445',V_BUSDATE,1,0, V_BRID_LV1, '0','0',V_REFAFACCTID,
            V_CIACCTID_LV1,V_CCYCD,'VND',  ABS( VC.AMOUNT),V_AFLEVEL_1,'N','UNHOLD + THANH TOAN TIEN MUA CHUNG KHOAN',F_GET_SYS_USER, SYSDATE , V_REFTRANID  );
        END IF;
    END IF;
 END LOOP;

 EXCEPTION
   WHEN OTHERS  THEN
     P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;


PROCEDURE PROC_GET_3331_TO_UNHOLD
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2,
  P_CURSOR OUT PKG_COMMON.TCURSOR
 )
 IS
 V_BUSDATE DATE  := F_BUSDATE;
 V_COUNT NUMBER;

 BEGIN
   P_RETURN := 0;

 -- chua ro ngay hạn chót chuyển tiền cho VSD -1 la ngay nao
 -- cap 1 khong co cap 2
 OPEN P_CURSOR FOR SELECT  CIMAST.TRADEAMT, A.TRANID,  A.AMOUNT, AF.AFACCTNO, AF.CASHACCOUNT,
 AF.AFLEVEL, CIMAST.CIACCTID, SECURITIES.SYMBOL, CIMAST.TRADEAMT,
 'Payment for right subscription ' || SECURITIES.symbol || '-Record date: ' || TO_CHAR(CAMAST.reportdate, 'DD/MM/YYYY') || '-EventID:' || a.caid TXDESC
   FROM CATRAN A
  INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
  INNER JOIN CIMAST ON AF.AFACCTID = CIMAST.AFACCTID  AND CIMAST.CCYCD = '00'
  INNER JOIN SECURITIES ON A.SECID = SECURITIES.SECID
  INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
  left join (
   select distinct refafacctid, 1 haschil  from afmast where deleted = 0
  ) refafmast on AF.afacctid = refafmast.refafacctid
 WHERE A.TLTXCD = '3331' AND A.DELETED = 0
   AND A.STATUS IN('2', '11') AND FUNC_GET_TRADING_DATE( V_BUSDATE , 1, '01') = CAMAST.PAYMENTDUEDATE AND a.PAYMONEY = 'A'
   AND LENGTH(A.AFACCTNO) = 10  AND NVL(refafmast.haschil, 0)=  0

   UNION ALL
-- lay nguyen cap 2
   SELECT CIMAST.TRADEAMT,  A.TRANID,   A.AMOUNT, AF.AFACCTNO, AF.CASHACCOUNT,
   AF.AFLEVEL, CIMAST.CIACCTID,  SECURITIES.SYMBOL, CIMAST.TRADEAMT,
   'Payment for right subscription ' || SECURITIES.symbol || '-Record date: ' || TO_CHAR(CAMAST.reportdate, 'DD/MM/YYYY') || '-EventID:' || a.caid TXDESC
     FROM CATRAN A
   INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
   INNER JOIN CIMAST ON AF.AFACCTID = CIMAST.AFACCTID  AND CIMAST.CCYCD = '00'
   INNER JOIN AFMAST AF_REF ON AF.REFAFACCTID = AF_REF.AFACCTID
   INNER JOIN SECURITIES ON A.SECID = SECURITIES.SECID
   INNER JOIN CAMAST ON A.CAID = CAMAST.CAID
 WHERE A.TLTXCD = '3331' AND A.DELETED = 0
  AND A.STATUS IN('2', '11') AND FUNC_GET_TRADING_DATE( V_BUSDATE , 1, '01') = CAMAST.PAYMENTDUEDATE AND a.PAYMONEY = 'A'
   AND LENGTH(A.AFACCTNO) > 10   ;

 EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;

END;
/
