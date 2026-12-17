CREATE OR REPLACE PACKAGE                   pkg_ts_email_customer

/*
-- Version 4.0827.1

-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- HungTD   15/05/2024, xoa bo cac thu tuc khong dung den
-- Hungnd 30.06.2025, Sửa title email
-- HIEUDT 27082025 THEM TEMP EMAIL CHO JOB BAO CAO KHA NANG THANH TOAN VA BAO CAO CHI TIET GIAO DICH THIEU TIEN NPF.

*/


  IS
    TYPE TCURSOR IS REF CURSOR;
    V_BANK_TB  VARCHAR2(10) :='HDB TB: ';

    V_LINK_INFO  VARCHAR2(20) :='TESTHDB.COM';

    --SINH EMAIL
     PROCEDURE PKG_MAKE_EMAIL (P_RETURN OUT NUMBER);

    --LAY DANH SACH EMAIL GUIdbms_output.put_line('');
    PROCEDURE PKG_GET_EMAIL_TO_SEND (P_CURSOR OUT PKG_COMMON.TCURSOR );

    --CAP NHAT TRANG THAI MAIL SAU KHI GUI
    PROCEDURE PKG_UPDATE_EMAIL_AFTER_SEND
    (
        P_ID NUMBER ,
        P_STATUS IN VARCHAR2,
        P_LOG IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    --LAY THONG TIN 1 EMAIL
     PROCEDURE PROC_EMAIL_CUS_GETID
    (
      P_ID IN TS_EMAIL_CUSTOMER.ID % TYPE,
      P_CURSOR OUT TCURSOR
    );
    --GUI LAI EMAIL TRUOC DO GUI LOI
    PROCEDURE PKG_RESEND_EMAIL
    (
        P_ID IN TS_EMAIL_CUSTOMER.ID % TYPE,
        P_EMAIL IN TS_EMAIL_CUSTOMER.EMAIL % TYPE,
        P_RETURN OUT NUMBER
    );

     PROCEDURE PROC_EMAIL_CUS_INSERT
    (
        P_CIFNO IN TS_EMAIL_CUSTOMER.cifno % TYPE,
        P_EMAIL IN TS_EMAIL_CUSTOMER.email % TYPE,
        P_TRADE_TYPE IN TS_EMAIL_CUSTOMER.TRADE_TYPE % TYPE,
        P_MSGCONTENT IN TS_EMAIL_CUSTOMER.msgcontent % TYPE,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PRC_MAKE_EMAIL_THONG_BAO_PHAN_QUYEN(
        IN_USERNAME   IN VARCHAR2 ,
        IN_POSITION   IN VARCHAR2 ,
        OUT_RETURN    OUT NUMBER
    );

    PROCEDURE PRC_MAKE_EMAIL_CUSTOMER_CORE_COMPARE
    (
        P_CIFNO IN VARCHAR2,
        P_CHANGE_INFO IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PRC_MAKE_EMAIL_PROD_PAYMENT;

    PROCEDURE PROC_REPORT_PAYAMT
    (
     P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_DETAIL_PAYAMT_T1
    (
     P_RETURN OUT NUMBER
     );

    PROCEDURE PROC_DETAIL_PAYAMT_T2
    (
     P_RETURN OUT NUMBER
     );
END;
/

CREATE OR REPLACE PACKAGE BODY                   pkg_ts_email_customer
IS
/*
-- Version 4.0827.1

-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- HungTD   15/05/2024, xoa bo cac thu tuc khong dung den
-- Hungnd 30.06.2025, Sửa title email
-- HIEUDT 27082025 THEM TEMP EMAIL CHO JOB BAO CAO KHA NANG THANH TOAN VA BAO CAO CHI TIET GIAO DICH THIEU TIEN NPF.
-- LinhPH 20251030 Chỉnh sửa template html gửi tt khách hàng lệch DSB so với Core PRC_MAKE_EMAIL_CUSTOMER_CORE_COMPARE

*/
    PROCEDURE PKG_MAKE_EMAIL (P_RETURN OUT NUMBER)
    IS
    BEGIN
     -- pkg_log.LOGMSG('PKG_MAKE_EMAIL:');


        --PKG_TS_EMAIL_CUSTOMER.PRC_MAKE_EMAIL_CUSTOMER() ;

        --PKG_TS_EMAIL_CUSTOMER.PRC_MAKE_EMAIL_EVENT_TOCUST() ;

       -- PKG_TS_EMAIL_CUSTOMER.PRC_MAKE_EMAIL_EVENT_TOMSB();

      --  PKG_TS_EMAIL_CUSTOMER.PRC_MAKE_EMAIL_EVENT_TOMSB_T5();
       -- PRC_MAKE_EMAIL_OPEN_ACCT();


        --TC_PHOIHUY
       -- PROC_MAIL_DESTRUCT_ARCHIVE();

        --CN XAC NHAN GD DIEU CHUYEN PHOI (THIEU/THUA/LECH)
      --  PROC_MAIL_TC_7761();

       -- PROC_CANHBAO_HUYPHOI_CPN_MISS();
        P_RETURN:=0 ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        P_RETURN:=-1 ;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END ;

    PROCEDURE PKG_GET_EMAIL_TO_SEND (P_CURSOR OUT pkg_common.TCURSOR )
    IS
    BEGIN

       OPEN P_CURSOR FOR  SELECT  ID,  TRANID,  CIFNO,  SEACCTID,  EMAIL,  DATECREATE,
        NVL(TRADE_TYPE,'EVENT') TRADE_TYPE,  MSGCONTENT,  STATUS,  SENDLOG,  TIMESEND,TITLE ,
        CASE WHEN CIFNO IS NULL THEN '2' ELSE '1' END TYPE,nvl(MAILCC,'__') MAILCC
        FROM TS_EMAIL_CUSTOMER A WHERE STATUS = 'N' ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


    PROCEDURE PKG_UPDATE_EMAIL_AFTER_SEND
    (
        P_ID NUMBER ,
        P_STATUS IN VARCHAR2,
        P_LOG IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
    BEGIN
        P_RETURN:=0 ;
        UPDATE TS_EMAIL_CUSTOMER SET   STATUS =P_STATUS , SENDLOG =P_LOG, MODIFIED_DATE = SYSDATE
         WHERE ID  =P_ID   ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        P_RETURN:=-1 ;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


    PROCEDURE PROC_EMAIL_CUS_GETID
    (
      P_ID IN TS_EMAIL_CUSTOMER.ID % TYPE,
      P_CURSOR OUT TCURSOR
    )
    IS
     BEGIN
        OPEN P_CURSOR FOR
            SELECT E.*,C.FULLNAME, REGEXP_REPLACE(E.MSGCONTENT, '<.+?>', chr(10)) AS MSGCONTENT_DISPLAY,
                CASE E.STATUS WHEN 'S' THEN 'G?i thanh cong' WHEN 'E' THEN 'G?i l?i' WHEN 'N' THEN 'Ch?a g?i' ELSE 'Ch?a g?i' END AS STATUS_DISPLAY ,
                B.EMAIL AS OWNER_EMAIL, B.CFNAME
            FROM (SELECT * FROM ts_email_customer UNION ALL SELECT * FROM ts_email_customer_hist) E
                LEFT JOIN TS_CF_BOND_OWNER B ON E.CIFNO = B.CIFNO AND E.SEACCTID = B.TS_SEACCTID
                LEFT JOIN CFMAST C ON E.cifno = C.CIFNO
            WHERE E.ID = P_ID;
    END;

    PROCEDURE PKG_RESEND_EMAIL
        (
            P_ID IN TS_EMAIL_CUSTOMER.ID % TYPE,
            P_EMAIL IN TS_EMAIL_CUSTOMER.EMAIL % TYPE,
            P_RETURN OUT NUMBER
        )
        IS
            V_ID NUMBER ;
            V_TXDATE DATE;
            V_SQL nvarchar2(1000);
            V_COUNT NUMBER;
            V_STATUS VARCHAR2(10) := '';
            V_COUNT1 NUMBER;

       BEGIN


            SELECT COUNT(1) INTO V_COUNT FROM (select * from ts_email_customer union all select * from ts_email_customer_hist) WHERE ID = P_ID;
            IF V_COUNT <= 0 THEN
                P_RETURN :=-200020;
                RETURN;
            END IF;
            SELECT COUNT(1) INTO V_COUNT1 FROM ts_email_customer WHERE ID = P_ID;
            IF V_COUNT1 <= 0 THEN
                INSERT INTO ts_email_customer(ID,TRANID,CIFNO,SEACCTID,EMAIL,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS,SENDLOG,TIMESEND,TITLE,MAILCC,MODIFIED_DATE,AFACCTID)
                    SELECT ID,TRANID,CIFNO,SEACCTID,EMAIL,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS,SENDLOG,TIMESEND,TITLE,MAILCC,MODIFIED_DATE,AFACCTID FROM (select * from ts_email_customer union all select * from ts_email_customer_hist) WHERE ID = P_ID;

                DELETE FROM ts_email_customer_hist WHERE ID = P_ID;

                UPDATE TS_EMAIL_CUSTOMER
                SET  STATUS = 'N', EMAIL = P_EMAIL, SENDLOG = '', TIMESEND = TO_CHAR(CURRENT_DATE, 'HH24:MI:SS')
                WHERE ID = P_ID;
            ELSE
                UPDATE TS_EMAIL_CUSTOMER
                SET  STATUS = 'N', EMAIL = P_EMAIL, SENDLOG = '', TIMESEND = TO_CHAR(CURRENT_DATE, 'HH24:MI:SS')
                WHERE ID = P_ID;
            END IF;



            P_RETURN:= 1;
                EXCEPTION WHEN OTHERS THEN
                PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                P_RETURN:= -1;
              ROLLBACK;
            RAISE;
    END;

    PROCEDURE PROC_EMAIL_CUS_INSERT
    (
        P_CIFNO IN TS_EMAIL_CUSTOMER.cifno % TYPE,
        P_EMAIL IN TS_EMAIL_CUSTOMER.email % TYPE,
        P_TRADE_TYPE IN TS_EMAIL_CUSTOMER.TRADE_TYPE % TYPE,
        P_MSGCONTENT IN TS_EMAIL_CUSTOMER.msgcontent % TYPE,
        P_RETURN OUT NUMBER
    )
    IS
       V_ID NUMBER ;
       V_TXDATE DATE;
   BEGIN
        V_ID:= SEQ_EMAIL_CUSTOMER.NEXTVAL ;

        SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_TXDATE FROM SYSPARAMS WHERE PARAMNAME ='BUSDATE';

        INSERT INTO TS_EMAIL_CUSTOMER(ID,CIFNO, EMAIL, DATECREATE,TRADE_TYPE, MSGCONTENT,STATUS)
        VALUES(V_ID,P_CIFNO, P_EMAIL, V_TXDATE,P_TRADE_TYPE, P_MSGCONTENT,'N');

    P_RETURN:= V_ID;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
          ROLLBACK;
        RAISE;
END;



   PROCEDURE PRC_MAKE_EMAIL_THONG_BAO_PHAN_QUYEN(
    IN_USERNAME   IN VARCHAR2 ,
    IN_POSITION   IN VARCHAR2 ,
    OUT_RETURN    OUT NUMBER
   )
   IS
    V_CONTENTEMAIL VARCHAR2(4000) := '';
   BEGIN
    OUT_RETURN:=0;
    FOR VC IN  (
      SELECT * FROM TLPROFILES A WHERE A.TLTYPE IN ('MAKER', 'CHECKER', 'IT_OPS' )
      AND A.ACTIVE_DIRECTORY_EMAIL IS NOT NULL AND A.TLSTATUS  = 'A' AND A.DELETED = 0
      AND a.is_user_lk = 'Y'
     )
    LOOP
      V_CONTENTEMAIL := '<!DOCTYPE html>' ||
                      '<html lang="vi">' ||
                      '<body>' ||
                      '<style>' ||
                      '* { margin: 0; padding: 0; box-sizing: border-box; }' ||
                      'body { font-family: Arial, sans-serif; background-color: #f2f2f2; display: flex; justify-content: center; align-items: center; height: 100vh; }' ||
                      '.notification { background-color: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1); width: 650px; text-align: center; }' ||
                      '.notification h1 { color: #F00020; font-size: 1.5em; margin-bottom: 25px; }' ||
                      '.notification p { font-size: 1.1em; margin: 10px 0; }' ||
                      '.account-info p { margin: 10px 0; font-size: 1.1em; }' ||
                      '</style>' ||
                      '<div class="notification">' ||
                      '<h1>Hệ thống ngân hàng lưu ký HDBank xin thông báo</h1>' ||
                      '<p>Tài khoản khách hàng cần được CBNV phân quyền truy cập:</p>' ||
                      '<div class="account-info">' ||
                      '<p><strong>Username:</strong> ' || IN_USERNAME || '</p>' ||
                      '<p><strong>Vai trò:</strong> ' || IN_POSITION || '</p>' ||
                      '</div>' ||
                      '</div>' ||
                      '</body>' ||
                      '</html>';

        INSERT INTO TS_EMAIL_CUSTOMER (ID,EMAIL, DATECREATE,  MSGCONTENT, STATUS, TRADE_TYPE, TITLE)
        VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,vc.ACTIVE_DIRECTORY_EMAIL,F_BUSDATE,V_CONTENTEMAIL, 'N','CREATE_USER_SSO','DSB: THÔNG BÁO YÊU CẦU PHÂN QUYỀN USER SSO'  );
    END LOOP;

   EXCEPTION WHEN OTHERS THEN
    --ROLLBACK;
    OUT_RETURN := -1;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     RAISE;
   END ;

    PROCEDURE PRC_MAKE_EMAIL_CUSTOMER_CORE_COMPARE
    (
     P_CIFNO IN VARCHAR2,
     P_CHANGE_INFO IN VARCHAR2,
     P_RETURN OUT NUMBER
    )
    IS
        V_MSGCONTENT        CLOB;
        V_FULLNAME          VARCHAR2(50);
        V_STSNEW            VARCHAR2(1)     :='N' ;
        V_TRANSFER          VARCHAR2(10)    :='2209';
        V_BANK_CONTACT      VARCHAR2(20) := '. LH: 09999999999' ;
        V_ERRLOG            VARCHAR2(100) :='' ;
        v_field             VARCHAR2(1000);
        v_left              VARCHAR2(1000);
        v_right             VARCHAR2(1000);
        v_html              VARCHAR2(3000);
    BEGIN
    PKG_LOG.LOGMSG('PRC_MAKE_EMAIL_CUSTOMER_CORE_COMPARE: P_CIFNO = '||P_CIFNO||', P_CHANGE_INFO = '||P_CHANGE_INFO);
    P_RETURN := 0;

    -- Set up css cho table
    v_html := '<table border="1" cellspacing="0" cellpadding="6" style="border-collapse:collapse;width:100%;font-family:Times New Roman;font-size:13px;">
    <thead style="background-color:#f2f2f2;">
    <tr>
    <th style="width: 30%">Trường thông tin</th>
    <th style="width: 35%">Dữ liệu DSB</th>
    <th style="width: 35%">Dữ liệu Core</th>
    </tr>
    </thead><tbody>';

    --Tách chuỗi thông tin thay đổi của từng thay đổi
    FOR v_line IN (SELECT REGEXP_SUBSTR(P_CHANGE_INFO, '[^'||CHR(10)||']+', 1, LEVEL) AS line
                 FROM dual
               CONNECT BY REGEXP_SUBSTR(P_CHANGE_INFO, '[^'||CHR(10)||']+', 1, LEVEL) IS NOT NULL)
    LOOP
        -- Mỗi vòng lặp, v_line.line là 1 dòng ví dụ:
        -- "Tên khách hàng: CTCK nước ngoài  An → yathz"

        v_field := SUBSTR(v_line.line, 0, INSTR(v_line.line, ':') - 1);
        v_left  := TRIM(SUBSTR(v_line.line, INSTR(v_line.line, ':') + 1, INSTR(v_line.line, '→') - INSTR(v_line.line, ':') - 1));
        v_right := TRIM(SUBSTR(v_line.line, INSTR(v_line.line, '→') + 1));

        v_html := v_html || '<tr><td>' || v_field || '</td><td>' || v_left || '</td><td>' || v_right || '</td></tr>';
    END LOOP;

    v_html := v_html || '</tbody></table>'; --Sau khi tách dữ liệu vào bảng ta thực hiện đóng bảng


    SELECT FULLNAME INTO V_FULLNAME FROM CFMAST WHERE CIFNO = P_CIFNO;
    FOR PCUR IN (
            --Lấy danh sách các Email cần gửi thông tin khác nhau của khách hàng
            Select ACTIVE_DIRECTORY_EMAIL, TLFULLNAME from tlprofiles where IS_USER_LK = 'Y'
        )
        LOOP
            BEGIN
                V_MSGCONTENT :=
                    '<!DOCTYPE html>
                    <html lang="en">
                    <head>
                        <meta charset="UTF-8">
                        <style>
                            * {
                                box-sizing: border-box;
                                margin: 0;
                                font-size: 16px;
                            }
                            body {
                              font-family: Times New Roman;
                              color: #1a1a1a;
                              font-size: 14px;
                              line-height: 1.6;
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
                                width: 50%;
                            }

                            .w-50 {
                                width: 50%;
                            }
                            .HDB-header-date{
                                padding-top: 20px; text-align: right
                            }
                            .margin_Range{
                                margin: 10px 0;
                            }
                            h3 {
                              margin-bottom: 6px;
                              margin-top: 16px;
                              color: #003366;
                              font-style: italic;
                            }
                            .footer {
                              margin-top: 20px;
                            }
                        </style>
                    </head>

                    <body>
                        <div class="container" style="margin: 0px 80px;">
                            <div class="HDB-header">
                                <div class="overflow-hidden" style="margin-bottom: 5px">
                                    <div class="left">
                                        <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                                    </div>
                                    <div class="right">
                                        <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                                    </div>
                                </div>
                                <hr>
                                <div class="HDB-header-date">
                                    <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
                                </div>
                            </div>
                            <div class="margin_Range">
                                <span>Dear Anh/Chị,</span>
                                <p>DSB gửi thông tin khách hàng bị sai lệch giữa DSB và Core.</p>
                                <h3>Thông tin khách hàng:</h3>
                                <p>
                                  <strong>Tên KH:</strong> '||V_FULLNAME||'<br>
                                  <strong>Số CIF:</strong> '||P_CIFNO||'
                                </p>
                                <p style="margin-bottom: 2px;">Chi tiết sai lệch như sau:</p>
                                '||v_html||'
                            </div>
                            <div class="footer">
                                <p>Trân trọng,<br>
                                <strong>DSB Team</strong></p>
                            </div>
                        </div>
                    </body>';

                    V_STSNEW := 'N';
                    V_ERRLOG := '';

                    --INSERT CHO KHACH HANG NHAN
                    INSERT INTO TS_EMAIL_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,EMAIL,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS,SENDLOG , TITLE)
                    VALUES ( SEQ_EMAIL_CUSTOMER.NEXTVAL ,0 ,P_CIFNO,0,PCUR.ACTIVE_DIRECTORY_EMAIL,TRUNC(SYSDATE),
                    'COMPARE_CUSTOMER' ,TO_CLOB(V_MSGCONTENT),V_STSNEW,V_ERRLOG ,'DOI CHIEU THONG TIN KHACH HANG' ) ;

            EXCEPTION WHEN OTHERS THEN
                ROLLBACK;
                PKG_LOG.LOGMSG(' FOR PCUR TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            END ;

        END LOOP ;

        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END ;

    PROCEDURE PRC_MAKE_EMAIL_PROD_PAYMENT
    IS
        V_MSGCONTENT    clob :='' ;
        V_STSNEW        VARCHAR2(1)  :='N' ;
        V_TRADE_TYPE    VARCHAR2(10):='EVENT' ;
        V_BUSTDATE      DATE := F_BUSDATE;
        V_EVENT_ID      NUMBER DEFAULT 0;
        V_EVENT_ID_OLD  NUMBER DEFAULT 0;
        V_UPDATEEVENT   NUMBER DEFAULT 0;
        V_EVENT_CODE    VARCHAR2(100);
        V_EMAIL         VARCHAR2(100) := '';
        V_ERRLOG        VARCHAR2(100) :='' ;

        V_COUNT     NUMBER DEFAULT 0;
        V_NEXTDATE DATE ;
        V_BUSDATE DATE;
        V_STT NUMBER DEFAULT 0;
        V_EMAILMSB VARCHAR2(1000);
        V_CCEMAIL VARCHAR2(100) DEFAULT  'luuky@hdb.com.vn';
    BEGIN

    SELECT TO_DATE( A.PARAMVALUE, 'DD/MM/YYYY') INTO V_NEXTDATE  FROM SYSPARAMS A WHERE A.PARAMNAME = 'NEXTDATE';
    V_BUSDATE := F_BUSDATE;
    SELECT PARAMVALUE INTO V_EMAILMSB FROM SYSPARAMS A WHERE A.PARAMGRP = 'SYSTEM' AND A.PARAMNAME = 'EMAILMSB';

        -- KIEM TRA XEM CO NGAY THANH CHOT THANH TOAN LAI TRUNG NGAY DAO HAN SP HAY KHONG, NẾU CÓ THÌ PHẢI CẢNH BÁO EMAIL
        SELECT COUNT(0) INTO V_COUNT FROM TS_SETRAN A WHERE A.TLTXCD = '8102' AND A.STATUS = 'N' AND A.DELETED = 0 AND A.TXDATE = V_NEXTDATE;
        IF  V_COUNT > 0 THEN
          -- NEU CO THI KIEM TRA XEM CO TRUNG NGAY CHOT KHONG
          V_STT := 0;
           V_MSGCONTENT := '<html><body style="font-family:arial; font-size:16px">'
                            || '<div style="padding: 10px 0px;font-family:arial; font-size:16px">Tại ngày làm việc '|| TO_CHAR(V_NEXTDATE, 'DD/MM/YYYY')  ||
                              ' tồn tại các mã chứng khoán có ngày đáo hạn SP trùng ngày chốt DS thanh toán lãi như sau :</div>'
                            || '<table style="border-collapse: collapse">'
                                            || '<thead>'
                                                || '<tr style="font-family:arial; font-size:16px">'
                                                    || '<th style="border:1px solid #ddd">STT</th>'
                                                    || '<th style="border:1px solid #ddd">Mã chứng khoán</th>'
                                                || '</tr>'
                                            || '</thead>'
                                            || '<tbody>';
           FOR VC IN ( SELECT A.TXDATE, A.SYMBOL FROM TS_SETRAN A WHERE A.TLTXCD = '8102' AND A.STATUS = 'N' AND A.DELETED = 0 AND A.TXDATE = V_NEXTDATE
           GROUP BY A.TXDATE, A.SYMBOL   )
           LOOP
              SELECT COUNT(0) INTO V_COUNT FROM V_TS_INTEREST_CAMAST_SEARCH A WHERE A.REPORTDATE =  VC.TXDATE
              AND A.SYMBOL = VC.SYMBOL ;
              IF V_COUNT > 0 THEN
                    V_STT := V_STT + 1;
                 -- NẾU TRÙNG NGÀY CHỐT VÀ NGÀY THANH TOÁN THÌ THÔNG BÁO EMAIL
                    V_MSGCONTENT := V_MSGCONTENT ||
                     '<tr>'
                                            || '<td style="border:1px solid #ddd">' || V_STT || '</td>'
                                            || '<td style="border:1px solid #ddd">' || VC.SYMBOL || '</td>'

                                        || '</tr>';

              END IF;
           END LOOP;

             V_MSGCONTENT :=V_MSGCONTENT||'</BR>Trân trọng!</HR><BR>___________________________________________________________<DIV STYLE="FONT-SIZE:13PX">
                                <P><I>Bộ Phận Lưu ký Chứng Khoán - HDB</I></P>
                                </DIV></BODY></HTML>';

          IF V_STT > 0 THEN
                 INSERT INTO TS_EMAIL_CUSTOMER (ID, EMAIL, DATECREATE,  MSGCONTENT, STATUS, TRADE_TYPE , TITLE, MAILCC)
                SELECT SEQ_EMAIL_CUSTOMER.NEXTVAL , EMAILSEND, V_BUSTDATE, TO_CLOB(V_MSGCONTENT) , V_STSNEW, V_TRADE_TYPE ,'DSB: cảnh báo ngày đáo hạn trùng ngày chốt ds thanh toán lãi',
                 V_CCEMAIL
                    FROM (SELECT TO_CHAR(COLUMN_VALUE) EMAILSEND FROM TABLE(FN_PARSER(V_EMAILMSB,'|')))
                    WHERE INSTR(EMAILSEND,'@') > 0 AND LENGTH(EMAILSEND) > 10 ;
          END IF;


        END IF;

        COMMIT ;
    EXCEPTION WHEN OTHERS THEN
        --ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
         RAISE;
    END ;
PROCEDURE PROC_REPORT_PAYAMT
(

 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

V_TRANID VARCHAR2(100);
v_LINK VARCHAR(200);
v_month_en VARCHAR(200);
v_month varchar(5);
V_EMAIL_CONTENT_TABLE CLOB := '';
V_EMAIL_CONTENT_FOOTER CLOB := '';
V_TOTAL_SHOFTAMT NUMBER := 0;


BEGIN
P_RETURN := 0;
pkg_log.LOGMSG('pkg_ts_email_customer.PROC_REPORT_PAYAMT: Start');
  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thông báo tình trạng tiền thanh toán</title>
  <style>
  .company {
      display: flex;
      justify-content: flex-end;
      text-align: left;
      font-size: 13px;
      line-height: 1.3;
    }
    .company .right { width: 70%; text-align: right; font-style: italic; }
    body {
      font-family: Arial, sans-serif;
      margin: 40px;
      line-height: 1.5;
    }
    .title {
      text-align: center;
      margin-top: 20px;
    }
    .title h2 {
      margin: 0;
      font-size: 18px;
      font-weight: bold;
      text-transform: uppercase;
    }
    .title p {
      margin: 0;
      font-size: 14px;
      font-style: italic;
    }
    .date-line {
      text-align: right;
      margin: 20px 0;
    }
    .notice {
      margin: 10px 0;
      font-size: 14px;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 20px;
      font-size: 13px;
    }
    table, th, td {
      border: 1px solid #000;
    }
    th, td {
      padding: 6px;
      text-align: center;
      vertical-align: middle;
    }
    th {
      background: #f2f2f2;
      font-weight: bold;
    }
    .footer-note {
      margin-top: 10px;
      font-size: 12px;
      font-style: italic;
    }
    .signature {
      margin-top: 40px;
	  margin-right: 60px;
      text-align: right;
      font-size: 13px;
    }
  </style>
</head>
<body>
   <div class="company">
      <div class="left">
            <img src=https://cdn.hdbank.com.vn/hdbank-file/picture/logo_1645778839158.png alt="" style="width: 70%;">
        </div>
      <div class="right">
        <div style="font-weight:bold;">NGÂN HÀNG THƯƠNG MẠI VÀ CỔ PHẦN PHÁT TRIỂN THÀNH PHỐ HỒ CHÍ MINH</div>
        <div><b>P.DỊCH VỤ LK CHỨNG KHOÁN & NGÂN HÀNG GIÁM SÁT</b></div>
        <div><b>HDBANK - Securities Services Department</b></div>
        <div style="margin-top:8px;">
        TP HCM, ngày '||TO_CHAR(SYSDATE,'DD')||' tháng '||TO_CHAR(SYSDATE,'MM')||' năm '||TO_CHAR(SYSDATE,'YYYY')||'
        </div>
      </div>

    </div>

  <div class="title">
    <h2>THÔNG BÁO TÌNH TRẠNG TIỀN THANH TOÁN GIAO DỊCH CHỨNG KHOÁN</h2>
    <p>NOTICE OF SUFFICIENT PAYMENT STATUS FOR SECURITIES TRANSACTIONS</p>
  </div>

  <div class="notice">
    <strong>Kính gửi:</strong><br>
    Chúng tôi xin thông báo tình trạng tiền thanh toán giao dịch chứng khoán ngày '||TO_CHAR(f_busdate-1,'DD/MM/YYYY')||' như sau:<br>
    <em>We would like to inform you about the payment status for securities transactions on '||TO_CHAR(f_busdate-1,'DD/MM/YYYY')||' as follows:</em>
  </div>

  <table>
    <thead>
      <tr>
        <th>STT<br><em>No.</em></th>
        <th>Số hiệu lệnh<br><em>Order number</em></th>
        <th>Số tài khoản<br><em>Account number</em></th>
        <th>CTCK đặt lệnh<br><em>Brokerage firm</em></th>
        <th>Mã TVLK đặt lệnh<br><em>Brokerage firm code</em></th>
        <th>Mã chứng khoán<br><em>Ticker</em></th>
        <th>Số lượng khớp lệnh<br><em>Matched quantity</em></th>
        <th>Giá khớp lệnh<br><em>Matched price</em></th>
        <th>Giá trị khớp lệnh<br><em>Matched value</em></th>
        <th>Phí môi giới<br><em>Brokerage fee</em></th>
        <th>Giá trị ròng<br><em>Net value</em></th>
        <th>Số tiền đã phong toả<br><em>Amount blocked</em></th>
        <th>Số tiền thiếu hụt<br><em>Shortfall amount</em></th>
      </tr>
    </thead>
    <tbody>
    ';
FOR VC IN (SELECT ROWNUM AS STT, B.* FROM (  SELECT A.*
        FROM (
            SELECT

                O.TXDATE,
                O.AFACCTNO,
                F.FIRMNAME,
                F.DEPOCODE,
                O.SYMBOL,
                O.EXECQTTY,
                O.ORDERPRICE,
                O.EXECAMT,
                O.FEEAMT,
                (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT AS TOTAL,
                NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0) AS HOLDAMT,
                C.TRADEAMT + (SUM(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0)) OVER (
                    PARTITION BY O.TXDATE, O.AFACCTNO
                   ORDER BY
                        NVL(AF.NPFID, 0) DESC,
                        NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                        O.EXECAMT ASC,
                        F.DEPOCODE ASC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) - (SUM((O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT) OVER (
                    PARTITION BY O.TXDATE, O.AFACCTNO
                    ORDER BY
                        NVL(AF.NPFID, 0) DESC,
                        NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                        O.EXECAMT ASC,
                        F.DEPOCODE ASC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) As shoftamt
            FROM
                ODMAST O
                INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                INNER JOIN firms F ON F.FIRMID = O.FIRMID
                INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
            WHERE
                o.deleted = 0
                AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'
                AND (SELECT COUNT(*) FROM AFMAST AF  WHERE AF.REFAFACCTID = A.afacctid AND DELETED = 0 ) = 0
                AND o.status = 2
                AND O.reforderid is null
                AND O.ODTYPE = 'B'
                and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
            AND O.txdate IN (
              SELECT CLDRDATE
              FROM (
                  SELECT MAX (CLDRDATE) AS CLDRDATE
                  FROM calendars
                  WHERE CLDRTYPE = '01'
                    AND BUSDAY = 'Y'
                    AND DELETED = 0
                    AND CLDRDATE < f_busdate
              )
              WHERE ROWNUM <= 1
          )
            ORDER BY
                 -- Sắp xếp theo NPFID trước
                NVL(AF.NPFID, 0) DESC,

                -- Nếu không có NPFID, sắp xếp theo HOLDAMT (HOLDAMOUNTT0 + HOLDAMOUNTT1)
                NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                 SHOFTAMT DESC,
                -- Cuối cùng sắp xếp theo giá trị lệnh (EXECAMT)
                O.EXECAMT ASC


        ) A
        ORDER BY
              A.AFACCTNO ASC,
              A.SHOFTAMT DESC) B)
 LOOP
    V_EMAIL_CONTENT_TABLE :=V_EMAIL_CONTENT_TABLE || '
      <tr>
        <td>'|| VC.STT ||'</td>
        <td></td>
        <td>'||VC.AFACCTNO ||'</td>
        <td>'||VC.FIRMNAME ||'</td>
        <td>'||VC.DEPOCODE ||'</td>
        <td>'||VC.SYMBOL ||'</td>
        <td>'||TO_CHAR(VC.EXECQTTY,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.ORDERPRICE,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.EXECAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.FEEAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.TOTAL,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.HOLDAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.SHOFTAMT,'999G999G999G999G999') ||'</td>
      </tr>

    ';
    V_TOTAL_SHOFTAMT := V_TOTAL_SHOFTAMT + NVL(VC.SHOFTAMT,0);
 END LOOP;

  V_EMAIL_CONTENT_FOOTER := '</tbody>
    <tfoot>
      <tr>
        <td colspan="12" style="text-align:right;font-weight:bold">Tổng cộng:</td>
        <td align="center">' ||TO_CHAR(V_TOTAL_SHOFTAMT,'999G999G999G999G999') ||'</td>
      </tr>
    </tfoot>
  </table>
  <div class="footer-note">
    (*) Lệnh thanh toán được ưu tiên thanh toán theo chỉ thị sẵn của Khách hàng, Lệnh thanh toán được sắp xếp theo thứ tự giá trị tăng dần.<br>'
    ||'<em>Payment orders are prioritized based on the customer''s pre-defined instructions, and payment orders are arranged in ascending order of payment value.</em>
  </div>

  <div class="signature">
    <b>Người kiểm soát</b><br>
    <em>(Approved by)</em>
  </div>
</body>
</html>';

V_EMAIL_CONTENT := V_EMAIL_CONTENT || V_EMAIL_CONTENT_TABLE || V_EMAIL_CONTENT_FOOTER;
pkg_log.LOG_CLOB('V_EMAIL_CONTENT' || V_EMAIL_CONTENT);
  SELECT PARAMVALUE INTO V_MAIL FROM sysparams where PARAMGRP = 'SENTPAY' AND PARAMNAME = 'EMAIL';
     INSERT INTO TS_EMAIL_CUSTOMER (ID,TRANID, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,0, NULL,V_MAIL , TRUNC(SYSDATE), 'REPORT_PAY',V_EMAIL_CONTENT, 'N' ,NULL, 'BAO CAO KHA NANG THANH TOAN TIEN GIAO DICH CO PHIEU') ;
pkg_log.LOGMSG('PAYAMT2');
P_RETURN := 0;
commit;
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   /*raise;*/
END;


PROCEDURE PROC_DETAIL_PAYAMT_T1
(
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

V_TRANID VARCHAR2(100);
v_LINK VARCHAR(200);
v_month_en VARCHAR(200);
v_month varchar(5);
V_EMAIL_CONTENT_TABLE CLOB := '';
V_EMAIL_CONTENT_FOOTER CLOB := '';
V_TOTAL_SHOFTAMT NUMBER := 0;
V_TOTAL_HOLD NUMBER := 0;


BEGIN
P_RETURN := 0;
    FOR V IN (
            SELECT
                DISTINCT
               F.FIRMID,
               F.FIRMNAME,
               O.TXDATE
            FROM
                ODMAST O
                INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                INNER JOIN firms F ON F.FIRMID = O.FIRMID
                INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
            WHERE
                o.deleted = 0 AND LENGTH(A.afacctno) = 10
                AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'
                AND o.status = 2
                AND O.reforderid is null
                AND O.ODTYPE = 'B'
                and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
            AND O.txdate IN (
              SELECT CLDRDATE
              FROM (
                  SELECT MAX (CLDRDATE) AS CLDRDATE
                  FROM calendars
                  WHERE CLDRTYPE = '01'
                    AND BUSDAY = 'Y'
                    AND DELETED = 0
                    AND CLDRDATE < f_busdate
              )
              WHERE ROWNUM <= 1
          ))
 LOOP
    V_EMAIL_CONTENT := '<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>THÔNG BÁO - GIAO DỊCH THIẾU TIỀN</title>
  <style>
    @page { size: A4; margin: 0; }
    body {
      margin: 0;
      background: #ffffff;
      font-family: "Times New Roman", Times, serif;
      color: #000;
    }
    .page {
      width: 300mm;
      min-height: 297mm;
      margin: 0 auto;
      padding: 20mm 18mm;
      box-sizing: border-box;
    }
    .company {
      display: flex;
      justify-content: flex-end;
      text-align: left;
      font-size: 13px;
      line-height: 1.3;
    }
    .company .right { width: 70%; text-align: right; font-style: italic; }
    .title {
      text-align: center;
      text-transform: uppercase;
      font-weight: bold;
      font-size: 16px;
      margin: 8px 0 2px 0;
    }
    .subtitle {
      text-align: center;
      font-size: 12px;
      font-style: italic;
      margin-bottom: 14px;
      color: #333;
    }
    .intro, .para {
      font-size: 13px;
      line-height: 1.45;
      margin: 8px 0;
    }
    .table-wrap { margin-top: 8px; }
    table.report {
      width: 100%;
      border-collapse: collapse;
      font-size: 12.5px;
      table-layout: fixed;
    }
    table.report th, table.report td {
      border: 1px solid #000;
      padding: 6px 8px;
      vertical-align: middle;
      word-wrap: break-word;
      text-align: center;
    }
    table.report th {
      background: #fff;
      font-weight: bold;
      font-size: 12px;
      line-height: 1.2;
    }
    table.report td { height: 34px; }
    .total-row td { font-weight: bold; text-align: center; }
    .note { font-size: 11px; margin-top: 8px; font-style: italic; color:#333; }
    @media print {
      body { background: #fff; }
      .page { box-shadow: none; margin: 0; }
    }
  </style>
</head>
<body>
  <div class="page">
    <div class="company">
    <div class="left">
            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 60%;">
        </div>
      <div class="right">
        <div style="font-weight:bold;">Hội sở</div>
        <div>Địa chỉ: 25Bis Nguyễn Thị Minh Khai, Phường Sài Gòn, TP. Hồ Chí Minh</div>
        <div>ĐT: (848) 62 915 916 &nbsp;/ Fax: (848) 62 915 900 &nbsp;/ Website: www.hdbank.com.vn</div>
        <div style="margin-top:8px;">
        TP HCM, ngày '||TO_CHAR(SYSDATE,'DD')||' tháng '||TO_CHAR(SYSDATE,'MM')||' năm '||TO_CHAR(SYSDATE,'YYYY')||'
        </div>
      </div>

    </div>
    <div class="title">THÔNG BÁO CHI TIẾT GIAO DỊCH THIẾU TIỀN CỦA LỆNH NPF</div>
    <div class="intro">
      <strong>Kính gửi Quý VSDC và '||V.FIRMNAME||',</strong>
    </div>
    <div class="para">
      HDBank trân trọng thông báo tài khoản của khách hàng hiện tại không đủ số dư VND để thực hiện thanh toán
      cho giao dịch mua cổ phiếu không yêu cầu có đủ tiền khi đặt lệnh vào ngày giao dịch <strong>'||TO_CHAR(V.TXDATE,'DD/MM/YYYY')||'</strong>.
      Thông tin chi tiết giao dịch thiếu tiền như sau:
    </div>

    <div class="table-wrap">
      <table class="report">
        <thead>
          <tr>
            <th>Mã bảng giao dịch<br>(1)</th>
            <th>Số hiệu tài khoản<br>(2)</th>
            <th>Số hiệu lệnh<br>(3)</th>
            <th>Số xác nhận<br>(4)</th>
            <th>Mã cổ phiếu<br>(5)</th>
            <th>SL cổ phiếu khớp lệnh<br>(6)</th>
            <th>Giá khớp lệnh<br>(7)</th>
            <th>Giá trị giao dịch<br>(8)</th>
            <th>Tổng số tiền đã phong tỏa thanh toán lệnh tại NHLK<br>(9)</th>
            <th>Tổng số tiền CTCK còn phải phong tỏa<br>(10)</th>
          </tr>
        </thead>
        <tbody>

    ';
    V_TOTAL_SHOFTAMT := 0;
    V_TOTAL_HOLD := 0;
    V_EMAIL_CONTENT_TABLE := '';
    FOR VC IN (SELECT ROWNUM AS STT, B.* FROM (  SELECT A.*
            FROM (
                SELECT

                    O.TXDATE,
                    O.AFACCTNO,
                    F.FIRMNAME,
                    F.DEPOCODE,
                    O.SYMBOL,
                    O.EXECQTTY,
                    O.ORDERPRICE,
                    O.EXECAMT,
                    O.FEEAMT,
                    (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT AS TOTAL,
                    NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0) - NVL(O.feerecord,0) - CASE WHEN O.NPF_TFEE = 'Y' THEN NVL(O.FEEAMT, 0) ELSE 0 END, 0) AS HOLDAMT,
                    C.TRADEAMT + (SUM(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0)) OVER (
                        PARTITION BY O.TXDATE, O.AFACCTNO
                       ORDER BY
                            NVL(AF.NPFID, 0) DESC,
                            NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                            O.EXECAMT ASC,
                            F.DEPOCODE ASC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) - (SUM((O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT) OVER (
                        PARTITION BY O.TXDATE, O.AFACCTNO
                        ORDER BY
                            NVL(AF.NPFID, 0) DESC,
                            NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                            O.EXECAMT ASC,
                            F.DEPOCODE ASC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) As shoftamt
                FROM
                    ODMAST O
                    INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                    INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                    INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                    INNER JOIN firms F ON F.FIRMID = O.FIRMID
                    INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
                WHERE
                    o.deleted = 0 AND LENGTH(A.afacctno) = 10
                    AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'

                    AND o.status = 2
                    AND O.reforderid is null
                    AND O.ODTYPE = 'B'
                    and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                    and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
                    AND F.FIRMID = V.firmid
                AND O.txdate IN (
                  SELECT CLDRDATE
                  FROM (
                      SELECT MAX (CLDRDATE) AS CLDRDATE
                      FROM calendars
                      WHERE CLDRTYPE = '01'
                        AND BUSDAY = 'Y'
                        AND DELETED = 0
                        AND CLDRDATE < f_busdate
                  )
                  WHERE ROWNUM <= 1
              )
                ORDER BY
                     -- Sắp xếp theo NPFID trước
                    NVL(AF.NPFID, 0) DESC,

                    -- Nếu không có NPFID, sắp xếp theo HOLDAMT (HOLDAMOUNTT0 + HOLDAMOUNTT1)
                    NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                     SHOFTAMT DESC,
                    -- Cuối cùng sắp xếp theo giá trị lệnh (EXECAMT)
                    O.EXECAMT ASC


            ) A
            ORDER BY
                  A.AFACCTNO ASC,
                  A.SHOFTAMT DESC) B)
     LOOP
        V_EMAIL_CONTENT_TABLE :=V_EMAIL_CONTENT_TABLE || '
          <tr>
            <td></td>
            <td>'||VC.AFACCTNO ||'</td>
            <td></td>
            <td></td>
            <td>'||VC.SYMBOL ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.ORDERPRICE,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.HOLDAMT,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0) - NVL(VC.HOLDAMT,0),'999G999G999G999G999') ||'</td>
          </tr>

        ';
        V_TOTAL_SHOFTAMT := V_TOTAL_SHOFTAMT +NVL(VC.HOLDAMT,0);
        V_TOTAL_HOLD := V_TOTAL_HOLD +NVL( NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0) - NVL(VC.HOLDAMT,0),0);
     END LOOP;

      V_EMAIL_CONTENT_FOOTER := '<tr class="total-row">
                                    <td colspan="8">Tổng cộng</td>
                                    <td>'||TO_CHAR(NVL(V_TOTAL_SHOFTAMT,0),'999G999G999G999G999') ||'</td>
                                    <td>'||TO_CHAR(NVL(V_TOTAL_HOLD,0),'999G999G999G999G999') ||'</td>
                                  </tr>
                                </tbody>
                              </table>
                            </div>

                            <div class="note">
                              Quý CTCK vui lòng kiểm tra thông tin và chuẩn bị nguồn tiền để thanh toán cho giao dịch thiếu của lệnh NPF
                              theo Quy chế hoạt động bù trừ thanh toán giao dịch chứng khoán tại VSDC.
                            </div>

                            <div style="margin-top:12px; font-size:13px;">
                              <strong>HDBank xin thông tin đến Quý CTCK số tài khoản tiền gửi thanh toán bù trừ giao dịch chứng khoán môi giới nước ngoài của HDBank tại NHTT như sau:</strong>
                              <ul style="margin-top:6px;">
                                <li><strong>Tên chủ tài khoản:</strong> Ngân hàng Thương mại cổ phần Phát triển Thành phố Hồ Chí Minh</li>
                                <li><strong>Số tài khoản:</strong> 8610053158</li>
                                <li><strong>Tại ngân hàng:</strong> BIDV - chi nhánh Nam Kỳ Khởi Nghĩa</li>
                                <li><strong>Nội dung:</strong> '||V.FIRMNAME||'. – Thanh toán lệnh NPF ngày giao dịch '||TO_CHAR(V.TXDATE,'DD/MM/YYYY')||'</li>
                              </ul>
                              <div style="margin-top:12px;">Trân trọng!</div>
                              <div style="margin-top:12px;">HDBANK</div>
                            </div>
                          </div>
                        </body>
                        </html>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || V_EMAIL_CONTENT_TABLE || V_EMAIL_CONTENT_FOOTER;
    pkg_log.LOG_CLOB('V_EMAIL_CONTENT' || V_EMAIL_CONTENT);
    SELECT PARAMVALUE INTO V_MAIL FROM sysparams where PARAMGRP = 'SENTPAY' AND PARAMNAME = 'EMAIL';
    INSERT INTO TS_EMAIL_CUSTOMER (ID,TRANID, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
    VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,0, NULL,V_MAIL , TRUNC(SYSDATE), 'REPORT_PAY',V_EMAIL_CONTENT, 'N' ,NULL, 'THONG BAO CHO TIET GIAO DICH THIEU TIEN CUA LENH NPF') ;


 END LOOP;
P_RETURN := 0;
commit;
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   /*raise;*/
END;

PROCEDURE PROC_DETAIL_PAYAMT_T2
(
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

V_TRANID VARCHAR2(100);
v_LINK VARCHAR(200);
v_month_en VARCHAR(200);
v_month varchar(5);
V_EMAIL_CONTENT_TABLE CLOB := '';
V_EMAIL_CONTENT_FOOTER CLOB := '';
V_TOTAL_SHOFTAMT NUMBER := 0;
V_TOTAL_HOLD NUMBER := 0;


BEGIN
P_RETURN := 0;
    FOR V IN (
            SELECT
                DISTINCT
               F.FIRMID,
               F.FIRMNAME,
               O.TXDATE
            FROM
                ODMAST O
                INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                INNER JOIN firms F ON F.FIRMID = O.FIRMID
                INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
            WHERE
                o.deleted = 0 AND LENGTH(A.afacctno) = 10
                AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'

                AND o.status = 2
                AND O.reforderid is null
                AND O.ODTYPE = 'B'
                and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
            AND O.txdate IN (
              SELECT CLDRDATE
              FROM (
                  SELECT MAX (CLDRDATE) AS CLDRDATE
                  FROM calendars
                  WHERE CLDRTYPE = '01'
                    AND BUSDAY = 'Y'
                    AND DELETED = 0
                    AND CLDRDATE < f_busdate -1
              )
              WHERE ROWNUM <= 1
          ))
 LOOP
    V_EMAIL_CONTENT := '<!doctype html>
<html lang="vi">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>THÔNG BÁO - GIAO DỊCH THIẾU TIỀN</title>
  <style>
    @page { size: A4; margin: 0; }
    body {
      margin: 0;
      background: #ffffff;
      font-family: "Times New Roman", Times, serif;
      color: #000;
    }
    .page {
      width: 300mm;
      min-height: 297mm;
      margin: 0 auto;
      padding: 20mm 18mm;
      box-sizing: border-box;
    }
    .company {
      display: flex;
      justify-content: flex-end;
      text-align: left;
      font-size: 13px;
      line-height: 1.3;
    }
    .company .right { width: 70%; text-align: right; font-style: italic; }
    .title {
      text-align: center;
      text-transform: uppercase;
      font-weight: bold;
      font-size: 16px;
      margin: 8px 0 2px 0;
    }
    .subtitle {
      text-align: center;
      font-size: 12px;
      font-style: italic;
      margin-bottom: 14px;
      color: #333;
    }
    .intro, .para {
      font-size: 13px;
      line-height: 1.45;
      margin: 8px 0;
    }
    .table-wrap { margin-top: 8px; }
    table.report {
      width: 100%;
      border-collapse: collapse;
      font-size: 12.5px;
      table-layout: fixed;
    }
    table.report th, table.report td {
      border: 1px solid #000;
      padding: 6px 8px;
      vertical-align: middle;
      word-wrap: break-word;
      text-align: center;
    }
    table.report th {
      background: #fff;
      font-weight: bold;
      font-size: 12px;
      line-height: 1.2;
    }
    table.report td { height: 34px; }
    .total-row td { font-weight: bold; text-align: center; }
    .note { font-size: 11px; margin-top: 8px; font-style: italic; color:#333; }
    @media print {
      body { background: #fff; }
      .page { box-shadow: none; margin: 0; }
    }
  </style>
</head>
<body>
  <div class="page">
    <div class="company">
      <div class="left">
            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 60%;">
        </div>
      <div class="right">
        <div style="font-weight:bold;">Hội sở</div>
        <div>Địa chỉ: 25Bis Nguyễn Thị Minh Khai, Phường Sài Gòn, TP. Hồ Chí Minh</div>
        <div>ĐT: (848) 62 915 916 &nbsp;/ Fax: (848) 62 915 900 &nbsp;/ Website: www.hdbank.com.vn</div>
        <div style="margin-top:8px;">
        TP HCM, ngày '||TO_CHAR(SYSDATE,'DD')||' tháng '||TO_CHAR(SYSDATE,'MM')||' năm '||TO_CHAR(SYSDATE,'YYYY')||'
        </div>
      </div>

    </div>
    <div class="title">THÔNG BÁO CHI TIẾT GIAO DỊCH THIẾU TIỀN CỦA LỆNH NPF</div>
    <div class="intro">
      <strong>Kính gửi Quý VSDC và '||V.FIRMNAME||',</strong>
    </div>
    <div class="para">
      HDBank trân trọng thông báo tài khoản của khách hàng hiện tại không đủ số dư VND để thực hiện thanh toán
      cho giao dịch mua cổ phiếu không yêu cầu có đủ tiền khi đặt lệnh vào ngày giao dịch <strong>'||TO_CHAR(V.TXDATE,'DD/MM/YYYY')||'</strong>.
      Thông tin chi tiết giao dịch thiếu tiền như sau:
    </div>

    <div class="table-wrap">
      <table class="report">
        <thead>
          <tr>
            <th>Mã bảng giao dịch<br>(1)</th>
            <th>Số hiệu tài khoản<br>(2)</th>
            <th>Số hiệu lệnh<br>(3)</th>
            <th>Số xác nhận<br>(4)</th>
            <th>Mã cổ phiếu<br>(5)</th>
            <th>SL cổ phiếu khớp lệnh<br>(6)</th>
            <th>Giá khớp lệnh<br>(7)</th>
            <th>Giá trị giao dịch<br>(8)</th>
            <th>Tổng số tiền đã phong tỏa thanh toán lệnh tại NHLK<br>(9)</th>
            <th>Tổng số tiền CTCK còn phải phong tỏa<br>(10)</th>
          </tr>
        </thead>
        <tbody>

    ';
    V_TOTAL_SHOFTAMT := 0;
    V_TOTAL_HOLD := 0;
    V_EMAIL_CONTENT_TABLE := '';
    FOR VC IN (SELECT ROWNUM AS STT, B.* FROM (  SELECT A.*
            FROM (
                SELECT

                    O.TXDATE,
                    O.AFACCTNO,
                    F.FIRMNAME,
                    F.DEPOCODE,
                    O.SYMBOL,
                    O.EXECQTTY,
                    O.ORDERPRICE,
                    O.EXECAMT,
                    O.FEEAMT,
                    (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT AS TOTAL,
                    NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0) - NVL(O.feerecord,0) - CASE WHEN O.NPF_TFEE = 'Y' THEN NVL(O.FEEAMT, 0) ELSE 0 END, 0) AS HOLDAMT,
                    C.TRADEAMT + (SUM(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0)) OVER (
                        PARTITION BY O.TXDATE, O.AFACCTNO
                       ORDER BY
                            NVL(AF.NPFID, 0) DESC,
                            NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                            O.EXECAMT ASC,
                            F.DEPOCODE ASC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) - (SUM((O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT) OVER (
                        PARTITION BY O.TXDATE, O.AFACCTNO
                        ORDER BY
                            NVL(AF.NPFID, 0) DESC,
                            NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                            O.EXECAMT ASC,
                            F.DEPOCODE ASC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) As shoftamt
                FROM
                    ODMAST O
                    INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                    INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                    INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                    INNER JOIN firms F ON F.FIRMID = O.FIRMID
                    INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
                WHERE
                    o.deleted = 0 AND LENGTH(A.afacctno) = 10
                    AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'

                    AND o.status = 2
                    AND O.reforderid is null
                    AND O.ODTYPE = 'B'
                    and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                    and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
                    AND F.FIRMID = V.firmid
                AND O.txdate IN (
                  SELECT CLDRDATE
                  FROM (
                      SELECT MAX (CLDRDATE) AS CLDRDATE
                      FROM calendars
                      WHERE CLDRTYPE = '01'
                        AND BUSDAY = 'Y'
                        AND DELETED = 0
                        AND CLDRDATE < f_busdate - 1
                  )
                  WHERE ROWNUM <= 1
              )
                ORDER BY
                     -- Sắp xếp theo NPFID trước
                    NVL(AF.NPFID, 0) DESC,

                    -- Nếu không có NPFID, sắp xếp theo HOLDAMT (HOLDAMOUNTT0 + HOLDAMOUNTT1)
                    NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                     SHOFTAMT DESC,
                    -- Cuối cùng sắp xếp theo giá trị lệnh (EXECAMT)
                    O.EXECAMT ASC


            ) A
            ORDER BY
                  A.AFACCTNO ASC,
                  A.SHOFTAMT DESC) B)
     LOOP
        V_EMAIL_CONTENT_TABLE :=V_EMAIL_CONTENT_TABLE || '
          <tr>
            <td></td>
            <td>'||VC.AFACCTNO ||'</td>
            <td></td>
            <td></td>
            <td>'||VC.SYMBOL ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.ORDERPRICE,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.HOLDAMT,0),'999G999G999G999G999') ||'</td>
            <td>'||TO_CHAR(NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0) - NVL(VC.HOLDAMT,0),'999G999G999G999G999') ||'</td>
          </tr>

        ';
        V_TOTAL_SHOFTAMT := V_TOTAL_SHOFTAMT +NVL( VC.HOLDAMT,0);
        V_TOTAL_HOLD := V_TOTAL_HOLD +NVL( NVL(VC.EXECQTTY,0) * NVL(VC.ORDERPRICE,0) - NVL(VC.HOLDAMT,0),0);
     END LOOP;

      V_EMAIL_CONTENT_FOOTER := '<tr class="total-row">
                                    <td colspan="8">Tổng cộng</td>
                                    <td>'||TO_CHAR(NVL(V_TOTAL_SHOFTAMT,0),'999G999G999G999G999') ||'</td>
                                    <td>'||TO_CHAR(NVL(V_TOTAL_HOLD,0),'999G999G999G999G999') ||'</td>
                                  </tr>
                                </tbody>
                              </table>
                            </div>

                            <div class="note">
                              Quý CTCK vui lòng kiểm tra thông tin và chuẩn bị nguồn tiền để thanh toán cho giao dịch thiếu của lệnh NPF
                              theo Quy chế hoạt động bù trừ thanh toán giao dịch chứng khoán tại VSDC.
                            </div>

                            <div style="margin-top:12px; font-size:13px;">
                              <strong>HDBank xin thông tin đến Quý CTCK số tài khoản tiền gửi thanh toán bù trừ giao dịch chứng khoán môi giới nước ngoài của HDBank tại NHTT như sau:</strong>
                              <ul style="margin-top:6px;">
                                <li><strong>Tên chủ tài khoản:</strong> Ngân hàng Thương mại cổ phần Phát triển Thành phố Hồ Chí Minh</li>
                                <li><strong>Số tài khoản:</strong> 8610053158</li>
                                <li><strong>Tại ngân hàng:</strong> BIDV - chi nhánh Nam Kỳ Khởi Nghĩa</li>
                                <li><strong>Nội dung:</strong> '||V.FIRMNAME||'. – Thanh toán lệnh NPF ngày giao dịch '||TO_CHAR(V.TXDATE,'DD/MM/YYYY')||'</li>
                              </ul>
                              <div style="margin-top:12px;">Trân trọng!</div>
                              <div style="margin-top:12px;">HDBANK</div>
                            </div>
                          </div>
                        </body>
                        </html>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || V_EMAIL_CONTENT_TABLE || V_EMAIL_CONTENT_FOOTER;
    pkg_log.LOG_CLOB('V_EMAIL_CONTENT' || V_EMAIL_CONTENT);
    SELECT PARAMVALUE INTO V_MAIL FROM sysparams where PARAMGRP = 'SENTPAY' AND PARAMNAME = 'EMAIL';
    INSERT INTO TS_EMAIL_CUSTOMER (ID,TRANID, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
    VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,0, NULL,V_MAIL , TRUNC(SYSDATE), 'REPORT_PAY',V_EMAIL_CONTENT, 'N' ,NULL, 'THONG BAO CHO TIET GIAO DICH THIEU TIEN CUA LENH NPF') ;


 END LOOP;
P_RETURN := 0;
commit;
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   /*raise;*/
END;
END;
/
