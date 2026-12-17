CREATE OR REPLACE PACKAGE                             pkg_cmdauth AS
TYPE T_CURSOR IS REF CURSOR;
    --Insert CMDAUTH Declaration---
    PROCEDURE InsertCMDAUTH (
        p_AUTOID IN NUMBER,
        p_AUTHTYPE IN VARCHAR2,
        p_AUTHID IN VARCHAR2,
        p_CMDTYPE IN VARCHAR2,
        p_CMDCODE IN VARCHAR2,
        p_CMDALLOW IN VARCHAR2,
        p_STRAUTH IN VARCHAR2
    );
    
END PKG_CMDAUTH;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_cmdauth AS
    --Insert CMDAUTH Body---
    PROCEDURE InsertCMDAUTH (
        p_AUTOID IN NUMBER,
        p_AUTHTYPE IN VARCHAR2,
        p_AUTHID IN VARCHAR2,
        p_CMDTYPE IN VARCHAR2,
        p_CMDCODE IN VARCHAR2,
        p_CMDALLOW IN VARCHAR2,
        p_STRAUTH IN VARCHAR2
    )
    AS
    BEGIN
        INSERT INTO CMDAUTH (
            AUTOID,
            AUTHTYPE,
            AUTHID,
            CMDTYPE,
            CMDCODE,
            CMDALLOW,
            STRAUTH
        )
        VALUES (
            p_AUTOID,
            p_AUTHTYPE,
            p_AUTHID,
            p_CMDTYPE,
            p_CMDCODE,
            p_CMDALLOW,
            p_STRAUTH

        );      
    END InsertCMDAUTH;
    
END PKG_CMDAUTH;
/
