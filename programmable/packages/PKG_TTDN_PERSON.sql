CREATE OR REPLACE PACKAGE                             pkg_ttdn_person
IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_personid IN ttdn_person.personid % TYPE,
     p_locationcode IN ttdn_person.locationcode % TYPE,
     p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
     p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
     p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
     p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
     p_avatar IN ttdn_person.avatar % TYPE,
     p_fullname IN ttdn_person.fullname % TYPE,
     p_friendlyname IN ttdn_person.friendlyname % TYPE,
     p_yearsold IN ttdn_person.yearsold % TYPE,
     p_birthday IN ttdn_person.birthday % TYPE,
     p_gender IN ttdn_person.gender % TYPE,
     p_telephone IN ttdn_person.telephone % TYPE,
     p_mobile IN ttdn_person.mobile % TYPE,
     p_identityno IN ttdn_person.identityno % TYPE,
     p_identitydate IN ttdn_person.identitydate % TYPE,
     p_passportno IN ttdn_person.passportno % TYPE,
     p_passportdate IN ttdn_person.passportdate % TYPE,
     p_email IN ttdn_person.email % TYPE,
     p_address IN ttdn_person.address % TYPE,
     p_education IN ttdn_person.education % TYPE,
     p_workhistory IN ttdn_person.workhistory % TYPE,
     p_status IN ttdn_person.status % TYPE,
     p_createdate IN ttdn_person.createdate % TYPE,
     p_updatedate IN ttdn_person.updatedate % TYPE,
     p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_insert_convert
(
     p_personid IN ttdn_person.personid % TYPE,
     p_locationcode IN ttdn_person.locationcode % TYPE,
     p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
     p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
     p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
     p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
     p_avatar IN ttdn_person.avatar % TYPE,
     p_fullname IN ttdn_person.fullname % TYPE,
     p_friendlyname IN ttdn_person.friendlyname % TYPE,
     p_yearsold IN ttdn_person.yearsold % TYPE,
     p_birthday IN ttdn_person.birthday % TYPE,
     p_gender IN ttdn_person.gender % TYPE,
     p_telephone IN ttdn_person.telephone % TYPE,
     p_mobile IN ttdn_person.mobile % TYPE,
     p_identityno IN ttdn_person.identityno % TYPE,
     p_identitydate IN ttdn_person.identitydate % TYPE,
     p_passportno IN ttdn_person.passportno % TYPE,
     p_passportdate IN ttdn_person.passportdate % TYPE,
     p_email IN ttdn_person.email % TYPE,
     p_address IN ttdn_person.address % TYPE,
     p_education IN ttdn_person.education % TYPE,
     p_workhistory IN ttdn_person.workhistory % TYPE,
     p_status IN ttdn_person.status % TYPE,
     p_createdate IN ttdn_person.createdate % TYPE,
     p_updatedate IN ttdn_person.updatedate % TYPE,
     p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_personid IN ttdn_person.personid % TYPE,
     p_locationcode IN ttdn_person.locationcode % TYPE,
     p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
     p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
     p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
     p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
     p_avatar IN ttdn_person.avatar % TYPE,
     p_fullname IN ttdn_person.fullname % TYPE,
     p_friendlyname IN ttdn_person.friendlyname % TYPE,
     p_yearsold IN ttdn_person.yearsold % TYPE,
     p_birthday IN ttdn_person.birthday % TYPE,
     p_gender IN ttdn_person.gender % TYPE,
     p_telephone IN ttdn_person.telephone % TYPE,
     p_mobile IN ttdn_person.mobile % TYPE,
     p_identityno IN ttdn_person.identityno % TYPE,
     p_identitydate IN ttdn_person.identitydate % TYPE,
     p_passportno IN ttdn_person.passportno % TYPE,
     p_passportdate IN ttdn_person.passportdate % TYPE,
     p_email IN ttdn_person.email % TYPE,
     p_address IN ttdn_person.address % TYPE,
     p_education IN ttdn_person.education % TYPE,
     p_workhistory IN ttdn_person.workhistory % TYPE,
     p_status IN ttdn_person.status % TYPE,
     p_createdate IN ttdn_person.createdate % TYPE,
     p_updatedate IN ttdn_person.updatedate % TYPE,
     p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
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
     p_personid IN ttdn_person.personid % TYPE,
     p_cursor out tcursor
);
--4.end
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_person
IS
PROCEDURE Proc_Insert
(
    p_personid IN ttdn_person.personid % TYPE,
    p_locationcode IN ttdn_person.locationcode % TYPE,
    p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
    p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
    p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
    p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
    p_avatar IN ttdn_person.avatar % TYPE,
    p_fullname IN ttdn_person.fullname % TYPE,
    p_friendlyname IN ttdn_person.friendlyname % TYPE,
    p_yearsold IN ttdn_person.yearsold % TYPE,
    p_birthday IN ttdn_person.birthday % TYPE,
    p_gender IN ttdn_person.gender % TYPE,
    p_telephone IN ttdn_person.telephone % TYPE,
    p_mobile IN ttdn_person.mobile % TYPE,
    p_identityno IN ttdn_person.identityno % TYPE,
    p_identitydate IN ttdn_person.identitydate % TYPE,
    p_passportno IN ttdn_person.passportno % TYPE,
    p_passportdate IN ttdn_person.passportdate % TYPE,
    p_email IN ttdn_person.email % TYPE,
    p_address IN ttdn_person.address % TYPE,
    p_education IN ttdn_person.education % TYPE,
    p_workhistory IN ttdn_person.workhistory % TYPE,
    p_status IN ttdn_person.status % TYPE,
    p_createdate IN ttdn_person.createdate % TYPE,
    p_updatedate IN ttdn_person.updatedate % TYPE,
    p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_PERSON.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_person A WHERE A.personid= p_personid;
    IF V_CHECKEXIST=0 THEN
    INSERT INTO ttdn_person
    (
        personid, locationcode, birthplace_locationcode, identity_locationcode, passport_locationcode, ethnicitycode, avatar, fullname, friendlyname, yearsold, birthday, gender, telephone, mobile, identityno, identitydate, passportno, passportdate, email, address, education, workhistory, status, createdate, updatedate, en_fullname, en_friendlyname, en_address, en_education, en_workhistory, CREATED_DATE

    )
    VALUES
    (
        p_personid, p_locationcode, p_birthplace_locationcode, p_identity_locationcode, p_passport_locationcode, p_ethnicitycode, p_avatar, p_fullname, p_friendlyname, p_yearsold, p_birthday, p_gender, p_telephone, p_mobile, p_identityno, p_identitydate, p_passportno, p_passportdate, p_email, p_address, p_education, p_workhistory, p_status, p_createdate, p_updatedate, p_en_fullname, p_en_friendlyname, p_en_address, p_en_education, p_en_workhistory, V_SYSDATE

    );
     P_RESULT := 1;
     ELSE
     UPDATE ttdn_person SET
        personid = p_personid,
        locationcode = p_locationcode,
        birthplace_locationcode = p_birthplace_locationcode,
        identity_locationcode = p_identity_locationcode,
        passport_locationcode = p_passport_locationcode,
        ethnicitycode = p_ethnicitycode,
        avatar = p_avatar,
        fullname = p_fullname,
        friendlyname = p_friendlyname,
        yearsold = p_yearsold,
        birthday = p_birthday,
        gender = p_gender,
        telephone = p_telephone,
        mobile = p_mobile,
        identityno = p_identityno,
        identitydate = p_identitydate,
        passportno = p_passportno,
        passportdate = p_passportdate,
        email = p_email,
        address = p_address,
        education = p_education,
        workhistory = p_workhistory,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        en_fullname = p_en_fullname,
        en_friendlyname = p_en_friendlyname,
        en_address = p_en_address,
        en_education = p_en_education,
        en_workhistory = p_en_workhistory,
        MODIFIED_DATE = V_SYSDATE

    WHERE personid = p_personid;

    P_RESULT := 1;
    END IF;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


PROCEDURE Proc_Insert_Convert
(
    p_personid IN ttdn_person.personid % TYPE,
    p_locationcode IN ttdn_person.locationcode % TYPE,
    p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
    p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
    p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
    p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
    p_avatar IN ttdn_person.avatar % TYPE,
    p_fullname IN ttdn_person.fullname % TYPE,
    p_friendlyname IN ttdn_person.friendlyname % TYPE,
    p_yearsold IN ttdn_person.yearsold % TYPE,
    p_birthday IN ttdn_person.birthday % TYPE,
    p_gender IN ttdn_person.gender % TYPE,
    p_telephone IN ttdn_person.telephone % TYPE,
    p_mobile IN ttdn_person.mobile % TYPE,
    p_identityno IN ttdn_person.identityno % TYPE,
    p_identitydate IN ttdn_person.identitydate % TYPE,
    p_passportno IN ttdn_person.passportno % TYPE,
    p_passportdate IN ttdn_person.passportdate % TYPE,
    p_email IN ttdn_person.email % TYPE,
    p_address IN ttdn_person.address % TYPE,
    p_education IN ttdn_person.education % TYPE,
    p_workhistory IN ttdn_person.workhistory % TYPE,
    p_status IN ttdn_person.status % TYPE,
    p_createdate IN ttdn_person.createdate % TYPE,
    p_updatedate IN ttdn_person.updatedate % TYPE,
    p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    -- V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    INSERT INTO ttdn_person
    (
        personid, locationcode, birthplace_locationcode, identity_locationcode, passport_locationcode, ethnicitycode, avatar, fullname, friendlyname, yearsold, birthday, gender, telephone, mobile, identityno, identitydate, passportno, passportdate, email, address, education, workhistory, status, createdate, updatedate, en_fullname, en_friendlyname, en_address, en_education, en_workhistory, CREATED_DATE

    )
    VALUES
    (
        p_personid, p_locationcode, p_birthplace_locationcode, p_identity_locationcode, p_passport_locationcode, p_ethnicitycode, p_avatar, p_fullname, p_friendlyname, p_yearsold, p_birthday, p_gender, p_telephone, p_mobile, p_identityno, p_identitydate, p_passportno, p_passportdate, p_email, p_address, p_education, p_workhistory, p_status, p_createdate, p_updatedate, p_en_fullname, p_en_friendlyname, p_en_address, p_en_education, p_en_workhistory, V_SYSDATE

    );
     P_RESULT := 1;


    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


PROCEDURE proc_update
(
    p_personid IN ttdn_person.personid % TYPE,
    p_locationcode IN ttdn_person.locationcode % TYPE,
    p_birthplace_locationcode IN ttdn_person.birthplace_locationcode % TYPE,
    p_identity_locationcode IN ttdn_person.identity_locationcode % TYPE,
    p_passport_locationcode IN ttdn_person.passport_locationcode % TYPE,
    p_ethnicitycode IN ttdn_person.ethnicitycode % TYPE,
    p_avatar IN ttdn_person.avatar % TYPE,
    p_fullname IN ttdn_person.fullname % TYPE,
    p_friendlyname IN ttdn_person.friendlyname % TYPE,
    p_yearsold IN ttdn_person.yearsold % TYPE,
    p_birthday IN ttdn_person.birthday % TYPE,
    p_gender IN ttdn_person.gender % TYPE,
    p_telephone IN ttdn_person.telephone % TYPE,
    p_mobile IN ttdn_person.mobile % TYPE,
    p_identityno IN ttdn_person.identityno % TYPE,
    p_identitydate IN ttdn_person.identitydate % TYPE,
    p_passportno IN ttdn_person.passportno % TYPE,
    p_passportdate IN ttdn_person.passportdate % TYPE,
    p_email IN ttdn_person.email % TYPE,
    p_address IN ttdn_person.address % TYPE,
    p_education IN ttdn_person.education % TYPE,
    p_workhistory IN ttdn_person.workhistory % TYPE,
    p_status IN ttdn_person.status % TYPE,
    p_createdate IN ttdn_person.createdate % TYPE,
    p_updatedate IN ttdn_person.updatedate % TYPE,
    p_en_fullname IN ttdn_person.en_fullname % TYPE,
     p_en_friendlyname IN ttdn_person.en_friendlyname % TYPE,
     p_en_address IN ttdn_person.en_address % TYPE,
     p_en_education IN ttdn_person.en_education % TYPE,
     p_en_workhistory IN ttdn_person.en_workhistory % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_person SET
        personid = p_personid,
        locationcode = p_locationcode,
        birthplace_locationcode = p_birthplace_locationcode,
        identity_locationcode = p_identity_locationcode,
        passport_locationcode = p_passport_locationcode,
        ethnicitycode = p_ethnicitycode,
        avatar = p_avatar,
        fullname = p_fullname,
        friendlyname = p_friendlyname,
        yearsold = p_yearsold,
        birthday = p_birthday,
        gender = p_gender,
        telephone = p_telephone,
        mobile = p_mobile,
        identityno = p_identityno,
        identitydate = p_identitydate,
        passportno = p_passportno,
        passportdate = p_passportdate,
        email = p_email,
        address = p_address,
        education = p_education,
        workhistory = p_workhistory,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        en_fullname = p_en_fullname,
        en_friendlyname = p_en_friendlyname,
        en_address = p_en_address,
        en_education = p_en_education,
        en_workhistory = p_en_workhistory,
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
    OPEN p_cursor FOR SELECT * from ttdn_person;
END;


PROCEDURE proc_getbyid
(
    p_personid IN ttdn_person.personid % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_PERSON WHERE personid = p_personid;
END;
END;
/
