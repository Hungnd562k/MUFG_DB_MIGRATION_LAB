CREATE OR REPLACE PACKAGE pkg_soft_otp
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Hungnd      20.05.2025    Sửa nội dung email
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below

   PROCEDURE INSERT_EMAIL_ACTIVE_CODE(V_ACTIVE_CODE IN VARCHAR2, V_RECEIVE_EMAIL IN VARCHAR2, V_FULL_NAME IN NVARCHAR2, V_USER_NAME IN VARCHAR2);

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_soft_otp
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE INSERT_EMAIL_ACTIVE_CODE(V_ACTIVE_CODE IN VARCHAR2, V_RECEIVE_EMAIL IN VARCHAR2, V_FULL_NAME IN NVARCHAR2, V_USER_NAME IN VARCHAR2)
    IS
      -- Enter the procedure variables here. As shown below
     -- variable_name        datatype  NOT NULL DEFAULT default_value;
     V_EMAIL_TITLE  VARCHAR2(512) := 'DSB-HDBank Smart OTP';
     V_EMAIL_CONTENT  clob := '';
     V_STSNEW            VARCHAR2(1)     :='N';
     V_ERRLOG            VARCHAR2(100) :='';
   BEGIN
        -- V_EMAIL_CONTENT := 'Test active code' || V_ACTIVE_CODE;

        V_EMAIL_CONTENT := '<!DOCTYPE html>
            <html lang="en">
            <head>
                <meta charset="UTF-8">
                <title>Active Code</title>
            </head>
            <body>
                <div>
                    <p>Kính gửi Quý Khách hàng/<i>Dear Customer</i></p>
                    <p>Họ tên/<i>Full Name</i>: ' || V_FULL_NAME || '</p>
                    <p>Tên đăng nhập/<i>User name</i>: ' || V_USER_NAME ||' </p>
                </div>

                <div>
                    <p>HDBank trân trọng thông báo tới Quý khách mã kích hoạt HDBank Smart OTP: ' || V_ACTIVE_CODE ||'</p>
                    <p>
                        <i>
                            HDBank would like to inform you the authentication method of transactions in HDBank Online for Corporate has been converted to HDBank Smart OTP. The HDBank Smart OTP activation code: 925021
                        </i>
                    </p>
                </div>
                <div>
                    <p>
                        Quý khách vui lòng tải ứng dụng HDBank Smart OTP trên App store đối với hệ điều hành IOS hoặc Play Store đối với hệ điều hành Android và sử dụng mã kích hoạt 925021 để thực hiện kích hoạt ứng dụng HDBank Smart OTP
                    </p>
                    <p>
                        <i>
                            Please download the application HDBank Smart OTP on the App Store for IOS or Play Store for Android and use the activation code to activate the HDBank Smart OTP Application
                        </i>
                    </p>
                </div>
                <div>
                    <p>Mọi yêu cầu cần được hỗ trợ, Quý khách vui lòng liên hệ/<i>For assistance, please contact</i>:</p>
                    <p>Dịch vụ Khách hàng 24/7/<i>Customer service 24/7</i></p>
                    <p>- Điện thoại/Phone: <a href="tel:(+84) ">(+84) </a>/<a href="tel:1900 6060">1900 6060</a> (không bao gồm thuê bao quốc tế/<i>International call not supported</i>)</p>
                    <p>- Email: <a href="mailto:info@hdbank.com.vn">info@hdbank.com.vn</a></p>
                </div>
                <div>
                    <p>
                        Ngân hàng thương mại cổ phần Phát triển Thành phố Hồ Chí Minh – HDBank
                    </p>
                </div>
            </body>
            </html>';

        INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
        VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, NULL, NULL, NULL, V_RECEIVE_EMAIL, TRUNC(SYSDATE), NULL, TO_CLOB(V_EMAIL_CONTENT), V_STSNEW ,V_ERRLOG, V_EMAIL_TITLE) ;
   EXCEPTION WHEN OTHERS THEN
        --ROLLBACK;
        PKG_LOG.LOGMSG('TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
         RAISE;
   END;

   -- Enter further code below as specified in the Package spec.
END;
/
