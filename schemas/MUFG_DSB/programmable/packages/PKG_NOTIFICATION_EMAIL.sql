CREATE OR REPLACE PACKAGE PKG_NOTIFICATION_EMAIL
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
-- Version 16.05.2025
-- Purpose: Chứa các thủ tục xử lý luồng duyệt chốt phân bổ có lưu thêm số dư chờ huỷ
--
-- MODIFICATION HISTORY
-- Hungnd      20.05.2025    Sửa mail duyệt thêm mới tài khoản khách hàng
-- Hungnd      30.06.205     Sửa tiêu đề email
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below
    PROCEDURE NOTIFY_DAILY_CLOSURE_WARNING(IN_EMAIL IN VARCHAR2);
    PROCEDURE NOTIFY_NEW_TRANSACTION(IN_ID IN NUMBER);
    	PROCEDURE NOTIFY_TRAN_OTP(IN_REFTRANID IN NUMBER, IN_OTPCODE IN VARCHAR2, IN_USERID IN VARCHAR2);
   PROCEDURE NOTIFY_LOGIN_OTP(IN_REFUSERNAME IN VARCHAR2, IN_OTPCODE IN VARCHAR2);
END PKG_NOTIFICATION_EMAIL;
/

CREATE OR REPLACE PACKAGE BODY PKG_NOTIFICATION_EMAIL
IS
 	PROCEDURE NOTIFY_DAILY_CLOSURE_WARNING(IN_EMAIL IN VARCHAR2)
 	IS
 		V_EMAIL_TITLE       VARCHAR2(512);
   		V_EMAIL_CONTENT     clob;
 	BEGIN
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
			            <h2>THÔNG BÁO CÒN CHỈ THỊ TỪ WEBTRADING CHƯA ĐƯỢC XỬ LÝ</h2>
			        </div>
			        <div class="email-body">
			            <p style="color: #BE1128; font-size: 20px;"><strong>Thực hiện xử lý đóng ngày không thành công.</strong></p>
			            <p><strong>Bước thực hiện: </strong> Kiểm tra điều kiện đóng ngày</p>
			            <p><strong>Thông báo lỗi: </strong>Thời điểm đóng ngày, còn chỉ thị từ webtrading chưa được xử lý. Vui lòng truy cập vào hệ thống, phân hệ Online Trading || Quản lý giao dịch || Thực hiện chỉ thị để kiểm tra và hoàn thành chỉ thị trong thời gian sớm nhất.</p>
			        </div>
			    </div>
			</body>
			</html>';
	 	V_EMAIL_TITLE := 'HDB: CẢNH BÁO CUỐI NGÀY';

    	INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
    	VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, 0, '' , NULL, IN_EMAIL, SYSDATE, 'NOTI_RUN_BATCH',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;
	END;

	PROCEDURE NOTIFY_NEW_TRANSACTION(IN_ID IN NUMBER)
 	IS
 		V_EMAIL_TITLE       VARCHAR2(512);
   		V_EMAIL_CONTENT     clob;
   		V_VNTXDESC TLTX.VN_TXDESC%TYPE;
   		V_STAFFNAME USERONLINE.STAFF_NAME%TYPE;
   		V_APPROVEDDATE TD_REGISTER_MASTER.APPROVED_DATE%TYPE;
 	BEGIN
        SELECT B.VN_TXDESC, C.STAFF_NAME , A.APPROVED_DATE INTO V_VNTXDESC, V_STAFFNAME, V_APPROVEDDATE
	    FROM TD_REGISTER_MASTER A
	    INNER JOIN TLTX B ON B.TLTXCD = a.TLTXCD
	    INNER JOIN USERONLINE C ON C.ID = A.APPROVED_BY
	    WHERE A.ID = IN_ID;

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
			        li{list-style-type: none; line-height: 30px;}
			    </style>
			</head>
			<body>
			    <div class="email-container">
			        <div class="email-header">
			            <h2>THÔNG BÁO CHỈ THỊ KHÁCH HÀNG MỚI TỪ WEBTRADING</h2>
			        </div>
			        <div class="email-body" >
			            <p>Đã có chỉ thị khách hàng mới từ hệ thống Web Trading. Xin vui lòng kiểm tra và xử lý chỉ thị này trong thời gian sớm nhất. Thông tin chi tiết của giao dịch:</p>
			            <ul style="margin-left: 20px; ">
			                <li>- Mã giao dịch: <strong>' || IN_ID || '</strong></li>
			                <li>- Loại giao dịch: ' || V_VNTXDESC || '</li>
			                <li>- Người duyệt: ' || V_STAFFNAME || '</li>
			                <li>- Ngày duyệt: ' || TO_CHAR(V_APPROVEDDATE, 'HH24:MI:SS DD-MM-YYYY') || '</li>
			            </ul>
			        </div>
			    </div>
			</body>
			</html>';
	 	V_EMAIL_TITLE := 'THÔNG BÁO CÓ GIAO DỊCH ĐÃ ĐƯỢC DUYỆT THÀNH CÔNG TỪ WEB';

	 	FOR VC IN  (
	          SELECT * FROM TLPROFILES A WHERE A.TLTYPE IN ('MAKER', 'CHECKER')
	          AND A.ACTIVE_DIRECTORY_NAME IS NOT NULL AND A.TLSTATUS  = 'A' AND A.DELETED = 0
	         )
	        LOOP
					INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
    				VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, 0, '' , NULL, VC.ACTIVE_DIRECTORY_EMAIL, SYSDATE, 'NOTIFY_NEW_TRANSACTION',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;
	        END LOOP;
	END;

	PROCEDURE NOTIFY_TRAN_OTP(IN_REFTRANID IN NUMBER, IN_OTPCODE IN VARCHAR2, IN_USERID IN VARCHAR2)
 	IS
 		V_EMAIL_TITLE       VARCHAR2(512);
   		V_EMAIL_CONTENT     clob;
   	    V_USERNAME USERONLINE.STAFF_NAME%TYPE;
   	    V_EMAIL USERONLINE.EMAIL%TYPE;
   	    V_OTPTIME NUMBER;
 	BEGIN
	 	SELECT U.STAFF_NAME, U.EMAIL INTO V_USERNAME, V_EMAIL  FROM USERONLINE u WHERE u.ID = TO_NUMBER(IN_USERID);
	 	SELECT TO_NUMBER(S.PARAMVALUE) INTO V_OTPTIME  FROM SYSPARAMS s WHERE S.PARAMGRP = 'OL' AND S.PARAMNAME = 'OTP_TIME';
	 	V_EMAIL_CONTENT := '
			<!DOCTYPE html>
			<html lang="en">
			<head>
			    <meta charset="UTF-8">
			    <meta name="viewport" content="width=device-width, initial-scale=1.0">
			    <title>Thông báo hệ thống</title>
			    <style>
			        body {font-family: Arial, sans-serif;background-color: #f4f4f4;padding: 20px;}
			        .email-container {max-width: 650px;margin: 0 auto;background-color: #ffffff;padding: 20px; border: 1px solid #dddddd;border-radius: 8px;}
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
			            <h2>TRANSACTION AUTHENTICATION - YOUR OTP CODE</h2>
			        </div>
			        <div class="email-body">
			            <p>Dear Mr/Ms.<strong> ' || V_USERNAME || ' </strong>,</p>
			            <p>The OTP code for transaction authentication ' || IN_REFTRANID || ' is: <strong> ' || IN_OTPCODE || ' </strong></p>
			            <p>Please do not share this OTP code with anyone. This is a security code used to verify your identity and ensure the safety of your transaction.</p>
			            <p style="color: #BE1128; font-size: 12px;"><i>Note: The verification code can only be used to authenticate your account within || V_OTPTIME || minutes, and incorrect attempts are limited to 3 times.</i></p>
			        </div>
			    </div>
			</body>
			</html>';
	 	V_EMAIL_TITLE := 'TRANSACTION AUTHENTICATION - YOUR OTP CODE';


		INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
		VALUES
		(SEQ_EMAIL_CUSTOMER.NEXTVAL, 0, '' , NULL, V_EMAIL, SYSDATE, 'TRAN_OTP',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;

	END;

PROCEDURE NOTIFY_LOGIN_OTP(IN_REFUSERNAME IN VARCHAR2, IN_OTPCODE IN VARCHAR2)
 	IS
 		V_EMAIL_TITLE       VARCHAR2(512);
   		V_EMAIL_CONTENT     clob;
   	    V_USERNAME USERONLINE.STAFF_NAME%TYPE;
   	    V_EMAIL USERONLINE.EMAIL%TYPE;
   	    V_OTPTIME NUMBER;
 	BEGIN
	 	SELECT U.EMAIL INTO  V_EMAIL  FROM USERONLINE u WHERE u.USERNAME = IN_REFUSERNAME;
	 	SELECT TO_NUMBER(S.PARAMVALUE) INTO V_OTPTIME  FROM SYSPARAMS s WHERE S.PARAMGRP = 'OL' AND S.PARAMNAME = 'OTP_TIME';
	 	V_EMAIL_CONTENT := '
			<!DOCTYPE html>
			<html lang="en">
			<head>
			    <meta charset="UTF-8">
			    <meta name="viewport" content="width=device-width, initial-scale=1.0">
			    <title>Thông báo hệ thống</title>
			    <style>
			        body {font-family: Arial, sans-serif;background-color: #f4f4f4;padding: 20px;}
			        .email-container {max-width: 650px;margin: 0 auto;background-color: #ffffff;padding: 20px; border: 1px solid #dddddd;border-radius: 8px;}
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
                        <h2>ACCOUNT VERIFICATION - YOUR OTP CODE</h2>
                    </div>
                    <div class="email-body">
                        <p>Your account verification OTP code is: <strong> ' || IN_OTPCODE || ' </strong></p>
                        <p>Please do not share this OTP code with anyone. It is a security code used to verify your identity and ensure the safety of your account.</p>
                        <p style="color: #BE1128; font-size: 12px;"><i>Note: The verification code can only be used to authenticate your account within' || V_OTPTIME || 'minutes, and incorrect attempts are limited to 3 times.</i></p>
                    </div>
                </div>
			</body>
			</html>';
	 	V_EMAIL_TITLE := 'ACCOUNT VERIFICATION - YOUR OTP CODE';


		INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
		VALUES
		(SEQ_EMAIL_CUSTOMER.NEXTVAL, 0, '' , NULL, V_EMAIL, SYSDATE, 'TRAN_OTP',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;

	END;
END;
/
