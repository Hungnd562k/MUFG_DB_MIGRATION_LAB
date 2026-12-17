CREATE OR REPLACE PACKAGE                             pkg_ttdn_i_position
  IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_personid IN ttdn_i_position.personid % TYPE,
     p_organcode IN ttdn_i_position.organcode % TYPE,
     p_positionid IN ttdn_i_position.positionid % TYPE,
     p_adjusteddate IN ttdn_i_position.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_position.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_position.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_position.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_position.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_position.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_position.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_position.isfounder % TYPE,
     p_description IN ttdn_i_position.description % TYPE,
     p_status IN ttdn_i_position.status % TYPE,
     p_createdate IN ttdn_i_position.createdate % TYPE,
     p_updatedate IN ttdn_i_position.updatedate % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_personid IN ttdn_i_position.personid % TYPE,
     p_organcode IN ttdn_i_position.organcode % TYPE,
     p_positionid IN ttdn_i_position.positionid % TYPE,
     p_adjusteddate IN ttdn_i_position.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_position.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_position.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_position.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_position.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_position.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_position.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_position.isfounder % TYPE,
     p_description IN ttdn_i_position.description % TYPE,
     p_status IN ttdn_i_position.status % TYPE,
     p_createdate IN ttdn_i_position.createdate % TYPE,
     p_updatedate IN ttdn_i_position.updatedate % TYPE,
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
     p_personid IN ttdn_i_position.personid % TYPE,
     p_cursor out tcursor
);
--4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_i_position
IS
PROCEDURE Proc_Insert
(
    p_personid IN ttdn_i_position.personid % TYPE,
    p_organcode IN ttdn_i_position.organcode % TYPE,
    p_positionid IN ttdn_i_position.positionid % TYPE,
    p_adjusteddate IN ttdn_i_position.adjusteddate % TYPE,
    p_appointmentyear IN ttdn_i_position.appointmentyear % TYPE,
    p_appointmentdate IN ttdn_i_position.appointmentdate % TYPE,
    p_appointmentreason IN ttdn_i_position.appointmentreason % TYPE,
    p_resisnationyear IN ttdn_i_position.resisnationyear % TYPE,
    p_resisnationdate IN ttdn_i_position.resisnationdate % TYPE,
    p_resisnationreason IN ttdn_i_position.resisnationreason % TYPE,
    p_isfounder IN ttdn_i_position.isfounder % TYPE,
    p_description IN ttdn_i_position.description % TYPE,
    p_status IN ttdn_i_position.status % TYPE,
    p_createdate IN ttdn_i_position.createdate % TYPE,
    p_updatedate IN ttdn_i_position.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_I_POSITION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_i_position A WHERE A.personid= p_personid;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_i_position
        (
            personid, organcode, positionid, adjusteddate, appointmentyear, appointmentdate, appointmentreason, resisnationyear, resisnationdate, resisnationreason, isfounder, description, status, createdate, updatedate, CREATED_DATE

        )
        VALUES
        (
            p_personid, p_organcode, p_positionid, p_adjusteddate, p_appointmentyear, p_appointmentdate, p_appointmentreason, p_resisnationyear, p_resisnationdate, p_resisnationreason, p_isfounder, p_description, p_status, p_createdate, p_updatedate, V_SYSDATE

        );
    ELSE
        UPDATE ttdn_i_position SET
            personid = p_personid,
            organcode = p_organcode,
            positionid = p_positionid,
            adjusteddate = p_adjusteddate,
            appointmentyear = p_appointmentyear,
            appointmentdate = p_appointmentdate,
            appointmentreason = p_appointmentreason,
            resisnationyear = p_resisnationyear,
            resisnationdate = p_resisnationdate,
            resisnationreason = p_resisnationreason,
            isfounder = p_isfounder,
            description = p_description,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
        WHERE personid = p_personid;

    END IF;

    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



PROCEDURE proc_update
(
    p_personid IN ttdn_i_position.personid % TYPE,
    p_organcode IN ttdn_i_position.organcode % TYPE,
    p_positionid IN ttdn_i_position.positionid % TYPE,
    p_adjusteddate IN ttdn_i_position.adjusteddate % TYPE,
    p_appointmentyear IN ttdn_i_position.appointmentyear % TYPE,
    p_appointmentdate IN ttdn_i_position.appointmentdate % TYPE,
    p_appointmentreason IN ttdn_i_position.appointmentreason % TYPE,
    p_resisnationyear IN ttdn_i_position.resisnationyear % TYPE,
    p_resisnationdate IN ttdn_i_position.resisnationdate % TYPE,
    p_resisnationreason IN ttdn_i_position.resisnationreason % TYPE,
    p_isfounder IN ttdn_i_position.isfounder % TYPE,
    p_description IN ttdn_i_position.description % TYPE,
    p_status IN ttdn_i_position.status % TYPE,
    p_createdate IN ttdn_i_position.createdate % TYPE,
    p_updatedate IN ttdn_i_position.updatedate % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_i_position SET
        personid = p_personid,
        organcode = p_organcode,
        positionid = p_positionid,
        adjusteddate = p_adjusteddate,
        appointmentyear = p_appointmentyear,
        appointmentdate = p_appointmentdate,
        appointmentreason = p_appointmentreason,
        resisnationyear = p_resisnationyear,
        resisnationdate = p_resisnationdate,
        resisnationreason = p_resisnationreason,
        isfounder = p_isfounder,
        description = p_description,
        status = p_status,
        createdate = p_createdate,
        updatedate = TRUNC(p_updatedate),
        MODIFIED_DATE = V_SYSDATE
    WHERE personid = p_personid;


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
    OPEN p_cursor FOR SELECT * from ttdn_i_position;
END;


PROCEDURE proc_getbyid
(
    p_personid IN ttdn_i_position.personid % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_I_POSITION WHERE personid = p_personid;
END;

   -- Enter further code below as specified in the Package spec.
END;
/
