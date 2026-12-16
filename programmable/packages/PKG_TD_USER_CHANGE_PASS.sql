CREATE OR REPLACE PACKAGE pkg_td_user_change_pass
IS
-- Hungnd 30.06.2025
-- Sửa tiêu đề email
 PROCEDURE PROC_CHANGE_PASS
    (
        P_EMAIL IN VARCHAR2,
        P_USERNAME IN VARCHAR2,
        P_PHONE IN VARCHAR2,
        P_NEWPASS IN VARCHAR2,
        P_RETURN IN OUT NUMBER
    );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_td_user_change_pass
IS
 PROCEDURE PROC_CHANGE_PASS
    (
        P_EMAIL IN VARCHAR2,
        P_USERNAME IN VARCHAR2,
        P_PHONE IN VARCHAR2,
        P_NEWPASS IN VARCHAR2,
        P_RETURN IN OUT NUMBER
    )
    IS
    V_PASS              VARCHAR2(100);
    V_PASS_HASH         VARCHAR2(100);
    V_CHECK_USER        NUMBER :=0 ;
    V_EMAIL_TITLE       VARCHAR2(512);
    V_EMAIL_CONTENT     clob := '';
    V_STSNEW            VARCHAR2(1)     :='N';
    V_ERRLOG            VARCHAR2(100) :='';
    V_STAFFNAME 			VARCHAR2(100);
    V_LOCKED    VARCHAR2(10);
    BEGIN

        V_PASS:= UPPER(P_USERNAME) || P_NEWPASS;
        V_PASS_HASH := hash_sha256(V_PASS);
        P_RETURN := 0;

        pkg_log.logmsg('password: ' || V_PASS_HASH || ', v_pass: ' || V_PASS);
        SELECT COUNT(0) INTO V_CHECK_USER FROM USERONLINE WHERE USERNAME = P_USERNAME AND EMAIL = P_EMAIL AND PHONE = P_PHONE AND STATUS = 'A';
        IF(V_CHECK_USER = 0) THEN
            PKG_LOG.LOGMSG('V_PASS: P_USERNAME:' || P_USERNAME || ', P_NEWPASS:'|| P_NEWPASS);
            P_RETURN := -200051 ;
            RETURN;
        END IF;

       	SELECT COUNT(0) INTO V_CHECK_USER FROM USERONLINE WHERE USERNAME = P_USERNAME AND USER_TYPE = '01';
        IF(V_CHECK_USER = 0) THEN
            P_RETURN := -220203 ;
            RETURN;
        END IF;

        SELECT locked INTO V_LOCKED FROM USERONLINE WHERE USERNAME = P_USERNAME AND EMAIL = P_EMAIL AND PHONE = P_PHONE AND STATUS = 'A';
        IF V_LOCKED = 'Y' THEN
            P_RETURN := -200054;
            RETURN;
        END IF;

       	SELECT STAFF_NAME  INTO V_STAFFNAME FROM USERONLINE WHERE USERNAME = P_USERNAME;

         V_EMAIL_TITLE :=   'HDBANK: PASSWORD RESET';

        V_EMAIL_CONTENT := '
			<!DOCTYPE html>
			<html lang="en">
			<head>
			    <meta charset="UTF-8">
			    <meta name="viewport" content="width=device-width, initial-scale=1.0">
			    <title>Thông báo hệ thống</title>
			    <style>
			        body {font-family: Arial, sans-serif;background-color: #f4f4f4;padding: 20px;}
			        .email-container {max-width: 600px;margin: 0 auto;background-color: #ffffff;padding: 20px; border: 1px solid #dddddd;border-radius: 8px;}
			        .email-header {background-color: #BE1128;padding: 10px;color: white;text-align: center;border-radius: 8px 8px 0 0;}
			        .email-body {padding: 20px;text-align: left;color: #333;}
			        .email-body p {font-size: 16px;line-height: 1.6;}
			        .email-footer {padding: 10px;text-align: center;font-size: 14px;color: #888;}
			        .btn {display: inline-block;padding: 10px 15px;background-color: #4CAF50;color: white;text-decoration: none;border-radius: 5px;font-size: 16px;}
			    </style>
			</head>
			<body>
			    <div class="email-container">
			        <div class="email-header">
			            <h2>NOTIFICATION FROM HDBANK</h2>
			        </div>
			        <div class="email-body">
			            <p>Dear Mr/Ms. <strong>' || UPPER(V_STAFFNAME) || '</strong>,</p>
			            <p>Your password has been changed to: <strong>' || P_NEWPASS || '</strong> Please log in and update it soon for better security.</p>
			            <p>Best regards,</p>
			            <p>HDBank</p>
			        </div>
			    </div>
			</body>
			</html>';

        IF(V_CHECK_USER > 0) THEN
            UPDATE USERONLINE SET PASSWORD = V_PASS_HASH WHERE USERNAME = P_USERNAME;

            INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
            VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, NULL, NULL, NULL, P_EMAIL, TRUNC(SYSDATE), NULL, TO_CLOB(V_EMAIL_CONTENT), V_STSNEW ,V_ERRLOG, V_EMAIL_TITLE) ;
        END IF;

    COMMIT;
    EXCEPTION
    WHEN OTHERS THEN
        P_RETURN := -1;
          ROLLBACK;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;
END;
/
