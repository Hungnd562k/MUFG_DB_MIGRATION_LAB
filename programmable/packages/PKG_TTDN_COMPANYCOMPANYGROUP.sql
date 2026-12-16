CREATE OR REPLACE PACKAGE                             pkg_ttdn_companycompanygroup
IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
     p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
     p_status IN ttdn_companycompanygroup.status % TYPE,
     p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
     p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
     p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_insert_convert
(
     p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
     p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
     p_status IN ttdn_companycompanygroup.status % TYPE,
     p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
     p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
     p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
     p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
     p_status IN ttdn_companycompanygroup.status % TYPE,
     p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
     p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
     p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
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
     p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
     p_cursor out tcursor
);
--4.end
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_companycompanygroup
IS
PROCEDURE Proc_Insert
(
    p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
    p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
    p_status IN ttdn_companycompanygroup.status % TYPE,
    p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
    p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
    p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_companycompanygroup A WHERE A.organcode= p_organcode and comgroupcode=p_comgroupcode;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_companycompanygroup
        (
            organcode, comgroupcode, status, createdate, updatedate, marketcapflimit, CREATED_DATE
        )
        VALUES
        (
            p_organcode, p_comgroupcode, p_status, p_createdate, p_updatedate, p_marketcapflimit, V_SYSDATE
        );
        P_RESULT := 1;
    ELSE
        UPDATE ttdn_companycompanygroup SET
        organcode = p_organcode,
        comgroupcode = p_comgroupcode,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        marketcapflimit = p_marketcapflimit,
        MODIFIED_DATE = V_SYSDATE
        WHERE organcode = p_organcode  and comgroupcode=p_comgroupcode;

        P_RESULT := 1;
    END IF;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

PROCEDURE Proc_Insert_Convert
(
    p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
    p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
    p_status IN ttdn_companycompanygroup.status % TYPE,
    p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
    p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
    p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
    P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_SYSDATE DATE;
BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        INSERT INTO ttdn_companycompanygroup
        (
            organcode, comgroupcode, status, createdate, updatedate, marketcapflimit, CREATED_DATE
        )
        VALUES
        (
            p_organcode, p_comgroupcode, p_status, p_createdate, p_updatedate, p_marketcapflimit, V_SYSDATE
        );
        P_RESULT := 1;


    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

PROCEDURE proc_update
(
    p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
    p_comgroupcode IN ttdn_companycompanygroup.comgroupcode % TYPE,
    p_status IN ttdn_companycompanygroup.status % TYPE,
    p_createdate IN ttdn_companycompanygroup.createdate % TYPE,
    p_updatedate IN ttdn_companycompanygroup.updatedate % TYPE,
    p_marketcapflimit IN ttdn_companycompanygroup.marketcapflimit % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_companycompanygroup SET
        organcode = p_organcode,
        comgroupcode = p_comgroupcode,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        marketcapflimit = p_marketcapflimit,
        MODIFIED_DATE = V_SYSDATE
    WHERE organcode = p_organcode;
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
    OPEN p_cursor FOR SELECT * from ttdn_companycompanygroup;
END;


PROCEDURE proc_getbyid
(
    p_organcode IN ttdn_companycompanygroup.organcode % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_COMPANYCOMPANYGROUP WHERE organcode = p_organcode;
END;
END;
/
