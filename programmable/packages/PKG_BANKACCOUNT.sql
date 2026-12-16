CREATE OR REPLACE PACKAGE                             pkg_bankaccount AS
TYPE T_CURSOR IS REF CURSOR;
    --Insert BANKACCOUNT Declaration---
    PROCEDURE InsertBANKACCOUNT (
        p_ACCOUNTNO IN VARCHAR2,
        p_ACCOUNTNAME IN VARCHAR2,
        p_BALANCE IN NUMBER,
        p_CCYCD IN VARCHAR2,
        p_STATUS IN VARCHAR2
    );
    
END PKG_BANKACCOUNT;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_bankaccount AS
    --Insert BANKACCOUNT Body---
    PROCEDURE InsertBANKACCOUNT (
        p_ACCOUNTNO IN VARCHAR2,
        p_ACCOUNTNAME IN VARCHAR2,
        p_BALANCE IN NUMBER,
        p_CCYCD IN VARCHAR2,
        p_STATUS IN VARCHAR2
    )
    AS
    BEGIN
        INSERT INTO BANKACCOUNT (
            ACCOUNTNO,
            ACCOUNTNAME,
            BALANCE,
            CCYCD,
            STATUS
        )
        VALUES (
            p_ACCOUNTNO,
            p_ACCOUNTNAME,
            p_BALANCE,
            p_CCYCD,
            p_STATUS
        );      
    END InsertBANKACCOUNT;
    
END PKG_BANKACCOUNT;
/
