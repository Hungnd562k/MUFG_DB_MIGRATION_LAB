CREATE OR REPLACE PACKAGE PKG_CHECK_EXP
  IS
PROCEDURE PROC_CHECK_NOTICE_EXP
   ( P_CIFNO IN NUMBER ,
     P_RETURN  OUT VARCHAR);
PROCEDURE PROC_CHECK_NOTICE_EXP_CA
   ( P_CAID IN NUMBER ,
     P_RETURN  OUT VARCHAR);
PROCEDURE PROC_EMAIL_NOTCE_EXP;
END;
/

CREATE OR REPLACE PACKAGE BODY PKG_CHECK_EXP
IS
PROCEDURE PROC_CHECK_NOTICE_EXP
   ( P_CIFNO IN NUMBER ,
     P_RETURN  OUT VARCHAR)
IS
    V_COUNT NUMBER;
    V_IDCARDDUEDATE VARCHAR(30 CHAR);
BEGIN
    SELECT COUNT(*) INTO V_COUNT FROM CFMAST WHERE CIFNO = P_CIFNO  AND NVL(DELETED,0) = 0 AND STATUS = 'A';
    IF V_COUNT  > 0 THEN
        --  Kiem tra ngay het han giay phep kinh doanh.
        SELECT COUNT(*) INTO V_COUNT FROM CFMAST WHERE CIFNO = P_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
        IF (V_COUNT > 0) THEN

            SELECT TO_CHAR(IDCARDDUEDATE,'DD/MM/YYYY') INTO V_IDCARDDUEDATE FROM CFMAST WHERE CIFNO = P_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 AND (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
            P_RETURN := 'CFMAST_' || V_IDCARDDUEDATE || '|';


        END IF;


        SELECT COUNT(*) INTO V_COUNT FROM CFAUTH WHERE CIFNO = P_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A';
        IF (V_COUNT > 0) THEN
            FOR V IN (SELECT * FROM CFAUTH WHERE CIFNO = P_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A')
            LOOP
               SELECT COUNT(*) INTO V_COUNT FROM CFAUTH WHERE ID = V.id AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
                IF V_COUNT > 0 THEN
                    PKG_LOG.LOGMSG('ID_'|| V.id);
                    SELECT TO_CHAR(IDCARDDUEDATE,'DD-MM-RRRR') INTO V_IDCARDDUEDATE FROM CFAUTH WHERE ID = V.id AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
                    P_RETURN := P_RETURN || 'CFAUTH_' || V_IDCARDDUEDATE  || '_' || V.postype || '|';
                END IF;
            END LOOP;
        END IF;


    END IF;

EXCEPTION
   WHEN OTHERS  THEN
     P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END; -- Procedure

PROCEDURE PROC_CHECK_NOTICE_EXP_CA
   ( P_CAID IN NUMBER ,
     P_RETURN  OUT VARCHAR)
IS
    V_COUNT NUMBER;
    V_CIFNO NUMBER;
    V_IDCARDDUEDATE VARCHAR(30 CHAR);
BEGIN
    SELECT COUNT(*) INTO V_COUNT FROM CASCHD C WHERE C.caid = P_CAID AND C.STATUS = 'N' AND C.DELETED = 0;
    IF V_COUNT  > 0 THEN
        --  Kiem tra ngay het han giay phep kinh doanh.
        FOR N IN (SELECT *  FROM CASCHD C WHERE C.caid = P_CAID AND C.STATUS = 'N' AND C.DELETED = 0)
        LOOP
            SELECT COUNT(*) INTO V_COUNT FROM AFMAST A WHERE A.afacctno = N.afacctno AND A.deleted = 0 AND A.status In ('1','2') AND A.aflevel = 1;

            IF (V_COUNT > 0) THEN
            SELECT A.CIFNO INTO V_CIFNO FROM AFMAST A WHERE A.afacctno = N.afacctno AND A.deleted = 0 AND A.status In ('1','2') AND A.aflevel = 1;
            SELECT COUNT(*) INTO V_COUNT FROM CFMAST  WHERE CIFNO = V_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 AND (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
              IF (V_COUNT > 0) THEN
                SELECT TO_CHAR(IDCARDDUEDATE,'DD/MM/YYYY') INTO V_IDCARDDUEDATE FROM CFMAST  WHERE CIFNO = V_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 AND (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
                P_RETURN := P_RETURN ||'CFMAST_'|| N.afacctno ||'_' || V_IDCARDDUEDATE || '|';
              END IF;


            END IF;


            SELECT COUNT(*) INTO V_COUNT FROM CFAUTH WHERE CIFNO = V_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A';
            IF (V_COUNT > 0) THEN
                FOR V IN (SELECT * FROM CFAUTH WHERE CIFNO = V_CIFNO AND NVL(DELETED,0) = 0 AND STATUS = 'A')
                LOOP
                   SELECT COUNT(*) INTO V_COUNT FROM CFAUTH WHERE ID = V.id AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
                    IF V_COUNT > 0 THEN
                        SELECT COUNT(*) INTO V_COUNT FROM CFAUTH WHERE ID = V.id AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);

                        IF (V_COUNT > 0) THEN
                        PKG_LOG.LOGMSG('ID_'|| V.id);
                            SELECT TO_CHAR(IDCARDDUEDATE,'DD-MM-RRRR') INTO V_IDCARDDUEDATE FROM CFAUTH WHERE ID = V.id AND NVL(DELETED,0) = 0 AND STATUS = 'A' AND LENGTH(IDCARDDUEDATE) > 0 And (IDCARDDUEDATE BETWEEN f_busdate + 1 AND f_busdate + 2 Or IDCARDDUEDATE <= f_busdate);
                            P_RETURN := P_RETURN || 'CFAUTH_' || N.afacctno ||'_' || V_IDCARDDUEDATE  || '_' || V.postype || '|';
                        End if;
                    END IF;
                END LOOP;
            END IF;
        END LOOP;

    END IF;

EXCEPTION
   WHEN OTHERS  THEN
     P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END; -- Procedure

PROCEDURE PROC_EMAIL_NOTCE_EXP

IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_EMAIL VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_COUNT NUMBER;

BEGIN


FOR V IN (
SELECT * FROM (SELECT A.AFACCTNO AS AC,  '' POSITION , C.fullname AS NAME, AL.VN_CDCONTENT AS IDTYPE , C.IDCARDNO, C.IDCARDDUEDATE, A.AFACCTID FROM CFMAST C
INNER JOIN AFMAST A ON C.CIFNO = A.CIFNO
LEFT JOIN ALLCODE AL ON C.IDTYPE = AL.CDVAL
WHERE  AL.CDTYPE = 'CFMAST' AND AL.CDNAME = 'IDTYPE' AND NVL(C.DELETED,0) = 0 AND C.STATUS = 'A' AND  NVL(A.DELETED,0) = 0 AND A.STATUS = '2' AND A.aflevel = 1
UNION
SELECT A.AFACCTNO AS AC, C.VPOSTYPE, C.fullname AS NAME, AL.VN_CDCONTENT AS IDTYPE , C.IDCODE, C.IDCARDDUEDATE, A.AFACCTID FROM CFAUTH C
INNER JOIN AFMAST A ON C.CIFNO = A.CIFNO
LEFT JOIN ALLCODE AL ON C.IDTYPE = AL.CDVAL
WHERE  AL.CDTYPE = 'CFMAST' AND AL.CDNAME = 'IDTYPE' AND NVL(C.DELETED,0) = 0 AND C.STATUS = 'A' AND  NVL(A.DELETED,0) = 0 AND A.STATUS = '2' AND A.aflevel = 1) A
WHERE   LENGTH(A.IDCARDDUEDATE) > 0 And A.IDCARDDUEDATE BETWEEN f_busdate + 0 AND f_busdate + 15
)
LOOP
 V_EMAIL_CONTENT := '<!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Your Identification Document Will Expire</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                margin: 20px;
                line-height: 1.6;
            }
            .header {
                text-align: center;
                margin-bottom: 20px;
            }
            .important {
                font-weight: bold;
                color: red;
            }
            table {
                width: 100%;
                border-collapse: collapse;
                margin: 20px 0;
            }
            table, th, td {
                border: 1px solid #000;
            }
            th, td {
                padding: 10px;
                text-align: left;
            }
            .contact-info {
                margin-top: 20px;
            }
        </style>
    </head>
    <body>
        <div class="header">
            <h1>Your Identification Document Will Expire</h1>
            <p>Before January 1, 2025</p>
            <p class="important">Please update to avoid transaction disruption</p>
        </div>

        <p>Dear Valued Customer,</p>

        <p>The validity period of the identification documents of the account holder and related individuals is about to expire. The details are as follows:</p>

        <table>
        <thead>
            <tr>
                <th>A/C</th>
                <th>Position</th>
                <th>Name</th>
                <th>Identification Doc</th>
                <th>Identification No</th>
                <th>Expiry Date</th>
            </tr>
        </thead>
        <tbody>';

FOR VC IN (
SELECT * FROM (SELECT A.AFACCTNO AS AC, '' POSITION , C.fullname AS NAME, AL.VN_CDCONTENT AS IDTYPE , C.IDCARDNO, C.IDCARDDUEDATE, A.AFACCTID FROM CFMAST C
INNER JOIN AFMAST A ON C.CIFNO = A.CIFNO
LEFT JOIN ALLCODE AL ON C.IDTYPE = AL.CDVAL
WHERE  AL.CDTYPE = 'CFMAST' AND AL.CDNAME = 'IDTYPE' AND NVL(C.DELETED,0) = 0 AND C.STATUS = 'A' AND  NVL(A.DELETED,0) = 0 AND A.STATUS = '2' AND A.aflevel = 1
UNION
SELECT A.AFACCTNO AS AC, C.VPOSTYPE, C.fullname AS NAME, AL.VN_CDCONTENT AS IDTYPE , C.IDCODE, C.IDCARDDUEDATE, A.AFACCTID FROM CFAUTH C
INNER JOIN AFMAST A ON C.CIFNO = A.CIFNO
LEFT JOIN ALLCODE AL ON C.IDTYPE = AL.CDVAL
WHERE  AL.CDTYPE = 'CFMAST' AND AL.CDNAME = 'IDTYPE' AND NVL(C.DELETED,0) = 0 AND C.STATUS = 'A' AND  NVL(A.DELETED,0) = 0 AND A.STATUS = '2' AND A.aflevel = 1) A
WHERE   LENGTH(A.IDCARDDUEDATE) > 0 And A.IDCARDDUEDATE BETWEEN f_busdate + 0 AND f_busdate + 15 AND A.AC = V.AC
)
LOOP



   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '

            <tr>
                <td>'||VC.AC||'</td>
                <td>'||VC.POSITION||'</td>
                <td>'||VC.NAME||'</td>
                <td>'||VC.IDTYPE||'</td>
                <td>'||VC.IDCARDNO||'</td>
                <td>'||VC.IDCARDDUEDATE||'</td>
            </tr>';






END LOOP;
V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
</tbody>
    </table>

    <p>According to the provisions of Circular 17/2024/TT-NHNN, effective after January 1, 2025:</p>
    <ul>
        <li>If the Legal Representative/Chief Accountant/Accounting in-charge of the Company identification document is <span class="important">EXPIRED</span>, the account of <b>' || V.NAME ||'</b> will be <span class="important">SUSPENDED FROM ALL TRANSACTIONS</span>.</li>
        <li>If the identification document of the authorized person using the account is <span class="important">EXPIRED</span>, he/she will <span class="important">NOT BE ALLOWED TO MAKE TRANSACTIONS</span> by the account.</li>
    </ul>

    <p>Hence, to prevent any impact on the rights of <b>' || V.NAME ||'</b>, please submit your valid identification card to update immediately upon receiving this notification or no later than <strong>December 31, 2024</strong>.</p>

    <div class="contact-info">
        <p>Please call our hotline at <strong>1900234568</strong> or contact your Relationship Manager for assistance.</p>
        <p>Please disregard this message if you have successfully updated.</p>
    </div>

    <p>Thank you for using VPBank''s services.</p>
</body>
</html>';
select PARAMVALUE INTO V_EMAIL from sysparams where PARAMGRP = 'SENTPAY' And PARAMNAME = 'EMAIL';
 V_EMAIL_TITLE :=  V.NAME ||' IDENTIFICATION DOCUMENT WILL EXPIRE';
         INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
         VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, '','' , NULL, V_EMAIL, TRUNC(SYSDATE), 'MB24',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,v.afacctid) ;
END LOOP;
commit;

   EXCEPTION
    WHEN OTHERS THEN

   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

END;
/
