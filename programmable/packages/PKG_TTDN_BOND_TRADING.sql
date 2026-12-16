CREATE OR REPLACE PACKAGE pkg_ttdn_bond_trading
  IS
    type tcursor is ref cursor;
    --1.Insert
    PROCEDURE proc_insert
    (
         p_type IN ttdn_bond_trading.type % TYPE,
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
         p_bondid IN ttdn_bond_trading.bondid % TYPE,
         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
         p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
         p_coupon IN ttdn_bond_trading.coupon % TYPE,
         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
         p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
         p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
         p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
         p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
         p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
         p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
         p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
         p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
         p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
         p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
         p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
         p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
         p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
         p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
         p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
         p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
         p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
         p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
         p_openprice IN ttdn_bond_trading.openprice % TYPE,
         p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
         p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
         p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
         p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
         p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
         p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
         p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
         p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
         p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
         p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End

    --2.Update

    PROCEDURE proc_update
    (
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
         p_bondid IN ttdn_bond_trading.bondid % TYPE,
         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
         p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
         p_coupon IN ttdn_bond_trading.coupon % TYPE,
         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
         p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
         p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
         p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
         p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
         p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
         p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
         p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
         p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
         p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
         p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
         p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
         p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
         p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
         p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
         p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
         p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
         p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
         p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
         p_openprice IN ttdn_bond_trading.openprice % TYPE,
         p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
         p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
         p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
         p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
         p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
         p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
         p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
         p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
         p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
         p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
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
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
         p_cursor out tcursor
    );
    --4.end

    PROCEDURE proc_with_BondOutright
    (
         p_type IN ttdn_bond_trading.type % TYPE,
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
         p_bondid IN ttdn_bond_trading.bondid % TYPE,
         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
         p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
         p_coupon IN ttdn_bond_trading.coupon % TYPE,
         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
         p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
         p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
         p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
         p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
         p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
         p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
         p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
         p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
         p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
         p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
         p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
         p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
         p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
         p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
         p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
         p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
         p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
         p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
         p_openprice IN ttdn_bond_trading.openprice % TYPE,
         p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
         p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
         p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );

    PROCEDURE proc_BondRepos
    (
         p_type IN ttdn_bond_trading.type % TYPE,
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,

         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,

         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,

         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,

         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
         p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
         p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
         p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
         p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
         p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
         p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
         p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
         P_RESULT OUT NUMBER
    );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_bond_trading
IS

    PROCEDURE Proc_Insert
    (
        p_type IN ttdn_bond_trading.type % TYPE,
        p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
        p_bondid IN ttdn_bond_trading.bondid % TYPE,
        p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
        p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
        p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
        p_coupon IN ttdn_bond_trading.coupon % TYPE,
        p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
        p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
        p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
        p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
        p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
        p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
        p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
        p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
        p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
        p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
        p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
        p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
        p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
        p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
        p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
        p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
        p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
        p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
        p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
        p_openprice IN ttdn_bond_trading.openprice % TYPE,
        p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
        p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
        p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
        p_status IN ttdn_bond_trading.status % TYPE,
        p_createdate IN ttdn_bond_trading.createdate % TYPE,
        p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
        p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
        p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
        p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
        p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
        p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
        p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
        p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
        p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_trading A WHERE A.bondtradingid= p_bondtradingid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_trading
            (
                type,bondtradingid, bondid, currencycode, tradetypecode, tradingdate, coupon, remainingday, highestprice, highestyield, lowestprice, lowestyield, quoteprice, matchprice, maturityyield, totalvolume, totalvalue, bidvolume, askvolume, foreignbuyvolumetotal, foreignsellvolumetotal, foreignbuyvaluetotal, foreignsellvaluetotal, totalmatchtrade, totalmatchvolume, totalmatchvalue, openprice, closeprice, couponyield, coupontimetomaturity, status, createdate, updatedate, highestinterestrate, lowestinterestrate, totalvalueoffirst, totalvalueofsecond, highesthedgerate, lowesthedgerate, foreignvaluetotalbypar, foreignvaluetotaloffirst, CREATED_DATE

            )
            VALUES
            (
                p_type,p_bondtradingid, p_bondid, p_currencycode, p_tradetypecode, p_tradingdate, p_coupon, p_remainingday, p_highestprice, p_highestyield, p_lowestprice, p_lowestyield, p_quoteprice, p_matchprice, p_maturityyield, p_totalvolume, p_totalvalue, p_bidvolume, p_askvolume, p_foreignbuyvolumetotal, p_foreignsellvolumetotal, p_foreignbuyvaluetotal, p_foreignsellvaluetotal, p_totalmatchtrade, p_totalmatchvolume, p_totalmatchvalue, p_openprice, p_closeprice, p_couponyield, p_coupontimetomaturity, p_status, p_createdate, p_updatedate, p_highestinterestrate, p_lowestinterestrate, p_totalvalueoffirst, p_totalvalueofsecond, p_highesthedgerate, p_lowesthedgerate, p_foreignvaluetotalbypar, p_foreignvaluetotaloffirst, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_trading SET
            bondtradingid = p_bondtradingid,
            bondid = p_bondid,
            currencycode = p_currencycode,
            tradetypecode = p_tradetypecode,
            tradingdate = p_tradingdate,
            coupon = p_coupon,
            remainingday = p_remainingday,
            highestprice = p_highestprice,
            highestyield = p_highestyield,
            lowestprice = p_lowestprice,
            lowestyield = p_lowestyield,
            quoteprice = p_quoteprice,
            matchprice = p_matchprice,
            maturityyield = p_maturityyield,
            totalvolume = p_totalvolume,
            totalvalue = p_totalvalue,
            bidvolume = p_bidvolume,
            askvolume = p_askvolume,
            foreignbuyvolumetotal = p_foreignbuyvolumetotal,
            foreignsellvolumetotal = p_foreignsellvolumetotal,
            foreignbuyvaluetotal = p_foreignbuyvaluetotal,
            foreignsellvaluetotal = p_foreignsellvaluetotal,
            totalmatchtrade = p_totalmatchtrade,
            totalmatchvolume = p_totalmatchvolume,
            totalmatchvalue = p_totalmatchvalue,
            openprice = p_openprice,
            closeprice = p_closeprice,
            couponyield = p_couponyield,
            coupontimetomaturity = p_coupontimetomaturity,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            highestinterestrate = p_highestinterestrate,
            lowestinterestrate = p_lowestinterestrate,
            totalvalueoffirst = p_totalvalueoffirst,
            totalvalueofsecond = p_totalvalueofsecond,
            highesthedgerate = p_highesthedgerate,
            lowesthedgerate = p_lowesthedgerate,
            foreignvaluetotalbypar = p_foreignvaluetotalbypar,
            foreignvaluetotaloffirst = p_foreignvaluetotaloffirst,
            MODIFIED_DATE = V_SYSDATE
            WHERE bondtradingid = p_bondtradingid and type=p_type;
        END IF;


        P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;




    PROCEDURE proc_update
    (
        p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
        p_bondid IN ttdn_bond_trading.bondid % TYPE,
        p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
        p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
        p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
        p_coupon IN ttdn_bond_trading.coupon % TYPE,
        p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
        p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
        p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
        p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
        p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
        p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
        p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
        p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
        p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
        p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
        p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
        p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
        p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
        p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
        p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
        p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
        p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
        p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
        p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
        p_openprice IN ttdn_bond_trading.openprice % TYPE,
        p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
        p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
        p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
        p_status IN ttdn_bond_trading.status % TYPE,
        p_createdate IN ttdn_bond_trading.createdate % TYPE,
        p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
        p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
        p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
        p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
        p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
        p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
        p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
        p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
        p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        UPDATE ttdn_bond_trading SET
            bondtradingid = p_bondtradingid,
            bondid = p_bondid,
            currencycode = p_currencycode,
            tradetypecode = p_tradetypecode,
            tradingdate = p_tradingdate,
            coupon = p_coupon,
            remainingday = p_remainingday,
            highestprice = p_highestprice,
            highestyield = p_highestyield,
            lowestprice = p_lowestprice,
            lowestyield = p_lowestyield,
            quoteprice = p_quoteprice,
            matchprice = p_matchprice,
            maturityyield = p_maturityyield,
            totalvolume = p_totalvolume,
            totalvalue = p_totalvalue,
            bidvolume = p_bidvolume,
            askvolume = p_askvolume,
            foreignbuyvolumetotal = p_foreignbuyvolumetotal,
            foreignsellvolumetotal = p_foreignsellvolumetotal,
            foreignbuyvaluetotal = p_foreignbuyvaluetotal,
            foreignsellvaluetotal = p_foreignsellvaluetotal,
            totalmatchtrade = p_totalmatchtrade,
            totalmatchvolume = p_totalmatchvolume,
            totalmatchvalue = p_totalmatchvalue,
            openprice = p_openprice,
            closeprice = p_closeprice,
            couponyield = p_couponyield,
            coupontimetomaturity = p_coupontimetomaturity,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            highestinterestrate = p_highestinterestrate,
            lowestinterestrate = p_lowestinterestrate,
            totalvalueoffirst = p_totalvalueoffirst,
            totalvalueofsecond = p_totalvalueofsecond,
            highesthedgerate = p_highesthedgerate,
            lowesthedgerate = p_lowesthedgerate,
            foreignvaluetotalbypar = p_foreignvaluetotalbypar,
            foreignvaluetotaloffirst = p_foreignvaluetotaloffirst,
            MODIFIED_DATE = V_SYSDATE
        WHERE bondtradingid = p_bondtradingid;


    COMMIT;
    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from ttdn_bond_trading;
    END;


    PROCEDURE proc_getbyid
    (
        p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_BOND_TRADING WHERE bondtradingid = p_bondtradingid;
    END;

    PROCEDURE proc_with_BondOutright
    (
         p_type IN ttdn_bond_trading.type % TYPE,
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,
         p_bondid IN ttdn_bond_trading.bondid % TYPE,
         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,
         p_tradetypecode IN ttdn_bond_trading.tradetypecode % TYPE,
         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,
         p_coupon IN ttdn_bond_trading.coupon % TYPE,
         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,
         p_highestprice IN ttdn_bond_trading.highestprice % TYPE,
         p_highestyield IN ttdn_bond_trading.highestyield % TYPE,
         p_lowestprice IN ttdn_bond_trading.lowestprice % TYPE,
         p_lowestyield IN ttdn_bond_trading.lowestyield % TYPE,
         p_quoteprice IN ttdn_bond_trading.quoteprice % TYPE,
         p_matchprice IN ttdn_bond_trading.matchprice % TYPE,
         p_maturityyield IN ttdn_bond_trading.maturityyield % TYPE,
         p_totalvolume IN ttdn_bond_trading.totalvolume % TYPE,
         p_totalvalue IN ttdn_bond_trading.totalvalue % TYPE,
         p_bidvolume IN ttdn_bond_trading.bidvolume % TYPE,
         p_askvolume IN ttdn_bond_trading.askvolume % TYPE,
         p_foreignbuyvolumetotal IN ttdn_bond_trading.foreignbuyvolumetotal % TYPE,
         p_foreignsellvolumetotal IN ttdn_bond_trading.foreignsellvolumetotal % TYPE,
         p_foreignbuyvaluetotal IN ttdn_bond_trading.foreignbuyvaluetotal % TYPE,
         p_foreignsellvaluetotal IN ttdn_bond_trading.foreignsellvaluetotal % TYPE,
         p_totalmatchtrade IN ttdn_bond_trading.totalmatchtrade % TYPE,
         p_totalmatchvolume IN ttdn_bond_trading.totalmatchvolume % TYPE,
         p_totalmatchvalue IN ttdn_bond_trading.totalmatchvalue % TYPE,
         p_openprice IN ttdn_bond_trading.openprice % TYPE,
         p_closeprice IN ttdn_bond_trading.closeprice % TYPE,
         p_couponyield IN ttdn_bond_trading.couponyield % TYPE,
         p_coupontimetomaturity IN ttdn_bond_trading.coupontimetomaturity % TYPE,
         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_trading A WHERE A.bondtradingid= p_bondtradingid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_trading
            (
                type,bondtradingid, bondid, currencycode, tradetypecode, tradingdate, coupon, remainingday, highestprice, highestyield, lowestprice, lowestyield, quoteprice, matchprice, maturityyield, totalvolume, totalvalue, bidvolume, askvolume, foreignbuyvolumetotal, foreignsellvolumetotal, foreignbuyvaluetotal, foreignsellvaluetotal, totalmatchtrade, totalmatchvolume, totalmatchvalue, openprice, closeprice, couponyield, coupontimetomaturity, status, createdate, updatedate, CREATED_DATE

            )
            VALUES
            (
                p_type,p_bondtradingid, p_bondid, p_currencycode, p_tradetypecode, p_tradingdate, p_coupon, p_remainingday, p_highestprice, p_highestyield, p_lowestprice, p_lowestyield, p_quoteprice, p_matchprice, p_maturityyield, p_totalvolume, p_totalvalue, p_bidvolume, p_askvolume, p_foreignbuyvolumetotal, p_foreignsellvolumetotal, p_foreignbuyvaluetotal, p_foreignsellvaluetotal, p_totalmatchtrade, p_totalmatchvolume, p_totalmatchvalue, p_openprice, p_closeprice, p_couponyield, p_coupontimetomaturity, p_status, p_createdate, p_updatedate, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_trading SET
            bondtradingid = p_bondtradingid,
            bondid = p_bondid,
            currencycode = p_currencycode,
            tradetypecode = p_tradetypecode,
            tradingdate = p_tradingdate,
            coupon = p_coupon,
            remainingday = p_remainingday,
            highestprice = p_highestprice,
            highestyield = p_highestyield,
            lowestprice = p_lowestprice,
            lowestyield = p_lowestyield,
            quoteprice = p_quoteprice,
            matchprice = p_matchprice,
            maturityyield = p_maturityyield,
            totalvolume = p_totalvolume,
            totalvalue = p_totalvalue,
            bidvolume = p_bidvolume,
            askvolume = p_askvolume,
            foreignbuyvolumetotal = p_foreignbuyvolumetotal,
            foreignsellvolumetotal = p_foreignsellvolumetotal,
            foreignbuyvaluetotal = p_foreignbuyvaluetotal,
            foreignsellvaluetotal = p_foreignsellvaluetotal,
            totalmatchtrade = p_totalmatchtrade,
            totalmatchvolume = p_totalmatchvolume,
            totalmatchvalue = p_totalmatchvalue,
            openprice = p_openprice,
            closeprice = p_closeprice,
            couponyield = p_couponyield,
            coupontimetomaturity = p_coupontimetomaturity,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
            WHERE bondtradingid = p_bondtradingid and type=p_type;
        END IF;


        P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_BondRepos
    (
         p_type IN ttdn_bond_trading.type % TYPE,
         p_bondtradingid IN ttdn_bond_trading.bondtradingid % TYPE,

         p_currencycode IN ttdn_bond_trading.currencycode % TYPE,

         p_tradingdate IN ttdn_bond_trading.tradingdate % TYPE,

         p_remainingday IN ttdn_bond_trading.remainingday % TYPE,

         p_status IN ttdn_bond_trading.status % TYPE,
         p_createdate IN ttdn_bond_trading.createdate % TYPE,
         p_updatedate IN ttdn_bond_trading.updatedate % TYPE,
         p_highestinterestrate IN ttdn_bond_trading.highestinterestrate % TYPE,
         p_lowestinterestrate IN ttdn_bond_trading.lowestinterestrate % TYPE,
         p_totalvalueoffirst IN ttdn_bond_trading.totalvalueoffirst % TYPE,
         p_totalvalueofsecond IN ttdn_bond_trading.totalvalueofsecond % TYPE,
         p_highesthedgerate IN ttdn_bond_trading.highesthedgerate % TYPE,
         p_lowesthedgerate IN ttdn_bond_trading.lowesthedgerate % TYPE,
         p_foreignvaluetotalbypar IN ttdn_bond_trading.foreignvaluetotalbypar % TYPE,
         p_foreignvaluetotaloffirst IN ttdn_bond_trading.foreignvaluetotaloffirst % TYPE,
         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_trading A WHERE A.bondtradingid= p_bondtradingid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_trading
            (
                type,bondtradingid,  currencycode, tradingdate,remainingday,
                status, createdate, updatedate, highestinterestrate, lowestinterestrate, totalvalueoffirst, totalvalueofsecond,
                 highesthedgerate, lowesthedgerate, foreignvaluetotalbypar, foreignvaluetotaloffirst, CREATED_DATE

            )
            VALUES
            (
                p_type,p_bondtradingid,  p_currencycode,  p_tradingdate,  p_remainingday,
                p_status, p_createdate, p_updatedate, p_highestinterestrate, p_lowestinterestrate, p_totalvalueoffirst, p_totalvalueofsecond, p_highesthedgerate, p_lowesthedgerate, p_foreignvaluetotalbypar, p_foreignvaluetotaloffirst, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_trading SET
            bondtradingid = p_bondtradingid,

            currencycode = p_currencycode,

            tradingdate = p_tradingdate,

            remainingday = p_remainingday,

            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            highestinterestrate = p_highestinterestrate,
            lowestinterestrate = p_lowestinterestrate,
            totalvalueoffirst = p_totalvalueoffirst,
            totalvalueofsecond = p_totalvalueofsecond,
            highesthedgerate = p_highesthedgerate,
            lowesthedgerate = p_lowesthedgerate,
            foreignvaluetotalbypar = p_foreignvaluetotalbypar,
            foreignvaluetotaloffirst = p_foreignvaluetotaloffirst,
            MODIFIED_DATE = V_SYSDATE
            WHERE bondtradingid = p_bondtradingid and type=p_type;
        END IF;


        P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


   -- Enter further code below as specified in the Package spec.
END;
/
