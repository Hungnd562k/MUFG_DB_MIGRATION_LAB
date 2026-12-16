CREATE OR REPLACE PACKAGE                             pkg_tllogbank AS
TYPE T_CURSOR IS REF CURSOR;
    --Insert TLLOGBANK Declaration---
    PROCEDURE InsertTLLOGBANK (

        p_TRANSCODE IN VARCHAR2,
        p_TRANSDATE IN DATE,
        p_TRANSTIME IN VARCHAR2,
        p_CCYCD IN VARCHAR2,
        p_TRANSDESC IN VARCHAR2,
        p_TRANSSTATUS IN VARCHAR2,
        p_AMOUNT IN NUMBER,
        p_SRCACCOUNT IN VARCHAR2,
        p_BANKSRCACCOUNT IN VARCHAR2,
        p_DSCACCOUNT IN VARCHAR2,
        p_BANKDSCACCOUNT IN VARCHAR2,
        p_ORGTRANSNUM IN VARCHAR2,
        p_TRANSNUM IN VARCHAR2,
        p_MAKERID IN VARCHAR2,
        p_CHECKERID IN VARCHAR2,
        p_SECUSERNAME IN VARCHAR2,
        p_SECUSERPASSWORD IN VARCHAR2,
        p_CHAR01 IN VARCHAR2,
        p_CHAR02 IN VARCHAR2,
        p_CHAR03 IN VARCHAR2,
        p_CHAR04 IN VARCHAR2,
        p_CHAR05 IN VARCHAR2,
        p_CHAR06 IN VARCHAR2,
        p_CHAR07 IN VARCHAR2,
        p_CHAR08 IN VARCHAR2,
        p_CHAR09 IN VARCHAR2,
        p_CHAR10 IN VARCHAR2,
        p_CHAR11 IN VARCHAR2,
        p_CHAR12 IN VARCHAR2,
        p_CHAR13 IN VARCHAR2,
        p_CHAR14 IN VARCHAR2,
        p_CHAR15 IN VARCHAR2,
        p_CHAR16 IN VARCHAR2,
        p_CHAR17 IN VARCHAR2,
        p_CHAR18 IN VARCHAR2,
        p_CHAR19 IN VARCHAR2,
        p_CHAR20 IN VARCHAR2,
        p_CHAR21 IN VARCHAR2,
        p_CHAR22 IN VARCHAR2,
        p_CHAR23 IN VARCHAR2,
        p_CHAR24 IN VARCHAR2,
        p_CHAR25 IN VARCHAR2,
        p_CHAR26 IN VARCHAR2,
        p_CHAR27 IN VARCHAR2,
        p_CHAR28 IN VARCHAR2,
        p_CHAR29 IN VARCHAR2,
        p_CHAR30 IN VARCHAR2,
        p_NUM01 IN NUMBER,
        p_NUM02 IN NUMBER,
        p_NUM03 IN NUMBER,
        p_NUM04 IN NUMBER,
        p_NUM05 IN NUMBER,
        p_NUM06 IN NUMBER,
        p_NUM07 IN NUMBER,
        p_NUM08 IN NUMBER,
        p_NUM09 IN NUMBER,
        p_NUM10 IN NUMBER
    );

    PROCEDURE PROC_CHECK_TRAN_STT
    (
      P_RETURN OUT NUMBER,
      P_ORGTRANNUM IN VARCHAR2

    );

END PKG_TLLOGBANK;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_tllogbank AS
    --Insert TLLOGBANK Body---
    PROCEDURE InsertTLLOGBANK (

        p_TRANSCODE IN VARCHAR2,
        p_TRANSDATE IN DATE,
        p_TRANSTIME IN VARCHAR2,
        p_CCYCD IN VARCHAR2,
        p_TRANSDESC IN VARCHAR2,
        p_TRANSSTATUS IN VARCHAR2,
        p_AMOUNT IN NUMBER,
        p_SRCACCOUNT IN VARCHAR2,
        p_BANKSRCACCOUNT IN VARCHAR2,
        p_DSCACCOUNT IN VARCHAR2,
        p_BANKDSCACCOUNT IN VARCHAR2,
        p_ORGTRANSNUM IN VARCHAR2,
        p_TRANSNUM IN VARCHAR2,
        p_MAKERID IN VARCHAR2,
        p_CHECKERID IN VARCHAR2,
        p_SECUSERNAME IN VARCHAR2,
        p_SECUSERPASSWORD IN VARCHAR2,
        p_CHAR01 IN VARCHAR2,
        p_CHAR02 IN VARCHAR2,
        p_CHAR03 IN VARCHAR2,
        p_CHAR04 IN VARCHAR2,
        p_CHAR05 IN VARCHAR2,
        p_CHAR06 IN VARCHAR2,
        p_CHAR07 IN VARCHAR2,
        p_CHAR08 IN VARCHAR2,
        p_CHAR09 IN VARCHAR2,
        p_CHAR10 IN VARCHAR2,
        p_CHAR11 IN VARCHAR2,
        p_CHAR12 IN VARCHAR2,
        p_CHAR13 IN VARCHAR2,
        p_CHAR14 IN VARCHAR2,
        p_CHAR15 IN VARCHAR2,
        p_CHAR16 IN VARCHAR2,
        p_CHAR17 IN VARCHAR2,
        p_CHAR18 IN VARCHAR2,
        p_CHAR19 IN VARCHAR2,
        p_CHAR20 IN VARCHAR2,
        p_CHAR21 IN VARCHAR2,
        p_CHAR22 IN VARCHAR2,
        p_CHAR23 IN VARCHAR2,
        p_CHAR24 IN VARCHAR2,
        p_CHAR25 IN VARCHAR2,
        p_CHAR26 IN VARCHAR2,
        p_CHAR27 IN VARCHAR2,
        p_CHAR28 IN VARCHAR2,
        p_CHAR29 IN VARCHAR2,
        p_CHAR30 IN VARCHAR2,
        p_NUM01 IN NUMBER,
        p_NUM02 IN NUMBER,
        p_NUM03 IN NUMBER,
        p_NUM04 IN NUMBER,
        p_NUM05 IN NUMBER,
        p_NUM06 IN NUMBER,
        p_NUM07 IN NUMBER,
        p_NUM08 IN NUMBER,
        p_NUM09 IN NUMBER,
        p_NUM10 IN NUMBER
    )
    AS
    V_RETURN NUMBER;
    BEGIN

        INSERT INTO TLLOGBANK (
            TRANSCODE,
            TRANSDATE,
            TRANSTIME,
            CCYCD,
            TRANSDESC,
            TRANSSTATUS,
            AMOUNT,
            SRCACCOUNT,
            BANKSRCACCOUNT,
            DSCACCOUNT,
            BANKDSCACCOUNT,
            ORGTRANSNUM,
            TRANSNUM,
            MAKERID,
            CHECKERID,
            SECUSERNAME,
            SECUSERPASSWORD,
            CHAR01,
            CHAR02,
            CHAR03,
            CHAR04,
            CHAR05,
            CHAR06,
            CHAR07,
            CHAR08,
            CHAR09,
            CHAR10,
            CHAR11,
            CHAR12,
            CHAR13,
            CHAR14,
            CHAR15,
            CHAR16,
            CHAR17,
            CHAR18,
            CHAR19,
            CHAR20,
            CHAR21,
            CHAR22,
            CHAR23,
            CHAR24,
            CHAR25,
            CHAR26,
            CHAR27,
            CHAR28,
            CHAR29,
            CHAR30,
            NUM01,
            NUM02,
            NUM03,
            NUM04,
            NUM05,
            NUM06,
            NUM07,
            NUM08,
            NUM09,
            NUM10
        )
        VALUES (

            p_TRANSCODE,
            p_TRANSDATE,
            p_TRANSTIME,
            p_CCYCD,
            p_TRANSDESC,
            p_TRANSSTATUS,
            p_AMOUNT,
            p_SRCACCOUNT,
            p_BANKSRCACCOUNT,
            p_DSCACCOUNT,
            p_BANKDSCACCOUNT,

            p_ORGTRANSNUM,
            p_TRANSNUM,
            p_MAKERID,
            p_CHECKERID,
            p_SECUSERNAME,
            p_SECUSERPASSWORD,
            p_CHAR01,
            p_CHAR02,
            p_CHAR03,
            p_CHAR04,
            p_CHAR05,
            p_CHAR06,
            p_CHAR07,
            p_CHAR08,
            p_CHAR09,
            p_CHAR10,
            p_CHAR11,
            p_CHAR12,
            p_CHAR13,
            p_CHAR14,
            p_CHAR15,
            p_CHAR16,
            p_CHAR17,
            p_CHAR18,
            p_CHAR19,
            p_CHAR20,
            p_CHAR21,
            p_CHAR22,
            p_CHAR23,
            p_CHAR24,
            p_CHAR25,
            p_CHAR26,
            p_CHAR27,
            p_CHAR28,
            p_CHAR29,
            p_CHAR30,
            p_NUM01,
            p_NUM02,
            p_NUM03,
            p_NUM04,
            p_NUM05,
            p_NUM06,
            p_NUM07,
            p_NUM08,
            p_NUM09,
            p_NUM10

        );

          BEGIN



            PKG_TS_GL_TRAN_TAX.PKG_TS_GL_TRAN_TAX_INSERT(p_ORGTRANSNUM, p_TRANSDATE, p_CHAR29, NULL, p_BANKSRCACCOUNT, p_BANKDSCACCOUNT,
            NVL(p_SRCACCOUNT, p_DSCACCOUNT), p_AMOUNT, 0, 0, p_ORGTRANSNUM, NULL, NULL, NULL, NULL, NULL, NULL, V_RETURN);

            EXCEPTION WHEN OTHERS THEN
            V_RETURN := -1;
        END;
    END InsertTLLOGBANK;


    PROCEDURE PROC_CHECK_TRAN_STT
    (
       P_RETURN OUT NUMBER,
       P_ORGTRANNUM IN VARCHAR2

    )
    IS
    V_COUNT NUMBER;
    BEGIN
      P_RETURN := 0;

      SELECT COUNT(0) INTO V_COUNT FROM
      (
       SELECT TRANSNUM FROM TLLOGBANKOUT A WHERE A.TRANSNUM = P_ORGTRANNUM AND A.TRANSSTATUS = 5
       UNION ALL
       SELECT TRANSNUM FROM TLLOGBANKOUTHIST A WHERE A.TRANSNUM = P_ORGTRANNUM AND A.TRANSSTATUS = 5
      );

      P_RETURN := V_COUNT;

     EXCEPTION
     WHEN OTHERS THEN
     P_RETURN := 0;
     RAISE;
    END;







END PKG_TLLOGBANK;
/
