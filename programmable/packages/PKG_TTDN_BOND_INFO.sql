CREATE OR REPLACE PACKAGE                             pkg_ttdn_bond_info
  IS
    type tcursor is ref cursor;
    --1.Insert
    PROCEDURE proc_insert
    (
         p_bondid IN ttdn_bond_info.bondid % TYPE,
         p_organcode IN ttdn_bond_info.organcode % TYPE,
         p_bondcode IN ttdn_bond_info.bondcode % TYPE,
         p_bondisincode IN ttdn_bond_info.bondisincode % TYPE,
         p_bondname IN ttdn_bond_info.bondname % TYPE,
         p_comgroupcode IN ttdn_bond_info.comgroupcode % TYPE,
         p_bondtermstagecode IN ttdn_bond_info.bondtermstagecode % TYPE,
         p_issuedate IN ttdn_bond_info.issuedate % TYPE,
         p_maturitydate IN ttdn_bond_info.maturitydate % TYPE,
         p_parvalue IN ttdn_bond_info.parvalue % TYPE,
         p_outstandingshare IN ttdn_bond_info.outstandingshare % TYPE,
         p_bondtypecode IN ttdn_bond_info.bondtypecode % TYPE,
         p_bondstatuscode IN ttdn_bond_info.bondstatuscode % TYPE,
         p_registrationmodecode IN ttdn_bond_info.registrationmodecode % TYPE,
         p_bondissuemethod IN ttdn_bond_info.bondissuemethod % TYPE,
         p_interestrate IN ttdn_bond_info.interestrate % TYPE,
         p_paymentmethod IN ttdn_bond_info.paymentmethod % TYPE,
         p_note IN ttdn_bond_info.note % TYPE,
         p_sourceurl IN ttdn_bond_info.sourceurl % TYPE,
         p_securitiesregistrationcode IN ttdn_bond_info.securitiesregistrationcode % TYPE,
         p_listingdate IN ttdn_bond_info.listingdate % TYPE,
         p_coupon IN ttdn_bond_info.coupon % TYPE,
         p_startpayoutdate IN ttdn_bond_info.startpayoutdate % TYPE,
         p_lastpayoutdate IN ttdn_bond_info.lastpayoutdate % TYPE,
         p_status IN ttdn_bond_info.status % TYPE,
         p_createdate IN ttdn_bond_info.createdate % TYPE,
         p_updatedate IN ttdn_bond_info.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End

    --2.Update

    PROCEDURE proc_update
    (
         p_bondid IN ttdn_bond_info.bondid % TYPE,
         p_organcode IN ttdn_bond_info.organcode % TYPE,
         p_bondcode IN ttdn_bond_info.bondcode % TYPE,
         p_bondisincode IN ttdn_bond_info.bondisincode % TYPE,
         p_bondname IN ttdn_bond_info.bondname % TYPE,
         p_comgroupcode IN ttdn_bond_info.comgroupcode % TYPE,
         p_bondtermstagecode IN ttdn_bond_info.bondtermstagecode % TYPE,
         p_issuedate IN ttdn_bond_info.issuedate % TYPE,
         p_maturitydate IN ttdn_bond_info.maturitydate % TYPE,
         p_parvalue IN ttdn_bond_info.parvalue % TYPE,
         p_outstandingshare IN ttdn_bond_info.outstandingshare % TYPE,
         p_bondtypecode IN ttdn_bond_info.bondtypecode % TYPE,
         p_bondstatuscode IN ttdn_bond_info.bondstatuscode % TYPE,
         p_registrationmodecode IN ttdn_bond_info.registrationmodecode % TYPE,
         p_bondissuemethod IN ttdn_bond_info.bondissuemethod % TYPE,
         p_interestrate IN ttdn_bond_info.interestrate % TYPE,
         p_paymentmethod IN ttdn_bond_info.paymentmethod % TYPE,
         p_note IN ttdn_bond_info.note % TYPE,
         p_sourceurl IN ttdn_bond_info.sourceurl % TYPE,
         p_securitiesregistrationcode IN ttdn_bond_info.securitiesregistrationcode % TYPE,
         p_listingdate IN ttdn_bond_info.listingdate % TYPE,
         p_coupon IN ttdn_bond_info.coupon % TYPE,
         p_startpayoutdate IN ttdn_bond_info.startpayoutdate % TYPE,
         p_lastpayoutdate IN ttdn_bond_info.lastpayoutdate % TYPE,
         p_status IN ttdn_bond_info.status % TYPE,
         p_createdate IN ttdn_bond_info.createdate % TYPE,
         p_updatedate IN ttdn_bond_info.updatedate % TYPE,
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
         p_bondid IN ttdn_bond_info.bondid % TYPE,
         p_cursor out tcursor
    );
    --4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_bond_info
    IS
    PROCEDURE Proc_Insert
    (
        p_bondid IN ttdn_bond_info.bondid % TYPE,
        p_organcode IN ttdn_bond_info.organcode % TYPE,
        p_bondcode IN ttdn_bond_info.bondcode % TYPE,
        p_bondisincode IN ttdn_bond_info.bondisincode % TYPE,
        p_bondname IN ttdn_bond_info.bondname % TYPE,
        p_comgroupcode IN ttdn_bond_info.comgroupcode % TYPE,
        p_bondtermstagecode IN ttdn_bond_info.bondtermstagecode % TYPE,
        p_issuedate IN ttdn_bond_info.issuedate % TYPE,
        p_maturitydate IN ttdn_bond_info.maturitydate % TYPE,
        p_parvalue IN ttdn_bond_info.parvalue % TYPE,
        p_outstandingshare IN ttdn_bond_info.outstandingshare % TYPE,
        p_bondtypecode IN ttdn_bond_info.bondtypecode % TYPE,
        p_bondstatuscode IN ttdn_bond_info.bondstatuscode % TYPE,
        p_registrationmodecode IN ttdn_bond_info.registrationmodecode % TYPE,
        p_bondissuemethod IN ttdn_bond_info.bondissuemethod % TYPE,
        p_interestrate IN ttdn_bond_info.interestrate % TYPE,
        p_paymentmethod IN ttdn_bond_info.paymentmethod % TYPE,
        p_note IN ttdn_bond_info.note % TYPE,
        p_sourceurl IN ttdn_bond_info.sourceurl % TYPE,
        p_securitiesregistrationcode IN ttdn_bond_info.securitiesregistrationcode % TYPE,
        p_listingdate IN ttdn_bond_info.listingdate % TYPE,
        p_coupon IN ttdn_bond_info.coupon % TYPE,
        p_startpayoutdate IN ttdn_bond_info.startpayoutdate % TYPE,
        p_lastpayoutdate IN ttdn_bond_info.lastpayoutdate % TYPE,
        p_status IN ttdn_bond_info.status % TYPE,
        p_createdate IN ttdn_bond_info.createdate % TYPE,
        p_updatedate IN ttdn_bond_info.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

    /*PKG_LOG.LOGMSG('pkg_ttdn_bond_info.Proc_Insert: p_bondid:'|| p_bondid || ',p_organcode:'|| p_organcode || ',p_bondcode:'|| p_bondcode ||
    ',p_bondisincode:'|| p_bondisincode || ',p_bondname:'|| p_bondname || ',p_comgroupcode:'|| p_comgroupcode || ',p_bondtermstagecode:'|| p_bondtermstagecode ||
    ',p_issuedate:'|| p_issuedate || ',p_maturitydate:'|| p_maturitydate || ',p_parvalue:'|| p_parvalue || ',p_outstandingshare:'|| p_outstandingshare ||
    ',p_bondtypecode:'|| p_bondtypecode || ',p_bondstatuscode:'|| p_bondstatuscode || ',p_registrationmodecode:'|| p_registrationmodecode ||
    ',p_bondissuemethod:'|| p_bondissuemethod || ',p_interestrate:'|| p_interestrate || ',p_paymentmethod:'|| p_paymentmethod|| ',p_note:'|| p_note ||
    ',p_sourceurl:'|| p_sourceurl || ',p_securitiesregistrationcode:'|| p_securitiesregistrationcode || ',p_listingdate:'|| p_listingdate || ',p_coupon:'|| p_coupon ||
    ',p_startpayoutdate:'|| p_startpayoutdate || ',p_lastpayoutdate:'|| p_lastpayoutdate || ',p_status:'|| p_status);*/

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_INFO.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_info A WHERE A.bondid= p_bondid;

        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_info
            (
                bondid, organcode, bondcode, bondisincode, bondname, comgroupcode, bondtermstagecode, issuedate, maturitydate, parvalue, outstandingshare, bondtypecode, bondstatuscode, registrationmodecode, bondissuemethod, interestrate, paymentmethod, note, sourceurl, securitiesregistrationcode, listingdate, coupon, startpayoutdate, lastpayoutdate, status, createdate, updatedate, CREATED_DATE

            )
            VALUES
            (
                p_bondid, p_organcode, p_bondcode, p_bondisincode, p_bondname, p_comgroupcode, p_bondtermstagecode, p_issuedate, p_maturitydate, p_parvalue, p_outstandingshare, p_bondtypecode, p_bondstatuscode, p_registrationmodecode, p_bondissuemethod, p_interestrate, p_paymentmethod, p_note, p_sourceurl, p_securitiesregistrationcode, p_listingdate, p_coupon, p_startpayoutdate, p_lastpayoutdate, p_status, p_createdate, p_updatedate, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_info SET
            bondid = p_bondid,
            organcode = p_organcode,
            bondcode = p_bondcode,
            bondisincode = p_bondisincode,
            bondname = p_bondname,
            comgroupcode = p_comgroupcode,
            bondtermstagecode = p_bondtermstagecode,
            issuedate = p_issuedate,
            maturitydate = p_maturitydate,
            parvalue = p_parvalue,
            outstandingshare = p_outstandingshare,
            bondtypecode = p_bondtypecode,
            bondstatuscode = p_bondstatuscode,
            registrationmodecode = p_registrationmodecode,
            bondissuemethod = p_bondissuemethod,
            interestrate = p_interestrate,
            paymentmethod = p_paymentmethod,
            note = p_note,
            sourceurl = p_sourceurl,
            securitiesregistrationcode = p_securitiesregistrationcode,
            listingdate = p_listingdate,
            coupon = p_coupon,
            startpayoutdate = p_startpayoutdate,
            lastpayoutdate = p_lastpayoutdate,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
            WHERE bondid = p_bondid;
        END IF;

    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



    PROCEDURE proc_update
    (
        p_bondid IN ttdn_bond_info.bondid % TYPE,
        p_organcode IN ttdn_bond_info.organcode % TYPE,
        p_bondcode IN ttdn_bond_info.bondcode % TYPE,
        p_bondisincode IN ttdn_bond_info.bondisincode % TYPE,
        p_bondname IN ttdn_bond_info.bondname % TYPE,
        p_comgroupcode IN ttdn_bond_info.comgroupcode % TYPE,
        p_bondtermstagecode IN ttdn_bond_info.bondtermstagecode % TYPE,
        p_issuedate IN ttdn_bond_info.issuedate % TYPE,
        p_maturitydate IN ttdn_bond_info.maturitydate % TYPE,
        p_parvalue IN ttdn_bond_info.parvalue % TYPE,
        p_outstandingshare IN ttdn_bond_info.outstandingshare % TYPE,
        p_bondtypecode IN ttdn_bond_info.bondtypecode % TYPE,
        p_bondstatuscode IN ttdn_bond_info.bondstatuscode % TYPE,
        p_registrationmodecode IN ttdn_bond_info.registrationmodecode % TYPE,
        p_bondissuemethod IN ttdn_bond_info.bondissuemethod % TYPE,
        p_interestrate IN ttdn_bond_info.interestrate % TYPE,
        p_paymentmethod IN ttdn_bond_info.paymentmethod % TYPE,
        p_note IN ttdn_bond_info.note % TYPE,
        p_sourceurl IN ttdn_bond_info.sourceurl % TYPE,
        p_securitiesregistrationcode IN ttdn_bond_info.securitiesregistrationcode % TYPE,
        p_listingdate IN ttdn_bond_info.listingdate % TYPE,
        p_coupon IN ttdn_bond_info.coupon % TYPE,
        p_startpayoutdate IN ttdn_bond_info.startpayoutdate % TYPE,
        p_lastpayoutdate IN ttdn_bond_info.lastpayoutdate % TYPE,
        p_status IN ttdn_bond_info.status % TYPE,
        p_createdate IN ttdn_bond_info.createdate % TYPE,
        p_updatedate IN ttdn_bond_info.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        UPDATE ttdn_bond_info SET
            bondid = p_bondid,
            organcode = p_organcode,
            bondcode = p_bondcode,
            bondisincode = p_bondisincode,
            bondname = p_bondname,
            comgroupcode = p_comgroupcode,
            bondtermstagecode = p_bondtermstagecode,
            issuedate = p_issuedate,
            maturitydate = p_maturitydate,
            parvalue = p_parvalue,
            outstandingshare = p_outstandingshare,
            bondtypecode = p_bondtypecode,
            bondstatuscode = p_bondstatuscode,
            registrationmodecode = p_registrationmodecode,
            bondissuemethod = p_bondissuemethod,
            interestrate = p_interestrate,
            paymentmethod = p_paymentmethod,
            note = p_note,
            sourceurl = p_sourceurl,
            securitiesregistrationcode = p_securitiesregistrationcode,
            listingdate = p_listingdate,
            coupon = p_coupon,
            startpayoutdate = p_startpayoutdate,
            lastpayoutdate = p_lastpayoutdate,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
        WHERE bondid = p_bondid;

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
        OPEN p_cursor FOR SELECT * from ttdn_bond_info;
    END;


    PROCEDURE proc_getbyid
    (
        p_bondid IN ttdn_bond_info.bondid % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_BOND_INFO WHERE bondid = p_bondid;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
