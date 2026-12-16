CREATE OR REPLACE PACKAGE                             pkg_ttdn_ipo
  IS TYPE TCURSOR IS REF CURSOR;
--1.INSERT
PROCEDURE PROC_INSERT
(
     p_ipoid IN ttdn_ipo.ipoid % TYPE,
     p_organcode IN ttdn_ipo.organcode % TYPE,
     p_comgroupcode IN ttdn_ipo.comgroupcode % TYPE,
     p_ipotypecode IN ttdn_ipo.ipotypecode % TYPE,
     p_stateownerorgancode IN ttdn_ipo.stateownerorgancode % TYPE,
     p_auctiondate IN ttdn_ipo.auctiondate % TYPE,
     p_bidvolumn IN ttdn_ipo.bidvolumn % TYPE,
     p_allowvolforforeigner IN ttdn_ipo.allowvolforforeigner % TYPE,
     p_parvalue IN ttdn_ipo.parvalue % TYPE,
     p_beginprice IN ttdn_ipo.beginprice % TYPE,
     p_totalinvestorreg IN ttdn_ipo.totalinvestorreg % TYPE,
     p_corporateinvestorreg IN ttdn_ipo.corporateinvestorreg % TYPE,
     p_individualinvestorreg IN ttdn_ipo.individualinvestorreg % TYPE,
     p_totalordervolumn IN ttdn_ipo.totalordervolumn % TYPE,
     p_bidvolumnhighest IN ttdn_ipo.bidvolumnhighest % TYPE,
     p_bidvolumnlowest IN ttdn_ipo.bidvolumnlowest % TYPE,
     p_bidpricehighest IN ttdn_ipo.bidpricehighest % TYPE,
     p_bidpricelowest IN ttdn_ipo.bidpricelowest % TYPE,
     p_winpricehighest IN ttdn_ipo.winpricehighest % TYPE,
     p_winpricelowest IN ttdn_ipo.winpricelowest % TYPE,
     p_winpriceaverage IN ttdn_ipo.winpriceaverage % TYPE,
     p_totalbuyvolumn IN ttdn_ipo.totalbuyvolumn % TYPE,
     p_foreignerbuyvolumn IN ttdn_ipo.foreignerbuyvolumn % TYPE,
     p_totalbuyvalue IN ttdn_ipo.totalbuyvalue % TYPE,
     p_foreignerbuyvalue IN ttdn_ipo.foreignerbuyvalue % TYPE,
     p_corporateinvestorwin IN ttdn_ipo.corporateinvestorwin % TYPE,
     p_individualinvestorwin IN ttdn_ipo.individualinvestorwin % TYPE,
     p_paymentstartdate IN ttdn_ipo.paymentstartdate % TYPE,
     p_paymentenddate IN ttdn_ipo.paymentenddate % TYPE,
     p_goal IN ttdn_ipo.goal % TYPE,
     p_attachfileurl IN ttdn_ipo.attachfileurl % TYPE,
     p_sourceurl IN ttdn_ipo.sourceurl % TYPE,
     p_note IN ttdn_ipo.note % TYPE,
     p_governorgancode IN ttdn_ipo.governorgancode % TYPE,
     p_publicdate IN ttdn_ipo.publicdate % TYPE,
     p_ipomodeorgancode IN ttdn_ipo.ipomodeorgancode % TYPE,
     p_ipostatuscode IN ttdn_ipo.ipostatuscode % TYPE,
     p_ipostartyearplan IN ttdn_ipo.ipostartyearplan % TYPE,
     p_ipoendyearplan IN ttdn_ipo.ipoendyearplan % TYPE,
     p_ipoyear IN ttdn_ipo.ipoyear % TYPE,
     p_ipoplan IN ttdn_ipo.ipoplan % TYPE,
     p_divestedtoplan IN ttdn_ipo.divestedtoplan % TYPE,
     p_ownershipafteripo IN ttdn_ipo.ownershipafteripo % TYPE,
     p_status IN ttdn_ipo.status % TYPE,
     p_createdate IN ttdn_ipo.createdate % TYPE,
     p_updatedate IN ttdn_ipo.updatedate % TYPE,
     p_en_goal IN ttdn_ipo.en_goal % TYPE,
     p_en_sourceurl IN ttdn_ipo.en_sourceurl % TYPE,
     p_en_note IN ttdn_ipo.en_note % TYPE,
     P_RESULT OUT NUMBER
);
--1.END

--2.UPDATE

PROCEDURE PROC_UPDATE
(
     p_ipoid IN ttdn_ipo.ipoid % TYPE,
     p_organcode IN ttdn_ipo.organcode % TYPE,
     p_comgroupcode IN ttdn_ipo.comgroupcode % TYPE,
     p_ipotypecode IN ttdn_ipo.ipotypecode % TYPE,
     p_stateownerorgancode IN ttdn_ipo.stateownerorgancode % TYPE,
     p_auctiondate IN ttdn_ipo.auctiondate % TYPE,
     p_bidvolumn IN ttdn_ipo.bidvolumn % TYPE,
     p_allowvolforforeigner IN ttdn_ipo.allowvolforforeigner % TYPE,
     p_parvalue IN ttdn_ipo.parvalue % TYPE,
     p_beginprice IN ttdn_ipo.beginprice % TYPE,
     p_totalinvestorreg IN ttdn_ipo.totalinvestorreg % TYPE,
     p_corporateinvestorreg IN ttdn_ipo.corporateinvestorreg % TYPE,
     p_individualinvestorreg IN ttdn_ipo.individualinvestorreg % TYPE,
     p_totalordervolumn IN ttdn_ipo.totalordervolumn % TYPE,
     p_bidvolumnhighest IN ttdn_ipo.bidvolumnhighest % TYPE,
     p_bidvolumnlowest IN ttdn_ipo.bidvolumnlowest % TYPE,
     p_bidpricehighest IN ttdn_ipo.bidpricehighest % TYPE,
     p_bidpricelowest IN ttdn_ipo.bidpricelowest % TYPE,
     p_winpricehighest IN ttdn_ipo.winpricehighest % TYPE,
     p_winpricelowest IN ttdn_ipo.winpricelowest % TYPE,
     p_winpriceaverage IN ttdn_ipo.winpriceaverage % TYPE,
     p_totalbuyvolumn IN ttdn_ipo.totalbuyvolumn % TYPE,
     p_foreignerbuyvolumn IN ttdn_ipo.foreignerbuyvolumn % TYPE,
     p_totalbuyvalue IN ttdn_ipo.totalbuyvalue % TYPE,
     p_foreignerbuyvalue IN ttdn_ipo.foreignerbuyvalue % TYPE,
     p_corporateinvestorwin IN ttdn_ipo.corporateinvestorwin % TYPE,
     p_individualinvestorwin IN ttdn_ipo.individualinvestorwin % TYPE,
     p_paymentstartdate IN ttdn_ipo.paymentstartdate % TYPE,
     p_paymentenddate IN ttdn_ipo.paymentenddate % TYPE,
     p_goal IN ttdn_ipo.goal % TYPE,
     p_attachfileurl IN ttdn_ipo.attachfileurl % TYPE,
     p_sourceurl IN ttdn_ipo.sourceurl % TYPE,
     p_note IN ttdn_ipo.note % TYPE,
     p_governorgancode IN ttdn_ipo.governorgancode % TYPE,
     p_publicdate IN ttdn_ipo.publicdate % TYPE,
     p_ipomodeorgancode IN ttdn_ipo.ipomodeorgancode % TYPE,
     p_ipostatuscode IN ttdn_ipo.ipostatuscode % TYPE,
     p_ipostartyearplan IN ttdn_ipo.ipostartyearplan % TYPE,
     p_ipoendyearplan IN ttdn_ipo.ipoendyearplan % TYPE,
     p_ipoyear IN ttdn_ipo.ipoyear % TYPE,
     p_ipoplan IN ttdn_ipo.ipoplan % TYPE,
     p_divestedtoplan IN ttdn_ipo.divestedtoplan % TYPE,
     p_ownershipafteripo IN ttdn_ipo.ownershipafteripo % TYPE,
     p_status IN ttdn_ipo.status % TYPE,
     p_createdate IN ttdn_ipo.createdate % TYPE,
     p_updatedate IN ttdn_ipo.updatedate % TYPE,
     p_en_goal IN ttdn_ipo.en_goal % TYPE,
     p_en_sourceurl IN ttdn_ipo.en_sourceurl % TYPE,
     p_en_note IN ttdn_ipo.en_note % TYPE,
     P_RESULT OUT NUMBER
);
--2.END


--3.GETALL
PROCEDURE PROC_GETALL
(
     P_CURSOR OUT TCURSOR
);

--4.GET BY ID

PROCEDURE PROC_GETBYID
(
     P_IPOID IN TTDN_IPO.IPOID % TYPE,
     P_CURSOR OUT TCURSOR
);
--4.END
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_ipo
IS
PROCEDURE PROC_INSERT
(
    p_ipoid IN ttdn_ipo.ipoid % TYPE,
     p_organcode IN ttdn_ipo.organcode % TYPE,
     p_comgroupcode IN ttdn_ipo.comgroupcode % TYPE,
     p_ipotypecode IN ttdn_ipo.ipotypecode % TYPE,
     p_stateownerorgancode IN ttdn_ipo.stateownerorgancode % TYPE,
     p_auctiondate IN ttdn_ipo.auctiondate % TYPE,
     p_bidvolumn IN ttdn_ipo.bidvolumn % TYPE,
     p_allowvolforforeigner IN ttdn_ipo.allowvolforforeigner % TYPE,
     p_parvalue IN ttdn_ipo.parvalue % TYPE,
     p_beginprice IN ttdn_ipo.beginprice % TYPE,
     p_totalinvestorreg IN ttdn_ipo.totalinvestorreg % TYPE,
     p_corporateinvestorreg IN ttdn_ipo.corporateinvestorreg % TYPE,
     p_individualinvestorreg IN ttdn_ipo.individualinvestorreg % TYPE,
     p_totalordervolumn IN ttdn_ipo.totalordervolumn % TYPE,
     p_bidvolumnhighest IN ttdn_ipo.bidvolumnhighest % TYPE,
     p_bidvolumnlowest IN ttdn_ipo.bidvolumnlowest % TYPE,
     p_bidpricehighest IN ttdn_ipo.bidpricehighest % TYPE,
     p_bidpricelowest IN ttdn_ipo.bidpricelowest % TYPE,
     p_winpricehighest IN ttdn_ipo.winpricehighest % TYPE,
     p_winpricelowest IN ttdn_ipo.winpricelowest % TYPE,
     p_winpriceaverage IN ttdn_ipo.winpriceaverage % TYPE,
     p_totalbuyvolumn IN ttdn_ipo.totalbuyvolumn % TYPE,
     p_foreignerbuyvolumn IN ttdn_ipo.foreignerbuyvolumn % TYPE,
     p_totalbuyvalue IN ttdn_ipo.totalbuyvalue % TYPE,
     p_foreignerbuyvalue IN ttdn_ipo.foreignerbuyvalue % TYPE,
     p_corporateinvestorwin IN ttdn_ipo.corporateinvestorwin % TYPE,
     p_individualinvestorwin IN ttdn_ipo.individualinvestorwin % TYPE,
     p_paymentstartdate IN ttdn_ipo.paymentstartdate % TYPE,
     p_paymentenddate IN ttdn_ipo.paymentenddate % TYPE,
     p_goal IN ttdn_ipo.goal % TYPE,
     p_attachfileurl IN ttdn_ipo.attachfileurl % TYPE,
     p_sourceurl IN ttdn_ipo.sourceurl % TYPE,
     p_note IN ttdn_ipo.note % TYPE,
     p_governorgancode IN ttdn_ipo.governorgancode % TYPE,
     p_publicdate IN ttdn_ipo.publicdate % TYPE,
     p_ipomodeorgancode IN ttdn_ipo.ipomodeorgancode % TYPE,
     p_ipostatuscode IN ttdn_ipo.ipostatuscode % TYPE,
     p_ipostartyearplan IN ttdn_ipo.ipostartyearplan % TYPE,
     p_ipoendyearplan IN ttdn_ipo.ipoendyearplan % TYPE,
     p_ipoyear IN ttdn_ipo.ipoyear % TYPE,
     p_ipoplan IN ttdn_ipo.ipoplan % TYPE,
     p_divestedtoplan IN ttdn_ipo.divestedtoplan % TYPE,
     p_ownershipafteripo IN ttdn_ipo.ownershipafteripo % TYPE,
     p_status IN ttdn_ipo.status % TYPE,
     p_createdate IN ttdn_ipo.createdate % TYPE,
     p_updatedate IN ttdn_ipo.updatedate % TYPE,
     p_en_goal IN ttdn_ipo.en_goal % TYPE,
     p_en_sourceurl IN ttdn_ipo.en_sourceurl % TYPE,
     p_en_note IN ttdn_ipo.en_note % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_ipo A WHERE A.ipoid= p_ipoid;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_ipo
        (
            ipoid, organcode, comgroupcode, ipotypecode, stateownerorgancode, auctiondate, bidvolumn, allowvolforforeigner, parvalue, beginprice, totalinvestorreg, corporateinvestorreg, individualinvestorreg, totalordervolumn, bidvolumnhighest, bidvolumnlowest, bidpricehighest, bidpricelowest, winpricehighest, winpricelowest, winpriceaverage, totalbuyvolumn, foreignerbuyvolumn, totalbuyvalue, foreignerbuyvalue, corporateinvestorwin, individualinvestorwin, paymentstartdate, paymentenddate, goal, attachfileurl, sourceurl, note, governorgancode, publicdate, ipomodeorgancode, ipostatuscode, ipostartyearplan, ipoendyearplan, ipoyear, ipoplan, divestedtoplan, ownershipafteripo, status, createdate, updatedate, en_goal, en_sourceurl, en_note, CREATED_DATE

        )
        VALUES
        (
            p_ipoid, p_organcode, p_comgroupcode, p_ipotypecode, p_stateownerorgancode, p_auctiondate, p_bidvolumn, p_allowvolforforeigner, p_parvalue, p_beginprice, p_totalinvestorreg, p_corporateinvestorreg, p_individualinvestorreg, p_totalordervolumn, p_bidvolumnhighest, p_bidvolumnlowest, p_bidpricehighest, p_bidpricelowest, p_winpricehighest, p_winpricelowest, p_winpriceaverage, p_totalbuyvolumn, p_foreignerbuyvolumn, p_totalbuyvalue, p_foreignerbuyvalue, p_corporateinvestorwin, p_individualinvestorwin, p_paymentstartdate, p_paymentenddate, p_goal, p_attachfileurl, p_sourceurl, p_note, p_governorgancode, p_publicdate, p_ipomodeorgancode, p_ipostatuscode, p_ipostartyearplan, p_ipoendyearplan, p_ipoyear, p_ipoplan, p_divestedtoplan, p_ownershipafteripo, p_status, p_createdate, p_updatedate, p_en_goal, p_en_sourceurl, p_en_note, V_SYSDATE

        );
    ELSE
        UPDATE TTDN_IPO SET
        ORGANCODE = P_ORGANCODE,
        COMGROUPCODE = P_COMGROUPCODE,
        IPOTYPECODE = P_IPOTYPECODE,
        STATEOWNERORGANCODE = P_STATEOWNERORGANCODE,
        AUCTIONDATE = P_AUCTIONDATE,
        BIDVOLUMN = P_BIDVOLUMN,
        ALLOWVOLFORFOREIGNER = P_ALLOWVOLFORFOREIGNER,
        PARVALUE = P_PARVALUE,
        BEGINPRICE = P_BEGINPRICE,
        TOTALINVESTORREG = P_TOTALINVESTORREG,
        CORPORATEINVESTORREG = P_CORPORATEINVESTORREG,
        INDIVIDUALINVESTORREG = P_INDIVIDUALINVESTORREG,
        TOTALORDERVOLUMN = P_TOTALORDERVOLUMN,
        BIDVOLUMNHIGHEST = P_BIDVOLUMNHIGHEST,
        BIDVOLUMNLOWEST = P_BIDVOLUMNLOWEST,
        BIDPRICEHIGHEST = P_BIDPRICEHIGHEST,
        BIDPRICELOWEST = P_BIDPRICELOWEST,
        WINPRICEHIGHEST = P_WINPRICEHIGHEST,
        WINPRICELOWEST = P_WINPRICELOWEST,
        WINPRICEAVERAGE = P_WINPRICEAVERAGE,
        TOTALBUYVOLUMN = P_TOTALBUYVOLUMN,
        FOREIGNERBUYVOLUMN = P_FOREIGNERBUYVOLUMN,
        TOTALBUYVALUE = P_TOTALBUYVALUE,
        FOREIGNERBUYVALUE = P_FOREIGNERBUYVALUE,
        CORPORATEINVESTORWIN = P_CORPORATEINVESTORWIN,
        INDIVIDUALINVESTORWIN = P_INDIVIDUALINVESTORWIN,
        PAYMENTSTARTDATE = P_PAYMENTSTARTDATE,
        PAYMENTENDDATE = P_PAYMENTENDDATE,
        GOAL = P_GOAL,
        ATTACHFILEURL = P_ATTACHFILEURL,
        SOURCEURL = P_SOURCEURL,
        NOTE = P_NOTE,
        GOVERNORGANCODE = P_GOVERNORGANCODE,
        PUBLICDATE = P_PUBLICDATE,
        IPOMODEORGANCODE = P_IPOMODEORGANCODE,
        IPOSTATUSCODE = P_IPOSTATUSCODE,
        IPOSTARTYEARPLAN = P_IPOSTARTYEARPLAN,
        IPOENDYEARPLAN = P_IPOENDYEARPLAN,
        IPOYEAR = P_IPOYEAR,
        IPOPLAN = P_IPOPLAN,
        DIVESTEDTOPLAN = P_DIVESTEDTOPLAN,
        OWNERSHIPAFTERIPO = P_OWNERSHIPAFTERIPO,
        STATUS = P_STATUS,
        CREATEDATE = P_CREATEDATE,
        UPDATEDATE = P_UPDATEDATE,
        MODIFIED_DATE = V_SYSDATE
        WHERE IPOID = P_IPOID;
    END IF;
    P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



PROCEDURE PROC_UPDATE
(
    p_ipoid IN ttdn_ipo.ipoid % TYPE,
     p_organcode IN ttdn_ipo.organcode % TYPE,
     p_comgroupcode IN ttdn_ipo.comgroupcode % TYPE,
     p_ipotypecode IN ttdn_ipo.ipotypecode % TYPE,
     p_stateownerorgancode IN ttdn_ipo.stateownerorgancode % TYPE,
     p_auctiondate IN ttdn_ipo.auctiondate % TYPE,
     p_bidvolumn IN ttdn_ipo.bidvolumn % TYPE,
     p_allowvolforforeigner IN ttdn_ipo.allowvolforforeigner % TYPE,
     p_parvalue IN ttdn_ipo.parvalue % TYPE,
     p_beginprice IN ttdn_ipo.beginprice % TYPE,
     p_totalinvestorreg IN ttdn_ipo.totalinvestorreg % TYPE,
     p_corporateinvestorreg IN ttdn_ipo.corporateinvestorreg % TYPE,
     p_individualinvestorreg IN ttdn_ipo.individualinvestorreg % TYPE,
     p_totalordervolumn IN ttdn_ipo.totalordervolumn % TYPE,
     p_bidvolumnhighest IN ttdn_ipo.bidvolumnhighest % TYPE,
     p_bidvolumnlowest IN ttdn_ipo.bidvolumnlowest % TYPE,
     p_bidpricehighest IN ttdn_ipo.bidpricehighest % TYPE,
     p_bidpricelowest IN ttdn_ipo.bidpricelowest % TYPE,
     p_winpricehighest IN ttdn_ipo.winpricehighest % TYPE,
     p_winpricelowest IN ttdn_ipo.winpricelowest % TYPE,
     p_winpriceaverage IN ttdn_ipo.winpriceaverage % TYPE,
     p_totalbuyvolumn IN ttdn_ipo.totalbuyvolumn % TYPE,
     p_foreignerbuyvolumn IN ttdn_ipo.foreignerbuyvolumn % TYPE,
     p_totalbuyvalue IN ttdn_ipo.totalbuyvalue % TYPE,
     p_foreignerbuyvalue IN ttdn_ipo.foreignerbuyvalue % TYPE,
     p_corporateinvestorwin IN ttdn_ipo.corporateinvestorwin % TYPE,
     p_individualinvestorwin IN ttdn_ipo.individualinvestorwin % TYPE,
     p_paymentstartdate IN ttdn_ipo.paymentstartdate % TYPE,
     p_paymentenddate IN ttdn_ipo.paymentenddate % TYPE,
     p_goal IN ttdn_ipo.goal % TYPE,
     p_attachfileurl IN ttdn_ipo.attachfileurl % TYPE,
     p_sourceurl IN ttdn_ipo.sourceurl % TYPE,
     p_note IN ttdn_ipo.note % TYPE,
     p_governorgancode IN ttdn_ipo.governorgancode % TYPE,
     p_publicdate IN ttdn_ipo.publicdate % TYPE,
     p_ipomodeorgancode IN ttdn_ipo.ipomodeorgancode % TYPE,
     p_ipostatuscode IN ttdn_ipo.ipostatuscode % TYPE,
     p_ipostartyearplan IN ttdn_ipo.ipostartyearplan % TYPE,
     p_ipoendyearplan IN ttdn_ipo.ipoendyearplan % TYPE,
     p_ipoyear IN ttdn_ipo.ipoyear % TYPE,
     p_ipoplan IN ttdn_ipo.ipoplan % TYPE,
     p_divestedtoplan IN ttdn_ipo.divestedtoplan % TYPE,
     p_ownershipafteripo IN ttdn_ipo.ownershipafteripo % TYPE,
     p_status IN ttdn_ipo.status % TYPE,
     p_createdate IN ttdn_ipo.createdate % TYPE,
     p_updatedate IN ttdn_ipo.updatedate % TYPE,
     p_en_goal IN ttdn_ipo.en_goal % TYPE,
     p_en_sourceurl IN ttdn_ipo.en_sourceurl % TYPE,
     p_en_note IN ttdn_ipo.en_note % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE TTDN_IPO SET
        ORGANCODE = P_ORGANCODE,
        COMGROUPCODE = P_COMGROUPCODE,
        IPOTYPECODE = P_IPOTYPECODE,
        STATEOWNERORGANCODE = P_STATEOWNERORGANCODE,
        AUCTIONDATE = P_AUCTIONDATE,
        BIDVOLUMN = P_BIDVOLUMN,
        ALLOWVOLFORFOREIGNER = P_ALLOWVOLFORFOREIGNER,
        PARVALUE = P_PARVALUE,
        BEGINPRICE = P_BEGINPRICE,
        TOTALINVESTORREG = P_TOTALINVESTORREG,
        CORPORATEINVESTORREG = P_CORPORATEINVESTORREG,
        INDIVIDUALINVESTORREG = P_INDIVIDUALINVESTORREG,
        TOTALORDERVOLUMN = P_TOTALORDERVOLUMN,
        BIDVOLUMNHIGHEST = P_BIDVOLUMNHIGHEST,
        BIDVOLUMNLOWEST = P_BIDVOLUMNLOWEST,
        BIDPRICEHIGHEST = P_BIDPRICEHIGHEST,
        BIDPRICELOWEST = P_BIDPRICELOWEST,
        WINPRICEHIGHEST = P_WINPRICEHIGHEST,
        WINPRICELOWEST = P_WINPRICELOWEST,
        WINPRICEAVERAGE = P_WINPRICEAVERAGE,
        TOTALBUYVOLUMN = P_TOTALBUYVOLUMN,
        FOREIGNERBUYVOLUMN = P_FOREIGNERBUYVOLUMN,
        TOTALBUYVALUE = P_TOTALBUYVALUE,
        FOREIGNERBUYVALUE = P_FOREIGNERBUYVALUE,
        CORPORATEINVESTORWIN = P_CORPORATEINVESTORWIN,
        INDIVIDUALINVESTORWIN = P_INDIVIDUALINVESTORWIN,
        PAYMENTSTARTDATE = P_PAYMENTSTARTDATE,
        PAYMENTENDDATE = P_PAYMENTENDDATE,
        GOAL = P_GOAL,
        ATTACHFILEURL = P_ATTACHFILEURL,
        SOURCEURL = P_SOURCEURL,
        NOTE = P_NOTE,
        GOVERNORGANCODE = P_GOVERNORGANCODE,
        PUBLICDATE = P_PUBLICDATE,
        IPOMODEORGANCODE = P_IPOMODEORGANCODE,
        IPOSTATUSCODE = P_IPOSTATUSCODE,
        IPOSTARTYEARPLAN = P_IPOSTARTYEARPLAN,
        IPOENDYEARPLAN = P_IPOENDYEARPLAN,
        IPOYEAR = P_IPOYEAR,
        IPOPLAN = P_IPOPLAN,
        DIVESTEDTOPLAN = P_DIVESTEDTOPLAN,
        OWNERSHIPAFTERIPO = P_OWNERSHIPAFTERIPO,
        STATUS = P_STATUS,
        CREATEDATE = P_CREATEDATE,
        UPDATEDATE = TRUNC(P_UPDATEDATE),
        MODIFIED_DATE = V_SYSDATE
    WHERE IPOID = P_IPOID;

    P_RESULT := P_IPOID;
EXCEPTION WHEN OTHERS THEN
    P_RESULT := -1001;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;


PROCEDURE PROC_GETALL
(
    P_CURSOR OUT TCURSOR
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_IPO;
END;


PROCEDURE PROC_GETBYID
(
    P_IPOID IN TTDN_IPO.IPOID % TYPE,
    P_CURSOR OUT TCURSOR
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_IPO WHERE IPOID = P_IPOID;
END;
END;
/
