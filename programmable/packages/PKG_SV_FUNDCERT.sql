CREATE OR REPLACE PACKAGE                             pkg_sv_fundcert
  IS  TYPE TCURSOR IS REF CURSOR ;
/*------------------------------------------------------------------------------
OWNER: validate du lieu
------------------------------------------------------------------------------*/

   PROCEDURE PROC_CHECK_IMPORT_OWNER
    (
        P_FUNDOWNER IN VARCHAR2,--MA KH SH CCQ
        P_FULLNAME IN VARCHAR2,
        P_SEX IN  VARCHAR2 DEFAULT NULL,
        P_DOB IN  VARCHAR2 DEFAULT NULL,
        P_CUSTTYPE IN VARCHAR2,
        P_ADDRESS IN  VARCHAR2,
        P_TAXCODE IN VARCHAR2 DEFAULT NULL,
        P_PHONE IN  VARCHAR2 DEFAULT NULL,
        P_BANKNAME IN  VARCHAR2 ,
        P_BANKACCOUNT IN  VARCHAR2,
        P_IDCARDNO IN  VARCHAR2,
        P_IDCARDDATE IN  VARCHAR2 ,
        P_IDCARDISSUER IN  VARCHAR2,
        P_EMAIL IN  VARCHAR2 DEFAULT NULL,
        P_BATCH_ID IN  NUMBER,

        P_RETURN OUT NUMBER
    );

/*------------------------------------------------------------------------------
OWNER: import du lieu
------------------------------------------------------------------------------*/

    PROCEDURE PROC_IMPORT_OWNER
    (
        P_FUNDOWNER IN VARCHAR2,--MA KH SH CCQ
        P_FULLNAME IN VARCHAR2,
        P_SEX IN  VARCHAR2 DEFAULT NULL,
        P_DOB IN  VARCHAR2 DEFAULT NULL,
        P_CUSTTYPE IN VARCHAR2,
        P_ADDRESS IN  VARCHAR2,
        P_TAXCODE IN VARCHAR2 DEFAULT NULL,
        P_PHONE IN  VARCHAR2 DEFAULT NULL,
        P_BANKNAME IN  VARCHAR2 ,
        P_BANKACCOUNT IN  VARCHAR2,
        P_IDCARDNO IN  VARCHAR2,
        P_IDCARDDATE IN  VARCHAR2 ,
        P_IDCARDISSUER IN  VARCHAR2,
        P_EMAIL IN  VARCHAR2 DEFAULT NULL,
        P_BATCH_ID IN  NUMBER,

        P_BRID IN VARCHAR2,
        P_TLID IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

/*------------------------------------------------------------------------------
OWNER: GET LIST BY BATCH_ID
------------------------------------------------------------------------------*/
PROCEDURE PROC_GETBATCH_OWNER
(
    P_ID IN NUMBER,
    P_CURSOR OUT TCURSOR,
    P_DETAIL_CURSOR OUT TCURSOR
);

PROCEDURE PROC_IMPORT_OWNER_APPR
(
    P_ID IN NUMBER,
    P_FLAG IN VARCHAR2,
    P_TLID IN VARCHAR2,
    P_RETURN OUT NUMBER
);

/*------------------------------------------------------------------------------
TRANS: validate du lieu
------------------------------------------------------------------------------*/

   PROCEDURE PROC_CHECK_IMPORT_TRANS
    (
        P_AFACCTNO IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_INVESTOR_ACCT IN  VARCHAR2 DEFAULT NULL,
        P_FUNDOWNER IN  VARCHAR2 DEFAULT NULL,
        P_FIRST_TRAN IN NUMBER,
        P_TRANS_TYPE IN  VARCHAR2,
        P_AGENCY IN VARCHAR2 DEFAULT NULL,
        P_ISSUE_PRICE IN  NUMBER,
        P_NAV IN  NUMBER,
        P_NAV_UNIT IN  NUMBER,
        P_QUANTITY IN  NUMBER,
        P_AMOUNT IN  NUMBER,
        P_FUNDMANAGECMP_FEE IN  NUMBER,
        P_AGENCY_FEE IN  NUMBER,
        P_FUND_FEE IN  NUMBER,
        P_SALE_TAX IN  NUMBER,
        P_NOTE IN  VARCHAR2,
        P_BATCH_ID IN  NUMBER,

        P_RETURN OUT NUMBER
    );

/*------------------------------------------------------------------------------
TRANS: import du lieu
------------------------------------------------------------------------------*/

    PROCEDURE PROC_IMPORT_TRANS
    (
        P_AFACCTNO IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_INVESTOR_ACCT IN  VARCHAR2 DEFAULT NULL,
        P_FUNDOWNER IN  VARCHAR2 DEFAULT NULL,
        P_FIRST_TRAN IN NUMBER,
        P_TRANS_TYPE IN  VARCHAR2,
        P_AGENCY IN VARCHAR2 DEFAULT NULL,
        P_ISSUE_PRICE IN  NUMBER,
        P_NAV IN  NUMBER,
        P_NAV_UNIT IN  NUMBER,
        P_QUANTITY IN  NUMBER,
        P_AMOUNT IN  NUMBER,
        P_FUNDMANAGECMP_FEE IN  NUMBER,
        P_AGENCY_FEE IN  NUMBER,
        P_FUND_FEE IN  NUMBER,
        P_SALE_TAX IN  NUMBER,
        P_NOTE IN  VARCHAR2,
        P_BATCH_ID IN  NUMBER,

        P_BRID IN VARCHAR2,
        P_TLID IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

/*------------------------------------------------------------------------------
TRANS: GET LIST BY BATCH_ID
------------------------------------------------------------------------------*/
PROCEDURE PROC_GETBATCH_TRANS
(
    P_ID IN NUMBER,
    P_CURSOR OUT TCURSOR,
    P_DETAIL_CURSOR OUT TCURSOR
);

PROCEDURE PROC_IMPORT_TRANS_APPR
(
    P_ID IN NUMBER,
    P_FLAG IN VARCHAR2,
    P_TLID IN VARCHAR2,
    P_RETURN OUT NUMBER
);

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_sv_fundcert
IS


/*------------------------------------------------------------------------------
OWNER: validate du lieu
------------------------------------------------------------------------------*/
PROCEDURE PROC_CHECK_IMPORT_OWNER
    (
        P_FUNDOWNER IN VARCHAR2,--MA KH SH CCQ
        P_FULLNAME IN VARCHAR2,
        P_SEX IN  VARCHAR2 DEFAULT NULL,
        P_DOB IN  VARCHAR2 DEFAULT NULL,
        P_CUSTTYPE IN VARCHAR2,
        P_ADDRESS IN  VARCHAR2,
        P_TAXCODE IN VARCHAR2 DEFAULT NULL,
        P_PHONE IN  VARCHAR2 DEFAULT NULL,
        P_BANKNAME IN  VARCHAR2 ,
        P_BANKACCOUNT IN  VARCHAR2,
        P_IDCARDNO IN  VARCHAR2,
        P_IDCARDDATE IN  VARCHAR2 ,
        P_IDCARDISSUER IN  VARCHAR2,
        P_EMAIL IN  VARCHAR2 DEFAULT NULL,
        P_BATCH_ID IN  NUMBER,

        P_RETURN OUT NUMBER
    )
IS
        V_COUNT    number default 0;

BEGIN
P_RETURN := 0;


    BEGIN
        --check MA KH SO HUU da ton tai
        SELECT COUNT(1) INTO V_COUNT FROM sv_fundcert_owner a WHERE FUNDOWNER = P_FUNDOWNER AND NVL(DELETED, 0) = 0
        AND a.status IN ('A', 'N');
        if V_COUNT > 0 then
            P_RETURN:=-880400;
            return;
        end if;

        --check so CMND da ton tai
        SELECT COUNT(1) INTO V_COUNT FROM sv_fundcert_owner C WHERE C.IDCARDNO = P_IDCARDNO AND NVL(DELETED, 0) = 0
         AND C.status IN ('A', 'N');
         if V_COUNT > 0 then
            P_RETURN:=-880401;
            return;
        end if;

        --check taxcode da ton tai
        IF LENGTH(p_TAXCODE) > 0 THEN
            SELECT COUNT(1) INTO V_COUNT from sv_fundcert_owner A where TAXCODE  = P_TAXCODE AND NVL(DELETED, 0) = 0
             AND a.status IN ('A', 'N');
            IF V_COUNT > 0 THEN
                P_RETURN:=-440129; --dung chung vs modcode CFMAST =))
            END IF;
        END IF;


    EXCEPTION
        WHEN OTHERS THEN  RETURN;
    END;


EXCEPTION
    WHEN OTHERS THEN
    P_RETURN:=-1;
    PKG_LOG.LOGMSG('PROC_CHECK_IMPORT_OWNER TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
END;




/*------------------------------------------------------------------------------
OWNER: import du lieu
------------------------------------------------------------------------------*/
PROCEDURE PROC_IMPORT_OWNER
    (
        P_FUNDOWNER IN VARCHAR2,--MA KH SH CCQ
        P_FULLNAME IN VARCHAR2,
        P_SEX IN  VARCHAR2 DEFAULT NULL,
        P_DOB IN  VARCHAR2 DEFAULT NULL,
        P_CUSTTYPE IN VARCHAR2,
        P_ADDRESS IN  VARCHAR2,
        P_TAXCODE IN VARCHAR2 DEFAULT NULL,
        P_PHONE IN  VARCHAR2 DEFAULT NULL,
        P_BANKNAME IN  VARCHAR2 ,
        P_BANKACCOUNT IN  VARCHAR2,
        P_IDCARDNO IN  VARCHAR2,
        P_IDCARDDATE IN  VARCHAR2 ,
        P_IDCARDISSUER IN  VARCHAR2,
        P_EMAIL IN  VARCHAR2 DEFAULT NULL,
        P_BATCH_ID IN  NUMBER,

        P_BRID IN VARCHAR2,
        P_TLID IN VARCHAR2,
        P_RETURN OUT NUMBER
    )

IS
        v_BUSDATE date := f_busdate();
        V_TLNAME VARCHAR2(10):= '';
        V_SEX VARCHAR2(1) := 'O';

BEGIN
P_RETURN:=0;

    IF LENGTH(TRIM(P_SEX)) = 1 THEN
        V_SEX := P_SEX;
    END IF;

    SELECT TLNAME INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = p_TLID AND NVL(T.DELETED,0) = 0;

    INSERT INTO SV_FUNDCERT_OWNER (
        FUNDOWNER, FULLNAME, SEX, DOB, CUSTTYPE, ADDRESS, TAXCODE, PHONE,
        BANKNAME, BANKACCOUNT, IDCARDNO, IDCARDDATE, IDCARDISSUER, EMAIL, BATCH_ID, STATUS,
        CREATED_BY, CREATED_DATE, DELETED
    )
    VALUES
    (
        P_FUNDOWNER, P_FULLNAME, V_SEX, TO_DATE(P_DOB, 'DD/MM/YYYY'), P_CUSTTYPE, P_ADDRESS, P_TAXCODE, P_PHONE,
        P_BANKNAME, P_BANKACCOUNT, P_IDCARDNO,  TO_DATE(P_IDCARDDATE, 'DD/MM/YYYY'), P_IDCARDISSUER, P_EMAIL, P_BATCH_ID, 'N',
        V_TLNAME, v_BUSDATE, 0
    );


EXCEPTION
  WHEN OTHERS THEN
    P_RETURN:=-1;
      PKG_LOG.LOGMSG('PROC_IMPORT_OWNER TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;

/*------------------------------------------------------------------------------
OWNER: GET LIST BY BATCH_ID
------------------------------------------------------------------------------*/
PROCEDURE PROC_GETBATCH_OWNER
(
    P_ID IN NUMBER,
    P_CURSOR OUT TCURSOR,
    P_DETAIL_CURSOR OUT TCURSOR
)
IS
BEGIN
    OPEN P_CURSOR FOR
       SELECT UNIQUE A.BATCH_ID ,  A.CREATED_BY, A.CREATED_DATE, B.VN_CDCONTENT AS STATUS_NAME
       FROM SV_FUNDCERT_OWNER A
       LEFT JOIN ALLCODE B ON B.CDVAL = A.STATUS AND B.CDTYPE= 'SV_IMPORT_NAV' AND B.CDNAME = 'STATUS'  --muon tam status  =))
       WHERE A.BATCH_ID = P_ID AND NVL(A.DELETED, 0) = 0 AND A.STATUS IN ('N', 'R');
    OPEN P_DETAIL_CURSOR FOR SELECT A.* FROM SV_FUNDCERT_OWNER A WHERE A.BATCH_ID = P_ID and nvl(a.deleted, 0) = 0;
EXCEPTION
  WHEN OTHERS THEN
      PKG_LOG.LOGMSG('PROC_GETBATCH_OWNER TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;

/*------------------------------------------------------------------------------
OWNER: approve
------------------------------------------------------------------------------*/
PROCEDURE PROC_IMPORT_OWNER_APPR
(
    P_ID IN NUMBER,
    P_FLAG IN VARCHAR2,

    P_TLID IN VARCHAR2,
    P_RETURN OUT NUMBER
)
IS

    V_TLNAME VARCHAR2(10) :='';
    v_BUSDATE date := f_busdate();
BEGIN
    P_RETURN := 0;

    SELECT TLNAME INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = p_TLID AND NVL(T.DELETED,0) = 0;

    --c?p nh?t lo import
    UPDATE SV_FUNDCERT_OWNER  A  SET STATUS  = P_FLAG, APPROVED_BY = V_TLNAME, APPROVED_DATE = v_BUSDATE
    WHERE A.batch_id = P_ID AND NVL(A.DELETED, 0) = 0;

EXCEPTION
  WHEN OTHERS THEN
    P_RETURN := -1;
      PKG_LOG.LOGMSG('PROC_GETBATCH_OWNER TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;


/*------------------------------------------------------------------------------
TRANS: validate du lieu
------------------------------------------------------------------------------*/
PROCEDURE PROC_CHECK_IMPORT_TRANS
    (
        P_AFACCTNO IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_INVESTOR_ACCT IN  VARCHAR2 DEFAULT NULL,
        P_FUNDOWNER IN  VARCHAR2 DEFAULT NULL,
        P_FIRST_TRAN IN NUMBER,
        P_TRANS_TYPE IN  VARCHAR2,
        P_AGENCY IN VARCHAR2 DEFAULT NULL,
        P_ISSUE_PRICE IN  NUMBER,
        P_NAV IN  NUMBER,
        P_NAV_UNIT IN  NUMBER,
        P_QUANTITY IN  NUMBER,
        P_AMOUNT IN  NUMBER,
        P_FUNDMANAGECMP_FEE IN  NUMBER,
        P_AGENCY_FEE IN  NUMBER,
        P_FUND_FEE IN  NUMBER,
        P_SALE_TAX IN  NUMBER,
        P_NOTE IN  VARCHAR2,
        P_BATCH_ID IN  NUMBER,

        P_RETURN OUT NUMBER
    )
IS
        V_COUNT    number default 0;

BEGIN
P_RETURN := 0;


    BEGIN
        --check SO TK LUU KY
        SELECT COUNT(1) INTO V_COUNT FROM AFMAST WHERE AFACCTNO = P_AFACCTNO AND CIFTYPE = '004' AND NVL(DELETED, 0) = 0;
        if V_COUNT = 0 then
            P_RETURN:=-880402;
            return;
        end if;

        /*check so giao d?ch:
        cung s? tai kho?n
        + cung lo?i giao d?ch ( mua / ban )
        + cung ngay giao d?ch
        + cung l?n import( l?n d?u/ l?n ti?p ) d? co ch?a*/
        /*SELECT COUNT(1) INTO V_COUNT FROM sv_fundcert_trans C WHERE C.afacctno = P_AFACCTNO and c.txdate = TO_DATE(P_TXDATE, 'DD/MM/YYYY') AND C.trans_type = P_TRANS_TYPE AND C.first_trans = P_FIRST_TRAN  AND NVL(DELETED, 0) = 0;
         if V_COUNT > 0 then
            P_RETURN:=-880403;
            return;
        end if;*/

        --check fundowner
        SELECT COUNT(1) INTO V_COUNT FROM sv_fundcert_owner C WHERE C.fundowner = P_FUNDOWNER AND NVL(C.deleted, 0) = 0
        AND c.status IN ('N', 'A');
        if V_COUNT = 0 then
            P_RETURN:=-880404;
            return;
        end if;

    EXCEPTION
        WHEN OTHERS THEN  RETURN;
    END;


EXCEPTION
    WHEN OTHERS THEN
    P_RETURN:=-1;
    PKG_LOG.LOGMSG('PROC_CHECK_IMPORT_TRANS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
END;




/*------------------------------------------------------------------------------
TRANS: import du lieu
------------------------------------------------------------------------------*/
PROCEDURE PROC_IMPORT_TRANS
    (
        P_AFACCTNO IN VARCHAR2,
        P_TXDATE IN VARCHAR2,
        P_INVESTOR_ACCT IN  VARCHAR2 DEFAULT NULL,
        P_FUNDOWNER IN  VARCHAR2 DEFAULT NULL,
        P_FIRST_TRAN IN NUMBER,
        P_TRANS_TYPE IN  VARCHAR2,
        P_AGENCY IN VARCHAR2 DEFAULT NULL,
        P_ISSUE_PRICE IN  NUMBER,
        P_NAV IN  NUMBER,
        P_NAV_UNIT IN  NUMBER,
        P_QUANTITY IN  NUMBER,
        P_AMOUNT IN  NUMBER,
        P_FUNDMANAGECMP_FEE IN  NUMBER,
        P_AGENCY_FEE IN  NUMBER,
        P_FUND_FEE IN  NUMBER,
        P_SALE_TAX IN  NUMBER,
        P_NOTE IN  VARCHAR2,
        P_BATCH_ID IN  NUMBER,

        P_BRID IN VARCHAR2,
        P_TLID IN VARCHAR2,
        P_RETURN OUT NUMBER
    )

IS
        v_BUSDATE date := f_busdate();
        V_TLNAME VARCHAR2(10):= '';
        V_SEX VARCHAR2(1) := 'O';
        V_TRANID NUMBER;

BEGIN
P_RETURN:=0;

    SELECT TLNAME INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = p_TLID AND NVL(T.DELETED,0) = 0;
    SELECT SV_FUNDCERT_TRANS_SEQ.NEXTVAL INTO V_TRANID FROM DUAL;

    INSERT INTO SV_FUNDCERT_TRANS (
        TRANID, AFACCTNO, TXDATE, INVESTOR_ACCT, FUNDOWNER, FIRST_TRANS, TRANS_TYPE,
        AGENCY, ISSUE_PRICE, NAV, NAV_UNIT, QUANTITY, AMOUNT, FUNDMANAGECOMP_FEE, AGENCY_FEE, FUND_FEE,
        SALE_TAX, NOTES, BATCH_ID, STATUS,
        CREATED_BY, CREATED_DATE, DELETED
    )
    VALUES
    (
        V_TRANID, P_AFACCTNO, TO_DATE(P_TXDATE, 'DD/MM/YYYY'), P_INVESTOR_ACCT, P_FUNDOWNER, P_FIRST_TRAN, P_TRANS_TYPE,
        P_AGENCY, P_ISSUE_PRICE, P_NAV, P_NAV_UNIT, ROUND(P_QUANTITY,2), P_AMOUNT, P_FUNDMANAGECMP_FEE, P_AGENCY_FEE, P_FUND_FEE,
        P_SALE_TAX, P_NOTE, P_BATCH_ID, 'N',
        V_TLNAME, v_BUSDATE, 0
    );


EXCEPTION
  WHEN OTHERS THEN
    P_RETURN:=-1;
      PKG_LOG.LOGMSG('PROC_IMPORT_TRANS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;


/*------------------------------------------------------------------------------
TRANS: GET LIST BY BATCH_ID
------------------------------------------------------------------------------*/
PROCEDURE PROC_GETBATCH_TRANS
(
    P_ID IN NUMBER,
    P_CURSOR OUT TCURSOR,
    P_DETAIL_CURSOR OUT TCURSOR
)
IS
BEGIN
    OPEN P_CURSOR FOR
       SELECT UNIQUE A.BATCH_ID ,  A.CREATED_BY, A.CREATED_DATE, B.VN_CDCONTENT AS STATUS_NAME
       FROM SV_FUNDCERT_TRANS A
       LEFT JOIN ALLCODE B ON B.CDVAL = A.STATUS AND B.CDTYPE= 'SV_IMPORT_NAV' AND B.CDNAME = 'STATUS'  --muon tam status  =))
       WHERE A.BATCH_ID = P_ID AND NVL(A.DELETED, 0) = 0 AND A.STATUS IN ('N', 'R');
    OPEN P_DETAIL_CURSOR FOR SELECT A.* FROM SV_FUNDCERT_TRANS A WHERE A.BATCH_ID = P_ID and nvl(a.deleted, 0) = 0;


EXCEPTION
  WHEN OTHERS THEN
      PKG_LOG.LOGMSG('PROC_GETBATCH_TRANS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;


/*------------------------------------------------------------------------------
TRANS: approve
------------------------------------------------------------------------------*/
PROCEDURE PROC_IMPORT_TRANS_APPR
(
    P_ID IN NUMBER, --BATCH_ID
    P_FLAG IN VARCHAR2,
    P_TLID IN VARCHAR2,
    P_RETURN OUT NUMBER
)
IS
    V_TLNAME VARCHAR2(10) := '';
    v_BUSDATE date := f_busdate();
BEGIN
    P_RETURN := 0;

    SELECT TLNAME INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = p_TLID AND NVL(T.DELETED,0) = 0;

    --c?p nh?t lo import
    UPDATE SV_FUNDCERT_TRANS  A  SET STATUS  = P_FLAG, APPROVED_BY = V_TLNAME, APPROVED_DATE = v_BUSDATE
    WHERE A.batch_id = P_ID AND NVL(A.DELETED, 0) = 0;

    IF P_FLAG = 'A' THEN
        --tinh toan s? l??ng CCQ hi?n t?i theo t?ng ndt
        PKG_SV_FUND_MAST.PROC_CACL_FUND_MAST(P_RETURN, P_ID, V_TLNAME );
    END IF;


EXCEPTION
  WHEN OTHERS THEN
    P_RETURN := -1;
      PKG_LOG.LOGMSG('PROC_GETBATCH_OWNER TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;

   -- Enter further code below as specified in the Package spec.
END;
/
