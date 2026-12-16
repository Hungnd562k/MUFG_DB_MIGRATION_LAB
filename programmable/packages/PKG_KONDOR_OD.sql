CREATE OR REPLACE PACKAGE pkg_kondor_od
  IS
  -- Hungnd modified 03.09.2025
  -- Sửa lại dòng insert firms, af_firms bị lỗi do thêm cột
PROCEDURE  PROC_IMPORT_INSERT
(
  P_RETURN OUT NUMBER,
 P_RETURN_ERROR IN OUT VARCHAR2,
 P_VIA IN VARCHAR2,
 P_FILENAME IN VARCHAR2,
 P_CONTENT IN CLOB ,
 P_CREATED_BY IN VARCHAR2
) ;
PROCEDURE PROC_GET_DATA_BY_FILENAME
(
 P_FILENAME IN VARCHAR2,
 P_CURSOR OUT PKG_COMMON.TCURSOR
);
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_kondor_od
IS

PROCEDURE  PROC_IMPORT_INSERT
(
 P_RETURN OUT NUMBER,
 P_RETURN_ERROR IN OUT VARCHAR2,
 P_VIA IN VARCHAR2,
 P_FILENAME IN VARCHAR2,
 P_CONTENT IN CLOB ,
 P_CREATED_BY IN VARCHAR2
)
IS
V_COUNT NUMBER;
V_CONTENT_LENGTH NUMBER := 0;
V_CONTENT_LENGTH_NEW NUMBER := 0;
BEGIN
  P_RETURN := 0;

  SELECT COUNT(0) INTO V_COUNT FROM KONDOR_BOND_IMPORT A WHERE A.DELETED = 0 AND A.FILENAME = UPPER(P_FILENAME);
dbms_output.put_line('111');
  IF V_COUNT =  0 THEN
        V_CONTENT_LENGTH := 0;
        INSERT INTO KONDOR_BOND_IMPORT (
        VIA, FILENAME, CONTENT, CREATED_BY, created_date, STATUS, DELETED, IMPORTDATE, BUSDATE, TOTAL_ROWS
        ) VALUES
        (P_VIA, UPPER(P_FILENAME), P_CONTENT, P_CREATED_BY, sysdate, 'NEW', 0, SYSDATE, F_BUSDATE, 0 );
    ELSE
        UPDATE  KONDOR_BOND_IMPORT A SET A.CONTENT = P_CONTENT, IMPORTDATE = SYSDATE, BUSDATE = F_BUSDATE
        WHERE A.FILENAME = UPPER(P_FILENAME);

       SELECT TOTAL_ROWS INTO    V_CONTENT_LENGTH FROM KONDOR_BOND_IMPORT  A WHERE A.FILENAME = UPPER(P_FILENAME);


  END IF;


  -- thu hien xu ly doc email
  DECLARE

      v_email_content CLOB ;
      V_EMAIL_TITLE VARCHAR2(200);
  BEGIN
   V_COUNT :=0;


  -- Lấy độ dài của CLOB
     V_CONTENT_LENGTH_NEW := DBMS_LOB.getlength(P_CONTENT);




  IF V_CONTENT_LENGTH <> V_CONTENT_LENGTH_NEW THEN
     V_EMAIL_TITLE :=   'DSB:THÔNG BÁO LỆNH TỪ HỆ THỐNG FA';
     v_email_content := '
             <!DOCTYPE html>
        <html lang="en">
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Thông báo hệ thống</title>
            <style>

                body {
                    font-family: Arial, sans-serif;
                    background-color: #f4f4f4;
                    padding: 20px;
                }

                .email-container {
                    max-width: 600px;
                    margin: 0 auto;
                    background-color: #ffffff;
                    padding: 20px;
                    border: 1px solid #dddddd;
                    border-radius: 8px;
                }

                .email-header {
                    background-color: #4CAF50;
                    padding: 10px;
                    color: white;
                    text-align: center;
                    border-radius: 8px 8px 0 0;
                }

                .email-body {
                    padding: 20px;
                    text-align: left;
                    color: #333;
                }

                .email-body p {
                    font-size: 16px;
                    line-height: 1.6;
                }

                .email-footer {
                    padding: 10px;
                    text-align: center;
                    font-size: 14px;
                    color: #888;
                }

                .btn {
                    display: inline-block;
                    padding: 10px 15px;
                    background-color: #4CAF50;
                    color: white;
                    text-decoration: none;
                    border-radius: 5px;
                    font-size: 16px;
                }
            </style>
        </head>
        <body>
            <div class="email-container">
                <div class="email-header">
                    <h2>Thông báo lệnh từ FA</h2>
                </div>
                <div class="email-body">
                    <p>Hệ thống thông báo có cập nhật mới tại file lệnh từ FA.</p>
                    <p><strong>Tên file:</strong> '|| P_FILENAME || '</p>
                    <p>Vui lòng kiểm tra file lệnh để cập nhật thông tin mới nhất.</p>
                </div>
            </div>
        </body>
        </html> ';

         FOR VC IN  (
          SELECT * FROM TLPROFILES A WHERE A.TLTYPE IN ('MAKER' )
          AND A.ACTIVE_DIRECTORY_NAME IS NOT NULL AND A.TLSTATUS  = 'A' AND A.DELETED = 0
         )
        LOOP

          INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
          VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, 0, '' , NULL, NVL( vc.ACTIVE_DIRECTORY_EMAIL, vc.ACTIVE_DIRECTORY_NAME), SYSDATE, 'OD_FA_NOTI',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;


        END LOOP;

  END IF;

   EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
  END;


   UPDATE  KONDOR_BOND_IMPORT A SET  A.TOTAL_ROWS = V_CONTENT_LENGTH_NEW
        WHERE A.FILENAME = UPPER(P_FILENAME);

 EXCEPTION WHEN OTHERS THEN
   P_RETURN := -1;
   P_RETURN_ERROR := 'CO LOI XAY RA TRONG QUA TRINH LUU FILE XUONG DATABASE';
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;

PROCEDURE PROC_GET_DATA_BY_FILENAME
(
 P_FILENAME IN VARCHAR2,
 P_CURSOR OUT PKG_COMMON.TCURSOR
)
IS
V_AFACCTNO VARCHAR2(20);
V_AFACCTID NUMBER;
V_COUNT NUMBER;

BEGIN
/*SELECT A.AFACCTNO, AFACCTID INTO V_AFACCTNO, V_AFACCTID FROM AFMAST A
 WHERE A.AFACCTNO LIKE  PKG_COMMON.C_AF_FIX_TD ||'%'  AND A.STATUS IN (2) AND A.DELETED = 0;*/
 SELECT A.AFACCTNO, AFACCTID INTO V_AFACCTNO, V_AFACCTID FROM AFMAST A
 WHERE SUBSTR( A.AFACCTNO,1,4)  =    PKG_COMMON.C_AF_FIX_TD     AND A.STATUS IN (2) AND A.DELETED = 0;

pkg_log.LOGMSG('PROC_GET_DATA_BY_FILENAME:' || P_FILENAME );
   OPEN P_CURSOR FOR SELECT V_AFACCTNO AFACCTNO, A.* FROM KONDOR_BOND_IMPORT A WHERE UPPER( A.FILENAME) = UPPER(P_FILENAME);

   SELECT COUNT(0) INTO V_COUNT FROM FIRMS A WHERE A.FIRMID = '0000';
   IF V_COUNT = 0 THEN
       INSERT INTO firms (FIRMID,TRADECODE,DEPOCODE,TYPE,FIRMNAME,SHORTNAME,TRADENAME,ADDRESS,PHONE,FAX,EMAIL,WEBSITE,LICENSENO,LICENSEDATE,LICENSEISSUER,CAPITAL,REPNAME,REPPOSITION,REPCARDNO,REPCARDDATE,REPCARDISSUER,STAFFNAME,STAFFPOSITION,STAFFPHONE,STAFFCELLPHONE,STAFFEMAIL,NOTES,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE,BANKACCTNO,PASSWORD,BICCODE,PAYTAX,STATUS,NPF_TFEE)
       VALUES(0,'0000','0000','C','NONE',NULL,NULL,'NONE',NULL,NULL,NULL,NULL,NULL,TO_DATE('2023-10-09 00:00:00', 'YYYY-MM-DD HH24:MI:SS'),NULL,NULL,NULL,NULL,NULL,TO_DATE('2023-10-09 00:00:00', 'YYYY-MM-DD HH24:MI:SS'),NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,'6430',TO_DATE('2023-10-09 00:00:00', 'YYYY-MM-DD HH24:MI:SS'),NULL,NULL,NULL,NULL,NULL,'N','A',NULL);
     INSERT INTO af_firms (AFACCTID,FIRMID,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE,ISSHOW,STATUS,NPFID)
     VALUES(V_AFACCTID,0,0,'1521',TO_DATE('2025-05-14 00:00:00', 'YYYY-MM-DD HH24:MI:SS'),NULL,NULL,1,'N',NULL);
   END IF;

 EXCEPTION WHEN OTHERS THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;




END;
/
