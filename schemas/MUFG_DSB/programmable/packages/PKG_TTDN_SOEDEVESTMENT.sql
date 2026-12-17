CREATE OR REPLACE PACKAGE                             pkg_ttdn_soedevestment
  IS
    type tcursor is ref cursor;
    --1.Insert
    PROCEDURE proc_insert
    (
         p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
         p_organcode IN ttdn_soedevestment.organcode % TYPE,
         p_stateownerorgancode IN ttdn_soedevestment.stateownerorgancode % TYPE,
         p_governorgancode IN ttdn_soedevestment.governorgancode % TYPE,
         p_roleid IN ttdn_soedevestment.roleid % TYPE,
         p_ownershipbeforedivest IN ttdn_soedevestment.ownershipbeforedivest % TYPE,
         p_soeactiontypecode IN ttdn_soedevestment.soeactiontypecode % TYPE,
         p_chartercapital IN ttdn_soedevestment.chartercapital % TYPE,
         p_publicdate IN ttdn_soedevestment.publicdate % TYPE,
         p_soemodeorgancode IN ttdn_soedevestment.soemodeorgancode % TYPE,
         p_soestatuscode IN ttdn_soedevestment.soestatuscode % TYPE,
         p_divestmentstartyearplan IN ttdn_soedevestment.divestmentstartyearplan % TYPE,
         p_divestmentendyearplan IN ttdn_soedevestment.divestmentendyearplan % TYPE,
         p_auctiondate IN ttdn_soedevestment.auctiondate % TYPE,
         p_divestedyear IN ttdn_soedevestment.divestedyear % TYPE,
         p_divestedmethodcode IN ttdn_soedevestment.divestedmethodcode % TYPE,
         p_bidvolumn IN ttdn_soedevestment.bidvolumn % TYPE,
         p_divestedplan IN ttdn_soedevestment.divestedplan % TYPE,
         p_allowvolforforeigner IN ttdn_soedevestment.allowvolforforeigner % TYPE,
         p_parvalue IN ttdn_soedevestment.parvalue % TYPE,
         p_beginprice IN ttdn_soedevestment.beginprice % TYPE,
         p_totalinvestorreg IN ttdn_soedevestment.totalinvestorreg % TYPE,
         p_corporateinvestorreg IN ttdn_soedevestment.corporateinvestorreg % TYPE,
         p_individualinvestorreg IN ttdn_soedevestment.individualinvestorreg % TYPE,
         p_totalordervolumn IN ttdn_soedevestment.totalordervolumn % TYPE,
         p_bidvolumnhighest IN ttdn_soedevestment.bidvolumnhighest % TYPE,
         p_bidvolumnlowest IN ttdn_soedevestment.bidvolumnlowest % TYPE,
         p_bidpricehighest IN ttdn_soedevestment.bidpricehighest % TYPE,
         p_bidpricelowest IN ttdn_soedevestment.bidpricelowest % TYPE,
         p_winpricehighest IN ttdn_soedevestment.winpricehighest % TYPE,
         p_winpricelowest IN ttdn_soedevestment.winpricelowest % TYPE,
         p_winpriceaverage IN ttdn_soedevestment.winpriceaverage % TYPE,
         p_totalbuyvolumn IN ttdn_soedevestment.totalbuyvolumn % TYPE,
         p_foreignerbuyvolumn IN ttdn_soedevestment.foreignerbuyvolumn % TYPE,
         p_totalbuyvalue IN ttdn_soedevestment.totalbuyvalue % TYPE,
         p_totalbuyvalueusd IN ttdn_soedevestment.totalbuyvalueusd % TYPE,
         p_foreignerbuyvalue IN ttdn_soedevestment.foreignerbuyvalue % TYPE,
         p_corporateinvestorwin IN ttdn_soedevestment.corporateinvestorwin % TYPE,
         p_individualinvestorwin IN ttdn_soedevestment.individualinvestorwin % TYPE,
         p_paymentstartdate IN ttdn_soedevestment.paymentstartdate % TYPE,
         p_paymentenddate IN ttdn_soedevestment.paymentenddate % TYPE,
         p_divestedtoplan IN ttdn_soedevestment.divestedtoplan % TYPE,
         p_ownershipafterdivest IN ttdn_soedevestment.ownershipafterdivest % TYPE,
         p_goal IN ttdn_soedevestment.goal % TYPE,
         p_attachfileurl IN ttdn_soedevestment.attachfileurl % TYPE,
         p_sourceurl IN ttdn_soedevestment.sourceurl % TYPE,
         p_buyersnote IN ttdn_soedevestment.buyersnote % TYPE,
         p_countrynote IN ttdn_soedevestment.countrynote % TYPE,
         p_note IN ttdn_soedevestment.note % TYPE,
         p_divestmentperiod IN ttdn_soedevestment.divestmentperiod % TYPE,
         p_status IN ttdn_soedevestment.status % TYPE,
         p_createdate IN ttdn_soedevestment.createdate % TYPE,
         p_updatedate IN ttdn_soedevestment.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End

    --2.Update

    PROCEDURE proc_update
    (
         p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
         p_organcode IN ttdn_soedevestment.organcode % TYPE,
         p_stateownerorgancode IN ttdn_soedevestment.stateownerorgancode % TYPE,
         p_governorgancode IN ttdn_soedevestment.governorgancode % TYPE,
         p_roleid IN ttdn_soedevestment.roleid % TYPE,
         p_ownershipbeforedivest IN ttdn_soedevestment.ownershipbeforedivest % TYPE,
         p_soeactiontypecode IN ttdn_soedevestment.soeactiontypecode % TYPE,
         p_chartercapital IN ttdn_soedevestment.chartercapital % TYPE,
         p_publicdate IN ttdn_soedevestment.publicdate % TYPE,
         p_soemodeorgancode IN ttdn_soedevestment.soemodeorgancode % TYPE,
         p_soestatuscode IN ttdn_soedevestment.soestatuscode % TYPE,
         p_divestmentstartyearplan IN ttdn_soedevestment.divestmentstartyearplan % TYPE,
         p_divestmentendyearplan IN ttdn_soedevestment.divestmentendyearplan % TYPE,
         p_auctiondate IN ttdn_soedevestment.auctiondate % TYPE,
         p_divestedyear IN ttdn_soedevestment.divestedyear % TYPE,
         p_divestedmethodcode IN ttdn_soedevestment.divestedmethodcode % TYPE,
         p_bidvolumn IN ttdn_soedevestment.bidvolumn % TYPE,
         p_divestedplan IN ttdn_soedevestment.divestedplan % TYPE,
         p_allowvolforforeigner IN ttdn_soedevestment.allowvolforforeigner % TYPE,
         p_parvalue IN ttdn_soedevestment.parvalue % TYPE,
         p_beginprice IN ttdn_soedevestment.beginprice % TYPE,
         p_totalinvestorreg IN ttdn_soedevestment.totalinvestorreg % TYPE,
         p_corporateinvestorreg IN ttdn_soedevestment.corporateinvestorreg % TYPE,
         p_individualinvestorreg IN ttdn_soedevestment.individualinvestorreg % TYPE,
         p_totalordervolumn IN ttdn_soedevestment.totalordervolumn % TYPE,
         p_bidvolumnhighest IN ttdn_soedevestment.bidvolumnhighest % TYPE,
         p_bidvolumnlowest IN ttdn_soedevestment.bidvolumnlowest % TYPE,
         p_bidpricehighest IN ttdn_soedevestment.bidpricehighest % TYPE,
         p_bidpricelowest IN ttdn_soedevestment.bidpricelowest % TYPE,
         p_winpricehighest IN ttdn_soedevestment.winpricehighest % TYPE,
         p_winpricelowest IN ttdn_soedevestment.winpricelowest % TYPE,
         p_winpriceaverage IN ttdn_soedevestment.winpriceaverage % TYPE,
         p_totalbuyvolumn IN ttdn_soedevestment.totalbuyvolumn % TYPE,
         p_foreignerbuyvolumn IN ttdn_soedevestment.foreignerbuyvolumn % TYPE,
         p_totalbuyvalue IN ttdn_soedevestment.totalbuyvalue % TYPE,
         p_totalbuyvalueusd IN ttdn_soedevestment.totalbuyvalueusd % TYPE,
         p_foreignerbuyvalue IN ttdn_soedevestment.foreignerbuyvalue % TYPE,
         p_corporateinvestorwin IN ttdn_soedevestment.corporateinvestorwin % TYPE,
         p_individualinvestorwin IN ttdn_soedevestment.individualinvestorwin % TYPE,
         p_paymentstartdate IN ttdn_soedevestment.paymentstartdate % TYPE,
         p_paymentenddate IN ttdn_soedevestment.paymentenddate % TYPE,
         p_divestedtoplan IN ttdn_soedevestment.divestedtoplan % TYPE,
         p_ownershipafterdivest IN ttdn_soedevestment.ownershipafterdivest % TYPE,
         p_goal IN ttdn_soedevestment.goal % TYPE,
         p_attachfileurl IN ttdn_soedevestment.attachfileurl % TYPE,
         p_sourceurl IN ttdn_soedevestment.sourceurl % TYPE,
         p_buyersnote IN ttdn_soedevestment.buyersnote % TYPE,
         p_countrynote IN ttdn_soedevestment.countrynote % TYPE,
         p_note IN ttdn_soedevestment.note % TYPE,
         p_divestmentperiod IN ttdn_soedevestment.divestmentperiod % TYPE,
         p_status IN ttdn_soedevestment.status % TYPE,
         p_createdate IN ttdn_soedevestment.createdate % TYPE,
         p_updatedate IN ttdn_soedevestment.updatedate % TYPE,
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
         p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
         p_cursor out tcursor
    );
    --4.end
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_soedevestment
IS
PROCEDURE Proc_Insert
(
    p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
    p_organcode IN ttdn_soedevestment.organcode % TYPE,
    p_stateownerorgancode IN ttdn_soedevestment.stateownerorgancode % TYPE,
    p_governorgancode IN ttdn_soedevestment.governorgancode % TYPE,
    p_roleid IN ttdn_soedevestment.roleid % TYPE,
    p_ownershipbeforedivest IN ttdn_soedevestment.ownershipbeforedivest % TYPE,
    p_soeactiontypecode IN ttdn_soedevestment.soeactiontypecode % TYPE,
    p_chartercapital IN ttdn_soedevestment.chartercapital % TYPE,
    p_publicdate IN ttdn_soedevestment.publicdate % TYPE,
    p_soemodeorgancode IN ttdn_soedevestment.soemodeorgancode % TYPE,
    p_soestatuscode IN ttdn_soedevestment.soestatuscode % TYPE,
    p_divestmentstartyearplan IN ttdn_soedevestment.divestmentstartyearplan % TYPE,
    p_divestmentendyearplan IN ttdn_soedevestment.divestmentendyearplan % TYPE,
    p_auctiondate IN ttdn_soedevestment.auctiondate % TYPE,
    p_divestedyear IN ttdn_soedevestment.divestedyear % TYPE,
    p_divestedmethodcode IN ttdn_soedevestment.divestedmethodcode % TYPE,
    p_bidvolumn IN ttdn_soedevestment.bidvolumn % TYPE,
    p_divestedplan IN ttdn_soedevestment.divestedplan % TYPE,
    p_allowvolforforeigner IN ttdn_soedevestment.allowvolforforeigner % TYPE,
    p_parvalue IN ttdn_soedevestment.parvalue % TYPE,
    p_beginprice IN ttdn_soedevestment.beginprice % TYPE,
    p_totalinvestorreg IN ttdn_soedevestment.totalinvestorreg % TYPE,
    p_corporateinvestorreg IN ttdn_soedevestment.corporateinvestorreg % TYPE,
    p_individualinvestorreg IN ttdn_soedevestment.individualinvestorreg % TYPE,
    p_totalordervolumn IN ttdn_soedevestment.totalordervolumn % TYPE,
    p_bidvolumnhighest IN ttdn_soedevestment.bidvolumnhighest % TYPE,
    p_bidvolumnlowest IN ttdn_soedevestment.bidvolumnlowest % TYPE,
    p_bidpricehighest IN ttdn_soedevestment.bidpricehighest % TYPE,
    p_bidpricelowest IN ttdn_soedevestment.bidpricelowest % TYPE,
    p_winpricehighest IN ttdn_soedevestment.winpricehighest % TYPE,
    p_winpricelowest IN ttdn_soedevestment.winpricelowest % TYPE,
    p_winpriceaverage IN ttdn_soedevestment.winpriceaverage % TYPE,
    p_totalbuyvolumn IN ttdn_soedevestment.totalbuyvolumn % TYPE,
    p_foreignerbuyvolumn IN ttdn_soedevestment.foreignerbuyvolumn % TYPE,
    p_totalbuyvalue IN ttdn_soedevestment.totalbuyvalue % TYPE,
    p_totalbuyvalueusd IN ttdn_soedevestment.totalbuyvalueusd % TYPE,
    p_foreignerbuyvalue IN ttdn_soedevestment.foreignerbuyvalue % TYPE,
    p_corporateinvestorwin IN ttdn_soedevestment.corporateinvestorwin % TYPE,
    p_individualinvestorwin IN ttdn_soedevestment.individualinvestorwin % TYPE,
    p_paymentstartdate IN ttdn_soedevestment.paymentstartdate % TYPE,
    p_paymentenddate IN ttdn_soedevestment.paymentenddate % TYPE,
    p_divestedtoplan IN ttdn_soedevestment.divestedtoplan % TYPE,
    p_ownershipafterdivest IN ttdn_soedevestment.ownershipafterdivest % TYPE,
    p_goal IN ttdn_soedevestment.goal % TYPE,
    p_attachfileurl IN ttdn_soedevestment.attachfileurl % TYPE,
    p_sourceurl IN ttdn_soedevestment.sourceurl % TYPE,
    p_buyersnote IN ttdn_soedevestment.buyersnote % TYPE,
    p_countrynote IN ttdn_soedevestment.countrynote % TYPE,
    p_note IN ttdn_soedevestment.note % TYPE,
    p_divestmentperiod IN ttdn_soedevestment.divestmentperiod % TYPE,
    p_status IN ttdn_soedevestment.status % TYPE,
    p_createdate IN ttdn_soedevestment.createdate % TYPE,
    p_updatedate IN ttdn_soedevestment.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_SOEDEVESTMENT.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_soedevestment A WHERE A.soedivestmentid= p_soedivestmentid;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_soedevestment
        (
            soedivestmentid, organcode, stateownerorgancode, governorgancode, roleid, ownershipbeforedivest, soeactiontypecode, chartercapital, publicdate, soemodeorgancode, soestatuscode, divestmentstartyearplan, divestmentendyearplan, auctiondate, divestedyear, divestedmethodcode, bidvolumn, divestedplan, allowvolforforeigner, parvalue, beginprice, totalinvestorreg, corporateinvestorreg, individualinvestorreg, totalordervolumn, bidvolumnhighest, bidvolumnlowest, bidpricehighest, bidpricelowest, winpricehighest, winpricelowest, winpriceaverage, totalbuyvolumn, foreignerbuyvolumn, totalbuyvalue, totalbuyvalueusd, foreignerbuyvalue, corporateinvestorwin, individualinvestorwin, paymentstartdate, paymentenddate, divestedtoplan, ownershipafterdivest, goal, attachfileurl, sourceurl, buyersnote, countrynote, note, divestmentperiod, status, createdate, updatedate, CREATED_DATE

        )
        VALUES
        (
            p_soedivestmentid, p_organcode, p_stateownerorgancode, p_governorgancode, p_roleid, p_ownershipbeforedivest, p_soeactiontypecode, p_chartercapital, p_publicdate, p_soemodeorgancode, p_soestatuscode, p_divestmentstartyearplan, p_divestmentendyearplan, p_auctiondate, p_divestedyear, p_divestedmethodcode, p_bidvolumn, p_divestedplan, p_allowvolforforeigner, p_parvalue, p_beginprice, p_totalinvestorreg, p_corporateinvestorreg, p_individualinvestorreg, p_totalordervolumn, p_bidvolumnhighest, p_bidvolumnlowest, p_bidpricehighest, p_bidpricelowest, p_winpricehighest, p_winpricelowest, p_winpriceaverage, p_totalbuyvolumn, p_foreignerbuyvolumn, p_totalbuyvalue, p_totalbuyvalueusd, p_foreignerbuyvalue, p_corporateinvestorwin, p_individualinvestorwin, p_paymentstartdate, p_paymentenddate, p_divestedtoplan, p_ownershipafterdivest, p_goal, p_attachfileurl, p_sourceurl, p_buyersnote, p_countrynote, p_note, p_divestmentperiod, p_status, p_createdate, p_updatedate, V_SYSDATE

        );
    ELSE
            UPDATE ttdn_soedevestment SET
            soedivestmentid = p_soedivestmentid,
            organcode = p_organcode,
            stateownerorgancode = p_stateownerorgancode,
            governorgancode = p_governorgancode,
            roleid = p_roleid,
            ownershipbeforedivest = p_ownershipbeforedivest,
            soeactiontypecode = p_soeactiontypecode,
            chartercapital = p_chartercapital,
            publicdate = p_publicdate,
            soemodeorgancode = p_soemodeorgancode,
            soestatuscode = p_soestatuscode,
            divestmentstartyearplan = p_divestmentstartyearplan,
            divestmentendyearplan = p_divestmentendyearplan,
            auctiondate = p_auctiondate,
            divestedyear = p_divestedyear,
            divestedmethodcode = p_divestedmethodcode,
            bidvolumn = p_bidvolumn,
            divestedplan = p_divestedplan,
            allowvolforforeigner = p_allowvolforforeigner,
            parvalue = p_parvalue,
            beginprice = p_beginprice,
            totalinvestorreg = p_totalinvestorreg,
            corporateinvestorreg = p_corporateinvestorreg,
            individualinvestorreg = p_individualinvestorreg,
            totalordervolumn = p_totalordervolumn,
            bidvolumnhighest = p_bidvolumnhighest,
            bidvolumnlowest = p_bidvolumnlowest,
            bidpricehighest = p_bidpricehighest,
            bidpricelowest = p_bidpricelowest,
            winpricehighest = p_winpricehighest,
            winpricelowest = p_winpricelowest,
            winpriceaverage = p_winpriceaverage,
            totalbuyvolumn = p_totalbuyvolumn,
            foreignerbuyvolumn = p_foreignerbuyvolumn,
            totalbuyvalue = p_totalbuyvalue,
            totalbuyvalueusd = p_totalbuyvalueusd,
            foreignerbuyvalue = p_foreignerbuyvalue,
            corporateinvestorwin = p_corporateinvestorwin,
            individualinvestorwin = p_individualinvestorwin,
            paymentstartdate = p_paymentstartdate,
            paymentenddate = p_paymentenddate,
            divestedtoplan = p_divestedtoplan,
            ownershipafterdivest = p_ownershipafterdivest,
            goal = p_goal,
            attachfileurl = p_attachfileurl,
            sourceurl = p_sourceurl,
            buyersnote = p_buyersnote,
            countrynote = p_countrynote,
            note = p_note,
            divestmentperiod = p_divestmentperiod,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
        WHERE soedivestmentid = p_soedivestmentid;

        END IF;

    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



PROCEDURE proc_update
(
    p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
    p_organcode IN ttdn_soedevestment.organcode % TYPE,
    p_stateownerorgancode IN ttdn_soedevestment.stateownerorgancode % TYPE,
    p_governorgancode IN ttdn_soedevestment.governorgancode % TYPE,
    p_roleid IN ttdn_soedevestment.roleid % TYPE,
    p_ownershipbeforedivest IN ttdn_soedevestment.ownershipbeforedivest % TYPE,
    p_soeactiontypecode IN ttdn_soedevestment.soeactiontypecode % TYPE,
    p_chartercapital IN ttdn_soedevestment.chartercapital % TYPE,
    p_publicdate IN ttdn_soedevestment.publicdate % TYPE,
    p_soemodeorgancode IN ttdn_soedevestment.soemodeorgancode % TYPE,
    p_soestatuscode IN ttdn_soedevestment.soestatuscode % TYPE,
    p_divestmentstartyearplan IN ttdn_soedevestment.divestmentstartyearplan % TYPE,
    p_divestmentendyearplan IN ttdn_soedevestment.divestmentendyearplan % TYPE,
    p_auctiondate IN ttdn_soedevestment.auctiondate % TYPE,
    p_divestedyear IN ttdn_soedevestment.divestedyear % TYPE,
    p_divestedmethodcode IN ttdn_soedevestment.divestedmethodcode % TYPE,
    p_bidvolumn IN ttdn_soedevestment.bidvolumn % TYPE,
    p_divestedplan IN ttdn_soedevestment.divestedplan % TYPE,
    p_allowvolforforeigner IN ttdn_soedevestment.allowvolforforeigner % TYPE,
    p_parvalue IN ttdn_soedevestment.parvalue % TYPE,
    p_beginprice IN ttdn_soedevestment.beginprice % TYPE,
    p_totalinvestorreg IN ttdn_soedevestment.totalinvestorreg % TYPE,
    p_corporateinvestorreg IN ttdn_soedevestment.corporateinvestorreg % TYPE,
    p_individualinvestorreg IN ttdn_soedevestment.individualinvestorreg % TYPE,
    p_totalordervolumn IN ttdn_soedevestment.totalordervolumn % TYPE,
    p_bidvolumnhighest IN ttdn_soedevestment.bidvolumnhighest % TYPE,
    p_bidvolumnlowest IN ttdn_soedevestment.bidvolumnlowest % TYPE,
    p_bidpricehighest IN ttdn_soedevestment.bidpricehighest % TYPE,
    p_bidpricelowest IN ttdn_soedevestment.bidpricelowest % TYPE,
    p_winpricehighest IN ttdn_soedevestment.winpricehighest % TYPE,
    p_winpricelowest IN ttdn_soedevestment.winpricelowest % TYPE,
    p_winpriceaverage IN ttdn_soedevestment.winpriceaverage % TYPE,
    p_totalbuyvolumn IN ttdn_soedevestment.totalbuyvolumn % TYPE,
    p_foreignerbuyvolumn IN ttdn_soedevestment.foreignerbuyvolumn % TYPE,
    p_totalbuyvalue IN ttdn_soedevestment.totalbuyvalue % TYPE,
    p_totalbuyvalueusd IN ttdn_soedevestment.totalbuyvalueusd % TYPE,
    p_foreignerbuyvalue IN ttdn_soedevestment.foreignerbuyvalue % TYPE,
    p_corporateinvestorwin IN ttdn_soedevestment.corporateinvestorwin % TYPE,
    p_individualinvestorwin IN ttdn_soedevestment.individualinvestorwin % TYPE,
    p_paymentstartdate IN ttdn_soedevestment.paymentstartdate % TYPE,
    p_paymentenddate IN ttdn_soedevestment.paymentenddate % TYPE,
    p_divestedtoplan IN ttdn_soedevestment.divestedtoplan % TYPE,
    p_ownershipafterdivest IN ttdn_soedevestment.ownershipafterdivest % TYPE,
    p_goal IN ttdn_soedevestment.goal % TYPE,
    p_attachfileurl IN ttdn_soedevestment.attachfileurl % TYPE,
    p_sourceurl IN ttdn_soedevestment.sourceurl % TYPE,
    p_buyersnote IN ttdn_soedevestment.buyersnote % TYPE,
    p_countrynote IN ttdn_soedevestment.countrynote % TYPE,
    p_note IN ttdn_soedevestment.note % TYPE,
    p_divestmentperiod IN ttdn_soedevestment.divestmentperiod % TYPE,
    p_status IN ttdn_soedevestment.status % TYPE,
    p_createdate IN ttdn_soedevestment.createdate % TYPE,
    p_updatedate IN ttdn_soedevestment.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_soedevestment SET
        soedivestmentid = p_soedivestmentid,
        organcode = p_organcode,
        stateownerorgancode = p_stateownerorgancode,
        governorgancode = p_governorgancode,
        roleid = p_roleid,
        ownershipbeforedivest = p_ownershipbeforedivest,
        soeactiontypecode = p_soeactiontypecode,
        chartercapital = p_chartercapital,
        publicdate = p_publicdate,
        soemodeorgancode = p_soemodeorgancode,
        soestatuscode = p_soestatuscode,
        divestmentstartyearplan = p_divestmentstartyearplan,
        divestmentendyearplan = p_divestmentendyearplan,
        auctiondate = p_auctiondate,
        divestedyear = p_divestedyear,
        divestedmethodcode = p_divestedmethodcode,
        bidvolumn = p_bidvolumn,
        divestedplan = p_divestedplan,
        allowvolforforeigner = p_allowvolforforeigner,
        parvalue = p_parvalue,
        beginprice = p_beginprice,
        totalinvestorreg = p_totalinvestorreg,
        corporateinvestorreg = p_corporateinvestorreg,
        individualinvestorreg = p_individualinvestorreg,
        totalordervolumn = p_totalordervolumn,
        bidvolumnhighest = p_bidvolumnhighest,
        bidvolumnlowest = p_bidvolumnlowest,
        bidpricehighest = p_bidpricehighest,
        bidpricelowest = p_bidpricelowest,
        winpricehighest = p_winpricehighest,
        winpricelowest = p_winpricelowest,
        winpriceaverage = p_winpriceaverage,
        totalbuyvolumn = p_totalbuyvolumn,
        foreignerbuyvolumn = p_foreignerbuyvolumn,
        totalbuyvalue = p_totalbuyvalue,
        totalbuyvalueusd = p_totalbuyvalueusd,
        foreignerbuyvalue = p_foreignerbuyvalue,
        corporateinvestorwin = p_corporateinvestorwin,
        individualinvestorwin = p_individualinvestorwin,
        paymentstartdate = p_paymentstartdate,
        paymentenddate = p_paymentenddate,
        divestedtoplan = p_divestedtoplan,
        ownershipafterdivest = p_ownershipafterdivest,
        goal = p_goal,
        attachfileurl = p_attachfileurl,
        sourceurl = p_sourceurl,
        buyersnote = p_buyersnote,
        countrynote = p_countrynote,
        note = p_note,
        divestmentperiod = p_divestmentperiod,
        status = p_status,
        createdate = p_createdate,
        updatedate = TRUNC(p_updatedate),
        MODIFIED_DATE = V_SYSDATE
    WHERE soedivestmentid = p_soedivestmentid;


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
    OPEN p_cursor FOR SELECT * from ttdn_soedevestment;
END;


PROCEDURE proc_getbyid
(
    p_soedivestmentid IN ttdn_soedevestment.soedivestmentid % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_SOEDEVESTMENT WHERE soedivestmentid = p_soedivestmentid;
END;
   -- Enter further code below as specified in the Package spec.
END;
/
