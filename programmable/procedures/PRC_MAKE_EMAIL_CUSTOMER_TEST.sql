CREATE OR REPLACE PROCEDURE                             prc_make_email_customer_test
    IS
        V_MSGCONTENT        CLOB;
        V_MSG_RECV_2209     CLOB;
        V_STSNEW            VARCHAR2(1)     :='N' ;
        V_TRANSFER          VARCHAR2(10)    :='2209';
        V_BANK_CONTACT      VARCHAR2(20) := '. LH: 09999999999' ;
        V_EMAIL             VARCHAR2(100) := '';
        V_ERRLOG            VARCHAR2(100) :='' ;
        V_OPERATE_DATE      NUMBER := 5;  -- G?I THONG BAO CHO KH S? X? LY TRONG XX NGAY SAU KHI KH NH?N DC MAIL

        V_CURID             NUMBER;
        V_DESCTAB  DBMS_SQL.DESC_TAB;
        V_COLCNT   NUMBER;
        V_NAME_VAR  VARCHAR2(10000):='';
        V_NUM_VAR   NUMBER;
        V_DATE_VAR  DATE;
        V_DATA_CLOB CLOB;
        V_EMAILSUBJECT       CLOB;
        V_TRANID NUMBER;
        V_CIFNO VARCHAR2 (20):='';
        V_SEACCTID NUMBER;
        V_TLTXCD VARCHAR2 (20):='';
        V_SQL    VARCHAR2(4000):='';
        V_IGNORE        NUMBER;
    BEGIN

       BEGIN
         V_SQL:='SELECT A.TRANID, A.CIFNO, A.TXDATE, A.TXNUM, A.TLTXCD, A.SEACCTID,A.RECV_SEACCTID, CB.EMAIL EMAILSEND , CFRECV.EMAIL AS EMAILRECEIVE, A.BUSDATE, A.STATUS,
                       A.BRID, A.TLID, A.APPROVEID, A.AFACCTNO,
                        A.RECV_AFACCTNO, A.RECV_CIACCTID, A.SYMBOL,
                       A.TRADE_QTTY, A.TRANSFER_QTTY, A.TRANSFER_PRICE, A.REST_QTTY,
                       A.REST_TRANSFER_QTTY, A.TRANSFER_TYPE, A.FEEAMT, A.MORTGAGE_QTTY,
                       A.MORTGAGE_VALUE, A.MORTGAGE_QTTY_RELEASE,
                       A.MORTGAGE_VALUE_RELEASE, A.BROKERID, A.BROKER_FEE, A.TRANS_RATE,
                       A.FEE_CAL_BOS, A.FEE_TRANS, A.FEE_DISCOUNT, A.VAT, A.BANKNAME,
                       A.BANKACCOUNT, A.CHAR01, A.CHAR02, A.CHAR03, A.TXDESC  ,A.TRANSTYPE,
                       A.PAYMONEY, A.RECV_CIFNO, A.TXTIME, A.MODTRANID,
                       A.MODTRAN_TO_BANK, A.MODTRAN_TO_BANK_TAX, A.PTAX,
                       A.BROKERID_SELL, A.PERCENT, A.TAX_ESOP, A.TAX_OTC, A.TOTALQTTY,
                       A.TOTALORTHER ,
                       CF.FULLNAME, CF.IDCARDNO , CF.IDCARDDATE, CF.ADDRESS ,AF.AFNAME,
                       RCF.FULLNAME RFULLNAME, RCF.IDCARDNO RIDCARDNO , TO_CHAR(RCF.IDCARDDATE, ''DD/MM/RRRR'') RIDCARDDATE, RCF.ADDRESS RADDRESS, RAF.AFNAME RAFNAME,
                       NVL(SE.PARVALUE, 0) PARVALUE, NVL(SE.TERMS, 0) TERMS, TO_CHAR(SE.ISSUEDATE, ''DD/MM/RRRR'') ISSUEDATE, TO_CHAR( ADD_MONTHS(SE.ISSUEDATE, NVL(SE.TERMS,0)  *12), ''DD/MM/RRRR'') EXPIREDATE,
                       RAF.CASHACCOUNT , NVL(TMP_SMS.MSGCONTENT,'''')  SMSCONTENT
                       , TMP_EMAIL.SUBJECT  EMAILSUBJECT
                       , TMP_EMAIL.MSGCONTENT  EMAILBODY
            FROM TS_SETRAN A
                LEFT JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
                LEFT JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO AND CF.EMAIL IS NOT NULL
                LEFT JOIN TS_CF_BOND_OWNER CB ON A.SEACCTID = CB.TS_SEACCTID AND CB.CIFNO = CF.CIFNO
                LEFT  JOIN TS_CF_BOND_OWNER CFRECV ON A.RECV_CIFNO = CFRECV.CIFNO AND A.RECV_SEACCTID = CFRECV.TS_SEACCTID
                AND CFRECV.STATUS = ''A'' AND CFRECV.DELETED = 0 AND CFRECV.EMAIL IS NOT NULL
                LEFT JOIN SECURITIES SE ON SE.SYMBOL = A.SYMBOL AND NVL(SE.DELETED, 0) = 0
                LEFT JOIN AFMAST RAF ON RAF.AFACCTNO = A.RECV_AFACCTNO AND NVL(RAF.DELETED,0) = 0
                LEFT JOIN CFMAST RCF ON RCF.CIFNO = A.RECV_CIFNO
                 LEFT JOIN TS_EMAIL_TEMP TMP_SMS ON TMP_SMS.TRADE_TYPE=A.TLTXCD AND TMP_SMS.TEMP_TYPE=''SMS''
                LEFT JOIN TS_EMAIL_TEMP TMP_EMAIL ON TMP_EMAIL.TRADE_TYPE=A.TLTXCD AND TMP_EMAIL.TEMP_TYPE=''EMAIL''

            WHERE RAF.ISINTENAL =1
                AND RAF.DELETED= 0
                AND RCF.DELETED=0
                AND RAF.STATUS =''2''
                AND RCF.STATUS =''A''
                AND A.STATUS =''A''
               AND NVL(A.EMAIL,''N'')  =''N''
                AND RCF.RECVEMAIL =''Y''
                AND A.DELETED =0
                AND CFRECV.STATUS = ''A'' AND CFRECV.DELETED = 0
                AND A.TLTXCD = ''2209'' ';
        END;
        V_CURID := DBMS_SQL.OPEN_CURSOR;

        DBMS_SQL.PARSE(V_CURID, V_SQL, DBMS_SQL.NATIVE);
        DBMS_SQL.DESCRIBE_COLUMNS(V_CURID, v_colcnt, V_DESCTAB);
        -- define d?nh d?ng d? li?u cac c?t
        FOR i IN 1 .. v_colcnt LOOP
                CASE v_desctab(i).col_type
                WHEN 1 THEN
                   DBMS_SQL.DEFINE_COLUMN (V_CURID,i,V_NAME_VAR,2000);
                WHEN 2 THEN
                   DBMS_SQL.DEFINE_COLUMN (V_CURID, i, V_NUM_VAR);
                WHEN 12 THEN
                  DBMS_SQL.DEFINE_COLUMN (V_CURID, i, V_DATE_VAR);
                WHEN 112 THEN
                  DBMS_SQL.DEFINE_COLUMN (V_CURID, i, V_DATA_CLOB);
                ELSE
                   DBMS_SQL.DEFINE_COLUMN (V_CURID,i,V_NAME_VAR,2000);
                END CASE;
         END LOOP;

        V_MSGCONTENT:='';
        V_EMAILSUBJECT:='';
        V_IGNORE := DBMS_SQL.EXECUTE(v_curid);
        --- loop cac b?n ghi c?n g?i mail
     LOOP
      IF DBMS_SQL.FETCH_ROWS(v_curid) > 0 THEN
            -- gan gia tr? vao 1 s?  bi?n s? d?ng
            DBMS_SQL.COLUMN_VALUE (v_curid, v_colcnt-1, V_EMAILSUBJECT);
            DBMS_SQL.COLUMN_VALUE (v_curid, v_colcnt, V_MSGCONTENT);
            DBMS_SQL.COLUMN_VALUE (v_curid, 9, V_EMAIL);
            DBMS_SQL.COLUMN_VALUE (v_curid, 1, V_TRANID);
            DBMS_SQL.COLUMN_VALUE (v_curid, 2, V_CIFNO);
            DBMS_SQL.COLUMN_VALUE (v_curid, 6, V_SEACCTID);
            DBMS_SQL.COLUMN_VALUE (v_curid, 5, V_TLTXCD);
            -- l?y d? li?u ? t?ng collum d? thay vao n?i dung email
            FOR i IN 1 .. v_colcnt LOOP
               CASE v_desctab(i).col_type
               WHEN 1 THEN
                  DBMS_SQL.COLUMN_VALUE (v_curid, i, v_name_var);
                  V_MSGCONTENT := REPLACE(V_MSGCONTENT,'{'||TO_CHAR(v_desctab(i).col_name)||'}',v_name_var);
               WHEN 2 THEN
                  DBMS_SQL.COLUMN_VALUE (v_curid, i, v_num_var);
                  V_MSGCONTENT := REPLACE(V_MSGCONTENT,'{'||TO_CHAR(v_desctab(i).col_name)||'}',TRIM(TO_CHAR(v_num_var,'999,999,999,999')));
               WHEN 12 THEN
                  DBMS_SQL.COLUMN_VALUE (v_curid, i, v_date_var);
                  V_MSGCONTENT := REPLACE(V_MSGCONTENT,'{'||TO_CHAR(v_desctab(i).col_name)||'}',TO_CHAR (v_date_var, 'DD/MM/YYYY'));
                WHEN 112 THEN
                  DBMS_SQL.COLUMN_VALUE (v_curid, i, V_DATA_CLOB);
                  V_MSGCONTENT := REPLACE(V_MSGCONTENT,'{'||TO_CHAR(v_desctab(i).col_name)||'}',TO_CHAR (V_DATA_CLOB));
               ELSE
                  DBMS_SQL.COLUMN_VALUE (v_curid, i, v_name_var);
                  V_MSGCONTENT := REPLACE(V_MSGCONTENT,'{'||TO_CHAR(v_desctab(i).col_name)||'}',v_name_var);
               END CASE;

            END LOOP;


            IF (LENGTH(V_EMAILSUBJECT)>0 AND LENGTH(V_MSGCONTENT)>0)
               THEN

                    IF(LENGTH(V_MSGCONTENT)>10) THEN

                        V_STSNEW := 'N';
                        V_ERRLOG := '';
                        IF INSTR(V_EMAIL,'@') < 0 OR TRIM(LENGTH(V_EMAIL)) = 0 OR V_EMAIL IS NULL THEN
                            V_STSNEW := 'E';
                            V_ERRLOG := 'EMAIL KHONG DUNG DINH DANG';
                        END IF;

                        --INSERT CHO KHACH HANG NHAN CHUYEN NHUONG
                        INSERT INTO TS_EMAIL_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,EMAIL,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS,SENDLOG )
                        VALUES ( SEQ_EMAIL_CUSTOMER.NEXTVAL ,V_TRANID ,V_CIFNO,V_SEACCTID,V_EMAIL,TRUNC(SYSDATE), V_TLTXCD ,TO_CLOB(V_MSGCONTENT),V_STSNEW,V_ERRLOG  ) ;
                    END IF;

                    UPDATE TS_SETRAN SET EMAIL ='Y' WHERE  NVL(EMAIL,'N') ='N' AND TRANID = V_TRANID;
                END IF;
      ELSE
         EXIT;
      END IF;
   END LOOP;

        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END ;
/
