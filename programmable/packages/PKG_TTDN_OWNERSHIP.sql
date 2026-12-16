CREATE OR REPLACE PACKAGE                             pkg_ttdn_ownership
  IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
     p_organcode IN ttdn_ownership.organcode % TYPE,
     p_outstandingshare IN ttdn_ownership.outstandingshare % TYPE,
     p_publicdate IN ttdn_ownership.publicdate % TYPE,
     p_foreignervolumn IN ttdn_ownership.foreignervolumn % TYPE,
     p_foreignerroom IN ttdn_ownership.foreignerroom % TYPE,
     p_foreignerpercentage IN ttdn_ownership.foreignerpercentage % TYPE,
     p_statevolumn IN ttdn_ownership.statevolumn % TYPE,
     p_statepercentage IN ttdn_ownership.statepercentage % TYPE,
     p_othervolumn IN ttdn_ownership.othervolumn % TYPE,
     p_otherpercentage IN ttdn_ownership.otherpercentage % TYPE,
     p_status IN ttdn_ownership.status % TYPE,
     p_createdate IN ttdn_ownership.createdate % TYPE,
     p_updatedate IN ttdn_ownership.updatedate % TYPE,
     p_totalforeignroom IN ttdn_ownership.totalforeignroom % TYPE,
     p_maximumforeignpercentage IN ttdn_ownership.maximumforeignpercentage % TYPE,
     p_tradingdate IN ttdn_ownership.tradingdate % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
     p_organcode IN ttdn_ownership.organcode % TYPE,
     p_outstandingshare IN ttdn_ownership.outstandingshare % TYPE,
     p_publicdate IN ttdn_ownership.publicdate % TYPE,
     p_foreignervolumn IN ttdn_ownership.foreignervolumn % TYPE,
     p_foreignerroom IN ttdn_ownership.foreignerroom % TYPE,
     p_foreignerpercentage IN ttdn_ownership.foreignerpercentage % TYPE,
     p_statevolumn IN ttdn_ownership.statevolumn % TYPE,
     p_statepercentage IN ttdn_ownership.statepercentage % TYPE,
     p_othervolumn IN ttdn_ownership.othervolumn % TYPE,
     p_otherpercentage IN ttdn_ownership.otherpercentage % TYPE,
     p_status IN ttdn_ownership.status % TYPE,
     p_createdate IN ttdn_ownership.createdate % TYPE,
     p_updatedate IN ttdn_ownership.updatedate % TYPE,
     p_totalforeignroom IN ttdn_ownership.totalforeignroom % TYPE,
     p_maximumforeignpercentage IN ttdn_ownership.maximumforeignpercentage % TYPE,
     p_tradingdate IN ttdn_ownership.tradingdate % TYPE,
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
     p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
     p_cursor out tcursor
);
--4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_ownership
IS
    PROCEDURE Proc_Insert
    (
        p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
        p_organcode IN ttdn_ownership.organcode % TYPE,
        p_outstandingshare IN ttdn_ownership.outstandingshare % TYPE,
        p_publicdate IN ttdn_ownership.publicdate % TYPE,
        p_foreignervolumn IN ttdn_ownership.foreignervolumn % TYPE,
        p_foreignerroom IN ttdn_ownership.foreignerroom % TYPE,
        p_foreignerpercentage IN ttdn_ownership.foreignerpercentage % TYPE,
        p_statevolumn IN ttdn_ownership.statevolumn % TYPE,
        p_statepercentage IN ttdn_ownership.statepercentage % TYPE,
        p_othervolumn IN ttdn_ownership.othervolumn % TYPE,
        p_otherpercentage IN ttdn_ownership.otherpercentage % TYPE,
        p_status IN ttdn_ownership.status % TYPE,
        p_createdate IN ttdn_ownership.createdate % TYPE,
        p_updatedate IN ttdn_ownership.updatedate % TYPE,
        p_totalforeignroom IN ttdn_ownership.totalforeignroom % TYPE,
        p_maximumforeignpercentage IN ttdn_ownership.maximumforeignpercentage % TYPE,
        p_tradingdate IN ttdn_ownership.tradingdate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_OWNERSHIP.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_ownership A WHERE A.ownershipid= p_ownershipid;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_ownership
            (
                ownershipid, organcode, outstandingshare, publicdate, foreignervolumn, foreignerroom, foreignerpercentage, statevolumn, statepercentage, othervolumn, otherpercentage, status, createdate, updatedate, totalforeignroom, maximumforeignpercentage, tradingdate, CREATED_DATE

            )
            VALUES
            (
                p_ownershipid, p_organcode, p_outstandingshare, p_publicdate, p_foreignervolumn, p_foreignerroom, p_foreignerpercentage, p_statevolumn, p_statepercentage, p_othervolumn, p_otherpercentage, p_status, p_createdate, p_updatedate, p_totalforeignroom, p_maximumforeignpercentage, p_tradingdate, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_ownership SET
                ownershipid = p_ownershipid,
                organcode = p_organcode,
                outstandingshare = p_outstandingshare,
                publicdate = p_publicdate,
                foreignervolumn = p_foreignervolumn,
                foreignerroom = p_foreignerroom,
                foreignerpercentage = p_foreignerpercentage,
                statevolumn = p_statevolumn,
                statepercentage = p_statepercentage,
                othervolumn = p_othervolumn,
                otherpercentage = p_otherpercentage,
                status = p_status,
                createdate = p_createdate,
                updatedate = p_updatedate,
                totalforeignroom = p_totalforeignroom,
                maximumforeignpercentage = p_maximumforeignpercentage,
                tradingdate = p_tradingdate,
                MODIFIED_DATE = V_SYSDATE
            WHERE ownershipid = p_ownershipid;
        END IF;

        P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



    PROCEDURE proc_update
    (
        p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
        p_organcode IN ttdn_ownership.organcode % TYPE,
        p_outstandingshare IN ttdn_ownership.outstandingshare % TYPE,
        p_publicdate IN ttdn_ownership.publicdate % TYPE,
        p_foreignervolumn IN ttdn_ownership.foreignervolumn % TYPE,
        p_foreignerroom IN ttdn_ownership.foreignerroom % TYPE,
        p_foreignerpercentage IN ttdn_ownership.foreignerpercentage % TYPE,
        p_statevolumn IN ttdn_ownership.statevolumn % TYPE,
        p_statepercentage IN ttdn_ownership.statepercentage % TYPE,
        p_othervolumn IN ttdn_ownership.othervolumn % TYPE,
        p_otherpercentage IN ttdn_ownership.otherpercentage % TYPE,
        p_status IN ttdn_ownership.status % TYPE,
        p_createdate IN ttdn_ownership.createdate % TYPE,
        p_updatedate IN ttdn_ownership.updatedate % TYPE,
        p_totalforeignroom IN ttdn_ownership.totalforeignroom % TYPE,
        p_maximumforeignpercentage IN ttdn_ownership.maximumforeignpercentage % TYPE,
        p_tradingdate IN ttdn_ownership.tradingdate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        UPDATE ttdn_ownership SET
            ownershipid = p_ownershipid,
            organcode = p_organcode,
            outstandingshare = p_outstandingshare,
            publicdate = p_publicdate,
            foreignervolumn = p_foreignervolumn,
            foreignerroom = p_foreignerroom,
            foreignerpercentage = p_foreignerpercentage,
            statevolumn = p_statevolumn,
            statepercentage = p_statepercentage,
            othervolumn = p_othervolumn,
            otherpercentage = p_otherpercentage,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            totalforeignroom = p_totalforeignroom,
            maximumforeignpercentage = p_maximumforeignpercentage,
            tradingdate = TRUNC(p_tradingdate),
            MODIFIED_DATE = V_SYSDATE
        WHERE ownershipid = p_ownershipid;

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
        OPEN p_cursor FOR SELECT * from ttdn_ownership;
    END;


    PROCEDURE proc_getbyid
    (
        p_ownershipid IN ttdn_ownership.ownershipid % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_OWNERSHIP WHERE ownershipid = p_ownershipid;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
