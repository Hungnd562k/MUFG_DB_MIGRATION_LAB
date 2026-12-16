CREATE OR REPLACE PACKAGE                             pkg_ttdn_treasurystock
  IS type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
     p_organcode IN ttdn_treasurystock.organcode % TYPE,
     p_tradetypecode IN ttdn_treasurystock.tradetypecode % TYPE,
     p_actiontypecode IN ttdn_treasurystock.actiontypecode % TYPE,
     p_issuestatuscode IN ttdn_treasurystock.issuestatuscode % TYPE,
     p_publicdate IN ttdn_treasurystock.publicdate % TYPE,
     p_sharebeforetrade IN ttdn_treasurystock.sharebeforetrade % TYPE,
     p_shareregisted IN ttdn_treasurystock.shareregisted % TYPE,
     p_shareacquire IN ttdn_treasurystock.shareacquire % TYPE,
     p_priceacquire IN ttdn_treasurystock.priceacquire % TYPE,
     p_valueacquire IN ttdn_treasurystock.valueacquire % TYPE,
     p_shareaftertrade IN ttdn_treasurystock.shareaftertrade % TYPE,
     p_startdate IN ttdn_treasurystock.startdate % TYPE,
     p_enddate IN ttdn_treasurystock.enddate % TYPE,
     p_financialresource IN ttdn_treasurystock.financialresource % TYPE,
     p_goal IN ttdn_treasurystock.goal % TYPE,
     p_sourceurl IN ttdn_treasurystock.sourceurl % TYPE,
     p_note IN ttdn_treasurystock.note % TYPE,
     p_en_goal IN ttdn_treasurystock.en_goal % TYPE,
     p_en_financialresource IN ttdn_treasurystock.en_financialresource % TYPE,
     p_en_sourceurl IN ttdn_treasurystock.en_sourceurl % TYPE,
     p_en_note IN ttdn_treasurystock.en_note % TYPE,
     p_status IN ttdn_treasurystock.status % TYPE,
     p_createdate IN ttdn_treasurystock.createdate % TYPE,
     p_updatedate IN ttdn_treasurystock.updatedate % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
     p_organcode IN ttdn_treasurystock.organcode % TYPE,
     p_tradetypecode IN ttdn_treasurystock.tradetypecode % TYPE,
     p_actiontypecode IN ttdn_treasurystock.actiontypecode % TYPE,
     p_issuestatuscode IN ttdn_treasurystock.issuestatuscode % TYPE,
     p_publicdate IN ttdn_treasurystock.publicdate % TYPE,
     p_sharebeforetrade IN ttdn_treasurystock.sharebeforetrade % TYPE,
     p_shareregisted IN ttdn_treasurystock.shareregisted % TYPE,
     p_shareacquire IN ttdn_treasurystock.shareacquire % TYPE,
     p_priceacquire IN ttdn_treasurystock.priceacquire % TYPE,
     p_valueacquire IN ttdn_treasurystock.valueacquire % TYPE,
     p_shareaftertrade IN ttdn_treasurystock.shareaftertrade % TYPE,
     p_startdate IN ttdn_treasurystock.startdate % TYPE,
     p_enddate IN ttdn_treasurystock.enddate % TYPE,
     p_financialresource IN ttdn_treasurystock.financialresource % TYPE,
     p_goal IN ttdn_treasurystock.goal % TYPE,
     p_sourceurl IN ttdn_treasurystock.sourceurl % TYPE,
     p_note IN ttdn_treasurystock.note % TYPE,
     p_en_goal IN ttdn_treasurystock.en_goal % TYPE,
     p_en_financialresource IN ttdn_treasurystock.en_financialresource % TYPE,
     p_en_sourceurl IN ttdn_treasurystock.en_sourceurl % TYPE,
     p_en_note IN ttdn_treasurystock.en_note % TYPE,
     p_status IN ttdn_treasurystock.status % TYPE,
     p_createdate IN ttdn_treasurystock.createdate % TYPE,
     p_updatedate IN ttdn_treasurystock.updatedate % TYPE,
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
     p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
     p_cursor out tcursor
);
--4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_treasurystock
IS
PROCEDURE Proc_Insert
(
    p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
    p_organcode IN ttdn_treasurystock.organcode % TYPE,
    p_tradetypecode IN ttdn_treasurystock.tradetypecode % TYPE,
    p_actiontypecode IN ttdn_treasurystock.actiontypecode % TYPE,
    p_issuestatuscode IN ttdn_treasurystock.issuestatuscode % TYPE,
    p_publicdate IN ttdn_treasurystock.publicdate % TYPE,
    p_sharebeforetrade IN ttdn_treasurystock.sharebeforetrade % TYPE,
    p_shareregisted IN ttdn_treasurystock.shareregisted % TYPE,
    p_shareacquire IN ttdn_treasurystock.shareacquire % TYPE,
    p_priceacquire IN ttdn_treasurystock.priceacquire % TYPE,
    p_valueacquire IN ttdn_treasurystock.valueacquire % TYPE,
    p_shareaftertrade IN ttdn_treasurystock.shareaftertrade % TYPE,
    p_startdate IN ttdn_treasurystock.startdate % TYPE,
    p_enddate IN ttdn_treasurystock.enddate % TYPE,
    p_financialresource IN ttdn_treasurystock.financialresource % TYPE,
    p_goal IN ttdn_treasurystock.goal % TYPE,
    p_sourceurl IN ttdn_treasurystock.sourceurl % TYPE,
    p_note IN ttdn_treasurystock.note % TYPE,
    p_en_goal IN ttdn_treasurystock.en_goal % TYPE,
    p_en_financialresource IN ttdn_treasurystock.en_financialresource % TYPE,
    p_en_sourceurl IN ttdn_treasurystock.en_sourceurl % TYPE,
    p_en_note IN ttdn_treasurystock.en_note % TYPE,
    p_status IN ttdn_treasurystock.status % TYPE,
    p_createdate IN ttdn_treasurystock.createdate % TYPE,
    p_updatedate IN ttdn_treasurystock.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_treasurystock A WHERE A.treasurystockid= p_treasurystockid;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_treasurystock
        (
            treasurystockid, organcode, tradetypecode, actiontypecode, issuestatuscode, publicdate, sharebeforetrade, shareregisted, shareacquire, priceacquire, valueacquire, shareaftertrade, startdate, enddate, financialresource, goal, sourceurl, note, en_goal, en_financialresource, en_sourceurl, en_note, status, createdate, updatedate, CREATED_DATE

        )
        VALUES
        (
            p_treasurystockid, p_organcode, p_tradetypecode, p_actiontypecode, p_issuestatuscode, p_publicdate, p_sharebeforetrade, p_shareregisted, p_shareacquire, p_priceacquire, p_valueacquire, p_shareaftertrade, p_startdate, p_enddate, p_financialresource, p_goal, p_sourceurl, p_note, p_en_goal, p_en_financialresource, p_en_sourceurl, p_en_note, p_status, p_createdate, p_updatedate, V_SYSDATE

        );
     ELSE
        UPDATE ttdn_treasurystock SET
        treasurystockid = p_treasurystockid,
        organcode = p_organcode,
        tradetypecode = p_tradetypecode,
        actiontypecode = p_actiontypecode,
        issuestatuscode = p_issuestatuscode,
        publicdate = p_publicdate,
        sharebeforetrade = p_sharebeforetrade,
        shareregisted = p_shareregisted,
        shareacquire = p_shareacquire,
        priceacquire = p_priceacquire,
        valueacquire = p_valueacquire,
        shareaftertrade = p_shareaftertrade,
        startdate = p_startdate,
        enddate = p_enddate,
        financialresource = p_financialresource,
        goal = p_goal,
        sourceurl = p_sourceurl,
        note = p_note,
        en_goal = p_en_goal,
        en_financialresource = p_en_financialresource,
        en_sourceurl = p_en_sourceurl,
        en_note = p_en_note,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        MODIFIED_DATE = V_SYSDATE
        WHERE treasurystockid = p_treasurystockid;

    END IF;
    P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



PROCEDURE proc_update
(
    p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
    p_organcode IN ttdn_treasurystock.organcode % TYPE,
    p_tradetypecode IN ttdn_treasurystock.tradetypecode % TYPE,
    p_actiontypecode IN ttdn_treasurystock.actiontypecode % TYPE,
    p_issuestatuscode IN ttdn_treasurystock.issuestatuscode % TYPE,
    p_publicdate IN ttdn_treasurystock.publicdate % TYPE,
    p_sharebeforetrade IN ttdn_treasurystock.sharebeforetrade % TYPE,
    p_shareregisted IN ttdn_treasurystock.shareregisted % TYPE,
    p_shareacquire IN ttdn_treasurystock.shareacquire % TYPE,
    p_priceacquire IN ttdn_treasurystock.priceacquire % TYPE,
    p_valueacquire IN ttdn_treasurystock.valueacquire % TYPE,
    p_shareaftertrade IN ttdn_treasurystock.shareaftertrade % TYPE,
    p_startdate IN ttdn_treasurystock.startdate % TYPE,
    p_enddate IN ttdn_treasurystock.enddate % TYPE,
    p_financialresource IN ttdn_treasurystock.financialresource % TYPE,
    p_goal IN ttdn_treasurystock.goal % TYPE,
    p_sourceurl IN ttdn_treasurystock.sourceurl % TYPE,
    p_note IN ttdn_treasurystock.note % TYPE,
    p_en_goal IN ttdn_treasurystock.en_goal % TYPE,
    p_en_financialresource IN ttdn_treasurystock.en_financialresource % TYPE,
    p_en_sourceurl IN ttdn_treasurystock.en_sourceurl % TYPE,
    p_en_note IN ttdn_treasurystock.en_note % TYPE,
    p_status IN ttdn_treasurystock.status % TYPE,
    p_createdate IN ttdn_treasurystock.createdate % TYPE,
    p_updatedate IN ttdn_treasurystock.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_treasurystock SET
        treasurystockid = p_treasurystockid,
        organcode = p_organcode,
        tradetypecode = p_tradetypecode,
        actiontypecode = p_actiontypecode,
        issuestatuscode = p_issuestatuscode,
        publicdate = p_publicdate,
        sharebeforetrade = p_sharebeforetrade,
        shareregisted = p_shareregisted,
        shareacquire = p_shareacquire,
        priceacquire = p_priceacquire,
        valueacquire = p_valueacquire,
        shareaftertrade = p_shareaftertrade,
        startdate = p_startdate,
        enddate = p_enddate,
        financialresource = p_financialresource,
        goal = p_goal,
        sourceurl = p_sourceurl,
        note = p_note,
        en_goal = p_en_goal,
        en_financialresource = p_en_financialresource,
        en_sourceurl = p_en_sourceurl,
        en_note = p_en_note,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        MODIFIED_DATE = V_SYSDATE
    WHERE treasurystockid = p_treasurystockid;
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
    OPEN p_cursor FOR SELECT * from ttdn_treasurystock;
END;


PROCEDURE proc_getbyid
(
    p_treasurystockid IN ttdn_treasurystock.treasurystockid % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_TREASURYSTOCK WHERE treasurystockid = p_treasurystockid;
END;

   -- Enter further code below as specified in the Package spec.
END;
/
