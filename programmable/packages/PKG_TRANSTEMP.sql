CREATE OR REPLACE PACKAGE                             pkg_transtemp AS
TYPE T_CURSOR IS REF CURSOR;
    --Insert TRANSTEMP Declaration---
    PROCEDURE InsertTRANSTEMP (
        p_ID IN VARCHAR2,
        p_TRANSNUM IN VARCHAR2,
        p_ACCOUNT IN VARCHAR2,
        p_AMOUNT IN NUMBER
    );
    
END PKG_TRANSTEMP;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_transtemp AS
    --Insert TRANSTEMP Body---
    PROCEDURE InsertTRANSTEMP (
        p_ID IN VARCHAR2,
        p_TRANSNUM IN VARCHAR2,
        p_ACCOUNT IN VARCHAR2,
        p_AMOUNT IN NUMBER
    )
    AS
    BEGIN
        INSERT INTO TRANSTEMP (
            ID,
            TRANSNUM,
            ACCOUNT,
            AMOUNT
        )
        VALUES (
            p_ID,
            p_TRANSNUM,
            p_ACCOUNT,
            p_AMOUNT

        );      
    END InsertTRANSTEMP;
    
END PKG_TRANSTEMP;
/
