CREATE OR REPLACE PACKAGE                                           PKG_TS_BACKUP_EOD
  IS
   --BACKUP CAC BAN HIST CUA PHAN GIAO DICH GIAY TO CO GIA
   PROCEDURE  PKG_BACKUP_TO_HIST ;
   --BACKUP DU LIEU LENH
   PROCEDURE PKG_BACKUP_OD ;
END;
/

CREATE OR REPLACE PACKAGE BODY               PKG_TS_BACKUP_EOD
IS

    PROCEDURE  PKG_BACKUP_TO_HIST
        IS
        V_BUSDATE DATE ;
        V_NEXDATE DATE ;
        v_dateback DATE ;
        v_count NUMBER DEFAULT 0;
        BEGIN

        V_BUSDATE:= F_BUSDATE ;
        V_NEXDATE := FUNC_GET_NEXTDATE ;
        PKG_LOG.LOGMSG(' START APPROVE TS_SEMAST_HIST ');
        --TS_SETRAN_HIST TS_SEMAST_HIST TS_ODMAST_HIST TS_IOD_HIST TS_ODTRAN_HIST
        PKG_GARTHER.PROC_SET_UNUSABLE_IDX(P_TABLE_NAME=> 'TS_SETRAN_HIST');
        PKG_GARTHER.PROC_SET_UNUSABLE_IDX(P_TABLE_NAME=> 'TS_SEMAST_HIST');
        PKG_GARTHER.PROC_SET_UNUSABLE_IDX(P_TABLE_NAME=> 'TS_ODMAST_HIST');
        PKG_GARTHER.PROC_SET_UNUSABLE_IDX(P_TABLE_NAME=> 'TS_IOD_HIST');
        PKG_GARTHER.PROC_SET_UNUSABLE_IDX(P_TABLE_NAME=> 'TS_ODTRAN_HIST');



         --20210504 XU LY CAC GIAO DICH DUYET BACKDATE
        SELECT COUNT(1) INTO V_COUNT FROM TS_APPROVE_SEMAST_HIST;



        -- tu dong chuyen NDT chuyen nghiep -> NO neu den ngay het han
        SELECT COUNT(1) INTO V_COUNT FROM CFMAST WHERE EXPIREPROINVEST IS NOT NULL AND EXPIREPROINVEST < V_NEXDATE;
        IF V_COUNT > 0 THEN
            UPDATE CFMAST A SET A.PRO_INVEST = 'N' WHERE A.EXPIREPROINVEST IS NOT NULL AND A.EXPIREPROINVEST < V_NEXDATE;
        END IF;
        --end

        PKG_LOG.LOGMSG(' START BACKUP PKG_BACKUP_TO_HIST' ) ;
            INSERT INTO   TS_SETRAN_HIST (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
                      )
            SELECT   TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
            FROM    TS_SETRAN A WHERE STATUS NOT IN ('N', 'C','O') AND A.TLTXCD NOT IN ('9929', '9930', '8101');
            --CHO PHEP DUYET BACKDATE NEN CHI LAY CAC TRANG THAI DA XU LY

            --TuanNA 20210330 lenh HO duyet moi back up
            INSERT INTO   TS_SETRAN_HIST (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
                      )
            SELECT   TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
            FROM
            (
                SELECT A.* FROM TS_SETRAN A
                JOIN VIEW_TS_IOD IOD ON IOD.EXORDERID = A.NUM01 AND IOD.STATUS IN ('D', 'C')
                WHERE A.TLTXCD IN ('9929', '9930') AND A.STATUS NOT IN ('N', 'C','O')
            );


            DELETE TS_SETRAN A
            WHERE A.STATUS NOT IN ('N', 'C','O') AND A.TLTXCD IN ('9929', '9930' )
            AND A.NUM01 IN (SELECT EXORDERID FROM VIEW_TS_IOD IOD WHERE IOD.STATUS IN ('D', 'C'));

            --
            INSERT INTO  TS_BROKER_INCOME_HIST (ID,  REFTRANSID,  TXDATE,  TLTXCD,  SYMBOL,  BROKERID,
                 TRADING_QTTY,  TRADING_VALUE,  TRADING_FEE,  BROKER_FEE_BF,
                 BF_PRATE,  BROKER_FEE_BS,  BS_PRATE,  BROKER_FEE_EV,
                 EV_PRATE,  BROKER_FEE_ES,  ES_PRATE,  PAYMENT,  NUM01,
                 NUM02,  NUM03,  CHAR01,  CHAR02,  CHAR03 )

            SELECT  ID,  REFTRANSID,  TXDATE,  TLTXCD,  SYMBOL,  BROKERID,
                 TRADING_QTTY,  TRADING_VALUE,  TRADING_FEE,  BROKER_FEE_BF,
                 BF_PRATE,  BROKER_FEE_BS,  BS_PRATE,  BROKER_FEE_EV,
                 EV_PRATE,  BROKER_FEE_ES,  ES_PRATE,  PAYMENT,  NUM01,
                 NUM02,  NUM03,  CHAR01,  CHAR02,  CHAR03 FROM TS_BROKER_INCOME ;

            DELETE  TS_SETRAN  WHERE   STATUS NOT IN ('N', 'C','O') AND TLTXCD NOT IN ('9929', '9930', '8101');

             INSERT INTO   TS_SETRAN_HIST (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
                      )
            SELECT   TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
                                                BRID, TLID, APPROVEID, SEACCTID, AFACCTNO,
                                                RECV_SEACCTID, RECV_AFACCTNO, RECV_CIACCTID, SYMBOL,
                                                TRADE_QTTY, TRANSFER_QTTY, TRANSFER_PRICE, REST_QTTY,
                                                REST_TRANSFER_QTTY, TRANSFER_TYPE, FEEAMT, MORTGAGE_QTTY,
                                                MORTGAGE_VALUE, MORTGAGE_QTTY_RELEASE,
                                                MORTGAGE_VALUE_RELEASE, BROKERID, BROKER_FEE, TRANS_RATE,
                                                FEE_CAL_BOS, FEE_TRANS, FEE_DISCOUNT, VAT, BANKNAME,
                                                BANKACCOUNT, CHAR01, CHAR02, CHAR03, TXDESC, DELETED,
                                                CREATED_BY, CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,
                                                CONNECTVSD, VSDLOCATION, PRODUCTID, TRANSTYPE,
                                                PAYMONEY, CIFNO, RECV_CIFNO, TXTIME, MODTRANID,
                                                MODTRAN_TO_BANK, MODTRAN_TO_BANK_TAX, PTAX,
                                                BROKERID_SELL, PERCENT, TAX_ESOP, TAX_OTC, TOTALQTTY,
                                                TOTALORTHER, REJECTID, REJECTDATE, CHAR04, CHAR05,
                                                NUM01, NUM02, NUM03, SMS, EMAIL, APPROVEDATE,
                                                CATA_ID, BUYDATE, BUYBB, REFTRANID, OLAPPROVE_BY,
                                                OLAPPROVE_DATE, BANKACCOUNT_CO, PRO_TAXVALUE,
                                                PRO_AMOUNTVALUE, PRO_RATE, PRO_REAL_AMOUNTVALUE,
                                                SERI_SELL, TC_SERI_ID_SELL, SERI_CURRENT_BUY, TC_SERID_BUY, TRANID_CHANGE_SERI, SERI_BUY,
                                                CHAR06, CHAR07, CHAR08, CHAR09, CHAR10,
                                                NUM04, NUM05, NUM06, NUM07, NUM08, NUM09, NUM10, QTTY_FREE_FEE
            FROM
            (
                SELECT A.* FROM TS_SETRAN A
                WHERE A.TLTXCD IN ('8101') AND A.STATUS NOT IN ('N', 'C','O')
                AND A.REFTRANID NOT IN ( SELECT TRANID FROM TS_SETRAN WHERE TLTXCD = '8100' )
            );

            DELETE FROM TS_SETRAN A
                WHERE A.TLTXCD IN ('8101') AND A.STATUS NOT IN ('N', 'C','O')
                AND A.REFTRANID NOT IN ( SELECT TRANID FROM TS_SETRAN WHERE TLTXCD = '8100' ) ;

            DELETE  TS_BROKER_INCOME  ;

            INSERT INTO  TS_CITRANS_HIST ( TRANID,  TXDATE,  TXNUM,  TLTXCD,  BUSDATE,  STATUS,
                BRID,  TLID,  APPROVEID,  CIACCTID,  REF_CIACCTID,
                AFACCTNO,  REF_AFACCTNO,  CCYCD,  TRADEAMT,  AMOUNT,
                FEEAMT,  BANKACCTNO,  REF_BANKACCTNO,  BANKSEQNUM,
                BANK_AMOUNT,  DETAIL,  CHAR01,  CHAR02,  CHAR03,  TXDESC,
                DELETED,  CREATED_BY,  CREATED_DATE,  MODIFIED_BY,
                MODIFIED_DATE )
            SELECT  TRANID,  TXDATE,  TXNUM,  TLTXCD,  BUSDATE,  STATUS,
                BRID,  TLID,  APPROVEID,  CIACCTID,  REF_CIACCTID,
                AFACCTNO,  REF_AFACCTNO,  CCYCD,  TRADEAMT,  AMOUNT,
                FEEAMT,  BANKACCTNO,  REF_BANKACCTNO,  BANKSEQNUM,
                BANK_AMOUNT,  DETAIL,  CHAR01,  CHAR02,  CHAR03,  TXDESC,
                DELETED,  CREATED_BY,  CREATED_DATE,  MODIFIED_BY,
                MODIFIED_DATE FROM  TS_CITRANS  ;

            DELETE  TS_CITRANS ;

            --BACKUP DU LIEU VAO BANG SEMAST HIST DAY DU CA T7/CN
            V_DATEBACK:= V_BUSDATE ;
            WHILE(V_DATEBACK < V_NEXDATE)
            LOOP

                INSERT INTO TS_SEMAST_HIST(HISTDATE , TS_SEACCTID,  AFACCTNO,  SYMBOL,  OPNDATE,  CLSDATE,
                     LASTDATE,  STATUS,  LISTEDQTTY,  TRADEQTTY,
                     RESTRICTEDQTTY,  MORTAGEQTTY,  MORTAGEVALUE,  BLOCKEDQTTY,
                     ODBLOCKQTTY,  SECUREDQTTY,  WITHDRAWQTTY,  TRANSFERQTTY,
                     CAQTTY,  NETTINGQTTY,  LISTINGQTTY,  RELISTINGQTTY,
                     KEEPINGQTTY,  COSTPRICE,  COSTDATE,  PRODUCTID,  RATE,
                     DELETED,  CREATED_BY,  CREATED_DATE,  MODIFILED_BY,
                     MODIFILED_DATE,  MORTAGEDATE,  MORTAGECONTRACT,
                     BANKACCOUNT,  BANKNAMEMORGAGE ,CH_PRODUCT_DATE ,
                     MORTAGEQTTY_WAITING ,MORTAGEVALUE_WAITING, MORTAGE_INTEREST, SALEID,
                     REF_SALEID, EXORDERID,  BUYDATE, BUYBB,CATA_ID , BB_COSTPRICE , BB_PRODUCTNEW_ID,
                     PRO_EXPDATE,  PRO_AMOUNT_TMP, PRO_RIGHT_AMOUNT_TMP, PRO_TAXAMOUNT ,FILE_STATUS,  CONFIRM_FILE ,CONFIRM_FILE_BY, CONFIRM_FILE_DATE)
                SELECT V_DATEBACK, TS_SEACCTID,  AFACCTNO,  SYMBOL,  OPNDATE,  CLSDATE,
                     LASTDATE,  STATUS,  LISTEDQTTY,  TRADEQTTY,
                     RESTRICTEDQTTY,  MORTAGEQTTY,  MORTAGEVALUE,  BLOCKEDQTTY,
                     ODBLOCKQTTY,  SECUREDQTTY,  WITHDRAWQTTY,  TRANSFERQTTY,
                     CAQTTY,  NETTINGQTTY,  LISTINGQTTY,  RELISTINGQTTY,
                     KEEPINGQTTY,  COSTPRICE,  COSTDATE,  PRODUCTID,  RATE,
                     DELETED,  CREATED_BY,  CREATED_DATE,  MODIFILED_BY,
                     MODIFILED_DATE,  MORTAGEDATE,  MORTAGECONTRACT,
                     BANKACCOUNT,  BANKNAMEMORGAGE ,CH_PRODUCT_DATE ,
                     MORTAGEQTTY_WAITING ,MORTAGEVALUE_WAITING, MORTAGE_INTEREST, SALEID,
                     REF_SALEID, EXORDERID,  BUYDATE, BUYBB ,CATA_ID , BB_COSTPRICE , BB_PRODUCTNEW_ID,
                     PRO_EXPDATE,  PRO_AMOUNT_TMP, PRO_RIGHT_AMOUNT_TMP, PRO_TAXAMOUNT,FILE_STATUS,  CONFIRM_FILE ,CONFIRM_FILE_BY, CONFIRM_FILE_DATE
                FROM TS_SEMAST A;

                V_DATEBACK :=V_DATEBACK +1 ;

            END  LOOP ;


            INSERT INTO TS_CIMAST_DETAIL_HIST (HISTDATE,  CIACCTID,  AFACCTID,  CCYCD,  OPNDATE,
                 CLSDATE,  DORMDATE,  LASTDATE,  TRADEAMT,  BLOCKAMT,
                 SECUREDAMT,  NETTINGAMT,  RECEIVEAMT,  CAAMT,  AAMT,
                 LOANAMT,  TRUSTEDAMT,  CRAMT,  DRAMT,  AVGBAL,
                 BANKACCOUNT,  BANKBAL,  BANKHOLDBAL,  DELETED,  CREATED_BY,
                 CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE)

            SELECT V_BUSDATE ,CIACCTID,  AFACCTID,  CCYCD,  OPNDATE,  CLSDATE,
                 DORMDATE,  LASTDATE,  TRADEAMT,  BLOCKAMT,  SECUREDAMT,
                 NETTINGAMT,  RECEIVEAMT,  CAAMT,  AAMT,  LOANAMT,
                 TRUSTEDAMT,  CRAMT,  DRAMT,  AVGBAL,  BANKACCOUNT,
                 BANKBAL,  BANKHOLDBAL,  DELETED,  CREATED_BY,
                 CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE FROM  TS_CIMAST_DETAIL ;

            --GD2.
            INSERT INTO  TS_SMS_CUSTOMER_HIST (
                ID,  TRANID,  CIFNO,  SEACCTID,  PHONENUMBER,  DATECREATE,
                TRADE_TYPE,  MSGCONTENT,  STATUS,  SENDLOG,  TIMESEND,
                DELETED
                )
            SELECT  ID,  TRANID,  CIFNO,  SEACCTID,  PHONENUMBER,  DATECREATE,
                TRADE_TYPE,  MSGCONTENT,  STATUS,  SENDLOG,  TIMESEND,
                DELETED
            FROM TS_SMS_CUSTOMER  WHERE  NVL(STATUS,'N') != 'N';

            DELETE TS_SMS_CUSTOMER WHERE  NVL(STATUS,'N') != 'N';

            INSERT INTO  TS_EMAIL_CUSTOMER_HIST
            SELECT *
            FROM TS_EMAIL_CUSTOMER WHERE  NVL(STATUS,'N') != 'N';

            DELETE  TS_EMAIL_CUSTOMER WHERE  NVL(STATUS,'N') != 'N';

            INSERT INTO  ts_notify_customer_his (id, tranid, seacctid, createdate, cifno, phone,
               event, msgid, title, msgcontent, htmlcontent,
               msg_sent, msg_rev, status, time_send, fwsms, msg )
                    SELECT  id, tranid, seacctid, createdate, cifno, phone,
               event, msgid, title, msgcontent, htmlcontent,
               msg_sent, msg_rev, status, time_send, fwsms, msg
            FROM ts_notify_customer WHERE  NVL(STATUS,'N') != 'N';

            DELETE  ts_notify_customer WHERE  NVL(STATUS,'N') != 'N';

            PKG_LOG.LOGMSG('1.2.BACKUP TS_ODMAST_HIST CACS BAN GHI TRONG IOD = C.D.DELETED =0' ) ;
            PKG_BACKUP_OD ;



            PKG_LOG.LOGMSG(' END BACKUP PKG_BACKUP_TO_HIST' ) ;

    EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    END  ;

    --BACKUP DU LIEU LENH
   PROCEDURE PKG_BACKUP_OD
    IS
        V_BUSDATE DATE ;
        V_CHECKED NUMBER ;

        V_TRANTYPE          VARCHAR2(1) ;
        V_TRANSTATUS        VARCHAR2(1) ;
        V_QTTY_WAIT_CANCEL  NUMBER ;
        V_DESC              VARCHAR2(50);

        V_CHECK_UNHOLD_SECURED  NUMBER:=0 ;
        V_SECURED               NUMBER:=0 ;
        V_SELL_TS_SEACCTID      NUMBER :=0 ;
    BEGIN
        V_BUSDATE:= F_BUSDATE ;
        --1........TRANG THAI TS_ODMAST..............
        --N: CHO DUYET
        --A: DA DUYET
        --P: CHI NHANH DOI UNG DA XAC NHAN
        --J: TU CHOI
        --D: HOAN THANH
        --R: TU CHOI
        --C: HUY
        --2..... TRANG THAI TS_IOD..................
        --N: CHO DUYET
        --A: HOAT DONG
        --C: CANCEL
        --P: CHO BEN MUA XAC NHAN
        --D: LENH DA THANH TOAN TIEN
        --3.........TRANG THAI TS_ODTRAN................
        --A: HOAT DONG
        --C: CANCEL
        --N: CHO DUYET
        --P: CHO SO DUYET LENH HUY -- KO CO DO BO DI ROI
        --W: CHO DOI UNG DUYET LENH HUY
        --...................................................................---
        --LENH KHOP KO CHO HUY.
        --CUOI NGAY HUY LENH DA HET HAN DI
        --GIAI TOA LENH SUA TANG CHO DUYET

        V_DESC:='GIAI TOA PHAN DU KET THUC PHIEN';

        FOR P_EDIT IN
        (
            SELECT A.ODTRAN_ID, A.NUM01 QTT_EDIT , B.SEACCTID , B.SIDE , B.ORDERID FROM TS_ODTRAN A  INNER JOIN  TS_ODMAST  B ON A.ORDERID = B.ORDERID
            AND A.TRAN_TYPE ='E' AND A.STATUS ='N'  AND NVL(A.NUM01,0)>0 AND B.SIDE ='S'
            AND A.DELETED =0  AND B.DELETED =0 AND B.STATUS NOT IN ('C','R')
        )
        LOOP

             IF( P_EDIT.SIDE ='S') THEN

                UPDATE TS_SEMAST SET TRADEQTTY =   TRADEQTTY +   P_EDIT.QTT_EDIT ,
                SECUREDQTTY = SECUREDQTTY -  P_EDIT.QTT_EDIT  WHERE  TS_SEACCTID = P_EDIT.SEACCTID;

                INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                VALUES(P_EDIT.SEACCTID,V_BUSDATE,''  ,P_EDIT.QTT_EDIT  ,0      ,'','SECUREDQTTY','TS_SEMAST','D',P_EDIT.ORDERID );

                INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                VALUES(P_EDIT.SEACCTID ,V_BUSDATE,''  ,P_EDIT.QTT_EDIT  ,0      ,'','TRADEQTTY','TS_SEMAST','C',P_EDIT.ORDERID );
            END IF;
             UPDATE TS_ODTRAN SET STATUS ='C' ,REJECTBY ='EOD', REJECTDATE = V_BUSDATE, REJECTDES =V_DESC
            WHERE  ODTRAN_ID =P_EDIT.ODTRAN_ID  ;

        END LOOP;




        FOR P_OD IN
        (
            SELECT  B.ODTRANID, B.ORDERID,  B.CIFNO, B.SYMBOL,  B.STATUS , B.SIDE, B.SEACCTID ,
            B.ORDER_QTTY , B.REMAIN_QTTY,B.EXEC_QTTY,B.CANCEL_QTTY ,
            B.REAL_EXEC_QTTY ,B.REAL_CANCEL_QTTY
            FROM    TS_ODMAST B  WHERE   B.DELETED =0 AND B.STATUS IN ('N','A')
            AND (B.REMAIN_QTTY > 0 OR  B.CANCEL_QTTY <> B.REAL_CANCEL_QTTY)
            AND  EXPDATE <= V_BUSDATE  AND B.ORDERID NOT IN
            (   -- ('A','P','N')
                SELECT ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND DELETED =0
                        UNION
                        -- ('A','P','N')
                SELECT REF_ORDERID ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND DELETED =0
            )
        )
        LOOP

            -- XU LY RIENG CHO TH LENH HUY CHO DUYET CO TRONG ODTRAN VS TRANTYPE = C : CANCEL, STATUS = N
            --HUY CHO DUYET TANG CANCEL_QTTY, GIAM REMAIN TRONG ODMAST ROI NHUNG CHUA TANG REAL_CANCEL_QTTY
            SELECT COUNT(1) INTO V_CHECKED FROM TS_ODTRAN WHERE ORDERID =P_OD.ORDERID AND STATUS ='N' AND TRAN_TYPE ='C'  AND DELETED =0  ;
            IF(V_CHECKED =1) THEN

                 SELECT ORDER_QTTY INTO V_QTTY_WAIT_CANCEL FROM TS_ODTRAN WHERE ORDERID =P_OD.ORDERID
                 AND STATUS ='N' AND TRAN_TYPE ='C'  AND DELETED =0  ;

                 PKG_LOG.LOGMSG('1.XX LENH HUY CHO DUYET : P_OD.ORDERID:' || TO_CHAR(P_OD.ORDERID) || ' V_QTTY_WAIT_CANCEL:' || TO_CHAR(V_QTTY_WAIT_CANCEL));

                 UPDATE TS_ODMAST SET
                 REJECTBY ='EOD', REJECTDATE = V_BUSDATE, REJECTDES =V_DESC,
                 REAL_CANCEL_QTTY = REAL_CANCEL_QTTY +  V_QTTY_WAIT_CANCEL  WHERE ORDERID = P_OD.ORDERID  ;

                 UPDATE TS_REQUEST_ORDER_IB  SET   STATUS ='C' , TXDESC =' EOD BACKUP ODMAST' WHERE  ORDERID =  P_OD.ORDERID  AND  STATUS <>'C';

                IF(P_OD.REAL_EXEC_QTTY =0 AND  P_OD.EXEC_QTTY =0  ) THEN
                    UPDATE  TS_ODMAST SET STATUS ='C' WHERE ORDERID = P_OD.ORDERID  ;
                END IF;

                UPDATE  TS_ODTRAN SET  STATUS ='C',
                REJECTBY ='EOD', REJECTDATE = V_BUSDATE, REJECTDES =V_DESC
                WHERE  ORDERID =P_OD.ORDERID AND STATUS ='N' AND DELETED =0  ;

                 --NEU LENH BAN THI GIAI TOA
                IF( P_OD.SIDE ='S') THEN
                    UPDATE TS_SEMAST SET TRADEQTTY =   TRADEQTTY +   V_QTTY_WAIT_CANCEL ,
                    SECUREDQTTY = SECUREDQTTY -  V_QTTY_WAIT_CANCEL WHERE  TS_SEACCTID = P_OD.SEACCTID;

                    INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                    VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,V_QTTY_WAIT_CANCEL  ,0      ,'','SECUREDQTTY','TS_SEMAST','D',P_OD.ORDERID );

                    INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                    VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,V_QTTY_WAIT_CANCEL  ,0      ,'','TRADEQTTY','TS_SEMAST','C',P_OD.ORDERID );
                END IF;

            --END HUY CHO DUYET
            ELSIF( V_CHECKED =0)  THEN

                SELECT COUNT(1) INTO  V_CHECKED FROM TS_IOD WHERE   ( ORDERID =   P_OD.ORDERID OR REF_ORDERID =   P_OD.ORDERID  )  AND STATUS ='N' ;

                IF(V_CHECKED >0) THEN
                    PKG_LOG.LOGMSG(' BAK EOD 122020 KO HUY DO CO LENH KHOP ROI:' || TO_CHAR(P_OD.ORDERID));
                ELSE
                    UPDATE TS_ODMAST SET  REMAIN_QTTY = REMAIN_QTTY - P_OD.REMAIN_QTTY ,
                     CANCEL_QTTY= CANCEL_QTTY  + P_OD.REMAIN_QTTY ,
                     REJECTBY ='EOD', REJECTDATE = V_BUSDATE, REJECTDES =V_DESC,
                     REAL_CANCEL_QTTY = REAL_CANCEL_QTTY +  P_OD.REMAIN_QTTY  WHERE ORDERID = P_OD.ORDERID    ;

                    UPDATE TS_REQUEST_ORDER_IB  SET   STATUS ='C' , TXDESC =' EOD BACKUP ODMAST' WHERE  ORDERID =  P_OD.ORDERID  AND  STATUS <>'C';

                    IF(P_OD.REAL_EXEC_QTTY =0 AND  P_OD.EXEC_QTTY =0  ) THEN
                          UPDATE  TS_ODMAST SET STATUS ='C' WHERE ORDERID = P_OD.ORDERID  ;
                    END IF;
                         --CHECK TRONG ODTRAN CAP NHAT CAC TRANG THAI
                    UPDATE  TS_ODTRAN SET  STATUS ='C',
                    REJECTBY ='EOD', REJECTDATE = V_BUSDATE, REJECTDES =V_DESC
                    WHERE  ORDERID =P_OD.ORDERID AND STATUS ='N' AND DELETED =0  ;

                    UPDATE  TS_IOD SET STATUS  ='C' , REJECTBY ='EOD' , REJECTDATE= V_BUSDATE, REJECTDES  =V_DESC
                    WHERE  ORDERID =   P_OD.ORDERID  AND STATUS ='N' ;

                    UPDATE  TS_IOD SET STATUS  ='C' ,REJECTBY  ='EOD', REJECTDATE= V_BUSDATE, REJECTDES  =V_DESC
                    WHERE  REF_ORDERID =   P_OD.ORDERID  AND STATUS ='N' ;
                    --NEU LENH BAN THI GIAI TOA
                    IF( P_OD.SIDE ='S') THEN
                        UPDATE TS_SEMAST SET TRADEQTTY =   TRADEQTTY +   P_OD.REMAIN_QTTY ,
                        SECUREDQTTY = SECUREDQTTY -  P_OD.REMAIN_QTTY WHERE  TS_SEACCTID = P_OD.SEACCTID   ;

                        INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                        VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,P_OD.REMAIN_QTTY  ,0      ,'','SECUREDQTTY','TS_SEMAST','D',P_OD.ORDERID );

                        INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                        VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,P_OD.REMAIN_QTTY  ,0      ,'','TRADEQTTY','TS_SEMAST','C',P_OD.ORDERID );
                    END IF;
                END IF;

            ELSE
                   PKG_LOG.LOGMSG('1.3.BACKUP TS_ODMAST_ STATUS =N AND TRAN_TYPE =C V_CHECKED:' || TO_CHAR(V_CHECKED) || ' ORDERID:' || TO_CHAR(P_OD.ORDERID)) ;

            END IF;

        END LOOP ;


        --GIAI TOA REMAIN KHI HET HIEU LUC CHI CAP NHAT LAI SO DU THOI CHU KO CAP NHAT TRANG THAI
        --TH LENH MUA TRUOC
         FOR P_OD IN
        (
            SELECT  B.ODTRANID, B.ORDERID,  B.CIFNO, B.SYMBOL,  B.STATUS , B.SIDE, B.SEACCTID ,
            B.ORDER_QTTY , B.REMAIN_QTTY,B.EXEC_QTTY,B.CANCEL_QTTY ,
            B.REAL_EXEC_QTTY ,B.REAL_CANCEL_QTTY
            FROM    TS_ODMAST B  WHERE   B.DELETED =0 AND B.STATUS IN ('A')
            AND (B.REMAIN_QTTY > 0) AND  EXPDATE <= V_BUSDATE  AND B.SIDE IN('S','B')
        )
        LOOP
              --PKG_LOG.LOGMSG('1.333.BGIAI TOA REMAIN' ) ;
              UPDATE TS_ODMAST SET  REMAIN_QTTY = REMAIN_QTTY - P_OD.REMAIN_QTTY ,
                 CANCEL_QTTY= CANCEL_QTTY  + P_OD.REMAIN_QTTY ,
                 REAL_CANCEL_QTTY = REAL_CANCEL_QTTY +  P_OD.REMAIN_QTTY  WHERE ORDERID = P_OD.ORDERID  ;

               UPDATE TS_REQUEST_ORDER_IB  SET   STATUS ='C' , TXDESC =' EOD BACKUP ODMAST' WHERE  ORDERID =  P_OD.ORDERID  AND  STATUS <>'C';
                 IF( P_OD.SIDE ='S') THEN
                    UPDATE TS_SEMAST SET TRADEQTTY =   TRADEQTTY +   P_OD.REMAIN_QTTY ,
                    SECUREDQTTY = SECUREDQTTY -  P_OD.REMAIN_QTTY WHERE  TS_SEACCTID = P_OD.SEACCTID ;

                    INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                    VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,P_OD.REMAIN_QTTY  ,0      ,'','SECUREDQTTY','TS_SEMAST','D',P_OD.ORDERID );

                    INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                    VALUES(P_OD.SEACCTID,V_BUSDATE,''  ,P_OD.REMAIN_QTTY  ,0      ,'','TRADEQTTY','TS_SEMAST','C',P_OD.ORDERID );
                END IF;

        END LOOP;


        --XU LY LENH BAN
        --20201130 GIAI TOA THIEU MAT BEN BAN LA TCPH NEU LENH DC GIAI TOA LA BEN MUA
        --GIAI TOA LENH MUA, NHUNG DA KHOP THI PHAI GIAI TOA LENH BAN DOI UNG.
        --CHI GIAI TOA VS LENH TRONG IOD DA HUY
        FOR P_OD IN
        (
            /*  SELECT  B.ODTRANID, B.ORDERID,  B.CIFNO, B.SYMBOL,  B.STATUS , B.SIDE, B.SEACCTID ,
            B.ORDER_QTTY , B.REMAIN_QTTY,B.EXEC_QTTY,B.CANCEL_QTTY ,
            B.REAL_EXEC_QTTY ,B.REAL_CANCEL_QTTY , (EXEC_QTTY - REAL_EXEC_QTTY) AS MATCH_ODCANCEL
            FROM TS_ODMAST B  WHERE   B.DELETED =0 AND B.STATUS IN ('N','A')
            AND  B.REMAIN_QTTY = 0 AND   B.REAL_EXEC_QTTY <> B.EXEC_QTTY  AND  EXEC_QTTY > REAL_EXEC_QTTY
            AND  EXPDATE <= V_BUSDATE  AND B.ORDERID
            IN
            (
                SELECT ORDERID FROM TS_IOD WHERE STATUS IN  ('C' ) AND DELETED =0
                    UNION
                SELECT REF_ORDERID ORDERID FROM TS_IOD WHERE STATUS IN  ('C') AND DELETED =0
            )   AND NVL(B.NUM01,0) = 0*/

            SELECT  B.ODTRANID, B.ORDERID,  B.CIFNO, B.SYMBOL,  B.STATUS , B.SIDE, B.SEACCTID ,
            B.ORDER_QTTY , B.REMAIN_QTTY,B.EXEC_QTTY,B.CANCEL_QTTY ,
            B.REAL_EXEC_QTTY ,B.REAL_CANCEL_QTTY ,  D.MATCH_QTTY   AS MATCH_ODCANCEL
            FROM TS_ODMAST B
            INNER JOIN
             (
                SELECT ORDERID ,  MATCH_QTTY FROM TS_IOD WHERE STATUS IN  ('C' ) AND DELETED =0 AND REJECTBY ='EOD'
                    UNION
                SELECT REF_ORDERID ORDERID , MATCH_QTTY FROM TS_IOD WHERE STATUS IN  ('C') AND DELETED =0 AND REJECTBY ='EOD'
            ) D  ON B.ORDERID = D.ORDERID

            WHERE   B.DELETED =0 AND B.STATUS IN ('N','A')
            AND  B.REMAIN_QTTY = 0 AND   B.REAL_EXEC_QTTY <> B.EXEC_QTTY  AND  EXEC_QTTY > REAL_EXEC_QTTY
            AND  EXPDATE <= V_BUSDATE     AND NVL(B.NUM01,0) = 0
        )
        LOOP
            V_CHECK_UNHOLD_SECURED:=0;
            V_SELL_TS_SEACCTID:=0 ;

            IF(P_OD.SIDE ='B') THEN
                --CHECK LENH SELL CON O ODMAST HAY KO XU LY CHO LENH QUA KHU THOI
                SELECT COUNT(1) INTO V_CHECK_UNHOLD_SECURED  FROM TS_ODMAST   A  WHERE A.ORDERID IN
                ( SELECT CASE WHEN SIDE ='S' THEN ORDERID  ELSE  REF_ORDERID END ORDERID FROM TS_IOD
                        WHERE  (CASE WHEN SIDE='B' THEN   ORDERID ELSE REF_ORDERID END  ) = P_OD.ORDERID
                         AND   STATUS IN  ('C' ) AND DELETED =0) AND A.STATUS <>'C' ;
            ELSE
                V_SELL_TS_SEACCTID:=  P_OD.SEACCTID ;
            END IF;

           IF(V_CHECK_UNHOLD_SECURED =0  AND P_OD.SIDE ='B' ) THEN
                SELECT CASE WHEN SIDE ='S' THEN SEACCTID  ELSE  REF_SEACCTID END INTO   V_SELL_TS_SEACCTID      FROM TS_IOD
                WHERE  (CASE WHEN SIDE='B' THEN   ORDERID ELSE REF_ORDERID END  ) = P_OD.ORDERID AND   STATUS IN  ('C' ) AND DELETED =0  ;
            END IF ;

            UPDATE TS_ODMAST SET   CANCEL_QTTY = CANCEL_QTTY +    P_OD.MATCH_ODCANCEL , REAL_CANCEL_QTTY  = REAL_CANCEL_QTTY +    P_OD.MATCH_ODCANCEL ,
            EXEC_QTTY =  EXEC_QTTY  -  P_OD.MATCH_ODCANCEL , TXDESC = TXDESC || ' EOD CANCEL :' || TO_CHAR( P_OD.MATCH_ODCANCEL )   ,
            NUM01 = 1   WHERE  ORDERID =  P_OD.ORDERID ;

            PKG_LOG.LOGMSG('19.BACKUP   ' || P_OD.ORDERID || ' SELL TS_SEACCTID :' || TO_CHAR(V_SELL_TS_SEACCTID)  || '  P_OD.MATCH_ODCANCEL:' ||  P_OD.MATCH_ODCANCEL );
            IF(V_CHECK_UNHOLD_SECURED =0 ) THEN


                UPDATE TS_SEMAST SET TRADEQTTY =   TRADEQTTY +   P_OD.MATCH_ODCANCEL ,
                SECUREDQTTY = SECUREDQTTY -  P_OD.MATCH_ODCANCEL WHERE  TS_SEACCTID =V_SELL_TS_SEACCTID  AND  SECUREDQTTY  >=  P_OD.MATCH_ODCANCEL ;

                INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                VALUES(V_SELL_TS_SEACCTID,V_BUSDATE,''  ,P_OD.MATCH_ODCANCEL  ,0      ,'','SECUREDQTTY','TS_SEMAST','D',P_OD.ORDERID );

                INSERT INTO TS_SECHANGE  ( SEMASTID,    TXDATE,  CIFNO,  NAMT  ,  DELTD,  TLTXCD,  FIELD , TABLENAME,  TXTYPE,ORDERID  )
                VALUES(V_SELL_TS_SEACCTID,V_BUSDATE,''  ,P_OD.MATCH_ODCANCEL  ,0      ,'','TRADEQTTY','TS_SEMAST','C',P_OD.ORDERID );

            END IF;

        END LOOP;


        PKG_LOG.LOGMSG('1.3.BACKUP TS_ODMAST_HIST J,C,R' ) ;

        INSERT INTO TS_ODMAST_HIST
        SELECT  V_BUSDATE BUSDATE,A.*
        FROM TS_ODMAST a WHERE a.STATUS IN ('J','C','R') OR a.DELETED =1 ;

        DELETE  TS_ODMAST WHERE STATUS IN ('J','C','R') OR DELETED =1  ;

        PKG_LOG.LOGMSG('1.4.BACKUP TS_ODTRAN_HIST J,C' ) ;

        INSERT INTO TS_ODTRAN_HIST  SELECT  V_BUSDATE BUSDATE,A.*
        FROM TS_ODTRAN A WHERE STATUS IN (  'J','C')   OR DELETED =1 ;

        DELETE  TS_ODTRAN A WHERE STATUS IN ( 'J','C') OR DELETED =1 ;

        PKG_LOG.LOGMSG('1.4.BACKUP TS_ODMAST_HIST A,P' ) ;

        --KHOP HET ROI, HOAC REMAIN =0  NHUNG IOD CHUA THANH TOAN THI CUNG KO DC INSERT VAO
        --DK NEU LENH BAN VAO SAU LENH MUA VAO TRC CHON LENH MUA CHO DUYET THI KO DAY VAO HIST
        -- AND A.EXEC_QTTY  = A.REAL_EXEC_QTTY
        INSERT INTO TS_ODMAST_HIST SELECT  V_BUSDATE BUSDATE,A.*
        FROM TS_ODMAST A  WHERE A.REMAIN_QTTY =0 AND A.EXEC_QTTY  = A.REAL_EXEC_QTTY   AND A.EXPDATE <= V_BUSDATE  AND A.ORDERID NOT IN
        (
            SELECT ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND  DELETED =0
                    UNION
            SELECT REF_ORDERID ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND DELETED =0
        ) ;
        --XOA DI
        DELETE TS_ODMAST A WHERE A.REMAIN_QTTY =0 AND A.EXEC_QTTY  = A.REAL_EXEC_QTTY   AND A.EXPDATE <= V_BUSDATE  AND A.ORDERID NOT IN
        (
            SELECT ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND DELETED =0
                    UNION
            SELECT REF_ORDERID ORDERID FROM TS_IOD WHERE STATUS IN  ('A','P') AND DELETED =0
        );

        PKG_LOG.LOGMSG('1.6.BACKUP TS_IOD_HIST A,P' ) ;
        INSERT INTO  TS_IOD_HIST SELECT  V_BUSDATE BUSDATE,A.* FROM TS_IOD A WHERE
        A.ORDERID NOT IN (
            SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        )
        AND A.REF_ORDERID NOT IN  (
          SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        ) ;

        --CAP NHAT VAO HIST
        DELETE   TS_IOD A  WHERE  ORDERID NOT IN (
            SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        )
        AND A.REF_ORDERID NOT IN  (
          SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        ) ;
        --2020.12.03
        INSERT INTO  TS_IOD_HIST SELECT  V_BUSDATE BUSDATE,A.* FROM TS_IOD A WHERE STATUS ='C' ;

        DELETE   TS_IOD A  WHERE  STATUS ='C' ;
        --end

        INSERT INTO  TS_ODTRAN_HIST SELECT V_BUSDATE BUSDATE,A.* FROM TS_ODTRAN A
        WHERE A.ORDERID NOT IN (
            SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        );

        DELETE TS_ODTRAN A  WHERE A.ORDERID NOT IN (
            SELECT B.ORDERID FROM TS_ODMAST B WHERE B.DELETED =0
        );

        PKG_LOG.LOGMSG('1.7 END BACKUP TS_ODTRAN,' ) ;

    EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    END ;

   -- ENTER FURTHER CODE BELOW AS SPECIFIED IN THE PACKAGE SPEC.
END;
/
