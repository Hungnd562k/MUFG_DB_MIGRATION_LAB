CREATE OR REPLACE PACKAGE               pkg_td_command_customer_import
  IS

  PROCEDURE PROC_TD_REGISTER_MASTER_INSERT
    (
        P_TXDATE IN VARCHAR2,
        P_AFLEVEL IN NUMBER ,
        P_CREATED_BY IN TD_REGISTER_MASTER.CREATED_BY % TYPE,
        P_TD_TXDESC IN TD_REGISTER_MASTER.TD_TXDESC % TYPE,
        P_RETURN IN OUT NUMBER
    );

   PROCEDURE PRC_IMP_COMMAND_CUSTOMER
     (
       P_ORDERNUMBER IN VARCHAR2,
       P_BROKERCODE IN VARCHAR2,
       P_TRANSTYPE IN VARCHAR2,
       P_FUND_CODE IN VARCHAR2,
       P_SECID IN VARCHAR2,
       P_TRAND_DATE IN VARCHAR2,
       P_SETTLE_DATE IN VARCHAR2,
       P_QUANTITY IN NUMBER,
       P_PRICE IN VARCHAR2,
       P_GROSS_AMOUNT IN VARCHAR2,
       P_COMMISSION_FEE IN VARCHAR2,
       P_TAX_OTHER_FEE IN VARCHAR2,
       P_NET_AMOUNT IN VARCHAR2,
       P_TICKER_CODE IN VARCHAR2,
       P_ISIN_CODE IN VARCHAR2,
       P_DESCRIPTION IN VARCHAR,
       P_CCY IN VARCHAR2,
       P_CLIENT_TYPE IN VARCHAR2,
       P_IMPORTID IN NUMBER,
       P_CREATED_BY IN VARCHAR2,
       P_RESULT OUT VARCHAR2);

  PROCEDURE PROC_GET_INFO_BY_ID
   (
       P_ID IN NUMBER,
       IN_USERID IN VARCHAR2,
       P_CURSOR OUT PKG_COMMON.TCURSOR,
       P_DETAIL_CURSOR OUT  PKG_COMMON.TCURSOR
   );

END;
/

CREATE OR REPLACE PACKAGE BODY               pkg_td_command_customer_import
IS
 PROCEDURE PROC_TD_REGISTER_MASTER_INSERT
(
    P_TXDATE IN VARCHAR2,
    P_AFLEVEL IN NUMBER,
    P_CREATED_BY IN TD_REGISTER_MASTER.CREATED_BY % TYPE,
    P_TD_TXDESC IN TD_REGISTER_MASTER.TD_TXDESC % TYPE,
    P_RETURN IN OUT NUMBER
)
IS
   V_ID NUMBER;
   V_TLTXCD VARCHAR2(10) := '8001';
   V_CIFNO VARCHAR2(20);
   V_AFACCTNO VARCHAR2(20);
   V_BUSDATE DATE := F_BUSDATE;
   V_AFACCTID NUMBER;
   V_COUNT NUMBER;
--   V_COUNT_RULES NUMBER;
BEGIN

    pkg_log.logmsg('PROC_TD_REGISTER_MASTER_INSERT TRACE P_CREATED_BY: ' || P_CREATED_BY);
    P_RETURN := 0;
   
    SELECT COUNT(0) INTO V_COUNT FROM TLTX A WHERE A.TLTXCD = '8001';
    IF V_COUNT = 0 THEN
        INSERT INTO TLTX
         VALUES('8001','Import xac nh?n l?nh','Import xac nh?n l?nh','T','CI',0,'Y',2,'N',NULL,'Y','N','N','N',NULL,'N','N');
    END IF;
	
    SELECT COUNT(0) INTO V_COUNT
    FROM USERONLINE u 
    INNER JOIN TS_GROUP_USER tsu ON tsu.ID_USER = u.ID 
    INNER JOIN TS_GROUPINFO tg ON tg.ID = tsu.ID_GROUP 
    WHERE tg.GROUP_TYPE = 'A' AND u.ID = TO_NUMBER(P_CREATED_BY);
    IF V_COUNT = 0 THEN
    	select a.cifno, B.AFACCTNO into V_CIFNO, V_AFACCTNO  from useronline a JOIN AFMAST B ON A.cifno = B.cifno where a.id = TO_NUMBER(P_CREATED_BY)  and b.aflevel = 1 AND B.DELETED = 0;
    END IF;
    -- KIỂM TRA QUYỀN
--    V_COUNT_RULES := PKG_TD_RULES.FUNC_CHECK(P_CREATED_BY, '', V_AFACCTNO,'TD_REGISTER_MASTER', '', '');
--    IF V_COUNT_RULES = 0 THEN
--    	P_RETURN := -220204;
--    	RETURN;
--    END IF;
   
    SELECT SEQ_TD_REGISTER_MASTER.NEXTVAL INTO V_ID FROM DUAL;
    INSERT INTO TD_REGISTER_MASTER
    (
        ID, CIFNO, AFACCTNO, TLTXCD, SYMBOL, QTTY, AMOUNT, TXDATE, BUSDATE, CREATED_DATE, CREATED_BY,  TD_TXDESC,  TD_STATUS, DELETED,
        NUM01
    )
    VALUES
    (
        V_ID,  V_CIFNO, V_AFACCTNO, V_TLTXCD, '', 0, 0, TO_DATE(P_TXDATE, 'DD/MM/YYYY'), V_BUSDATE, SYSDATE, TO_NUMBER(P_CREATED_BY),   P_TD_TXDESC, 'N', 0,
        P_AFLEVEL
    );

    P_RETURN := V_ID;

EXCEPTION
WHEN OTHERS THEN
    P_RETURN := -1;
      ROLLBACK;
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RAISE;
END;




    PROCEDURE PRC_IMP_COMMAND_CUSTOMER
    (
        P_ORDERNUMBER IN VARCHAR2,
        P_BROKERCODE IN VARCHAR2,
        P_TRANSTYPE IN VARCHAR2,
        P_FUND_CODE IN VARCHAR2,
        P_SECID IN VARCHAR2,
        P_TRAND_DATE IN VARCHAR2,
        P_SETTLE_DATE IN varchar2,
        P_QUANTITY IN NUMBER,
        P_PRICE IN VARCHAR2,
        P_GROSS_AMOUNT IN VARCHAR2,
        P_COMMISSION_FEE IN VARCHAR2,
        P_TAX_OTHER_FEE IN VARCHAR2,
        P_NET_AMOUNT IN VARCHAR2,
        P_TICKER_CODE IN VARCHAR2,
        P_ISIN_CODE IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR,
        P_CCY IN VARCHAR2,
        P_CLIENT_TYPE IN VARCHAR2,
        P_IMPORTID IN NUMBER,
        P_CREATED_BY IN VARCHAR2,
        P_RESULT OUT VARCHAR2
    )
    IS
        V_AFLEVEL_IMPORT NUMBER;
        V_AFACCTNO_COUNT NUMBER;
        V_SYMBOL_COUNT NUMBER;
		V_COUNT_RULES NUMBER;
    BEGIN
    	PKG_LOG.LOG('import', 'PRC_IMP_COMMAND_CUSTOMER 0:'|| P_DESCRIPTION || ' sec id ' || P_SECID);
		
    	 V_COUNT_RULES := PKG_TD_RULES.FUNC_CHECK(P_CREATED_BY, '', P_FUND_CODE,'TD_REGISTER_MASTER', '', '');
	    IF V_COUNT_RULES = 0 THEN
	    	UPDATE TD_REGISTER_MASTER 
	    	SET DELETED = 1
	    	WHERE  ID = P_IMPORTID;
	    	P_RESULT := -220204;
	    	RETURN;
	    END IF;

        SELECT COUNT(0) INTO V_AFACCTNO_COUNT from  AFMAST A WHERE A.AFACCTNO = P_FUND_CODE AND A.AFLEVEL = 1 AND A.DELETED = 0;  --Check đếm số bản ghi theo AFACCTNO tại bảng AFMAST(Lv1)
        IF V_AFACCTNO_COUNT = 0 THEN
            P_RESULT := -200052; --[-200052] Không tồn tại số tài khoản lưu ký vui lòng kiểm tra lại
            RETURN;
        END IF;

        SELECT NUM01 INTO V_AFLEVEL_IMPORT FROM TD_REGISTER_MASTER A WHERE A.ID = P_IMPORTID; -- Check level trong bảng AFMAST
        
        IF V_AFLEVEL_IMPORT = 1 THEN
            SELECT COUNT(0) INTO V_SYMBOL_COUNT from SECURITIES where SYMBOL = P_SECID and DELETED = 0;  --Check đếm số bản ghi theo AFACCTNO tại bảng AFMAST(Lv1)
        ELSE
            SELECT COUNT(0) INTO V_SYMBOL_COUNT from SECURITIES where SYMBOL = P_TICKER_CODE and DELETED = 0;  --Check đếm số bản ghi theo AFACCTNO tại bảng AFMAST(Lv2)
        END IF;
        pkg_log.logmsg('V_AFLEVEL_IMPORT: ' || V_AFLEVEL_IMPORT || ' P_SECID: ' || P_SECID || ' P_TICKER_CODE: ' || P_TICKER_CODE);
         IF V_SYMBOL_COUNT = 0 THEN
            P_RESULT := -200053; --[-200053] Không tồn tại mã chứng khoán vui lòng kiểm tra lại
            RETURN;
        END IF;

        INSERT INTO TD_command_customer
        (
            id, ordernumber, broker_code, trans_type, fund_code, secid,
            trand_date, settle_date, quantity, price, gross_amount,
            commission_fee, tax_other_fee, net_amount, ticker_code,
            isin_code, description, ccy, status, deleted,
            created_by, created_date, modified_by, modified_date,
            client_type, importid
        )
        VALUES
        (
            seq_cmd_customer.nextval, P_ORDERNUMBER, P_BROKERCODE, P_TRANSTYPE, P_FUND_CODE, P_SECID,
            TO_DATE(P_TRAND_DATE,'yyyy-MM-dd'), TO_DATE(P_SETTLE_DATE, 'yyyy-MM-dd'), P_QUANTITY, P_PRICE, P_GROSS_AMOUNT,
            P_COMMISSION_FEE, P_TAX_OTHER_FEE, P_NET_AMOUNT, P_TICKER_CODE,
            P_ISIN_CODE, P_DESCRIPTION, P_CCY, 'N', '0',
            P_CREATED_BY, SYSDATE, P_CREATED_BY, SYSDATE, P_CLIENT_TYPE, P_IMPORTID
        );
        P_RESULT := '0';
        PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER 1:');
    EXCEPTION WHEN OTHERS THEN
      PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER : Exception');
        P_RESULT := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


    PROCEDURE PROC_GET_INFO_BY_ID
    (
       P_ID IN NUMBER,
       IN_USERID IN VARCHAR2,
       P_CURSOR OUT PKG_COMMON.TCURSOR,
       P_DETAIL_CURSOR OUT  PKG_COMMON.TCURSOR
    )
    IS
        V_AFLEVEL_IMPORT NUMBER;
	    V_COUNT_RULES NUMBER;
    BEGIN
	    
        -- KIỂM TRA QUYỀN
        V_COUNT_RULES := PKG_TD_RULES.FUNC_CHECK(IN_USERID, '', '','TD_REGISTER_MASTER', TO_CHAR(P_ID), '');
	    
        OPEN P_CURSOR FOR
        SELECT A.ID, NUM01 AS AFLEVEL   ,  A.CIFNO, A.AFACCTNO,   A.TLTXCD,TLTX.VN_TXDESC  TLTXCD_NAME,  A.QTTY, A.AMOUNT, A.SYMBOL ,
            A.TXDATE, A.BUSDATE, A.CREATED_DATE, A.CREATED_BY, A.TD_STATUS, AL1.VN_CDCONTENT TD_STATUS_NAME,
            A.TD_TXDESC, A.BO_STATUS, AL2.VN_CDCONTENT BO_STATUS_NAME, A.BO_CREATED_DATE, A.BO_CREATED_BY,
            A.BO_APPROVED_DATE, A.BO_APPROVED_BY, A.BO_CANCEL_DATE,
            A.BO_CANCEL_BY, A.MODIFIED_BY, A.MODIFIED_DATE, A.BO_TXDESC,
            TL1.EMAIL  CREATED_BY_NAME, TL2.EMAIL  MODIFIED_BY_NAME
        FROM TD_REGISTER_MASTER A
        LEFT JOIN TLTX ON A.TLTXCD =  TLTX.TLTXCD
        LEFT JOIN V_TLPROFILE TL1 ON A.CREATED_BY = TL1.TLID
        LEFT JOIN V_TLPROFILE TL2 ON A.MODIFIED_BY = TL2.TLID
        LEFT JOIN ( SELECT * FROM ALLCODE WHERE  CDTYPE = 'TD_REGISTER_MASTER' AND CDNAME = 'TD_STATUS' )  AL1 ON AL1.CDVAL = A.TD_STATUS
        LEFT JOIN ( SELECT * FROM ALLCODE WHERE  CDTYPE = 'TD_REGISTER_MASTER' AND CDNAME = 'BO_STATUS' )  AL2 ON AL2.CDVAL = A.BO_STATUS
        WHERE   A.DELETED = 0 --AND A.TD_STATUS = 'N'
        AND a.TLTXCD = '8001' AND A.ID = P_ID AND V_COUNT_RULES > 0;

        SELECT NUM01 INTO V_AFLEVEL_IMPORT FROM TD_REGISTER_MASTER A WHERE A.ID = P_ID;
        IF V_AFLEVEL_IMPORT = 1 THEN
            OPEN P_DETAIL_CURSOR FOR
            SELECT a.broker_code BrokerCode, a.trans_type TransType, a.fund_code FundCode, a.secid, a.trand_date TradeDate,
                a.settle_date SettleDate, a.quantity, a.price, a.gross_amount GrossAmount,
                a.commission_fee CommissionFee, a.tax_other_fee Tax, a.net_amount NetAmount, a .ticker_code TickerCode,
                a.isin_code ISINCode, a.description, a.ccy, a.status, a.deleted,
                a.created_by, a.created_date, a.modified_by, a.modified_date,
                a.client_type ClientType, a.importid, a.id, a.ordernumber,
                TO_CHAR(a. settle_date, 'dd/MM/yyyy') StrSettleDate,TO_CHAR(a.trand_date, 'dd/MM/yyyy') StrTradeDate
            FROM TD_command_customer A WHERE A.IMPORTID = P_ID AND V_COUNT_RULES > 0;
        ELSE
            OPEN P_DETAIL_CURSOR FOR
            SELECT a.broker_code Broker, a.trans_type Type, a.fund_code FundCode, a.secid, a.trand_date TradeDate,
                a.settle_date OriginalSettleDate, a.quantity, a.price, a.gross_amount GrossAmount,
               a.commission_fee CommissionFee, a.tax_other_fee Tax, a.net_amount NetAmount, a.ticker_code TickerCode,
               a.isin_code ISINCode, a.description, a.ccy, a.status, a.deleted,
               a.created_by, a.created_date, a.modified_by, a.modified_date,
               a.client_type ClientType, a.importid, a.id,  a.ordernumber,
                TO_CHAR(a. settle_date, 'dd/MM/yyyy') StrOriginalSettleDate,TO_CHAR(a.trand_date, 'dd/MM/yyyy') StrTradeDate
            FROM TD_command_customer A WHERE A.IMPORTID = P_ID AND V_COUNT_RULES > 0;
        END IF;


        EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER : Exception');
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


END;
/
