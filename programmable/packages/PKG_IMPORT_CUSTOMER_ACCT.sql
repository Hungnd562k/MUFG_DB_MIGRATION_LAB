CREATE OR REPLACE PACKAGE                             pkg_import_customer_acct
  IS
/*------------------------------------------------------------------------------
IMPORT FILE: TAO MOI KHACH HANG  + TAI KHOAN NOI BO ( B...... )
------------------------------------------------------------------------------*/

   PROCEDURE IMPORT_CUS_CHECKDATA
    (
        p_CIFNO in VARCHAR2, --CIF
        p_FULLNAME in VARCHAR2,--ten KH
        p_ADDRESS in  VARCHAR2,--D?a ch? HKTT
        p_IDCARDNO in  VARCHAR2,--CMND/HC/CCCD/DKDN
        p_IDCARDDATE in  VARCHAR2 ,--Ngay c?p
        p_IDCARDDUEDATE in  VARCHAR2 ,--Ngay h?t h?n
        p_IDCARDISSUER in  VARCHAR2,--N?i c?p
        p_CASHACCOUNT in  VARCHAR2,--S? TK
        p_SEX in  VARCHAR2 DEFAULT NULL,--Gi?i tinh
        p_PHONE in  VARCHAR2 DEFAULT NULL, --S? di?n tho?i
        p_EMAIL in  VARCHAR2 DEFAULT NULL,--Email
        p_DOB in  VARCHAR2 DEFAULT NULL,--Ngay sinh

        p_CIFTYPE IN VARCHAR2,--Lo?i KH
        p_IDTYPE IN VARCHAR2,--Lo?i gi?y t?
        p_PROINVESTOR IN VARCHAR2 DEFAULT NULL, --Nha d?u t? chuyen nghi?p  ( Y/N )

        p_REPCIFNO IN VARCHAR2 DEFAULT NULL, --CIF ng??i d?i di?n
        p_REPNAME IN VARCHAR2 DEFAULT NULL, --Ten ng??i d?i di?n
        p_REPIDCARDNO IN VARCHAR2 DEFAULT NULL, --CMND/HC/CCCD ng??i d?i di?n
        p_REPIDCARDISSUER IN VARCHAR2 DEFAULT NULL, --N?i c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDATE IN VARCHAR2 DEFAULT NULL, --Ngay c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDUEDATE IN VARCHAR2 DEFAULT NULL, --Ngay h?t h?n gi?y t? ng??i d?i di?n
        p_TAXCODE IN VARCHAR2 DEFAULT NULL, --M? s? thu? ng??i d?i di?n

        p_ICCFID IN VARCHAR2 DEFAULT NULL, --M? bi?u phi ap d?ng cho tai kho?n trai phi?u

       P_RETURN out number
    );

    PROCEDURE IMPORT_CUS_CREATE
    (
        p_CIFNO in VARCHAR2, --CIF
        p_FULLNAME in VARCHAR2,--ten KH
        p_ADDRESS in  VARCHAR2,--D?a ch? HKTT
        p_IDCARDNO in  VARCHAR2,--CMND/HC/CCCD/DKDN
        p_IDCARDDATE in  VARCHAR2 ,--Ngay c?p
        p_IDCARDDUEDATE in  VARCHAR2 ,--Ngay h?t h?n
        p_IDCARDISSUER in  VARCHAR2,--N?i c?p
        p_CASHACCOUNT in  VARCHAR2,--S? TK
        p_SEX in  VARCHAR2 DEFAULT NULL,--Gi?i tinh
        p_PHONE in  VARCHAR2 DEFAULT NULL, --S? di?n tho?i
        p_EMAIL in  VARCHAR2 DEFAULT NULL,--Email
        p_DOB in  VARCHAR2 DEFAULT NULL,--Ngay sinh

        p_CIFTYPE IN VARCHAR2,--Lo?i KH
        p_IDTYPE IN VARCHAR2,--Lo?i gi?y t?
        p_PROINVESTOR IN VARCHAR2 DEFAULT NULL, --Nha d?u t? chuyen nghi?p  ( Y/N )

        p_REPCIFNO IN VARCHAR2 DEFAULT NULL, --CIF ng??i d?i di?n
        p_REPNAME IN VARCHAR2 DEFAULT NULL, --Ten ng??i d?i di?n
        p_REPIDCARDNO IN VARCHAR2 DEFAULT NULL, --CMND/HC/CCCD ng??i d?i di?n
        p_REPIDCARDISSUER IN VARCHAR2 DEFAULT NULL, --N?i c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDATE IN VARCHAR2 DEFAULT NULL, --Ngay c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDUEDATE IN VARCHAR2 DEFAULT NULL, --Ngay h?t h?n gi?y t? ng??i d?i di?n
        p_TAXCODE IN VARCHAR2 DEFAULT NULL, --M? s? thu? ng??i d?i di?n

        p_ICCFID IN VARCHAR2 DEFAULT NULL, --M? bi?u phi ap d?ng cho tai kho?n trai phi?u

        p_PASSWORD IN VARCHAR2 DEFAULT NULL, -- Password tao useronle ( TKKH la to chuc: type 009 )

       p_BRID IN VARCHAR2,
       p_TLID IN VARCHAR2,

       P_RETURN out number
    );


END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_import_customer_acct
IS




/*------------------------------------------------------------------------------
validate du lieu
------------------------------------------------------------------------------*/
PROCEDURE IMPORT_CUS_CHECKDATA
    (
        p_CIFNO in VARCHAR2, --CIF
        p_FULLNAME in VARCHAR2,--ten KH
        p_ADDRESS in  VARCHAR2,--D?a ch? HKTT
        p_IDCARDNO in  VARCHAR2,--CMND/HC/CCCD/DKDN
        p_IDCARDDATE in  VARCHAR2 ,--Ngay c?p
        p_IDCARDDUEDATE in  VARCHAR2 ,--Ngay h?t h?n
        p_IDCARDISSUER in  VARCHAR2,--N?i c?p
        p_CASHACCOUNT in  VARCHAR2,--S? TK
        p_SEX in  VARCHAR2 DEFAULT NULL,--Gi?i tinh
        p_PHONE in  VARCHAR2 DEFAULT NULL, --S? di?n tho?i
        p_EMAIL in  VARCHAR2 DEFAULT NULL,--Email
        p_DOB in  VARCHAR2 DEFAULT NULL,--Ngay sinh

        p_CIFTYPE IN VARCHAR2,--Lo?i KH
        p_IDTYPE IN VARCHAR2,--Lo?i gi?y t?
        p_PROINVESTOR IN VARCHAR2 DEFAULT NULL, --Nha d?u t? chuyen nghi?p  ( Y/N )

        p_REPCIFNO IN VARCHAR2, --CIF ng??i d?i di?n
        p_REPNAME IN VARCHAR2, --Ten ng??i d?i di?n
        p_REPIDCARDNO IN VARCHAR2, --CMND/HC/CCCD ng??i d?i di?n
        p_REPIDCARDISSUER IN VARCHAR2, --N?i c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDATE IN VARCHAR2, --Ngay c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDUEDATE IN VARCHAR2 DEFAULT NULL, --Ngay h?t h?n gi?y t? ng??i d?i di?n
        p_TAXCODE IN VARCHAR2 DEFAULT NULL, --M? s? thu? ng??i d?i di?n

        p_ICCFID IN VARCHAR2 DEFAULT NULL, --M? bi?u phi ap d?ng cho tai kho?n trai phi?u

        P_RETURN out number
    )
IS
        V_COUNT    number default 0;

BEGIN
P_RETURN := 0;


    BEGIN
        --check so CIF da ton tai
        SELECT COUNT(1) INTO V_COUNT FROM CFMAST WHERE CIFNO = p_CIFNO AND NVL(DELETED, 0) = 0;
        if V_COUNT > 0 then
            P_RETURN:=-440124;
            return;
        end if;

        --check so giay to cung loai da ton tai
        SELECT COUNT(1) INTO V_COUNT FROM CFMAST C WHERE C.IDCARDNO = p_IDCARDNO AND C.IDTYPE = p_IDTYPE AND NVL(DELETED, 0) = 0;
         if V_COUNT > 0 then
            P_RETURN:=-440125;
            return;
        end if;

        --check mail exists : khi them tai khoan KH TC -> add USERONLINE
        IF p_CIFTYPE = '009' THEN
            IF LENGTH(TRIM(p_EMAIL)) = 0 THEN
                P_RETURN:=-440126;
            ELSE
                SELECT COUNT(1) INTO V_COUNT FROM USERONLINE C WHERE (C.email = p_EMAIL OR C.username = p_EMAIL) AND C.status = 'A' AND NVL(DELETED, 0) = 0;
                 if V_COUNT > 0 then
                    P_RETURN:=-440127;
                    return;
                end if;
            END IF;
        END IF;

        --check iccfid ph?i co trong db
        IF LENGTH(p_ICCFID) > 0 THEN
            SELECT COUNT(1) INTO V_COUNT FROM ICCFTYPE WHERE ICCFID  = p_ICCFID AND NVL(DELETED, 0) = 0;
            IF V_COUNT <= 0 THEN
                P_RETURN:=-440128;
            END IF;
        END IF;

        --check taxcode t?n t?i ch?a
        IF LENGTH(p_TAXCODE) > 0 THEN
            SELECT COUNT(1) INTO V_COUNT from cfmast where taxcode  = p_TAXCODE AND NVL(DELETED, 0) = 0;
            IF V_COUNT > 0 THEN
                P_RETURN:=-440129;
            END IF;
        END IF;


    EXCEPTION
        WHEN OTHERS THEN  RETURN;
    END;


EXCEPTION
    WHEN OTHERS THEN
    P_RETURN:=-1;
    PKG_LOG.LOGMSG('IMPORT_CUS_CHECKDATA TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
END;




/*------------------------------------------------------------------------------
insert khach hang + tai khoan: SD TRANSACTION
------------------------------------------------------------------------------*/
PROCEDURE IMPORT_CUS_CREATE
    (
        p_CIFNO in VARCHAR2, --CIF
        p_FULLNAME in VARCHAR2,--ten KH
        p_ADDRESS in  VARCHAR2,--D?a ch? HKTT
        p_IDCARDNO in  VARCHAR2,--CMND/HC/CCCD/DKDN
        p_IDCARDDATE in  VARCHAR2 ,--Ngay c?p
        p_IDCARDDUEDATE in  VARCHAR2 ,--Ngay h?t h?n
        p_IDCARDISSUER in  VARCHAR2,--N?i c?p
        p_CASHACCOUNT in  VARCHAR2,--S? TK
        p_SEX in  VARCHAR2 DEFAULT NULL,--Gi?i tinh
        p_PHONE in  VARCHAR2 DEFAULT NULL, --S? di?n tho?i
        p_EMAIL in  VARCHAR2 DEFAULT NULL,--Email
        p_DOB in  VARCHAR2 DEFAULT NULL,--Ngay sinh

        p_CIFTYPE IN VARCHAR2,--Lo?i KH
        p_IDTYPE IN VARCHAR2,--Lo?i gi?y t?
        p_PROINVESTOR IN VARCHAR2 DEFAULT NULL, --Nha d?u t? chuyen nghi?p  ( Y/N )

        p_REPCIFNO IN VARCHAR2 DEFAULT NULL, --CIF ng??i d?i di?n
        p_REPNAME IN VARCHAR2 DEFAULT NULL, --Ten ng??i d?i di?n
        p_REPIDCARDNO IN VARCHAR2 DEFAULT NULL, --CMND/HC/CCCD ng??i d?i di?n
        p_REPIDCARDISSUER IN VARCHAR2 DEFAULT NULL, --N?i c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDATE IN VARCHAR2 DEFAULT NULL, --Ngay c?p gi?y t? ng??i d?i di?n
        p_REPIDCARDDUEDATE IN VARCHAR2 DEFAULT NULL, --Ngay h?t h?n gi?y t? ng??i d?i di?n
        p_TAXCODE IN VARCHAR2 DEFAULT NULL, --M? s? thu? ng??i d?i di?n

        p_ICCFID IN VARCHAR2 DEFAULT NULL, --M? bi?u phi ap d?ng cho tai kho?n trai phi?u

        p_PASSWORD IN VARCHAR2 DEFAULT NULL, -- Password tao useronle ( TKKH la to chuc: type 009 )

       p_BRID IN VARCHAR2,
       p_TLID IN VARCHAR2,

       P_RETURN out number
    )

IS

        p_FAX   VARCHAR2 (20):= '';
        p_RECVSMS   VARCHAR2 (1) := 'Y';
        p_RECVEMAIL  VARCHAR2 (1) := 'Y';
        p_ONLINETRADING VARCHAR2 (1) := 'Y';
        p_BROKERID   VARCHAR2(10):= '';
        p_REPIDTYPE   VARCHAR2 (20):= '';
        p_REPADDRESS   VARCHAR2 (20):= '';
        p_REPPOSITION  VARCHAR2 (20):= '';
        p_REPEMAIL   VARCHAR2 (20):= '';
        p_REPPHONE   VARCHAR2 (20);
        P_APPROVEDATE DATE := trunc(sysdate);
        P_IS_OTHERBANK VARCHAR2 (3) := '0';
        p_PROVINCE  VARCHAR2 (2) := '00';
        p_COUNTRY  VARCHAR2 (5) := 'VN';
        p_DORF   VARCHAR2(2):='D'; -- D trong nuoc, F nuoc ngoai

        V_AFACCTID VARCHAR2(20) := '';
        V_AFACCTNO VARCHAR2(20) := '' ;
        v_BUSDATE date := f_busdate();
        V_TLNAME VARCHAR2(10):= '';

        V_COREBANK_USERNAME VARCHAR2(10) := 'DD110001';
        V_COREBANK_CLIENTNAME VARCHAR2(10) := 'DSBUSR';


BEGIN
P_RETURN:=0;

    IF p_CIFTYPE <> '001' THEN
        p_REPIDTYPE := '01'; -- d? t?m la cmnd v?i lo?i gi?y t? c?a ng??i d?i di?n
    END IF;

    SELECT TLNAME INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = p_TLID AND NVL(T.DELETED,0) = 0;

    /*PKG_LOG.LOGMSG('IMPORT: CIF: ' || p_CIFNO ||' FULLNAME: ' || p_FULLNAME||' ADDRESS: '|| p_ADDRESS||' PROVICE: '|| p_PROVINCE||' PHONE: '|| p_PHONE||' FAX: '|| p_FAX||' MAIL: '|| p_EMAIL||' TAXCODE: '||p_TAXCODE||' IDCARDNO: '|| TRIM(p_IDCARDNO)||' IDCARDISSUER: '|| p_IDCARDISSUER||
        ' IDCARDDATE: '|| to_date(p_IDCARDDATE, 'DD/MM/YYYY')||' CIFTYPE: '|| p_CIFTYPE||' BRID: '|| p_BRID||' DOB: '|| to_date(p_DOB, 'DD/MM/YYYY')||' DORF: '|| p_DORF||' COUNTRY: '|| p_COUNTRY||' IDTYPE: '|| p_IDTYPE||' STATUS: '|| 'A'||' CONTACTS: '|| p_ADDRESS||' DELETED: '|| 0||' CREATED_BY: '|| V_TLNAME||' CREATED_DATE: '|| P_APPROVEDATE || ' IS_OTHERBANK: '|| P_IS_OTHERBANK||' PROINVESTOR: '|| p_PROINVESTOR||' p_RECVSMS: '|| p_RECVSMS||' RECVEMAIL: '|| p_RECVEMAIL||' ONLINETRADING: '|| p_ONLINETRADING||
        ' BRID: '|| p_BRID||' BROKERID: '|| p_BROKERID||' REPCIFNO: '|| p_REPCIFNO||' REPNAME: '|| p_REPNAME||' REPIDTYPE: '|| p_REPIDTYPE||' REPIDCARDNO: '|| p_REPIDCARDNO||' REPIDCARDDATE: '|| to_date(p_REPIDCARDDATE, 'DD/MM/YYYY')||' REPIDCARDISSUER: '|| p_REPIDCARDISSUER||' REPADDRESS: '|| p_REPADDRESS||' REPPOSITION: '|| p_REPPOSITION||' REPEMAIL: '|| p_REPEMAIL||' REPPHONE: '|| p_REPPHONE||' IDCARDDUEDATE: '|| to_date(p_IDCARDDUEDATE, 'DD/MM/YYYY')||
        ' SEX: '|| p_SEX||' '||
        --'M'||' '||'01'||' '||'01'||
        ' RESIDENT: '|| '01'||' CELLPHONE: '|| p_PHONE||' SHORTNAME: '|| p_FULLNAME || ' USERONLINEPASS: ' || p_PASSWORD);*/

    INSERT INTO CFMAST (
        CIFNO, FULLNAME, ADDRESS, PROVINCE, PHONE, FAX, EMAIL, TAXCODE, IDCARDNO, IDCARDISSUER, IDCARDDATE ,CIFTYPE, BRID,
        DOB, DORF, COUNTRY, IDTYPE, STATUS, CONTACTS, DELETED, CREATED_BY, CREATED_DATE,  IS_OTHERBANK, PRO_INVEST, RECVSMS, RECVEMAIL, TRADINGONLINE,
        OPENBRID, BROKERID, REPCIFNO, REPNAME, REPIDTYPE, REPIDCARDNO, REPIDCARDDATE, REPIDCARDDUEDATE, REPIDCARDISSUER, REPADDRESS, REPPOSITION, REPEMAIL, REPPHONE, IDCARDDUEDATE,
        SEX,
        --MARITALSTATUS,EDUCATION,OCCUPATION,
        RESIDENT, CELLPHONE, SHORTNAME, LASTISSUERDATE
    )
    VALUES
    (
        p_CIFNO, p_FULLNAME, p_ADDRESS, p_PROVINCE, p_PHONE, p_FAX, p_EMAIL,p_TAXCODE, TRIM(p_IDCARDNO), p_IDCARDISSUER, to_date(p_IDCARDDATE,'DD/MM/YYYY'), p_CIFTYPE, p_BRID,
        to_date(p_DOB,'DD/MM/YYYY'), p_DORF, p_COUNTRY, p_IDTYPE, 'A', p_ADDRESS, 0, V_TLNAME, P_APPROVEDATE, P_IS_OTHERBANK, p_PROINVESTOR, p_RECVSMS, p_RECVEMAIL, p_ONLINETRADING,
        p_BRID, p_BROKERID, p_REPCIFNO, p_REPNAME, p_REPIDTYPE, p_REPIDCARDNO, to_date(p_REPIDCARDDATE,'DD/MM/YYYY'), to_date(p_REPIDCARDDUEDATE,'DD/MM/YYYY'), p_REPIDCARDISSUER, p_REPADDRESS, p_REPPOSITION, p_REPEMAIL, p_REPPHONE, to_date(p_IDCARDDUEDATE,'DD/MM/YYYY'),
        p_SEX,
        --'M','01','01',
        '01', p_PHONE, p_FULLNAME, TO_DATE(p_IDCARDDATE, 'dd/MM/yyyy')
    );

    -- INSERT VAO CFRAN
    INSERT INTO CFTRAN
    (
        TRANID, TXDATE, TXNUM, TLTXCD,
        BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKGRPID, CIFNO,
        TXDESC, DELETED, CREATED_BY, CREATED_DATE
    )
    SELECT CFTRAN_SEQ.NEXTVAL, trunc(sysdate), 'CIF.'|| TO_CHAR(CFTRAN_TXNUM_SEQ.NEXTVAL), '1101',
    trunc(sysdate), 2, 0, p_BRID, p_TLID, p_TLID, p_CIFNO,
    'Them m?i khach hang CIF:' || p_CIFNO, 0, V_TLNAME, trunc(sysdate) FROM dual;

    v_AFACCTID:= AFMAST_SEQ.NEXTVAL;
    v_AFACCTNO:= FUNC_GEN_AFNO();
    INSERT INTO AFMAST
    (
        AFACCTID, CIFNO, AFACCTNO, AFNAME, AFLEVEL, CIFTYPE, DORF, DORC, ICCFID, CASHACCOUNT,
        STATUS, NOTES, DELETED, CREATED_BY, CREATED_DATE, STMCYCLE, GL, ISINTENAL,
        AGENCYFEE, GLTYPE, LASTDATE, IDCARDNO, IDTYPE
    )
    VALUES
    (
        v_AFACCTID, p_CIFNO, v_AFACCTNO, p_FULLNAME, 1, p_CIFTYPE, p_DORF, 'C', p_ICCFID, p_CASHACCOUNT ,
        2, '' , 0, V_TLNAME, P_APPROVEDATE , 'W', 'N', 1,
        'Y', 1, v_BUSDATE, p_IDCARDNO, p_IDTYPE
    );

    INSERT INTO CIMAST (
        CIACCTID, AFACCTID, CCYCD, OPNDATE, CLSDATE,
        DORMDATE, LASTDATE, TRADEAMT, BLOCKAMT, SECUREDAMT, NETTINGAMT, RECEIVEAMT, CAAMT, AAMT, LOANAMT,
        TRUSTEDAMT, CRAMT, DRAMT, AVGBAL, BANKACCOUNT, BANKBAL, BANKHOLDBAL, DELETED, CREATED_BY,
        CREATED_DATE, MODIFIED_BY, MODIFIED_DATE,  ODRBLOCKAMT, SIBSSYN, ODOLBLOCKAMT, OVDF_LIMIT, OVDF_FR_DATE,
        OVDF_TO_DATE, OVDF_BLOCK, OVDF_REAL, OVDR_INDAY, OVERDRAFT, LAST_MODIFIED_DATE, LAST_MODIFIED_TIME,
        BUYSEC_BLOCKAMT, MORTAGEVALUE
    )
    VALUES(
        CIMAST_SEQ.NEXTVAL, v_AFACCTID, '00', v_BUSDATE, NULL,
        NULL, v_BUSDATE, 0, 0, 0, 0, 0, 0, 0, 0,
        0, 0, 0, 0, p_CASHACCOUNT, 0, 0, 0, V_TLNAME ,
        v_BUSDATE, NULL, NULL, NULL, NULL, NULL, 0, NULL, NULL, 0, 0, 0, 0, NULL, NULL,
        0, 0
    );

    --THEM USERONLLINE USERN=MAIL, PASS = SCMND DV LOAI KH LA TO CHUC
    IF p_CIFTYPE = '009' THEN
         INSERT INTO USERONLINE(
                                    ID, USERNAME, PASSWORD, ACTYPE, DELETED, IS_ACTIVE, CHANGEPASS, EMAIL,
                                    MONTH_REVENUE, BRID, COREBANK_USERNAME, COREBANK_CLIENTNAME, ISSUERTYPE, CIFNO,
                                    STATUS, CREATEBY, CREATEDATE, APPROVEBY, APPROVEDATE
                                )
                          VALUES(
                                    TLPROFILES_SEQ.NEXTVAL, p_EMAIL, p_PASSWORD, '13', 0, 1,'N', p_EMAIL,
                                    0, p_BRID, V_COREBANK_USERNAME, V_COREBANK_CLIENTNAME, 'Y', p_CIFNO,
                                    'A', V_TLNAME, trunc(sysdate), V_TLNAME, trunc(sysdate)
                                );
    END IF;


EXCEPTION
  WHEN OTHERS THEN
    P_RETURN:=-1;
      PKG_LOG.LOGMSG('IMPORT_CUS_CREATE TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
      ROLLBACK;
END;





   -- Enter further code below as specified in the Package spec.
END;
/
