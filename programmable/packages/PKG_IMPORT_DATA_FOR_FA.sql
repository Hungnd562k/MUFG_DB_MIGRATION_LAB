CREATE OR REPLACE PACKAGE pkg_import_data_for_fa
  IS
    TYPE TCURSOR IS REF CURSOR ;
    PROCEDURE proc_fund_cert_insert
    (
        P_FUND_CODE IN VARCHAR,
        P_TRADINGID IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_EXECNAME IN VARCHAR2,
        P_CUSTODYCD IN VARCHAR2,
        P_FULLNAME IN VARCHAR2,
        P_BANKACCNAME IN VARCHAR2,
        P_CITYBANK IN VARCHAR2,
        P_BANKACC IN VARCHAR2,
        P_DBCODE IN VARCHAR2,
        P_NAV IN VARCHAR2,
        P_MATCHQTTY IN VARCHAR2,
        P_MATCHAMT IN VARCHAR2,
        P_TAXAMT IN VARCHAR2,
        P_FEEAMC IN VARCHAR2,
        P_FEEDXX IN VARCHAR2,
        P_FEEFUND IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_FUND_ORGANIZE_MAP_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_TRADING_DATE IN DATE,
        P_TRADING_ACCOUNT IN VARCHAR2,
        P_BANK_ID IN RAW,
        P_BANK_CODE IN VARCHAR2,
        P_TRADE_TYPE_CDVAL IN VARCHAR2,
        P_CODE_PROVIDER IN VARCHAR2,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_DEPOSIT_CONTRACT
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_CONTRACT_DATE IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_DEPOSITORY_BANK IN VARCHAR2,
        P_PRINCIPAL IN VARCHAR2,
        P_MATURITY_DATE IN VARCHAR2,
        P_INTEREST_RATE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_DAY_BASIC IN VARCHAR2,
        P_INTEREST_PERIOD IN VARCHAR2,
        P_INTEREST_ACCRUAL_METHOD IN VARCHAR2,
        P_INTEREST_FREQUENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_BANK_ID IN RAW,
        P_FUND_BANK_ACCOUNT_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_DAY_BASIC_CDVAL IN VARCHAR2,
        P_INTEREST_PERIOD_CDVAL IN VARCHAR2,
        P_ACCRUAL_OF_INTEREST_CDVAL IN VARCHAR2,
        P_INTEREST_FREQUENCY_CDVAL IN VARCHAR2,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_FUND_CERT_DEPOSIT
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRANSTYPE IN VARCHAR2,
        P_INTEREST_ACTUAL_METHOD IN VARCHAR,
        P_QUANTITY IN VARCHAR2,
        P_CONTRACT_VALUE IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TRADEDATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_OWNER_TRANSFER_FEE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_CONTRACT_TYPE_CDVAL IN VARCHAR2,
        P_FUND_ORGANIZE_MAP_ID IN RAW,
        P_SECURITY_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_ACCRUAL_OF_INTEREST_CDVAL IN VARCHAR2,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_FUND_STOCK_INVEST
    (
        P_BROKER_CODE IN VARCHAR2,
        P_TRANS_TYPE IN VARCHAR2,
        P_FUND IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_GROSS_AMOUNT IN VARCHAR2,
        P_BROKER_FEE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_NET_AMOUNT IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TRANSACTION_PROCESS_FEE IN VARCHAR2,
        P_TRADE_TYPE IN VARCHAR2,
        P_ETF_DATE IN VARCHAR2,
        P_AP IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURITY_ID IN RAW,
        P_FUND_ORGPRO_BROKE_ID IN RAW,
        P_TRADE_TYPE_CDVAL IN VARCHAR2,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_FUND_OTC
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_TRANS_TYPE IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_SETTLEMENT_AMOUNT IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_TRANSFER_FEE IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_ACCRUAL_OF_INTEREST IN VARCHAR2,
        P_RECORD_TYPE IN VARCHAR2,
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_SECURTITY_ID_NEW IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN NUMBER,
        P_EXCHANGE_RATE IN NUMBER,
        P_BANK_ID IN RAW,
        P_CONTRACT_VALUE IN NUMBER,
        P_OWNER_TRANSFER_FEE IN NUMBER,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_FUND_DERIVATIVES
    (
        P_FUND IN varchar2,
        P_TRADE_DATE IN varchar2,
        P_SECCODE IN VARCHAR2,
        P_BROKER IN VARCHAR2,
        P_POSITION IN VARCHAR2,
        P_TYPE IN VARCHAR2,
        P_QUANTITY IN NUMBER,
        P_BROKER_FEE IN NUMBER,
        P_VSD_FEE IN NUMBER,
        P_HNX_FEE IN NUMBER,
        P_TAX IN NUMBER,
        P_OPEN_POSITION_PRICE IN NUMBER,
        P_ENDING_PRICE IN NUMBER,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_LOAN_CONTRACT
    (
        P_FUND IN varchar2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_PRINCIPAL IN VARCHAR2,
        P_PLACEMENT_DATE IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_MATURITY_DATE IN VARCHAR2,
        P_INTEREST_RATE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_ORGANIZE_PROVIDER_ID IN RAW,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_INSERT_FCI
    (
        P_FUND IN VARCHAR2,
        P_SYMBOL IN VARCHAR2,
        P_TRANS_TYPE IN NVARCHAR2,
        P_COUNTER_PARTY IN NVARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_ALLOCATED_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_TRADE_AMOUNT IN VARCHAR2,
        P_FEE_AMOUNT IN VARCHAR2,
        P_DESCRIPTION IN NVARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_ORGANIZE_PROVIDER_NAME IN VARCHAR2,
        P_SECURITY_ID IN RAW,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT NVARCHAR2
    );

    PROCEDURE PROC_INSERT_OLT
    (
        P_FUND IN VARCHAR2,
        P_TRANS_TYPE IN NVARCHAR2,
        P_BROKER_CODE IN NVARCHAR2,
        P_SYMBOL IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_GROSS_AMOUNT IN VARCHAR2,
        P_FEE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_ORGPROVIDER_BROKE_ID IN RAW,
        P_DEFAULT_MONEY_FUND_ACCOUNT_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_CUSTODY_ACCOUNT IN VARCHAR2,
        P_STOCK_COMPANY IN RAW,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT NVARCHAR2
    );

    PROCEDURE  PROC_GET_LIST_FUNDCERT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUNDCERT_DEPOSIT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_DEPOSIT_CONTRACT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_STOCK_INVEST (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_OTC (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_PS (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_LC (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_FCI (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_FUND_OLT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE  PROC_GET_LIST_BATCH_TRANS (
        P_CIFNO IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_TXNUM IN VARCHAR2,
        P_PAGENUMBER IN DECIMAL,
        P_ORDER_BY IN VARCHAR2,
        P_PAGESIZE IN DECIMAL,
        P_CURSOR OUT PKG_COMMON.TCURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_import_data_for_fa
IS

    PROCEDURE proc_fund_cert_insert (
        P_FUND_CODE IN VARCHAR,
        P_TRADINGID IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_EXECNAME IN VARCHAR2,
        P_CUSTODYCD IN VARCHAR2,
        P_FULLNAME IN VARCHAR2,
        P_BANKACCNAME IN VARCHAR2,
        P_CITYBANK IN VARCHAR2,
        P_BANKACC IN VARCHAR2,
        P_DBCODE IN VARCHAR2,
        P_NAV IN VARCHAR2,
        P_MATCHQTTY IN VARCHAR2,
        P_MATCHAMT IN VARCHAR2,
        P_TAXAMT IN VARCHAR2,
        P_FEEAMC IN VARCHAR2,
        P_FEEDXX IN VARCHAR2,
        P_FEEFUND IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_FUND_ORGANIZE_MAP_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_TRADING_DATE IN DATE,
        P_TRADING_ACCOUNT IN VARCHAR2,
        P_BANK_ID IN RAW,
        P_BANK_CODE IN VARCHAR2,
        P_TRADE_TYPE_CDVAL IN VARCHAR2,
        P_CODE_PROVIDER IN VARCHAR2,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_cert_trans_seq.NEXTVAL INTO v_auto_id FROM dual;

        -- start insert table
        INSERT INTO fund_cert_trans(id, fund_code, trading_id, txdate, execname, custodycd, fullname,
            bankaccname, citybank, bankacc, dbcode, nav, matchqtty, matchamt, taxamt,
            feeamc, feedxx, feefund, created_by, created_date, batchId,
            FUND_ID,SECURTITY_ID,FUND_ORGPROVIDER_ID,FUND_ORGANIZE_MAP_ID,TRANS_TYPE_CDVAL,TRADING_DATE,TRADING_ACCOUNT,BANK_ID,BANK_CODE,TRADE_TYPE_CDVAL,CODE_PROVIDER)
        VALUES(
            v_auto_id, P_FUND_CODE, P_TRADINGID, TO_DATE(P_TXDATE, 'yyyy-MM-dd'), P_EXECNAME, P_CUSTODYCD, P_FULLNAME,
            P_BANKACCNAME, P_CITYBANK, P_BANKACC, P_DBCODE, P_NAV, P_MATCHQTTY, P_MATCHAMT, P_TAXAMT,
            P_FEEAMC, P_FEEDXX, P_FEEFUND, P_CREATED_BY, SYSDATE, P_BATCHID,
            P_FUND_ID,P_SECURTITY_ID,P_FUND_ORGPROVIDER_ID,P_FUND_ORGANIZE_MAP_ID,P_TRANS_TYPE_CDVAL,P_TRADING_DATE,P_TRADING_ACCOUNT,P_BANK_ID,P_BANK_CODE,P_TRADE_TYPE_CDVAL,P_CODE_PROVIDER);

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END;

    PROCEDURE PROC_INSERT_DEPOSIT_CONTRACT
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_CONTRACT_DATE IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_DEPOSITORY_BANK IN VARCHAR2,
        P_PRINCIPAL IN VARCHAR2,
        P_MATURITY_DATE IN VARCHAR2,
        P_INTEREST_RATE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_DAY_BASIC IN VARCHAR2,
        P_INTEREST_PERIOD IN VARCHAR2,
        P_INTEREST_ACCRUAL_METHOD IN VARCHAR2,
        P_INTEREST_FREQUENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_BANK_ID IN RAW,
        P_FUND_BANK_ACCOUNT_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_DAY_BASIC_CDVAL IN VARCHAR2,
        P_INTEREST_PERIOD_CDVAL IN VARCHAR2,
        P_ACCRUAL_OF_INTEREST_CDVAL IN VARCHAR2,
        P_INTEREST_FREQUENCY_CDVAL IN VARCHAR2,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_deposit_contract_seq.NEXTVAL INTO v_auto_id FROM dual;

        -- start insert table
        INSERT INTO fund_deposit_contract(
            id,
            FUND, --  VARCHAR2(50)
            CONTRACT_NUMBER, --  VARCHAR2(100)
            CONTRACT_DATE, --  DATE
            VALUE_DATE, -- DATE
            DEPOSITORY_BANK, -- VARCHAR2(100)
            PRINCIPAL, -- NUMBER
            MATURITY_DATE, -- DATE
            INTEREST_RATE, -- NUMBER
            CURRENCY, -- VARCHAR2(50)
            DAY_BASIC, -- NUMBER
            INTEREST_PERIOD, -- VARCHAR2(50)
            INTEREST_ACCRUAL_METHOD, -- VARCHAR2(50)
            INTEREST_FREQUENCY, -- VARCHAR2(50)
            CONTRACT_EXCHANGE_RATE, -- VARCHAR2(50)
            DESCRIPTION, -- VARCHAR2(200)
            CREATED_BY,
            CREATED_DATE,
            batchId,
            --
            fa_fund_id,
            fa_bank_id,
            fa_fund_bank_account_id,
            fa_currency_id,
            fa_day_basic_cdval,
            fa_interest_period_cdval,
            fa_accrual_of_interest_cdval,
            fa_interest_frequency_cdval
        )
        VALUES(
            v_auto_id,
            P_FUND,
            P_CONTRACT_NUMBER,
            TO_DATE(P_CONTRACT_DATE,'yyyy-MM-dd'),
            TO_DATE(P_VALUE_DATE,'yyyy-MM-dd'),
            P_DEPOSITORY_BANK,
            TO_NUMBER(P_PRINCIPAL),
            TO_DATE(P_MATURITY_DATE,'yyyy-MM-dd'),
            TO_NUMBER(P_INTEREST_RATE),
            P_CURRENCY,
            P_DAY_BASIC,
            P_INTEREST_PERIOD,
            P_INTEREST_ACCRUAL_METHOD,
            p_INTEREST_FREQUENCY,
            P_CONTRACT_EXCHANGE_RATE,
            P_DESCRIPTION,
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            --
            P_FUND_ID, -- IN RAW,
            P_BANK_ID, -- IN RAW,
            P_FUND_BANK_ACCOUNT_ID, -- IN RAW,
            P_CURRENCY_ID, -- IN RAW,
            P_DAY_BASIC_CDVAL, -- IN VARCHAR2,
            P_INTEREST_PERIOD_CDVAL, -- IN VARCHAR2,
            P_ACCRUAL_OF_INTEREST_CDVAL, -- IN VARCHAR2,
            P_INTEREST_FREQUENCY_CDVAL -- IN VARCHAR2
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_DEPOSIT_CONTRACT;

    PROCEDURE PROC_INSERT_FUND_CERT_DEPOSIT
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRANSTYPE IN VARCHAR2,
        P_INTEREST_ACTUAL_METHOD IN VARCHAR,
        P_QUANTITY IN VARCHAR2,
        P_CONTRACT_VALUE IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TRADEDATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_OWNER_TRANSFER_FEE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_CONTRACT_TYPE_CDVAL IN VARCHAR2,
        P_FUND_ORGANIZE_MAP_ID IN RAW,
        P_SECURITY_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_ACCRUAL_OF_INTEREST_CDVAL IN VARCHAR2,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_cert_deposit_seq.NEXTVAL INTO v_auto_id FROM dual;

        -- start insert table
        INSERT INTO fund_cert_deposit(
            id,
            fund, -- VARCHAR2(100),
            contract_number, -- VARCHAR2(100),
            value_date, -- DATE,
            seccode, -- VARCHAR2(100),
            transtype, -- VARCHAR2(50),
            interest_actual_method, -- VARCHAR2(50),
            quantity, -- NUMBER,
            contract_value, -- NUMBER,
            clean_amount, -- NUMBER,
            coupon, -- NUMBER,
            tradedate, -- DATE,
            settlement_date, -- DATE,
            owner_transfer_fee, -- NUMBER,
            currency, -- VARCHAR2(50),
            contract_exchange_rate, -- NUMBER,
            tax, -- NUMBER,
            counter_party, -- VARCHAR2(100),
            description, -- VARCHAR2(256)
            created_by,
            created_date,
            batchId,
            --
            fa_fund_id,
            fa_contract_type_cdval,
            fa_fund_organize_map_id,
            fa_security_id,
            fa_currency_id,
            fa_accrual_of_interest_cdval
        )
        VALUES(
            v_auto_id,
            P_FUND,
            P_CONTRACT_NUMBER,
            TO_DATE(P_VALUE_DATE,'yyyy-MM-dd'),
            P_SECCODE,
            P_TRANSTYPE,
            P_INTEREST_ACTUAL_METHOD,
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_CONTRACT_VALUE),
            TO_NUMBER(P_CLEAN_AMOUNT),
            TO_NUMBER(P_COUPON),
            TO_DATE(P_TRADEDATE,'yyyy-MM-dd'),
            TO_DATE(P_SETTLEMENT_DATE,'yyyy-MM-dd'),
            TO_NUMBER(P_OWNER_TRANSFER_FEE),
            P_CURRENCY,
            TO_NUMBER(P_CONTRACT_EXCHANGE_RATE),
            TO_NUMBER(P_TAX),
            P_COUNTER_PARTY,
            P_DESCRIPTION,
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            --
            P_FUND_ID, -- IN RAW,
            P_CONTRACT_TYPE_CDVAL, -- IN VARCHAR2,
            P_FUND_ORGANIZE_MAP_ID, -- IN RAW,
            P_SECURITY_ID, -- IN RAW,
            P_CURRENCY_ID, -- IN RAW,
            P_ACCRUAL_OF_INTEREST_CDVAL -- IN VARCHAR2,
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_FUND_CERT_DEPOSIT;

    PROCEDURE PROC_INSERT_FUND_STOCK_INVEST
    (
        P_BROKER_CODE IN VARCHAR2,
        P_TRANS_TYPE IN VARCHAR2,
        P_FUND IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_GROSS_AMOUNT IN VARCHAR2,
        P_BROKER_FEE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_NET_AMOUNT IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TRANSACTION_PROCESS_FEE IN VARCHAR2,
        P_TRADE_TYPE IN VARCHAR2,
        P_ETF_DATE IN VARCHAR2,
        P_AP IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURITY_ID IN RAW,
        P_FUND_ORGPRO_BROKE_ID IN RAW,
        P_TRADE_TYPE_CDVAL IN VARCHAR2,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_stock_invest_seq.NEXTVAL INTO v_auto_id FROM dual;
        pkg_log.logmsg('P_TRADE_DATE: ' || P_TRADE_DATE || ' P_SETTLEMENT_DATE: ' || P_SETTLEMENT_DATE || ' P_ETF_DATE: ' || P_ETF_DATE);

        -- start insert table
        INSERT INTO fund_stock_invest(
            id,
            BROKER_CODE, -- VARCHAR2(50),
            TRANS_TYPE, -- VARCHAR2(50),
            FUND, -- VARCHAR2(50),
            SECCODE, -- VARCHAR2(50),
            TRADE_DATE, -- DATE,
            SETTLEMENT_DATE, -- DATE,
            QUANTITY, -- NUMBER,
            PRICE, -- NUMBER,
            GROSS_AMOUNT, -- NUMBER,
            BROKER_FEE, -- NUMBER,
            TAX, -- NUMBER,
            NET_AMOUNT, -- NUMBER,
            CLEAN_AMOUNT, -- NUMBER,
            COUPON, -- NUMBER,
            TRANSACTION_PROCESS_FEE, -- NUMBER,
            TRADE_TYPE, -- VARCHAR2(50),
            ETF_DATE, -- DATE,
            AP, -- VARCHAR2(50),
            --
            FUND_ID,
            SECURITY_ID,
            FUND_ORGPRO_BROKE_ID,
            TRADE_TYPE_CDVAL,
            TRANS_TYPE_CDVAL,
            created_by,
            created_date,
            batchId
        )
        VALUES(
            v_auto_id,
            P_BROKER_CODE,
            P_TRANS_TYPE,
            P_FUND,
            P_SECCODE,
            TO_DATE(P_TRADE_DATE,'yyyy-MM-dd'),
            TO_DATE(P_SETTLEMENT_DATE,'yyyy-MM-dd'),
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_PRICE),
            TO_NUMBER(P_GROSS_AMOUNT),
            TO_NUMBER(P_BROKER_FEE),
            TO_NUMBER(P_TAX),
            TO_NUMBER(P_NET_AMOUNT),
            TO_NUMBER(P_CLEAN_AMOUNT),
            TO_NUMBER(P_COUPON),
            TO_NUMBER(P_TRANSACTION_PROCESS_FEE),
            P_TRADE_TYPE,
            TO_DATE(P_ETF_DATE,'yyyy-MM-dd'),
            P_AP,
            --
            P_FUND_ID,
            P_SECURITY_ID,
            P_FUND_ORGPRO_BROKE_ID,
            P_TRADE_TYPE_CDVAL,
            P_TRANS_TYPE_CDVAL,
            --
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_FUND_STOCK_INVEST;

    PROCEDURE PROC_INSERT_FUND_OTC
    (
        P_FUND IN VARCHAR2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_TRANS_TYPE IN VARCHAR2,
        P_SECCODE IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_SETTLEMENT_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_SETTLEMENT_AMOUNT IN VARCHAR2,
        P_CLEAN_AMOUNT IN VARCHAR2,
        P_COUPON IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_TRANSFER_FEE IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_ACCRUAL_OF_INTEREST IN VARCHAR2,
        P_RECORD_TYPE IN VARCHAR2,
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_SECURTITY_ID_NEW IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN NUMBER,
        P_EXCHANGE_RATE IN NUMBER,
        P_BANK_ID IN RAW,
        P_CONTRACT_VALUE IN NUMBER,
        P_OWNER_TRANSFER_FEE IN NUMBER,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT DECIMAL,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
        --
        v_price NUMBER DEFAULT 0;
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        v_price := ROUND(P_SETTLEMENT_AMOUNT / P_QUANTITY, 3);

        SELECT fund_otc_seq.NEXTVAL INTO v_auto_id FROM dual;

        -- start insert table
        INSERT INTO fund_otc(
            id, -- NUMBER,
            FUND, -- VARCHAR2(50),
            CONTRACT_NUMBER, -- VARCHAR2(50),
            TRANS_TYPE, -- VARCHAR2(50),
            SECCODE, -- VARCHAR2(50),
            TRADE_DATE, -- DATE,
            SETTLEMENT_DATE, -- DATE,
            QUANTITY, -- NUMBER,
            SETTLEMENT_AMOUNT, -- NUMBER,
            CLEAN_AMOUNT, -- NUMBER,
            COUPON, -- NUMBER,
            TAX, -- NUMBER,
            TRANSFER_FEE, -- NUMBER,
            COUNTER_PARTY, -- VARCHAR2(100),
            CREATED_BY, -- VARCHAR2(100),
            created_date, -- DATE,
            batchId,
            --
            ACCRUAL_OF_INTEREST,
            RECORD_TYPE,
            FUND_ID,
            SECURTITY_ID,
            SECURTITY_ID_NEW,
            FUND_ORGPROVIDER_ID,
            TRANS_TYPE_CDVAL,
            CONTRACT_EXCHANGE_RATE,
            EXCHANGE_RATE,
            BANK_ID,
            CONTRACT_VALUE,
            OWNER_TRANSFER_FEE,
            --
            price
        )
        VALUES(
            v_auto_id,
            P_FUND,
            P_CONTRACT_NUMBER,
            P_TRANS_TYPE,
            P_SECCODE,
            TO_DATE(P_TRADE_DATE,'yyyy-MM-dd'),
            TO_DATE(P_SETTLEMENT_DATE,'yyyy-MM-dd'),
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_SETTLEMENT_AMOUNT),
            TO_NUMBER(P_CLEAN_AMOUNT),
            TO_NUMBER(P_COUPON),
            TO_NUMBER(P_TAX),
            TO_NUMBER(P_TRANSFER_FEE),
            P_COUNTER_PARTY,
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            --
            P_ACCRUAL_OF_INTEREST,
            P_RECORD_TYPE,
            P_FUND_ID,
            P_SECURTITY_ID,
            P_SECURTITY_ID_NEW,
            P_FUND_ORGPROVIDER_ID,
            P_TRANS_TYPE_CDVAL,
            P_CONTRACT_EXCHANGE_RATE,
            P_EXCHANGE_RATE,
            P_BANK_ID,
            P_CONTRACT_VALUE,
            P_OWNER_TRANSFER_FEE,
            --
            v_price
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_FUND_OTC;

    PROCEDURE PROC_INSERT_FUND_DERIVATIVES
    (
        P_FUND IN varchar2,
        P_TRADE_DATE IN varchar2,
        P_SECCODE IN VARCHAR2,
        P_BROKER IN VARCHAR2,
        P_POSITION IN VARCHAR2,
        P_TYPE IN VARCHAR2,
        P_QUANTITY IN NUMBER,
        P_BROKER_FEE IN NUMBER,
        P_VSD_FEE IN NUMBER,
        P_HNX_FEE IN NUMBER,
        P_TAX IN NUMBER,
        P_OPEN_POSITION_PRICE IN NUMBER,
        P_ENDING_PRICE IN NUMBER,
        P_DESCRIPTION IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_ps_seq.NEXTVAL INTO V_AUTO_ID FROM DUAL;
        -- start insert table
        INSERT INTO fund_derivatives(
            ID, -- NUMBER,
            FUND, -- VARCHAR2(100),
            TRADE_DATE, -- DATE,
            SECCODE, -- VARCHAR2(100),
            BROKER, -- VARCHAR2(100),
            POSITION, -- VARCHAR2(100),
            "TYPE", -- VARCHAR2(50),
            QUANTITY, -- NUMBER,
            BROKER_FEE, -- NUMBER,
            VSD_FEE, -- NUMBER,
            HNX_FEE, -- NUMBER,
            TAX, -- NUMBER,
            OPEN_POSITION_PRICE, -- NUMBER,
            ENDING_PRICE, -- NUMBER,
            DESCRIPTION, -- VARCHAR2,
            CREATED_BY, -- VARCHAR2(50),
            CREATED_DATE, -- DATE
            batchId,
            fa_fund_id
        )
        VALUES(
            v_auto_id,
            P_FUND,
            TO_DATE(P_TRADE_DATE,'yyyy-MM-dd'),
            P_SECCODE,
            P_BROKER,
            P_POSITION,
            P_TYPE,
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_BROKER_FEE),
            TO_NUMBER(P_VSD_FEE),
            TO_NUMBER(P_HNX_FEE),
            TO_NUMBER(P_TAX),
            TO_NUMBER(P_OPEN_POSITION_PRICE),
            TO_NUMBER(P_ENDING_PRICE),
            P_DESCRIPTION,
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            P_FUND_ID
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_FUND_DERIVATIVES;

    PROCEDURE PROC_INSERT_LOAN_CONTRACT
    (
        P_FUND IN varchar2,
        P_CONTRACT_NUMBER IN VARCHAR2,
        P_COUNTER_PARTY IN VARCHAR2,
        P_PRINCIPAL IN VARCHAR2,
        P_PLACEMENT_DATE IN VARCHAR2,
        P_VALUE_DATE IN VARCHAR2,
        P_MATURITY_DATE IN VARCHAR2,
        P_INTEREST_RATE IN VARCHAR2,
        P_CURRENCY IN VARCHAR2,
        P_CONTRACT_EXCHANGE_RATE IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_CURRENCY_ID IN RAW,
        P_ORGANIZE_PROVIDER_ID IN RAW,
        --
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT VARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_loan_contracts_seq.NEXTVAL INTO V_AUTO_ID FROM DUAL;
        -- start insert table
        INSERT INTO fund_loan_contracts(
            ID, -- NUMBER,
            FUND, -- VARCHAR2(50),
            CONTRACT_NUMBER, -- VARCHAR2(50),
            COUNTER_PARTY, -- VARCHAR2(50),
            PRINCIPAL, -- NUMBER,
            PLACEMENT_DATE, -- DATE,
            MATURITY_DATE, -- DATE,
            INTEREST_RATE, -- NUMBER,
            CURRENCY, -- VARCHAR2(50),
            CONTRACT_EXCHANGE_RATE, -- NUMBER,
            CREATED_BY, -- VARCHAR2(50),
            created_date, -- DATE
            batchId,
            value_date,
            fa_fund_id,
            fa_currency_id,
            fa_organize_provider_id
        )
        VALUES(
            v_auto_id,
            P_FUND,
            P_CONTRACT_NUMBER,
            P_COUNTER_PARTY,
            TO_NUMBER(P_PRINCIPAL),
            TO_DATE(P_PLACEMENT_DATE,'yyyy-MM-dd'),
            TO_DATE(P_MATURITY_DATE,'yyyy-MM-dd'),
            TO_NUMBER(P_INTEREST_RATE),
            P_CURRENCY,
            TO_NUMBER(P_CONTRACT_EXCHANGE_RATE),
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            TO_DATE(P_VALUE_DATE,'yyyy-MM-dd'),
            --
            P_FUND_ID, -- IN RAW,
            P_CURRENCY_ID, -- IN RAW,
            P_ORGANIZE_PROVIDER_ID -- IN RAW,
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_INSERT_LOAN_CONTRACT;

    PROCEDURE PROC_INSERT_FCI
    (
        P_FUND IN VARCHAR2,
        P_SYMBOL IN VARCHAR2,
        P_TRANS_TYPE IN NVARCHAR2,
        P_COUNTER_PARTY IN NVARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_ALLOCATED_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_TRADE_AMOUNT IN VARCHAR2,
        P_FEE_AMOUNT IN VARCHAR2,
        P_DESCRIPTION IN NVARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_ORGANIZE_PROVIDER_NAME IN VARCHAR2,
        P_SECURITY_ID IN RAW,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT NVARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        pkg_log.logmsg('PROC_INSERT_FCI P_TRADE_DATE: ' || P_TRADE_DATE ||
                        ', P_ALLOCATED_DATE: ' || P_ALLOCATED_DATE);
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_cert_invest_seq.NEXTVAL INTO V_AUTO_ID FROM DUAL;

        INSERT INTO FUND_CERT_INVEST (
            ID, -- NUMBER,
            FUND, -- VARCHAR2(50),
            SYMBOL, -- VARCHAR2(20),
            TRANS_TYPE, -- NVARCHAR2(100),
            COUNTER_PARTY, -- NVARCHAR2(100),
            TRADE_DATE, -- DATE,
            ALLOCATED_DATE, -- DATE,
            QUANTITY, -- NUMBER,
            PRICE, -- NUMBER,
            TRADE_AMOUNT, -- NUMBER,
            FEE_AMOUNT, -- NUMBER,
            DESCRIPTION, -- NVARCHAR2(200),
            CREATED_BY, -- DATE,
            CREATED_DATE, -- DATE,
            BATCHID, -- NUMBER,
            FUND_ID, -- IN RAW,
            ORGANIZE_PROVIDER_NAME, -- IN VARCHAR2,
            SECURITY_ID -- IN RAW,
        )
        VALUES (
            v_auto_id,
            P_FUND,
            P_SYMBOL,
            P_TRANS_TYPE,
            P_COUNTER_PARTY,
            TO_DATE(P_TRADE_DATE, 'MM/DD/YYYY HH24:MI:SS'),
            TO_DATE(P_ALLOCATED_DATE, 'MM/DD/YYYY HH24:MI:SS'),
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_PRICE),
            TO_NUMBER(P_TRADE_AMOUNT),
            TO_NUMBER(P_FEE_AMOUNT),
            P_DESCRIPTION,
            P_CREATED_BY,
            SYSDATE,
            TO_NUMBER(P_BATCHID),
            P_FUND_ID, -- IN RAW,
            P_ORGANIZE_PROVIDER_NAME, -- IN VARCHAR2,
            P_SECURITY_ID -- IN RAW,
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END;

    PROCEDURE PROC_INSERT_OLT
    (
        P_FUND IN VARCHAR2,
        P_TRANS_TYPE IN NVARCHAR2,
        P_BROKER_CODE IN NVARCHAR2,
        P_SYMBOL IN VARCHAR2,
        P_TRADE_DATE IN VARCHAR2,
        P_QUANTITY IN VARCHAR2,
        P_PRICE IN VARCHAR2,
        P_GROSS_AMOUNT IN VARCHAR2,
        P_FEE IN VARCHAR2,
        P_TAX IN VARCHAR2,
        P_DESCRIPTION IN VARCHAR2,
        --
        P_FUND_ID IN RAW,
        P_SECURTITY_ID IN RAW,
        P_FUND_ORGPROVIDER_ID IN RAW,
        P_ORGPROVIDER_BROKE_ID IN RAW,
        P_DEFAULT_MONEY_FUND_ACCOUNT_ID IN RAW,
        P_TRANS_TYPE_CDVAL IN VARCHAR2,
        P_CUSTODY_ACCOUNT IN VARCHAR2,
        P_STOCK_COMPANY IN RAW,
        --
        P_BATCHID IN VARCHAR2,
        P_CREATED_BY IN VARCHAR2,
        O_ERROR_CODE OUT NUMBER,
        O_ERROR_MESSAGE OUT NVARCHAR2
    )
    IS
        v_auto_id NUMBER;
        v_count NUMBER DEFAULT 0;
        v_error VARCHAR2(512);
    BEGIN
        pkg_log.logmsg('P_TRADE_DATE: ' || P_TRADE_DATE);
        -- begin validate
        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a
        WHERE a.id = TO_NUMBER(P_BATCHID);

        IF v_count = 0 THEN
            o_error_code := -1;
            RETURN;
        END IF;
        -- end validate

        SELECT fund_odd_lot_trading_seq.NEXTVAL INTO V_AUTO_ID FROM DUAL;

        INSERT INTO fund_odd_lot_trading(
            ID, -- NUMBER,
            FUND, -- VARCHAR2(50),
            BROKER_CODE, -- VARCHAR2(20),
            TRANS_TYPE, -- NVARCHAR2(100),
            SYMBOL, -- VARCHAR2(20),
            TRADE_DATE, -- DATE,
            QUANTITY, -- NUMBER,
            PRICE, -- NUMBER,
            GROSS_AMOUNT, -- NUMBER,
            FEE, -- NUMBER,
            TAX, -- NUMBER,
            DESCRIPTION, -- NVARCHAR2(200),
            CREATED_BY, -- DATE,
            CREATED_DATE, -- DATE,
            BATCHID, -- NUMBER
            --
            FUND_ID, -- IN RAW,
            SECURTITY_ID, -- IN RAW,
            FUND_ORGPROVIDER_ID, -- IN RAW,
            ORGPROVIDER_BROKE_ID, -- IN RAW,
            DEFAULT_MONEY_FUND_ACCOUNT_ID, -- IN RAW,
            TRANS_TYPE_CDVAL, -- IN VARCHAR2,
            CUSTODY_ACCOUNT, -- IN VARCHAR2,
            STOCK_COMPANY -- IN RAW,
        )
        VALUES(
            v_auto_id,
            P_FUND,
            P_BROKER_CODE,
            P_TRANS_TYPE,
            P_SYMBOL,
            TO_DATE(P_TRADE_DATE, 'YYYY-MM-DD"T"HH24:MI:SS'),
            TO_NUMBER(P_QUANTITY),
            TO_NUMBER(P_PRICE),
            TO_NUMBER(P_GROSS_AMOUNT),
            TO_NUMBER(P_FEE),
            TO_NUMBER(P_TAX),
            P_DESCRIPTION,
            P_CREATED_BY,
            SYSDATE,
            P_BATCHID,
            --
            P_FUND_ID,
            P_SECURTITY_ID,
            P_FUND_ORGPROVIDER_ID,
            P_ORGPROVIDER_BROKE_ID,
            P_DEFAULT_MONEY_FUND_ACCOUNT_ID,
            P_TRANS_TYPE_CDVAL,
            P_CUSTODY_ACCOUNT,
            P_STOCK_COMPANY
        );

        O_ERROR_CODE := 0;
        O_ERROR_MESSAGE := '';
    EXCEPTION WHEN OTHERS THEN
        O_ERROR_CODE := -1;
        O_ERROR_MESSAGE := '';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END;

    PROCEDURE  PROC_GET_LIST_FUNDCERT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND_CODE,TRADING_ID,TXDATE,EXECNAME,CUSTODYCD,FULLNAME,BANKACCNAME,
                CITYBANK,BANKACC,DBCODE,NAV,MATCHQTTY,MATCHAMT,AMT,TAXAMT,FEEAMC,FEEDXX,
                FEEFUND,SYMBOL,NOTE,DELETED,STATUS,SYNCED,CREATED_BY,CREATED_DATE,
                MODIFIED_BY,MODIFIED_DATE,APPROVED_BY,APPROVED_DATE,IS_VALID,ERROR,BATCHID
            FROM fund_cert_trans a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND_CODE,TRADING_ID,TXDATE,EXECNAME,CUSTODYCD,FULLNAME,BANKACCNAME,
                CITYBANK,BANKACC,DBCODE,NAV,MATCHQTTY,MATCHAMT,AMT,TAXAMT,FEEAMC,FEEDXX,
                FEEFUND,SYMBOL,NOTE,BATCHID,
                FUND_ID,SECURTITY_ID,FUND_ORGPROVIDER_ID,FUND_ORGANIZE_MAP_ID,TRANS_TYPE_CDVAL,TRADING_DATE,TRADING_ACCOUNT,BANK_ID,BANK_CODE,TRADE_TYPE_CDVAL,CODE_PROVIDER
            FROM fund_cert_trans a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;


    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUNDCERT_DEPOSIT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,CONTRACT_NUMBER,VALUE_DATE,SECCODE,TRANSTYPE,INTEREST_ACTUAL_METHOD,
                QUANTITY,CONTRACT_VALUE,CLEAN_AMOUNT,COUPON,TRADEDATE,SETTLEMENT_DATE,
                OWNER_TRANSFER_FEE,CURRENCY,CONTRACT_EXCHANGE_RATE,TAX,COUNTER_PARTY,DESCRIPTION, BATCHID
            FROM fund_cert_deposit a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,CONTRACT_NUMBER,VALUE_DATE,SECCODE,TRANSTYPE,INTEREST_ACTUAL_METHOD,
                QUANTITY,CONTRACT_VALUE,CLEAN_AMOUNT,COUPON,TRADEDATE,SETTLEMENT_DATE,
                OWNER_TRANSFER_FEE,CURRENCY,CONTRACT_EXCHANGE_RATE,TAX,COUNTER_PARTY,DESCRIPTION, BATCHID,
                FA_FUND_ID AS FUND_ID,FA_CONTRACT_TYPE_CDVAL AS CONTRACT_TYPE_CDVAL,FA_FUND_ORGANIZE_MAP_ID AS FUND_ORGANIZE_MAP_ID,FA_SECURITY_ID AS SECURITY_ID,FA_CURRENCY_ID AS CURRENCY_ID,FA_ACCRUAL_OF_INTEREST_CDVAL AS ACCRUAL_OF_INTEREST_CDVAL
            FROM fund_cert_deposit a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;


    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_DEPOSIT_CONTRACT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,CONTRACT_NUMBER,CONTRACT_DATE,VALUE_DATE,DEPOSITORY_BANK,PRINCIPAL,
                MATURITY_DATE,INTEREST_RATE,CURRENCY,DAY_BASIC,INTEREST_PERIOD,INTEREST_ACCRUAL_METHOD,
                INTEREST_FREQUENCY,CONTRACT_EXCHANGE_RATE,DESCRIPTION, BATCHID
            FROM fund_deposit_contract a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,CONTRACT_NUMBER,CONTRACT_DATE,VALUE_DATE,DEPOSITORY_BANK,PRINCIPAL,
                MATURITY_DATE,INTEREST_RATE,CURRENCY,DAY_BASIC,INTEREST_PERIOD,INTEREST_ACCRUAL_METHOD,
                INTEREST_FREQUENCY,CONTRACT_EXCHANGE_RATE,DESCRIPTION, BATCHID, FA_FUND_ID AS FUND_ID,
                FA_BANK_ID AS BANK_ID, FA_FUND_BANK_ACCOUNT_ID AS FUND_BANK_ACCOUNT_ID, FA_CURRENCY_ID AS CURRENCY_ID, FA_DAY_BASIC_CDVAL AS DAY_BASIC_CDVAL, FA_INTEREST_PERIOD_CDVAL AS INTEREST_PERIOD_CDVAL,
                FA_ACCRUAL_OF_INTEREST_CDVAL AS ACCRUAL_OF_INTEREST_CDVAL, FA_INTEREST_FREQUENCY_CDVAL AS INTEREST_FREQUENCY_CDVAL
            FROM fund_deposit_contract a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_STOCK_INVEST (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,BROKER_CODE,TRANS_TYPE,FUND,SECCODE,TRADE_DATE,SETTLEMENT_DATE,QUANTITY,PRICE,
                GROSS_AMOUNT,BROKER_FEE,TAX,NET_AMOUNT,CLEAN_AMOUNT,COUPON,TRANSACTION_PROCESS_FEE,
                TRADE_TYPE,ETF_DATE,AP, BATCHID
            FROM fund_stock_invest a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                BROKER_CODE,TRANS_TYPE,FUND,SECCODE,TRADE_DATE,SETTLEMENT_DATE,QUANTITY,PRICE,
                GROSS_AMOUNT,BROKER_FEE,TAX,NET_AMOUNT,CLEAN_AMOUNT,COUPON,TRANSACTION_PROCESS_FEE,
                TRADE_TYPE,ETF_DATE,AP, BATCHID,
                FUND_ID,SECURITY_ID,FUND_ORGPRO_BROKE_ID,TRADE_TYPE_CDVAL,TRANS_TYPE_CDVAL
            FROM fund_stock_invest a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_OTC (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        PKG_LOG.LOGMSG('@@@TEST@@@: ' || P_BATCHID);
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,CONTRACT_NUMBER,TRANS_TYPE,SECCODE,TRADE_DATE,SETTLEMENT_DATE,QUANTITY,
                SETTLEMENT_AMOUNT,CLEAN_AMOUNT,COUPON,TAX,TRANSFER_FEE,COUNTER_PARTY,BATCHID
            FROM fund_otc a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,CONTRACT_NUMBER,TRANS_TYPE,SECCODE,TRADE_DATE,SETTLEMENT_DATE,QUANTITY,
                SETTLEMENT_AMOUNT,CLEAN_AMOUNT,COUPON,TAX,TRANSFER_FEE,COUNTER_PARTY,BATCHID,
                ACCRUAL_OF_INTEREST,'1' AS RECORD_TYPE,FUND_ID,SECURTITY_ID,SECURTITY_ID_NEW,FUND_ORGPROVIDER_ID,
                TRANS_TYPE_CDVAL,CONTRACT_EXCHANGE_RATE,EXCHANGE_RATE,BANK_ID,CONTRACT_VALUE,OWNER_TRANSFER_FEE,PRICE
            FROM fund_otc a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_PS (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,TRADE_DATE,SECCODE,BROKER,POSITION,TYPE,QUANTITY,BROKER_FEE,
                VSD_FEE,HNX_FEE,TAX,OPEN_POSITION_PRICE,ENDING_PRICE,DESCRIPTION,BATCHID
            FROM fund_derivatives a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,TRADE_DATE,SECCODE,BROKER,POSITION,TYPE,QUANTITY,BROKER_FEE,
                VSD_FEE,HNX_FEE,TAX,OPEN_POSITION_PRICE,ENDING_PRICE,DESCRIPTION,BATCHID,FA_FUND_ID AS FUND_ID
            FROM fund_derivatives a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_LC (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,CONTRACT_NUMBER,COUNTER_PARTY,PRINCIPAL,PLACEMENT_DATE,
                MATURITY_DATE,INTEREST_RATE,CURRENCY,CONTRACT_EXCHANGE_RATE, BATCHID
            FROM fund_loan_contracts a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,CONTRACT_NUMBER,COUNTER_PARTY,PRINCIPAL,PLACEMENT_DATE,
                MATURITY_DATE,INTEREST_RATE,CURRENCY,CONTRACT_EXCHANGE_RATE, BATCHID, VALUE_DATE,
                FA_FUND_ID AS FUND_ID,FA_CURRENCY_ID AS CURRENCY_ID,FA_ORGANIZE_PROVIDER_ID AS ORGANIZE_PROVIDER_ID
            FROM fund_loan_contracts a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_FCI (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,SYMBOL,TRANS_TYPE,COUNTER_PARTY,TRADE_DATE,ALLOCATED_DATE,
                QUANTITY,PRICE,TRADE_AMOUNT,FEE_AMOUNT,DESCRIPTION,BATCHID
            FROM fund_cert_invest a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,SYMBOL,TRANS_TYPE,COUNTER_PARTY,TRADE_DATE,ALLOCATED_DATE,
                TO_CHAR(QUANTITY) AS QUANTITY,TO_CHAR(PRICE) AS PRICE,TO_CHAR(TRADE_AMOUNT) AS TRADE_AMOUNT,TO_CHAR(FEE_AMOUNT) AS FEE_AMOUNT,DESCRIPTION,BATCHID,
                FUND_ID,ORGANIZE_PROVIDER_NAME,SECURITY_ID
            FROM fund_cert_invest a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_FUND_OLT (
        P_BATCHID IN VARCHAR2,
        P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN
        pkg_log.logmsg('P_BATCHID: ' || P_BATCHID || ' P_PURPOSE: ' || P_PURPOSE);
        IF P_PURPOSE = 'V' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                ID,FUND,BROKER_CODE,TRANS_TYPE,SYMBOL,TO_CHAR(TRADE_DATE, 'YYYY-MM-DD"T"HH24:MI:SS') AS TRADE_DATE,QUANTITY,PRICE,GROSS_AMOUNT,FEE,TAX,DESCRIPTION,BATCHID
            FROM fund_odd_lot_trading a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        ELSIF P_PURPOSE = 'P' THEN
            OPEN P_CURSOR FOR SELECT * FROM (
            SELECT
                FUND,BROKER_CODE,TRANS_TYPE,SYMBOL,TO_CHAR(TRADE_DATE, 'YYYY-MM-DD') AS TRADE_DATE,QUANTITY,PRICE,GROSS_AMOUNT,FEE,TAX,DESCRIPTION,BATCHID,
                FUND_ID,SECURTITY_ID,FUND_ORGPROVIDER_ID,ORGPROVIDER_BROKE_ID,DEFAULT_MONEY_FUND_ACCOUNT_ID,TRANS_TYPE_CDVAL,CUSTODY_ACCOUNT,STOCK_COMPANY
            FROM fund_odd_lot_trading a WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END;

    PROCEDURE  PROC_GET_LIST_BATCH_TRANS (
        P_CIFNO IN VARCHAR2,
        P_BATCHID IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_TXNUM IN VARCHAR2,
        P_PAGENUMBER IN DECIMAL,
        P_ORDER_BY IN VARCHAR2,
        P_PAGESIZE IN DECIMAL,
        P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    BEGIN

        OPEN P_CURSOR FOR SELECT * FROM (
        SELECT
            ID,FILENAME,STATUS,CREATED_BY,CREATED_DATE,TXNUM,APPROVED_BY,APPROVED_DATE,TXDATE,DELETED
        FROM fa_transaction_batch a WHERE a.deleted = 0);
    END PROC_GET_LIST_BATCH_TRANS;

   -- Enter further code below as specified in the Package spec.
END;
/
