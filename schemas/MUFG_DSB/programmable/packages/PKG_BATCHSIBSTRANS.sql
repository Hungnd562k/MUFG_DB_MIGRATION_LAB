CREATE OR REPLACE PACKAGE                             pkg_batchsibstrans AS
TYPE T_CURSOR IS REF CURSOR;
    --Insert BATCHSIBSTRANS Declaration---
    PROCEDURE InsertBATCHSIBSTRANS (
        p_ID IN NUMBER,
        p_TXNUM IN VARCHAR2,
        p_TRANSTIME IN VARCHAR2,
        p_REMARK IN VARCHAR2,
        p_TXCODE IN VARCHAR2,
        p_DORC IN VARCHAR2,
        p_AMOUNT IN NUMBER,
        p_STATUS IN VARCHAR2,
        p_ACCOUNT IN VARCHAR2
    );
    
END PKG_BATCHSIBSTRANS;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_batchsibstrans AS
    --Insert BATCHSIBSTRANS Body---
    PROCEDURE InsertBATCHSIBSTRANS (
        p_ID IN NUMBER,
        p_TXNUM IN VARCHAR2,
        p_TRANSTIME IN VARCHAR2,
        p_REMARK IN VARCHAR2,
        p_TXCODE IN VARCHAR2,
        p_DORC IN VARCHAR2,
        p_AMOUNT IN NUMBER,
        p_STATUS IN VARCHAR2,
        p_ACCOUNT IN VARCHAR2
    )
    AS
    BEGIN
        INSERT INTO BATCHSIBSTRANS (
            ID,
            TXNUM,
            TRANSTIME,
            REMARK,
            TXCODE,
            DORC,
            AMOUNT,
            STATUS,
            ACCOUNT
        )
        VALUES (
            p_ID,
            p_TXNUM,
            p_TRANSTIME,
            p_REMARK,
            p_TXCODE,
            p_DORC,
            p_AMOUNT,
            p_STATUS,
            p_ACCOUNT

        );      
    END InsertBATCHSIBSTRANS;
    
END PKG_BATCHSIBSTRANS;
/
