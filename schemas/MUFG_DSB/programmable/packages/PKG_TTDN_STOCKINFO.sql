CREATE OR REPLACE PACKAGE                             pkg_ttdn_stockinfo
  IS TYPE TCURSOR IS REF CURSOR;
    --1.Insert
    PROCEDURE proc_with_GetCoveredWarrant
    (
         p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
         p_type IN ttdn_stockinfo.type % TYPE,
         p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,
         p_issuerorgancode IN ttdn_stockinfo.issuerorgancode % TYPE,
         p_derivativetypecode IN ttdn_stockinfo.derivativetypecode % TYPE,
         p_organcode IN ttdn_stockinfo.organcode % TYPE,
         p_issueprice IN ttdn_stockinfo.issueprice % TYPE,
         p_exerciseprice IN ttdn_stockinfo.exerciseprice % TYPE,
         p_executionratecoveredwarrant IN ttdn_stockinfo.executionratecoveredwarrant % TYPE,
         p_executionrateshare IN ttdn_stockinfo.executionrateshare % TYPE,
         p_issuedate IN ttdn_stockinfo.issuedate % TYPE,
         p_termstagecode IN ttdn_stockinfo.termstagecode % TYPE,
         p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,
         p_maturitydate IN ttdn_stockinfo.maturitydate % TYPE,
         p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,
         p_rightstylecode IN ttdn_stockinfo.rightstylecode % TYPE,
         p_payoutmethodcode IN ttdn_stockinfo.payoutmethodcode % TYPE,
         p_ticker IN ttdn_stockinfo.ticker % TYPE,
         p_shareissue IN ttdn_stockinfo.shareissue % TYPE,
         p_guaranteevalue IN ttdn_stockinfo.guaranteevalue % TYPE,
         p_isincode IN ttdn_stockinfo.isincode % TYPE,
         p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
         p_status IN ttdn_stockinfo.status % TYPE,
         p_createdate IN ttdn_stockinfo.createdate % TYPE,
         p_updatedate IN ttdn_stockinfo.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End

    PROCEDURE proc_with_GetDerivative -- /Derivative/GetDerivative
    (
         p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
         p_type IN ttdn_stockinfo.type % TYPE,
         p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,


         p_organcode IN ttdn_stockinfo.organcode % TYPE,


         p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,

         p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,

         p_isincode IN ttdn_stockinfo.isincode % TYPE,
         p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
         p_status IN ttdn_stockinfo.status % TYPE,
         p_createdate IN ttdn_stockinfo.createdate % TYPE,
         p_updatedate IN ttdn_stockinfo.updatedate % TYPE,

         p_comgroupcode IN ttdn_stockinfo.comgroupcode % TYPE,
         p_bondcode IN ttdn_stockinfo.bondcode % TYPE,
         p_multiplier IN ttdn_stockinfo.multiplier % TYPE,
         p_tradetypecode IN ttdn_stockinfo.tradetypecode % TYPE,
         p_ticksize IN ttdn_stockinfo.ticksize % TYPE,
         p_unitcode IN ttdn_stockinfo.unitcode % TYPE,
         p_referenceprice IN ttdn_stockinfo.referenceprice % TYPE,
         p_pricerange IN ttdn_stockinfo.pricerange % TYPE,
         p_orderlimit IN ttdn_stockinfo.orderlimit % TYPE,
         p_marginrate IN ttdn_stockinfo.marginrate % TYPE,
         p_payoutdate IN ttdn_stockinfo.payoutdate % TYPE,
         p_dailypayoutpricemethod IN ttdn_stockinfo.dailypayoutpricemethod % TYPE,
         p_finalpayoutpricemethod IN ttdn_stockinfo.finalpayoutpricemethod % TYPE,
         p_individualpositionlimit IN ttdn_stockinfo.individualpositionlimit % TYPE,
         p_corporatepositionlimit IN ttdn_stockinfo.corporatepositionlimit % TYPE,
         p_bondstandard IN ttdn_stockinfo.bondstandard % TYPE,
         p_professionalpositionlimit IN ttdn_stockinfo.professionalpositionlimit % TYPE,

         P_RESULT OUT NUMBER
    );

    --2.Update

    PROCEDURE proc_update
    (
         p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
         p_type IN ttdn_stockinfo.type % TYPE,
         p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,
         p_issuerorgancode IN ttdn_stockinfo.issuerorgancode % TYPE,
         p_derivativetypecode IN ttdn_stockinfo.derivativetypecode % TYPE,
         p_organcode IN ttdn_stockinfo.organcode % TYPE,
         p_issueprice IN ttdn_stockinfo.issueprice % TYPE,
         p_exerciseprice IN ttdn_stockinfo.exerciseprice % TYPE,
         p_executionratecoveredwarrant IN ttdn_stockinfo.executionratecoveredwarrant % TYPE,
         p_executionrateshare IN ttdn_stockinfo.executionrateshare % TYPE,
         p_issuedate IN ttdn_stockinfo.issuedate % TYPE,
         p_termstagecode IN ttdn_stockinfo.termstagecode % TYPE,
         p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,
         p_maturitydate IN ttdn_stockinfo.maturitydate % TYPE,
         p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,
         p_rightstylecode IN ttdn_stockinfo.rightstylecode % TYPE,
         p_payoutmethodcode IN ttdn_stockinfo.payoutmethodcode % TYPE,
         p_ticker IN ttdn_stockinfo.ticker % TYPE,
         p_shareissue IN ttdn_stockinfo.shareissue % TYPE,
         p_guaranteevalue IN ttdn_stockinfo.guaranteevalue % TYPE,
         p_isincode IN ttdn_stockinfo.isincode % TYPE,
         p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
         p_status IN ttdn_stockinfo.status % TYPE,
         p_createdate IN ttdn_stockinfo.createdate % TYPE,
         p_updatedate IN ttdn_stockinfo.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --2.end


    --3.GetAll
    PROCEDURE proc_getall
    (
         p_cursor out tcursor
    );

    --4.get by id

    PROCEDURE proc_getbyid
    (
         p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
         p_cursor out tcursor
    );
    --4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_stockinfo
IS
    PROCEDURE proc_with_GetCoveredWarrant
    (
        p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
        p_type IN ttdn_stockinfo.type % TYPE,
        p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,
        p_issuerorgancode IN ttdn_stockinfo.issuerorgancode % TYPE,
        p_derivativetypecode IN ttdn_stockinfo.derivativetypecode % TYPE,
        p_organcode IN ttdn_stockinfo.organcode % TYPE,
        p_issueprice IN ttdn_stockinfo.issueprice % TYPE,
        p_exerciseprice IN ttdn_stockinfo.exerciseprice % TYPE,
        p_executionratecoveredwarrant IN ttdn_stockinfo.executionratecoveredwarrant % TYPE,
        p_executionrateshare IN ttdn_stockinfo.executionrateshare % TYPE,
        p_issuedate IN ttdn_stockinfo.issuedate % TYPE,
        p_termstagecode IN ttdn_stockinfo.termstagecode % TYPE,
        p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,
        p_maturitydate IN ttdn_stockinfo.maturitydate % TYPE,
        p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,
        p_rightstylecode IN ttdn_stockinfo.rightstylecode % TYPE,
        p_payoutmethodcode IN ttdn_stockinfo.payoutmethodcode % TYPE,
        p_ticker IN ttdn_stockinfo.ticker % TYPE,
        p_shareissue IN ttdn_stockinfo.shareissue % TYPE,
        p_guaranteevalue IN ttdn_stockinfo.guaranteevalue % TYPE,
        p_isincode IN ttdn_stockinfo.isincode % TYPE,
        p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
        p_status IN ttdn_stockinfo.status % TYPE,
        p_createdate IN ttdn_stockinfo.createdate % TYPE,
        p_updatedate IN ttdn_stockinfo.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_stockinfo A WHERE A.symbolcode= p_symbolcode and type=p_type;
        IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_stockinfo
        (
            symbolcode, type, coveredwarrantname, issuerorgancode, derivativetypecode, organcode, issueprice, exerciseprice, executionratecoveredwarrant, executionrateshare, issuedate, termstagecode, lasttradingdate, maturitydate, tradingstatuscode, rightstylecode, payoutmethodcode, ticker, shareissue, guaranteevalue, isincode, listingdate, status, createdate, updatedate, CREATED_DATE

        )
        VALUES
        (
            p_symbolcode, p_type, p_coveredwarrantname, p_issuerorgancode, p_derivativetypecode, p_organcode, p_issueprice, p_exerciseprice, p_executionratecoveredwarrant, p_executionrateshare, p_issuedate, p_termstagecode, p_lasttradingdate, p_maturitydate, p_tradingstatuscode, p_rightstylecode, p_payoutmethodcode, p_ticker, p_shareissue, p_guaranteevalue, p_isincode, p_listingdate, p_status, p_createdate, p_updatedate, V_SYSDATE

        );
        ELSE
            UPDATE ttdn_stockinfo SET
            symbolcode = p_symbolcode,
            type = p_type,
            coveredwarrantname = p_coveredwarrantname,
            issuerorgancode = p_issuerorgancode,
            derivativetypecode = p_derivativetypecode,
            organcode = p_organcode,
            issueprice = p_issueprice,
            exerciseprice = p_exerciseprice,
            executionratecoveredwarrant = p_executionratecoveredwarrant,
            executionrateshare = p_executionrateshare,
            issuedate = p_issuedate,
            termstagecode = p_termstagecode,
            lasttradingdate = p_lasttradingdate,
            maturitydate = p_maturitydate,
            tradingstatuscode = p_tradingstatuscode,
            rightstylecode = p_rightstylecode,
            payoutmethodcode = p_payoutmethodcode,
            ticker = p_ticker,
            shareissue = p_shareissue,
            guaranteevalue = p_guaranteevalue,
            isincode = p_isincode,
            listingdate = p_listingdate,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
        WHERE symbolcode = p_symbolcode and type=p_type;
        END IF;
    P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_GetDerivative -- /Derivative/GetDerivative
    (
         p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
         p_type IN ttdn_stockinfo.type % TYPE,
         p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,


         p_organcode IN ttdn_stockinfo.organcode % TYPE,


         p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,

         p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,

         p_isincode IN ttdn_stockinfo.isincode % TYPE,
         p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
         p_status IN ttdn_stockinfo.status % TYPE,
         p_createdate IN ttdn_stockinfo.createdate % TYPE,
         p_updatedate IN ttdn_stockinfo.updatedate % TYPE,

         p_comgroupcode IN ttdn_stockinfo.comgroupcode % TYPE,
         p_bondcode IN ttdn_stockinfo.bondcode % TYPE,
         p_multiplier IN ttdn_stockinfo.multiplier % TYPE,
         p_tradetypecode IN ttdn_stockinfo.tradetypecode % TYPE,
         p_ticksize IN ttdn_stockinfo.ticksize % TYPE,
         p_unitcode IN ttdn_stockinfo.unitcode % TYPE,
         p_referenceprice IN ttdn_stockinfo.referenceprice % TYPE,
         p_pricerange IN ttdn_stockinfo.pricerange % TYPE,
         p_orderlimit IN ttdn_stockinfo.orderlimit % TYPE,
         p_marginrate IN ttdn_stockinfo.marginrate % TYPE,
         p_payoutdate IN ttdn_stockinfo.payoutdate % TYPE,
         p_dailypayoutpricemethod IN ttdn_stockinfo.dailypayoutpricemethod % TYPE,
         p_finalpayoutpricemethod IN ttdn_stockinfo.finalpayoutpricemethod % TYPE,
         p_individualpositionlimit IN ttdn_stockinfo.individualpositionlimit % TYPE,
         p_corporatepositionlimit IN ttdn_stockinfo.corporatepositionlimit % TYPE,
         p_bondstandard IN ttdn_stockinfo.bondstandard % TYPE,
         p_professionalpositionlimit IN ttdn_stockinfo.professionalpositionlimit % TYPE,

         P_RESULT OUT NUMBER
    )
    IS
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_stockinfo A WHERE A.symbolcode= p_symbolcode and type=p_type;
        IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_stockinfo
        (
            symbolcode, type, coveredwarrantname,
            organcode,
            lasttradingdate,
            tradingstatuscode,

            isincode, listingdate, status, createdate, updatedate,
            comgroupcode, bondcode, multiplier, tradetypecode, ticksize, unitcode, referenceprice, pricerange, orderlimit, marginrate, payoutdate, dailypayoutpricemethod, finalpayoutpricemethod, individualpositionlimit, corporatepositionlimit, bondstandard, professionalpositionlimit, CREATED_DATE

        )
        VALUES
        (
            p_symbolcode, p_type, p_coveredwarrantname,
            p_organcode,
            p_lasttradingdate,
            p_tradingstatuscode,
            p_isincode, p_listingdate, p_status, p_createdate, p_updatedate,
            p_comgroupcode, p_bondcode, p_multiplier, p_tradetypecode, p_ticksize, p_unitcode, p_referenceprice, p_pricerange, p_orderlimit, p_marginrate, p_payoutdate, p_dailypayoutpricemethod, p_finalpayoutpricemethod, p_individualpositionlimit, p_corporatepositionlimit, p_bondstandard, p_professionalpositionlimit, V_SYSDATE


        );
        ELSE
            UPDATE ttdn_stockinfo SET
            symbolcode = p_symbolcode,
            type = p_type,
            coveredwarrantname = p_coveredwarrantname,

            organcode = p_organcode,

            lasttradingdate = p_lasttradingdate,


            isincode = p_isincode,
            listingdate = p_listingdate,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            comgroupcode = p_comgroupcode,
            bondcode = p_bondcode,
            multiplier = p_multiplier,
            tradetypecode = p_tradetypecode,
            ticksize = p_ticksize,
            unitcode = p_unitcode,
            referenceprice = p_referenceprice,
            pricerange = p_pricerange,
            orderlimit = p_orderlimit,
            marginrate = p_marginrate,
            payoutdate = p_payoutdate,
            dailypayoutpricemethod = p_dailypayoutpricemethod,
            finalpayoutpricemethod = p_finalpayoutpricemethod,
            individualpositionlimit = p_individualpositionlimit,
            corporatepositionlimit = p_corporatepositionlimit,
            bondstandard = p_bondstandard,
            professionalpositionlimit = p_professionalpositionlimit,
            MODIFIED_DATE = V_SYSDATE

        WHERE symbolcode = p_symbolcode and type=p_type;
        END IF;
    P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



    PROCEDURE proc_update
    (
        p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
        p_type IN ttdn_stockinfo.type % TYPE,
        p_coveredwarrantname IN ttdn_stockinfo.coveredwarrantname % TYPE,
        p_issuerorgancode IN ttdn_stockinfo.issuerorgancode % TYPE,
        p_derivativetypecode IN ttdn_stockinfo.derivativetypecode % TYPE,
        p_organcode IN ttdn_stockinfo.organcode % TYPE,
        p_issueprice IN ttdn_stockinfo.issueprice % TYPE,
        p_exerciseprice IN ttdn_stockinfo.exerciseprice % TYPE,
        p_executionratecoveredwarrant IN ttdn_stockinfo.executionratecoveredwarrant % TYPE,
        p_executionrateshare IN ttdn_stockinfo.executionrateshare % TYPE,
        p_issuedate IN ttdn_stockinfo.issuedate % TYPE,
        p_termstagecode IN ttdn_stockinfo.termstagecode % TYPE,
        p_lasttradingdate IN ttdn_stockinfo.lasttradingdate % TYPE,
        p_maturitydate IN ttdn_stockinfo.maturitydate % TYPE,
        p_tradingstatuscode IN ttdn_stockinfo.tradingstatuscode % TYPE,
        p_rightstylecode IN ttdn_stockinfo.rightstylecode % TYPE,
        p_payoutmethodcode IN ttdn_stockinfo.payoutmethodcode % TYPE,
        p_ticker IN ttdn_stockinfo.ticker % TYPE,
        p_shareissue IN ttdn_stockinfo.shareissue % TYPE,
        p_guaranteevalue IN ttdn_stockinfo.guaranteevalue % TYPE,
        p_isincode IN ttdn_stockinfo.isincode % TYPE,
        p_listingdate IN ttdn_stockinfo.listingdate % TYPE,
        p_status IN ttdn_stockinfo.status % TYPE,
        p_createdate IN ttdn_stockinfo.createdate % TYPE,
        p_updatedate IN ttdn_stockinfo.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        UPDATE ttdn_stockinfo SET
            symbolcode = p_symbolcode,
            type = p_type,
            coveredwarrantname = p_coveredwarrantname,
            issuerorgancode = p_issuerorgancode,
            derivativetypecode = p_derivativetypecode,
            organcode = p_organcode,
            issueprice = p_issueprice,
            exerciseprice = p_exerciseprice,
            executionratecoveredwarrant = p_executionratecoveredwarrant,
            executionrateshare = p_executionrateshare,
            issuedate = p_issuedate,
            termstagecode = p_termstagecode,
            lasttradingdate = p_lasttradingdate,
            maturitydate = p_maturitydate,
            tradingstatuscode = p_tradingstatuscode,
            rightstylecode = p_rightstylecode,
            payoutmethodcode = p_payoutmethodcode,
            ticker = p_ticker,
            shareissue = p_shareissue,
            guaranteevalue = p_guaranteevalue,
            isincode = p_isincode,
            listingdate = p_listingdate,
            status = p_status,
            createdate = p_createdate,
            updatedate = TRUNC(p_updatedate),
            MODIFIED_DATE = V_SYSDATE
        WHERE symbolcode = p_symbolcode;
    P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from ttdn_stockinfo;
    END;


    PROCEDURE proc_getbyid
    (
        p_symbolcode IN ttdn_stockinfo.symbolcode % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_STOCKINFO WHERE symbolcode = p_symbolcode;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
