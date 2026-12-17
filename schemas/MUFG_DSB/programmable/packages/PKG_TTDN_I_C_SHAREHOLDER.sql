CREATE OR REPLACE PACKAGE                             pkg_ttdn_i_c_shareholder
  IS
TYPE TCURSOR IS REF CURSOR;
--1.INSERT
PROCEDURE PROC_INSERT
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
);
--1.END

--2.UPDATE

PROCEDURE PROC_UPDATE
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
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
     P_PERSONID IN TTDN_I_C_SHAREHOLDER.PERSONID % TYPE,
     P_CURSOR OUT TCURSOR
);
--4.END

PROCEDURE PROC_WITH_IndividualShareHolder
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE PROC_WITH_CorporateShareHolder
(
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
);


END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_i_c_shareholder
IS
PROCEDURE PROC_INSERT
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
)
IS
    V_CHECKEXITS NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXITS FROM TTDN_I_C_SHAREHOLDER WHERE PERSONID=P_PERSONID;
    IF V_CHECKEXITS = 0 THEN
        INSERT INTO ttdn_i_c_shareholder
        (
            personid, organcode, stateorgancode, appointmentstatuscode, quantity, percentage, statequantity, notequantity, publicdate, quantityadjusted, percentageadjusted, statequantityadjusted, adjusteddate, appointmentyear, appointmentdate, appointmentreason, resisnationyear, resisnationdate, resisnationreason, isfounder, status, createdate, updatedate, masterorgancode, slaveorgancode, ownershiptypecode, en_appointmentreason, en_resisnationreason, type, CREATED_DATE

        )
        VALUES
        (
            p_personid, p_organcode, p_stateorgancode, p_appointmentstatuscode, p_quantity, p_percentage, p_statequantity, p_notequantity, p_publicdate, p_quantityadjusted, p_percentageadjusted, p_statequantityadjusted, p_adjusteddate, p_appointmentyear, p_appointmentdate, p_appointmentreason, p_resisnationyear, p_resisnationdate, p_resisnationreason, p_isfounder, p_status, p_createdate, p_updatedate, p_masterorgancode, p_slaveorgancode, p_ownershiptypecode, p_en_appointmentreason, p_en_resisnationreason, p_type, V_SYSDATE

        );
    else
        UPDATE ttdn_i_c_shareholder SET
        personid = p_personid,
        organcode = p_organcode,
        stateorgancode = p_stateorgancode,
        appointmentstatuscode = p_appointmentstatuscode,
        quantity = p_quantity,
        percentage = p_percentage,
        statequantity = p_statequantity,
        notequantity = p_notequantity,
        publicdate = p_publicdate,
        quantityadjusted = p_quantityadjusted,
        percentageadjusted = p_percentageadjusted,
        statequantityadjusted = p_statequantityadjusted,
        adjusteddate = p_adjusteddate,
        appointmentyear = p_appointmentyear,
        appointmentdate = p_appointmentdate,
        appointmentreason = p_appointmentreason,
        resisnationyear = p_resisnationyear,
        resisnationdate = p_resisnationdate,
        resisnationreason = p_resisnationreason,
        isfounder = p_isfounder,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        masterorgancode = p_masterorgancode,
        slaveorgancode = p_slaveorgancode,
        ownershiptypecode = p_ownershiptypecode,
        en_appointmentreason = p_en_appointmentreason,
        en_resisnationreason = p_en_resisnationreason,
        type = p_type,
        MODIFIED_DATE = V_SYSDATE
        WHERE personid = p_personid;
    end if;
    P_RESULT := 1;


    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



PROCEDURE PROC_UPDATE
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_i_c_shareholder SET
        personid = p_personid,
        organcode = p_organcode,
        stateorgancode = p_stateorgancode,
        appointmentstatuscode = p_appointmentstatuscode,
        quantity = p_quantity,
        percentage = p_percentage,
        statequantity = p_statequantity,
        notequantity = p_notequantity,
        publicdate = p_publicdate,
        quantityadjusted = p_quantityadjusted,
        percentageadjusted = p_percentageadjusted,
        statequantityadjusted = p_statequantityadjusted,
        adjusteddate = p_adjusteddate,
        appointmentyear = p_appointmentyear,
        appointmentdate = p_appointmentdate,
        appointmentreason = p_appointmentreason,
        resisnationyear = p_resisnationyear,
        resisnationdate = p_resisnationdate,
        resisnationreason = p_resisnationreason,
        isfounder = p_isfounder,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        masterorgancode = p_masterorgancode,
        slaveorgancode = p_slaveorgancode,
        ownershiptypecode = p_ownershiptypecode,
        en_appointmentreason = p_en_appointmentreason,
        en_resisnationreason = p_en_resisnationreason,
        type = p_type,
        MODIFIED_DATE = V_SYSDATE
        WHERE personid = p_personid;

    P_RESULT := P_PERSONID;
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
    OPEN P_CURSOR FOR SELECT * FROM TTDN_I_C_SHAREHOLDER;
END;




PROCEDURE PROC_GETBYID
(
    P_PERSONID IN TTDN_I_C_SHAREHOLDER.PERSONID % TYPE,
    P_CURSOR OUT TCURSOR
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_I_C_SHAREHOLDER WHERE PERSONID = P_PERSONID;
END;

PROCEDURE PROC_WITH_INDIVIDUALSHAREHOLDER
(
     p_personid IN ttdn_i_c_shareholder.personid % TYPE,
     p_organcode IN ttdn_i_c_shareholder.organcode % TYPE,
     p_stateorgancode IN ttdn_i_c_shareholder.stateorgancode % TYPE,
     p_appointmentstatuscode IN ttdn_i_c_shareholder.appointmentstatuscode % TYPE,
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_statequantity IN ttdn_i_c_shareholder.statequantity % TYPE,
     p_notequantity IN ttdn_i_c_shareholder.notequantity % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_statequantityadjusted IN ttdn_i_c_shareholder.statequantityadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_appointmentyear IN ttdn_i_c_shareholder.appointmentyear % TYPE,
     p_appointmentdate IN ttdn_i_c_shareholder.appointmentdate % TYPE,
     p_appointmentreason IN ttdn_i_c_shareholder.appointmentreason % TYPE,
     p_resisnationyear IN ttdn_i_c_shareholder.resisnationyear % TYPE,
     p_resisnationdate IN ttdn_i_c_shareholder.resisnationdate % TYPE,
     p_resisnationreason IN ttdn_i_c_shareholder.resisnationreason % TYPE,
     p_isfounder IN ttdn_i_c_shareholder.isfounder % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_en_appointmentreason IN ttdn_i_c_shareholder.en_appointmentreason % TYPE,
     p_en_resisnationreason IN ttdn_i_c_shareholder.en_resisnationreason % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
)IS
    V_CHECKEXITS NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXITS FROM TTDN_I_C_SHAREHOLDER WHERE PERSONID=P_PERSONID and type=p_type;
    IF V_CHECKEXITS = 0 THEN
        INSERT INTO ttdn_i_c_shareholder
        (
            personid, organcode, stateorgancode, appointmentstatuscode, quantity, percentage, statequantity, notequantity, publicdate, quantityadjusted, percentageadjusted, statequantityadjusted, adjusteddate, appointmentyear, appointmentdate, appointmentreason, resisnationyear, resisnationdate, resisnationreason, isfounder, status, createdate, updatedate,en_appointmentreason, en_resisnationreason, type, CREATED_DATE

        )
        VALUES
        (
            p_personid, p_organcode, p_stateorgancode, p_appointmentstatuscode, p_quantity, p_percentage, p_statequantity, p_notequantity, p_publicdate, p_quantityadjusted, p_percentageadjusted, p_statequantityadjusted, p_adjusteddate, p_appointmentyear, p_appointmentdate, p_appointmentreason, p_resisnationyear, p_resisnationdate, p_resisnationreason, p_isfounder, p_status, p_createdate, p_updatedate,  p_en_appointmentreason, p_en_resisnationreason, p_type, V_SYSDATE

        );
    else
        UPDATE ttdn_i_c_shareholder SET
        personid = p_personid,
        organcode = p_organcode,
        stateorgancode = p_stateorgancode,
        appointmentstatuscode = p_appointmentstatuscode,
        quantity = p_quantity,
        percentage = p_percentage,
        statequantity = p_statequantity,
        notequantity = p_notequantity,
        publicdate = p_publicdate,
        quantityadjusted = p_quantityadjusted,
        percentageadjusted = p_percentageadjusted,
        statequantityadjusted = p_statequantityadjusted,
        adjusteddate = p_adjusteddate,
        appointmentyear = p_appointmentyear,
        appointmentdate = p_appointmentdate,
        appointmentreason = p_appointmentreason,
        resisnationyear = p_resisnationyear,
        resisnationdate = p_resisnationdate,
        resisnationreason = p_resisnationreason,
        isfounder = p_isfounder,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        en_appointmentreason = p_en_appointmentreason,
        en_resisnationreason = p_en_resisnationreason,
        type = p_type,
        MODIFIED_DATE = V_SYSDATE
        WHERE personid = p_personid and type=p_type;
    end if;
    P_RESULT := 1;


    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE PROC_WITH_CORPORATESHAREHOLDER
(
     p_quantity IN ttdn_i_c_shareholder.quantity % TYPE,
     p_percentage IN ttdn_i_c_shareholder.percentage % TYPE,
     p_publicdate IN ttdn_i_c_shareholder.publicdate % TYPE,
     p_quantityadjusted IN ttdn_i_c_shareholder.quantityadjusted % TYPE,
     p_percentageadjusted IN ttdn_i_c_shareholder.percentageadjusted % TYPE,
     p_adjusteddate IN ttdn_i_c_shareholder.adjusteddate % TYPE,
     p_status IN ttdn_i_c_shareholder.status % TYPE,
     p_createdate IN ttdn_i_c_shareholder.createdate % TYPE,
     p_updatedate IN ttdn_i_c_shareholder.updatedate % TYPE,
     p_masterorgancode IN ttdn_i_c_shareholder.masterorgancode % TYPE,
     p_slaveorgancode IN ttdn_i_c_shareholder.slaveorgancode % TYPE,
     p_ownershiptypecode IN ttdn_i_c_shareholder.ownershiptypecode % TYPE,
     p_type IN ttdn_i_c_shareholder.type % TYPE,
     P_RESULT OUT NUMBER
)IS
    V_CHECKEXITS NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXITS FROM TTDN_I_C_SHAREHOLDER
    WHERE UPPER(masterorgancode)=UPPER(p_masterorgancode) AND UPPER(slaveorgancode)= UPPER(p_slaveorgancode) and type=p_type;
    IF V_CHECKEXITS = 0 THEN
        INSERT INTO ttdn_i_c_shareholder
        (
            personid,quantity, percentage, publicdate, quantityadjusted, percentageadjusted,
            adjusteddate, status, createdate, updatedate, masterorgancode, slaveorgancode, ownershiptypecode,
            type, CREATED_DATE

        )
        VALUES
        (
            0,p_quantity, p_percentage, p_publicdate, p_quantityadjusted, p_percentageadjusted,
            p_adjusteddate, p_status, p_createdate, p_updatedate, p_masterorgancode, p_slaveorgancode, p_ownershiptypecode,
            p_type, V_SYSDATE

        );
    else
        UPDATE ttdn_i_c_shareholder SET
        quantity = p_quantity,
        percentage = p_percentage,
        publicdate = p_publicdate,
        quantityadjusted = p_quantityadjusted,
        percentageadjusted = p_percentageadjusted,
        adjusteddate = p_adjusteddate,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        masterorgancode = p_masterorgancode,
        slaveorgancode = p_slaveorgancode,
        ownershiptypecode = p_ownershiptypecode,
        type = p_type,
        MODIFIED_DATE = V_SYSDATE
        WHERE UPPER(masterorgancode)=UPPER(p_masterorgancode) AND UPPER(slaveorgancode)= UPPER(p_slaveorgancode) and type=p_type;
    end if;
    P_RESULT := 1;


    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


END;
/
