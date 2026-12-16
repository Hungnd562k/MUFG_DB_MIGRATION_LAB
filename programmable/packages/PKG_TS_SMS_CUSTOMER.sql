CREATE OR REPLACE PACKAGE                             pkg_ts_sms_customer
  IS TYPE TCURSOR IS REF CURSOR;
    V_BANK_TB  VARCHAR2(50) :='Ngan hang luu ky xac nhan Quy khach hang: ';

    --V_LINK_INFO  VARCHAR2(20) :='TESTMSB.COM';

    PROCEDURE PKG_MAKE_SMS_CUSTOMER;

    PROCEDURE PKG_MAKE_SMS_EVENTS;

    PROCEDURE PKG_UPDATE_SMS_AFTER_SEND
    (
        P_ID NUMBER ,
        P_STATUS IN VARCHAR2,
        P_LOG IN VARCHAR2,
        P_RETURN OUT NUMBER
    );
    PROCEDURE PKG_MAKE_SMS (P_RETURN OUT NUMBER);

    PROCEDURE PKG_GET_SMS_TO_SEND (P_CURSOR OUT PKG_COMMON.TCURSOR );

    PROCEDURE PROC_SMS_CUS_UPDATE
    (
        P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
        P_TRADE_TYPE IN TS_SMS_CUSTOMER.TRADE_TYPE % TYPE,
        P_CIFNO IN TS_SMS_CUSTOMER.CIFNO % TYPE,
        P_SEACCTID IN TS_SMS_CUSTOMER.SEACCTID % TYPE,
        P_PHONENUMBER IN TS_SMS_CUSTOMER.PHONENUMBER % TYPE,
        --P_DATECREATE IN TS_SMS_CUSTOMER.DATECREATE % TYPE,
        P_MSGCONTENT IN TS_SMS_CUSTOMER.MSGCONTENT % TYPE,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_SMS_CUS_DELETE
    (
        P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_SMS_CUS_GETID
    (
      P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
      P_CURSOR OUT TCURSOR
    );

    PROCEDURE PROC_SMS_CUS_SENDAGAIN
    (
        P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
        P_RETURN OUT NUMBER
    );

 PROCEDURE PROC_SMS_CUS_INSERT
    (
        P_TRADE_TYPE IN TS_SMS_CUSTOMER.TRADE_TYPE % TYPE,
        P_CIFNO IN TS_SMS_CUSTOMER.CIFNO % TYPE,
        P_SEACCTID IN TS_SMS_CUSTOMER.SEACCTID % TYPE,
        P_PHONENUMBER IN TS_SMS_CUSTOMER.PHONENUMBER % TYPE,
        P_MSGCONTENT IN TS_SMS_CUSTOMER.MSGCONTENT % TYPE,
        P_RETURN OUT NUMBER
    );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_sms_customer
IS

    PROCEDURE PKG_MAKE_SMS_CUSTOMER
    IS
        V_MSGCONTENT        VARCHAR2(200)   :='' ;
        V_MSG_RECV_2209     VARCHAR2(200)   :='' ;
        V_STSNEW            VARCHAR2(1)     :='N' ;
        V_TRANSFER          VARCHAR2(10)    :='2209';
        V_BANK_CONTACT      VARCHAR2(20) := '. LH: 09999999999' ;

        V_STSERROR          VARCHAR2(1) :='E' ;
        V_STRERR            VARCHAR2(200) :='';

        V_STS               VARCHAR2(1) := '';
        v_PHONE_R           VARCHAR2(50) := '';
        V_VALIDATE_PHONE    NUMBER ;

        V_RECV_CFNAME VARCHAR2(200) := '';
        V_RECV_IDCODE VARCHAR2(50) := '';

        V_MSG_ORDER_SEND        VARCHAR2(250)   :='' ;
        V_MSG_ORDER_RECV        VARCHAR2(250)   :='' ;

        V_PHONE_ORDER_BUY      VARCHAR2(50) := '';
        V_PHONE_ORDER_SELL      VARCHAR2(50) := '';

    BEGIN

    FOR PCUR IN (
            SELECT A.TRANID, A.TXDATE,  A.TLTXCD, A.BUSDATE,
                        A.SEACCTID, A.AFACCTNO,
                       A.RECV_SEACCTID, A.RECV_AFACCTNO, A.RECV_CIACCTID, A.SYMBOL,
                       A.TRADE_QTTY, A.TRANSFER_QTTY, A.TRANSFER_PRICE, A.REST_QTTY,
                       A.REST_TRANSFER_QTTY, A.TRANSFER_TYPE, A.FEEAMT, A.MORTGAGE_QTTY,
                       A.MORTGAGE_VALUE, A.MORTGAGE_QTTY_RELEASE,
                       A.MORTGAGE_VALUE_RELEASE, A.BROKERID, A.BROKER_FEE, A.TRANS_RATE
                       ,A.TRANSTYPE, A.CIFNO, A.RECV_CIFNO, A.TXTIME, A.MODTRANID,  A.TOTALQTTY,
                       A.TOTALORTHER , CF.PHONE , CF.CFNAME , CF.idcode  FROM TS_SETRAN A
                INNER JOIN  TS_CF_BOND_OWNER CF ON A.SEACCTID = CF.TS_SEACCTID
                INNER JOIN  CFMAST CFMST ON CF.CIFNO = CFMST.CIFNO
                WHERE   CF.DELETED=0   AND CF.STATUS ='A'
                AND A.STATUS ='A' AND NVL(A.SMS,'N')  ='N'   AND CFMST.RECVSMS ='Y' AND A.DELETED =0
        )
        LOOP
            BEGIN
                --NEU GIAO DICH CHUYEN NHUONG THI GUI SMS CHO CA BEN MUA VA BEN BAN
                 V_MSGCONTENT:='';
                IF(PCUR.TLTXCD ='2209') THEN
                    --CHUYEN NHUONG TK CHUYEN
                     V_MSGCONTENT:= V_BANK_TB || f_ts_replace_unicode(PCUR.CFNAME) || ' voi so CMND:' || PCUR.IDCODE
                                      ||   ' da dang ky ban:' ||  SUBSTR(PCUR.SYMBOL,0,8)
                                      || ' voi so luong la: ' || TRIM(TO_CHAR(PCUR.TRANSFER_QTTY,'999,999,999,999'))  || ' Trai phieu. Xin cam on!';

                END IF;



                IF(V_TRANSFER = PCUR.TLTXCD) THEN
                     V_STS:= V_STSNEW ;
                    --VALIDATE SDT 10 SO
                    IF(LENGTH(V_MSGCONTENT)>10) THEN
                         SELECT PHONE , CFNAME , IDCODE  INTO V_PHONE_R , V_RECV_CFNAME  , V_RECV_IDCODE  FROM  TS_CF_BOND_OWNER    WHERE  CIFNO =PCUR.RECV_CIFNO
                                    AND  TS_SEACCTID =PCUR.RECV_SEACCTID  AND  DELETED=0 AND STATUS ='A' ;

                        IF(LENGTH(TRIM(V_PHONE_R)) !=10 OR v_PHONE_R IS NULL ) THEN
                            V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                            V_STS := V_STSERROR ;
                        END IF;

                        --KIEM TRA XEM SO DIEN THOAI NHAP VAO CO PHIA LA SO HAY KO/
                        BEGIN
                        --NEU SO DT KO PHAI KIEU SO THI BI EXCEPTION
                            SELECT  TO_NUMBER(V_PHONE_R) INTO V_VALIDATE_PHONE FROM DUAL ;
                        EXCEPTION WHEN OTHERS THEN
                            V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                            V_STS := V_STSERROR ;
                        END ;


                          V_MSG_RECV_2209:= V_BANK_TB || f_ts_replace_unicode(V_RECV_CFNAME) || ' voi so CMND:' || V_RECV_IDCODE
                                      ||   ' da dang ky mua:' ||   SUBSTR(PCUR.SYMBOL,0,8)
                                      || ' voi so luong la: ' || TRIM(TO_CHAR(PCUR.TRANSFER_QTTY,'999,999,999,999'))  || ' Trai phieu. Xin cam on!';

                        --INSERT CHO KHACH HANG NHAN
                        INSERT INTO TS_SMS_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,PHONENUMBER,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS ,SENDLOG )
                        VALUES ( SEQ_SMS_CUSTOMER.NEXTVAL ,PCUR.TRANID ,PCUR.RECV_CIFNO,PCUR.RECV_SEACCTID,V_PHONE_R,SYSDATE, PCUR.TLTXCD ,V_MSG_RECV_2209 ,V_STS  ,V_STRERR ) ;
                    END IF;

                END IF ;

                     V_STS:= V_STSNEW ;
                     V_STRERR :='';
                    --VALIDATE SDT 10 SO
                    IF(LENGTH(TRIM(PCUR.PHONE)) !=10 OR v_PHONE_R IS NULL ) THEN
                        V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                        V_STS := V_STSERROR ;
                    END IF;
                    --KIEM TRA XEM SO DIEN THOAI NHAP VAO CO PHIA LA SO HAY KO/
                    BEGIN
                    --NEU SO DT KO PHAI KIEU SO THI BI EXCEPTION
                        SELECT  TO_NUMBER(PCUR.PHONE) INTO V_VALIDATE_PHONE FROM DUAL ;
                    EXCEPTION WHEN OTHERS THEN
                        V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                        V_STS := V_STSERROR ;
                    END ;

                IF(LENGTH(V_MSGCONTENT)>10) THEN
                    --INSERT CHO KHACH HANG CHUYEN
                    INSERT INTO TS_SMS_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,PHONENUMBER,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS ,SENDLOG )
                    VALUES ( SEQ_SMS_CUSTOMER.NEXTVAL ,PCUR.TRANID ,PCUR.CIFNO,PCUR.SEACCTID,PCUR.PHONE,SYSDATE, PCUR.TLTXCD ,V_MSGCONTENT ,V_STS,V_STRERR ) ;
                END IF;

                UPDATE TS_SETRAN SET SMS ='Y' WHERE  NVL(SMS,'N') ='N' AND TRANID = PCUR.TRANID;

                COMMIT ;
            EXCEPTION WHEN OTHERS THEN
              --  ROLLBACK;
                PKG_LOG.LOGMSG(' FOR PCUR TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            END ;

        END LOOP ;

        -- GUI SMS CHO PHAN LENH KHOP GUI CA 1F VA 2F
        FOR P_ORDER IN (
            --MUA BAN THU CAP
                  SELECT A.EXORDERID,  SEC.cata_symbol AS SYMBOL, A.MATCH_QTTY,
                        CASE WHEN A.SIDE ='B' THEN   CF.CIFNO   ELSE CF_REF.CIFNO           END  CIFNO_BUY      ,
                        CASE WHEN A.SIDE ='S' THEN   CF.CIFNO   ELSE CF_REF.CIFNO           END  CIFNO_SELL     ,
                        CASE WHEN A.SIDE ='B' THEN   A.SEACCTID   ELSE A.REF_SEACCTID       END  SEACCTID_BUY      ,
                        CASE WHEN A.SIDE ='S' THEN   A.SEACCTID   ELSE A.REF_SEACCTID       END  SEACCTID_SELL     ,
                        CASE WHEN A.SIDE ='B' THEN   CF.FULLNAME   ELSE CF_REF.FULLNAME     END  FULLNAME_BUY      ,
                        CASE WHEN A.SIDE ='S' THEN   CF.FULLNAME   ELSE CF_REF.FULLNAME     END  FULLNAME_SELL     ,
                        CASE WHEN A.SIDE ='B' THEN   CF.CELLPHONE  ELSE CF_REF.CELLPHONE    END  CELLPHONE_BUY     ,
                        CASE WHEN A.SIDE ='S' THEN   CF.CELLPHONE  ELSE CF_REF.CELLPHONE    END  CELLPHONE_SELL    ,
                        CASE WHEN A.SIDE ='B' THEN   CF.IDCARDNO   ELSE CF_REF.IDCARDNO      END  IDCODE_BUY        ,
                        CASE WHEN A.SIDE ='S' THEN   CF.IDCARDNO   ELSE CF_REF.IDCARDNO      END  IDCODE_SELL
                     FROM TS_IOD A INNER JOIN   CFMAST CF ON A.CIFNO =  CF.CIFNO
                     INNER JOIN CFMAST CF_REF ON A.REF_CIFNO = CF_REF.CIFNO
                     INNER JOIN SECURITIES SEC ON A.SYMBOL = SEC.SYMBOL
                     WHERE CF.DELETED =0 AND CF.STATUS ='A'  AND CF_REF.DELETED =0 AND CF_REF.STATUS ='A'
                     AND A.STATUS = 'D' AND CF.RECVSMS='Y' AND CF_REF.RECVSMS='Y' AND SEC.DELETED =0  AND A.DELETED =0 AND NVL(A.SEND,'N') ='N'

            UNION ALL
            --MUA BAN SO CAP
            SELECT  EXORDERID ,SYMBOL, MATCH_QTTY, CIFNO_BUY, CIFNO_SELL, SEACCTID_BUY, SEACCTID_SELL, FULLNAME_BUY, FULLNAME_SELL, CELLPHONE_BUY,
                CELLPHONE_SELL,IDCODE_BUY,IDCODE_SELL  FROM  (
              SELECT A.EXORDERID,  SEC.CATA_SYMBOL AS SYMBOL, A.MATCH_QTTY,
                        CASE WHEN A.SIDE ='B' THEN   CF.CIFNO   ELSE CF_REF.CIFNO            END  CIFNO_BUY         ,
                        CASE WHEN A.SIDE ='S' THEN   CF.CIFNO   ELSE CF_REF.CIFNO            END  CIFNO_SELL        ,
                        CASE WHEN A.SIDE ='B' THEN   A.SEACCTID   ELSE A.REF_SEACCTID        END  SEACCTID_BUY      ,
                        CASE WHEN A.SIDE ='S' THEN   A.SEACCTID   ELSE A.REF_SEACCTID        END  SEACCTID_SELL     ,
                        CASE WHEN A.SIDE ='B' THEN   CF.FULLNAME   ELSE CF_REF.FULLNAME      END  FULLNAME_BUY      ,
                        CASE WHEN A.SIDE ='S' THEN   CF.FULLNAME   ELSE CF_REF.FULLNAME      END  FULLNAME_SELL     ,
                        CASE WHEN A.SIDE ='B' THEN   CF.CELLPHONE  ELSE CF_REF.CELLPHONE     END  CELLPHONE_BUY     ,
                        CASE WHEN A.SIDE ='S' THEN   CF.CELLPHONE  ELSE CF_REF.CELLPHONE     END  CELLPHONE_SELL    ,
                        CASE WHEN A.SIDE ='B' THEN   CF.IDCARDNO   ELSE CF_REF.IDCARDNO      END  IDCODE_BUY        ,
                        CASE WHEN A.SIDE ='S' THEN   CF.IDCARDNO   ELSE CF_REF.IDCARDNO      END  IDCODE_SELL       ,
                       F_TS_CHECK_CIF_TCPH_BB_SELL((  CASE WHEN A.SIDE ='S' THEN   CF.CIFNO  ELSE CF_REF.CIFNO  END ),
                        (CASE WHEN A.SIDE ='S' THEN   A.PRODUCT_ID   ELSE A.REF_PRODUCT_ID  END    ),A.SYMBOL ) BASEBB
                     FROM TS_IOD A INNER JOIN   CFMAST CF ON A.CIFNO =  CF.CIFNO
                     INNER JOIN CFMAST CF_REF ON A.REF_CIFNO = CF_REF.CIFNO
                     INNER JOIN SECURITIES SEC ON A.SYMBOL = SEC.SYMBOL
                     WHERE CF.DELETED =0 AND CF.STATUS ='A'  AND CF_REF.DELETED =0 AND CF_REF.STATUS ='A'
                     AND A.STATUS = 'A' AND CF.RECVSMS='Y' AND CF_REF.RECVSMS='Y' AND SEC.DELETED =0  AND A.DELETED =0 AND NVL(A.SEND,'N') ='N'
                     )  WHERE   BASEBB =1


                 )
        LOOP

            BEGIN
                V_MSG_ORDER_SEND :='';

                V_MSG_ORDER_SEND:= V_BANK_TB || F_TS_REPLACE_UNICODE(P_ORDER.FULLNAME_SELL) || ' voi so CMND:' || P_ORDER.IDCODE_SELL
                                      ||   ' chuyen nhuong:' || P_ORDER.SYMBOL
                                      || ' voi so luong la: ' || TRIM(TO_CHAR(P_ORDER.MATCH_QTTY,'999,999,999,999'))  || ' Trai phieu. Xin cam on!';

                V_MSG_ORDER_RECV :='';
                V_MSG_ORDER_RECV:= V_BANK_TB || F_TS_REPLACE_UNICODE(P_ORDER.FULLNAME_BUY) || ' voi so CMND:' || P_ORDER.IDCODE_BUY
                                      ||   ' da nhan:' || P_ORDER.SYMBOL
                                      || ' voi so luong la: ' || TRIM(TO_CHAR(P_ORDER.MATCH_QTTY,'999,999,999,999'))  || ' Trai phieu. Xin cam on!';

               V_STS:= V_STSNEW ;
               V_STRERR :='';

               V_PHONE_ORDER_BUY := P_ORDER.CELLPHONE_BUY ;
               V_PHONE_ORDER_SELL := P_ORDER.CELLPHONE_SELL ;

               IF(LENGTH(TRIM(V_PHONE_ORDER_BUY)) !=10 OR V_PHONE_ORDER_BUY IS NULL ) THEN
                    V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                    V_STS := V_STSERROR ;
                END IF;
                --KIEM TRA XEM SO DIEN THOAI NHAP VAO CO PHIA LA SO HAY KO/
               BEGIN
                --NEU SO DT KO PHAI KIEU SO THI BI EXCEPTION
                    SELECT  TO_NUMBER(V_PHONE_ORDER_BUY) INTO V_VALIDATE_PHONE FROM DUAL ;
               EXCEPTION WHEN OTHERS THEN
                    V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                    V_STS := V_STSERROR ;
               END ;

               IF(LENGTH(V_MSG_ORDER_RECV)>10) THEN
                --INSERT CHO KHACH HANG CHUYEN
                INSERT INTO TS_SMS_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,PHONENUMBER,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS ,SENDLOG )
                VALUES ( SEQ_SMS_CUSTOMER.NEXTVAL ,P_ORDER.EXORDERID ,P_ORDER.CIFNO_BUY,P_ORDER.SEACCTID_BUY,P_ORDER.CELLPHONE_BUY,
                            SYSDATE, '9929' ,SUBSTR( V_MSG_ORDER_RECV,0,200) ,V_STS,V_STRERR ) ;
                END IF;



               IF(LENGTH(TRIM(V_PHONE_ORDER_SELL)) !=10 OR V_PHONE_ORDER_SELL IS NULL ) THEN
                    V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                    V_STS := V_STSERROR ;
               END IF;
                --KIEM TRA XEM SO DIEN THOAI NHAP VAO CO PHIA LA SO HAY KO/
               BEGIN
                --NEU SO DT KO PHAI KIEU SO THI BI EXCEPTION
                    SELECT  TO_NUMBER(V_PHONE_ORDER_SELL) INTO V_VALIDATE_PHONE FROM DUAL ;
               EXCEPTION WHEN OTHERS THEN
                    V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                    V_STS := V_STSERROR ;
               END ;

               IF(LENGTH(V_MSG_ORDER_SEND)>10) THEN
                --INSERT CHO KHACH HANG CHUYEN
                INSERT INTO TS_SMS_CUSTOMER (ID ,TRANID,CIFNO ,SEACCTID,PHONENUMBER,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS ,SENDLOG )
                VALUES ( SEQ_SMS_CUSTOMER.NEXTVAL ,P_ORDER.EXORDERID ,P_ORDER.CIFNO_SELL,P_ORDER.SEACCTID_SELL,P_ORDER.CELLPHONE_SELL,
                            SYSDATE, '9930' ,SUBSTR( V_MSG_ORDER_SEND,0,200)  ,V_STS,V_STRERR ) ;
                END IF;

                UPDATE TS_IOD SET SEND ='Y' WHERE EXORDERID = P_ORDER.EXORDERID ;

                COMMIT ;
            EXCEPTION WHEN OTHERS THEN
              --  ROLLBACK;
                PKG_LOG.LOGMSG(' FOR PCUR TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            END ;


        END LOOP ;

        --END GUI THONG TIN LENH KHOP

    EXCEPTION WHEN OTHERS THEN
       -- ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        --RAISE;
    END ;

    PROCEDURE PKG_MAKE_SMS_EVENTS
    IS
        V_MSGCONTENT    VARCHAR2(500) :='' ;
        V_STSNEW        VARCHAR2(1)  :='N' ;
        V_BUSTDATE      DATE := F_BUSDATE;
        V_EVENT_ID      NUMBER DEFAULT 0;
        V_EVENT_ID_OLD  NUMBER DEFAULT 0;
        V_UPDATEEVENT   NUMBER DEFAULT 0;
        V_EVENT_CODE    VARCHAR2(100);

        V_STS     VARCHAR2(1);
        V_STRERR  VARCHAR2(100);
        V_STSERROR   VARCHAR2(1) := 'E';
        V_VALIDATE_PHONE        NUMBER ;

        V_COUNT     NUMBER DEFAULT 0;
    BEGIN

    /*FOR PCUR IN (
            SELECT * FROM (
                SELECT F_BUSDATE SENTDATE,
                    CB.CIFNO, CB.CFNAME FULLNAME, CB.IDCODE IDCARDNO, CB.PHONE,
                    A.*, S.SYMBOL, SE.TS_SEACCTID SEACCTID
                FROM TS_SECURITES_EVENTS A
                    INNER JOIN SECURITIES S ON A.SECID = S.SECID
                    INNER JOIN TS_SEMAST SE ON S.SYMBOL = SE.SYMBOL
                    INNER JOIN AFMAST AF ON SE.AFACCTNO = AF.AFACCTNO
                    INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO
                    INNER JOIN TS_CF_BOND_OWNER CB ON SE.TS_SEACCTID = CB.TS_SEACCTID AND CB.CIFNO = CF.CIFNO
                WHERE A.STATUS = 'A' AND A.DAYSENTMSG IS NOT NULL
                    AND A.EVENT_CODE IN ('NGAYTHANHTOANLAI','NGAYDAOHAN')
                    AND A.DELETED = 0 AND NVL(A.SMS_CUSTOMER, 'N') = 'N'
                    AND SE.DELETED = 0 AND (SE.TRADEQTTY + SE.MORTAGEQTTY) > 0
                    AND AF.STATUS = '2' AND AF.DELETED = 0
                    AND CF.STATUS = 'A' AND NVL(CF.RECVSMS,'N') ='Y'
                    AND CB.EMAIL IS NOT NULL AND CB.STATUS = 'A' AND CB.DELETED = 0
                )
            WHERE SENTDATE = V_BUSTDATE ORDER BY SENTDATE DESC, EVENT_ID, CIFNO
        )
        LOOP
            BEGIN
                V_EVENT_CODE := PCUR.EVENT_CODE;
                V_EVENT_ID := PCUR.EVENT_ID;
                V_UPDATEEVENT := 0;

                IF V_EVENT_ID_OLD = 0 THEN
                    V_EVENT_ID_OLD := V_EVENT_ID;
                END IF;

                IF V_EVENT_ID_OLD <> V_EVENT_ID THEN
                    V_UPDATEEVENT := 1;
                END IF;

                V_MSGCONTENT:='';

                IF (V_EVENT_CODE = 'NGAYTHANHTOANLAI') THEN
                    V_MSGCONTENT:= 'Ngan Hang Luu Ky tran trong thong bao v/v Thanh toan lai Trai phieu ' || PCUR.SYMBOL ||
                        ' den ky thanh toan ngay ' || TO_DATE(PCUR.EVENT_VALUE,'DD/MM/YYYY') || '. '||
                        'De dam bao qua trinh thanh toan dien ra thuan loi, vui long lien he voi Chi nhanh MSB gan nhat de hoan thien thu tuc. ' ||
                        'Thong tin chi tiet tham khao tai <' || V_LINK_INFO || '>. ' ||
                        'Xin cam on!';
                ELSIF (V_EVENT_CODE = 'NGAYDAOHAN') THEN
                    V_MSGCONTENT:= 'Ngan Hang Luu Ky tran trong thong bao v/v Thanh toan goc lai Trai phieu ' || PCUR.SYMBOL ||
                        ' den ky thanh toan ngay ' || TO_DATE(PCUR.EVENT_VALUE,'DD/MM/YYYY') || '. '||
                        'De dam bao qua trinh thanh toan dien ra thuan loi, vui long lien he voi Chi nhanh MSB gan nhat de hoan thien thu tuc. ' ||
                        'Thong tin chi tiet tham khao tai <' || V_LINK_INFO || '>. ' ||
                        'Xin cam on!';
                END IF;

                 V_STS:= V_STSNEW ;
                IF(LENGTH(V_MSGCONTENT)>10) THEN
                     V_STRERR :='';
                    --VALIDATE SDT 10 SO
                    IF(LENGTH(PCUR.PHONE) !=10) THEN
                        V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                        V_STS := V_STSERROR ;
                    END IF;
                    --KIEM TRA XEM SO DIEN THOAI NHAP VAO CO PHIA LA SO HAY KO/
                    BEGIN
                    --NEU SO DT KO PHAI KIEU SO THI BI EXCEPTION
                        SELECT  TO_NUMBER(PCUR.PHONE) INTO V_VALIDATE_PHONE FROM DUAL ;
                    EXCEPTION WHEN OTHERS THEN
                        V_STRERR :=' SO DIEN THOAI KHONG DUNG' ;
                        V_STS := V_STSERROR ;
                    END ;


                    INSERT INTO TS_SMS_CUSTOMER (ID, TRANID, CIFNO, SEACCTID,PHONENUMBER,DATECREATE,TRADE_TYPE,MSGCONTENT,STATUS ,SENDLOG )
                    VALUES ( SEQ_SMS_CUSTOMER.NEXTVAL, PCUR.EVENT_ID, PCUR.CIFNO, PCUR.SEACCTID,PCUR.PHONE,SYSDATE, 'EVENT' ,V_MSGCONTENT ,V_STS ,V_STRERR ) ;
                END IF;

                IF V_UPDATEEVENT > 0 THEN
                    UPDATE TS_SECURITES_EVENTS SET SMS_CUSTOMER ='Y' WHERE  NVL(SMS_CUSTOMER,'N') ='N' AND EVENT_ID = V_EVENT_ID_OLD;
                    V_EVENT_ID_OLD := V_EVENT_ID;
                END IF;

            EXCEPTION WHEN OTHERS THEN
               -- ROLLBACK;
                PKG_LOG.LOGMSG(' FOR PCUR TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            END ;

        END LOOP ;

        --UPDATE SU KIEN CUOI CUNG
        UPDATE TS_SECURITES_EVENTS SET SMS_CUSTOMER ='Y' WHERE  NVL(SMS_CUSTOMER,'N') ='N' AND EVENT_ID = V_EVENT_ID;*/

        COMMIT ;
    EXCEPTION WHEN OTHERS THEN
        --ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       -- RAISE;
    END ;

    PROCEDURE PKG_GET_SMS_TO_SEND (P_CURSOR OUT PKG_COMMON.TCURSOR )
    IS
    BEGIN

       OPEN P_CURSOR FOR  SELECT  ID,  TRANID,  CIFNO,  SEACCTID,  PHONENUMBER,  DATECREATE,
       TRADE_TYPE, (CASE WHEN INSTR('2427,2209',TRADE_TYPE)> 0 THEN '['||TO_CHAR(TRANID)||'] ' ELSE '' END) || MSGCONTENT AS MSGCONTENT,
       STATUS,  SENDLOG,  TIMESEND
       FROM TS_SMS_CUSTOMER A WHERE STATUS = 'N' AND NVL(DELETED,0)=0  ;


    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;

    PROCEDURE PKG_UPDATE_SMS_AFTER_SEND
    (
        P_ID NUMBER ,
        P_STATUS IN VARCHAR2,
        P_LOG IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
    BEGIN
        P_RETURN:=0 ;

        UPDATE TS_SMS_CUSTOMER SET   STATUS =P_STATUS , SENDLOG =P_LOG , TIMESEND = TO_CHAR(SYSDATE ,'DD/MM/RRRR:HH24:MI:SS')   WHERE ID  =P_ID   ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        P_RETURN:=-1 ;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


    PROCEDURE PKG_MAKE_SMS (P_RETURN OUT NUMBER)
    IS
    BEGIN PKG_TS_SMS_CUSTOMER.PKG_MAKE_SMS_CUSTOMER() ;

        --PKG_TS_SMS_CUSTOMER.PKG_MAKE_SMS_EVENTS();
        P_RETURN:=0 ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        P_RETURN:=-1 ;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END ;


    PROCEDURE PROC_SMS_CUS_UPDATE
        (
            P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
            P_TRADE_TYPE IN TS_SMS_CUSTOMER.TRADE_TYPE % TYPE,
            P_CIFNO IN TS_SMS_CUSTOMER.CIFNO % TYPE,
            P_SEACCTID IN TS_SMS_CUSTOMER.SEACCTID % TYPE,
            P_PHONENUMBER IN TS_SMS_CUSTOMER.PHONENUMBER % TYPE,
            --P_DATECREATE IN TS_SMS_CUSTOMER.DATECREATE % TYPE,
            P_MSGCONTENT IN TS_SMS_CUSTOMER.MSGCONTENT % TYPE,
            P_RETURN OUT NUMBER
        )
        IS
           V_ID NUMBER ;
           V_TXDATE DATE;
            V_COUNT NUMBER;
            V_STATUS VARCHAR2(10) := '';
       BEGIN

         SELECT COUNT(1) INTO V_COUNT FROM TS_SMS_CUSTOMER WHERE ID=P_ID AND DELETED=0 AND STATUS <> 'N';
            IF V_COUNT > 0 THEN
                P_RETURN :=-200018;
                RETURN;
         END IF;
         SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_TXDATE FROM SYSPARAMS WHERE PARAMNAME ='BUSDATE';

         UPDATE TS_SMS_CUSTOMER SET TRADE_TYPE=P_TRADE_TYPE,CIFNO=P_CIFNO,SEACCTID=P_SEACCTID,PHONENUMBER=P_PHONENUMBER,DATECREATE=V_TXDATE,
         MSGCONTENT=P_MSGCONTENT WHERE ID=P_ID;

        P_RETURN:= 1;
        EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:= -1;
              ROLLBACK;
            RAISE;
    END;

    PROCEDURE PROC_SMS_CUS_DELETE
        (
            P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
            P_RETURN OUT NUMBER
        )
        IS
           V_ID NUMBER ;
           V_COUNT NUMBER;
       BEGIN

         SELECT COUNT(1) INTO V_COUNT FROM TS_SMS_CUSTOMER WHERE ID=P_ID AND DELETED=0 AND STATUS <> 'N';
            IF V_COUNT > 0  THEN
                P_RETURN :=-200018;
                RETURN;
            END IF;

         DELETE FROM  TS_SMS_CUSTOMER  WHERE ID=P_ID AND STATUS = 'N';
        P_RETURN:= 1;
        EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:= -1;
              ROLLBACK;
            RAISE;
    END;


    PROCEDURE PROC_SMS_CUS_GETID
    (
      P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
      P_CURSOR OUT TCURSOR
    )
    IS
     BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TS_SMS_CUSTOMER WHERE ID = P_ID;
    END;


    PROCEDURE PROC_SMS_CUS_SENDAGAIN
        (
            P_ID IN TS_SMS_CUSTOMER.ID % TYPE,
            P_RETURN OUT NUMBER
        )
        IS
           V_ID NUMBER ;
           V_TXDATE DATE;
            V_COUNT NUMBER;
            V_STATUS VARCHAR2(10) := '';
       BEGIN

         SELECT COUNT(1) INTO V_COUNT FROM TS_SMS_CUSTOMER WHERE ID=P_ID AND DELETED=0;
            IF V_COUNT <= 0 THEN
                P_RETURN :=-200009;
                RETURN;
            END IF;
         SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_TXDATE FROM SYSPARAMS WHERE PARAMNAME ='BUSDATE';

         UPDATE TS_SMS_CUSTOMER SET DATECREATE=V_TXDATE,STATUS='N'
         WHERE ID=P_ID;

        P_RETURN:= 1;
        EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:= -1;
              ROLLBACK;
            RAISE;
    END;

    PROCEDURE PROC_SMS_CUS_INSERT
    (
        P_TRADE_TYPE IN TS_SMS_CUSTOMER.TRADE_TYPE % TYPE,
        P_CIFNO IN TS_SMS_CUSTOMER.CIFNO % TYPE,
        P_SEACCTID IN TS_SMS_CUSTOMER.SEACCTID % TYPE,
        P_PHONENUMBER IN TS_SMS_CUSTOMER.PHONENUMBER % TYPE,
        P_MSGCONTENT IN TS_SMS_CUSTOMER.MSGCONTENT % TYPE,
        P_RETURN OUT NUMBER
    )
    IS
       V_ID NUMBER ;
       V_TXDATE DATE;
    BEGIN
        V_ID:= SEQ_SMS_CUSTOMER.NEXTVAL ;

        SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_TXDATE FROM SYSPARAMS WHERE PARAMNAME ='BUSDATE';

        INSERT INTO TS_SMS_CUSTOMER(ID,TRADE_TYPE,CIFNO, SEACCTID, PHONENUMBER, DATECREATE, MSGCONTENT,STATUS,DELETED)
        VALUES(V_ID,P_TRADE_TYPE, P_CIFNO, P_SEACCTID, P_PHONENUMBER, V_TXDATE, P_MSGCONTENT,'N',0);

        P_RETURN:= V_ID;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
          ROLLBACK;
        RAISE;
    END;



 -- Enter further code below as specified in the Package spec.
END;
/
