CREATE OR REPLACE PACKAGE                             pkg_ts_open_acctno
  IS
    C_BRID_INVALID VARCHAR2(10) DEFAULT '-440101';-- MA CHI NHANH KHONG HO LE
    C_SEC_INVALID VARCHAR2(10) DEFAULT '-440102';-- MA CHUNG KHOAN CHUA KHAI BAO
    C_QTT_INVALID VARCHAR2(10) DEFAULT '-440103';--SO LUONG NAM GIU KHONG HOP LE
    C_BLOCK_INVALID VARCHAR2(10) DEFAULT '-440104';-- SO LUONG PHONG TO KHONG HOP LE
    C_MAXLENGTH_FULLNAME VARCHAR2(10) DEFAULT '-440105';-- TEN QUA DAI
    C_MAXLENG_IDCARDNO VARCHAR2(10) DEFAULT '-440106';--  QUA MAXLENGTH
    C_MAXLENG_CARDPLACE VARCHAR2(10) DEFAULT '-440107';--  QUA MAXLENGTH
    C_MAXLENG_ADDRESS VARCHAR2(10) DEFAULT '-440108';--  QUA MAXLENGTH
    C_MAXLENG_TELLNO VARCHAR2(10) DEFAULT '-440109';--  QUA MAXLENGTH
    C_MAXLENG_FAX VARCHAR2(10) DEFAULT '-440110';--  QUA MAXLENGTH
    C_MAXLENG_EMAIL VARCHAR2(10) DEFAULT '-440111';--  QUA MAXLENGTH
    C_MAXLENG_BANKACCOUNT VARCHAR2(10) DEFAULT '-440112';--  QUA MAXLENGTH
    C_MAXLENG_NGUOITHUHUONG VARCHAR2(10) DEFAULT '-440113';--  QUA MAXLENGTH
    C_MAXLENG_NOTES VARCHAR2(10) DEFAULT '-440114';--  QUA MAXLENGTH
    C_IDCARDNO_DUPLICATE VARCHAR2(10) DEFAULT '-440115';--    TRUNG IDCARDNO
    C_BANKACCOUNT_DUPLICATE VARCHAR2(10) DEFAULT '-440116';--  QUA TRUNG TAI KHOAN NGAN HANG
    C_IMPORT_DUPLICATE VARCHAR2(10) DEFAULT '-440117';--  TRUNG THONG TIN IMPORT
    C_AFMAST_DUPLICATE VARCHAR2(10) DEFAULT '-440118';--  KHACH HANG CHI DC PHEP MO 1 TAI KHOAN NOI BO
    C_AFBOND_INVALID_TRAN VARCHAR2(10) DEFAULT '-440119';--  GIAO DICH KHONG HOP LE
    C_TRUNGMATRAICHU VARCHAR2(10) DEFAULT '-440120';--  TRUNG MA TRAI CHU
    C_IDCARDNOKHONGKHOP VARCHAR2(10) DEFAULT '-440121';--  TRUNG MA TRAI CHU

    C_MAXLENG_FEEID VARCHAR2(10) DEFAULT '-440122';--  QUA MAXLENGTH
    C_FEEID_NOT_EXITS VARCHAR2(10) DEFAULT '-440123';--  NOT EXISTS

    C_BANKCODE VARCHAR2(10) DEFAULT 'MSB';-- MA NGAN HANG

PROCEDURE PROC_OPEN_TRADING_ACCOUNT
(
     P_CIFNO            IN VARCHAR2 ,
     P_FULLNAME         IN VARCHAR2 ,
     P_ADDRESS          IN VARCHAR2 ,
     P_PROVINCE         IN VARCHAR2 , --THANH PHO
     P_PHONE            IN VARCHAR2 ,
     P_FAX              IN VARCHAR2 ,
     P_EMAIL            IN VARCHAR2 ,
     P_IDTYPE           IN VARCHAR2 , --LOAI GIAY TO ,CMTND, BANG LAI
     P_IDCARDNO         IN VARCHAR2 , --SO CMTND
     P_IDCARDISSUER     IN VARCHAR2 , --NOI CAP
     P_IDCARDDATE       IN DATE     , --NGAY CAP
     P_IDCARDDUEDATE    IN DATE     , --NGAY HET HAN
     P_CIFTYPE          IN VARCHAR2 , --BIEU PHI
     P_BRID             IN VARCHAR2 , --CHI NHANH
     P_DORF             IN VARCHAR2 , --TRONG NUOC NUOC NGOAI
     P_COUNTRY          IN VARCHAR2 , --QUOC TICH
     P_CELLPHONE        IN VARCHAR2 ,
     P_CONTACTS         IN VARCHAR2 , --D/C LIEN HE
     P_SEX              IN VARCHAR2 , --GIOI TINH
     P_MARITALSTATUS    IN VARCHAR2 , --TINH TRANG HON NHAN
     P_BIRTHDAY         IN DATE     , --NGAY SINH
     P_REPCIFNO         IN VARCHAR2 , --SO CIF NGUOI DAI DIEN
     P_REPNAME          IN VARCHAR2 ,
     P_REPIDTYPE        IN VARCHAR2 , --LOAI GIAY TO DUNG CHO NGUOI DAI DIEN
     P_LASTISSUERDATE   IN DATE     , --NGAY CAP GAN NHAT CHO NGUOI DAI DIEN
     P_REPIDCARDNO      IN VARCHAR2 ,
     P_REPIDCARDISSUER  IN VARCHAR2 ,
     P_REPPOSITION      IN VARCHAR2 ,
     P_AUTHNUMBER       IN VARCHAR2 ,
     P_REPIDCARDDATE    IN DATE  ,
     P_REPIDCARDDUEDATE IN DATE  ,
     P_AUTHDUEDATE      IN DATE  ,
     /*P_FEETYPE          IN VARCHAR2 ,*/-- BIEU PHI KHAI BAO TRONG ICCTYPE BIEU PHI DEFAULT KHI MO TK ONLINE
     /*P_CASHACCOUNT      IN VARCHAR2 ,*/
     P_PRO_INVEST       IN VARCHAR2 , --NEW.NHA DAU TU CHUYEN NGHIEP, HAY KHONG CHUYEN P: CHUYEN NGHIEP, N: KHONG CHUYEN
     P_RECVSMS          IN VARCHAR2 , --NEW.DANG KY NHAN THONG BAO QUA SMS
     P_RECVEMAIL        IN VARCHAR2 , --NEW.DANG KY NHAN THONG BAO QUA EMAIL
     P_BROKERID         IN NUMBER  ,

     P_CREATED_BY       IN VARCHAR2 ,
     P_CREATED_DATE     IN DATE ,
     P_RETURN           OUT NUMBER
);


    PROCEDURE PROC_OPEN_AF_CI_ACCOUNT
    (
        P_CIFNO         IN VARCHAR2 ,
        P_FULLNAME      IN VARCHAR2 ,
        P_FEETYPE       IN VARCHAR2 ,
        P_CASHACCOUNT   IN VARCHAR2 ,
        P_IDCARDNO      IN VARCHAR2 ,
        P_CREATED_BY    IN VARCHAR2 ,
        P_CREATED_DATE  IN DATE  ,
        P_BRID          IN VARCHAR2  ,
        P_BUSDATE       IN DATE  ,
        P_IDTYPE        IN VARCHAR2 ,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PKG_IMPORT_ACCOUNT_APRV
        (
          P_TRANID               IN   NUMBER,
          P_APPROVE_BY           IN   VARCHAR2,
          P_APPROVE_DATE         IN   VARCHAR2 ,
          P_RETURN               OUT  NUMBER
        );

   PROCEDURE PKG_IMPORT_ACCOUNT_REJECT  (
      P_TRANID           IN   NUMBER,
      P_Reject_BY        IN   VARCHAR2,
      P_Reject_DATE      IN   VARCHAR2 ,
      P_RETURN           OUT  NUMBER
      );
      PROCEDURE PKG_CHECK_BEFORE_IMPORT
        (
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN VARCHAR2,
          P_RESTRICTED_QTTY     IN VARCHAR2,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_CREATED_BY          IN VARCHAR2,
          P_CREATED_DATE        IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_code          IN VARCHAR2 ,
          P_SALE_CODE           IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_RETURN              OUT VARCHAR2,
          P_ERROR_TEXT          OUT VARCHAR2,
          P_CHECKTYPE           IN VARCHAR2,
          P_CIFTYPE              IN VARCHAR2,
          P_BUYBB                IN VARCHAR2
        );


      PROCEDURE PKG_IMPORT_ACCOUNT_INSERT
        (
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN VARCHAR2,
          P_RESTRICTED_QTTY     IN VARCHAR2,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_CREATED_BY          IN VARCHAR2,
          P_CREATED_DATE        IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_code        IN VARCHAR2 ,
          P_SALE_CODE           IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_CIFTYPE             IN VARCHAR2,
          P_IDTYPE              IN VARCHAR2,
          P_IDCARDDUEDATE       IN date ,
          P_SEX                 IN VARCHAR2,
          P_DOB                 IN date ,
          P_REPNAME             IN VARCHAR2,
          P_REPIDCARDNO         IN VARCHAR2,
          P_REPIDCARDISSUER     IN VARCHAR2,
          P_REPIDCARDDATE       IN date,
          P_REPIDCARDDUEDATE    IN date,
          P_PRO_EXPDATE         IN date ,
          P_BUYDATE             IN date ,
          P_BUYBB               IN VARCHAR2,
          P_BB_COSTPRICE        IN number,
          P_TAXCODE             IN VARCHAR2,
          P_RETURN              OUT VARCHAR2
        );

      PROCEDURE PKG_IMPORT_ACCOUNT_UPDATE
        (
          P_TRANID              IN NUMBER,
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN NUMBER,
          P_RESTRICTED_QTTY     IN NUMBER,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_MODIFIED_BY         IN VARCHAR2,
          P_MODIFIED_DATE       IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_CODE        IN VARCHAR2 ,
          P_SALE_CODE           IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_CIFTYPE             IN VARCHAR2,
          P_IDTYPE              IN VARCHAR2,
          P_IDCARDDUEDATE       IN date ,
          P_SEX                 IN VARCHAR2,
          P_DOB                 IN date ,
          P_REPNAME             IN VARCHAR2,
          P_REPIDCARDNO         IN VARCHAR2,
          P_REPIDCARDISSUER     IN VARCHAR2,
          P_REPIDCARDDATE       IN date,
          P_REPIDCARDDUEDATE    IN date,
          P_PRO_EXPDATE         IN date ,
          P_BUYDATE             IN date ,
          P_BUYBB               IN VARCHAR2,
          P_BB_COSTPRICE        IN number,
          P_TAXCODE             IN VARCHAR2,
          P_RETURN              OUT VARCHAR2
        );

      PROCEDURE PKG_IMPORT_ACCOUNT_DELETE  (
      P_TRANID               IN   NUMBER,
      P_MODIFIED_BY          IN   VARCHAR2,
      P_MODIFIED_DATE        IN   VARCHAR2 ,
      P_RETURN               OUT  NUMBER
      );

   PROCEDURE PROC_GET_import_by_tranid
     ( p_tranid in number,
        P_CURSOR   OUT pkg_common.TCURSOR);
   function F_GET_ERR_DESCRIPTION  (   p_ERRNUM in number  ) return varchar2;

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_open_acctno
IS

    PROCEDURE PROC_OPEN_TRADING_ACCOUNT
    (
         P_CIFNO            IN VARCHAR2 ,
         P_FULLNAME         IN VARCHAR2 ,
         P_ADDRESS          IN VARCHAR2 ,
         P_PROVINCE         IN VARCHAR2 , --THANH PHO
         P_PHONE            IN VARCHAR2 ,
         P_FAX              IN VARCHAR2 ,
         P_EMAIL            IN VARCHAR2 ,
         P_IDTYPE           IN VARCHAR2 , --LOAI GIAY TO ,CMTND, BANG LAI
         P_IDCARDNO         IN VARCHAR2 , --SO CMTND
         P_IDCARDISSUER     IN VARCHAR2 , --NOI CAP
         P_IDCARDDATE       IN DATE     , --NGAY CAP
         P_IDCARDDUEDATE    IN DATE     , --NGAY HET HAN
         P_CIFTYPE          IN VARCHAR2 , --BIEU PHI
         P_BRID             IN VARCHAR2 , --CHI NHANH
         P_DORF             IN VARCHAR2 , --TRONG NUOC NUOC NGOAI
         P_COUNTRY          IN VARCHAR2 , --QUOC TICH
         P_CELLPHONE        IN VARCHAR2 ,
         P_CONTACTS         IN VARCHAR2 , --D/C LIEN HE
         P_SEX              IN VARCHAR2 , --GIOI TINH
         P_MARITALSTATUS    IN VARCHAR2 , --TINH TRANG HON NHAN
         P_BIRTHDAY         IN DATE     , --NGAY SINH
         P_REPCIFNO         IN VARCHAR2 , --SO CIF NGUOI DAI DIEN
         P_REPNAME          IN VARCHAR2 ,
         P_REPIDTYPE        IN VARCHAR2 , --LOAI GIAY TO DUNG CHO NGUOI DAI DIEN
         P_LASTISSUERDATE   IN DATE     , --NGAY CAP GAN NHAT CHO NGUOI DAI DIEN
         P_REPIDCARDNO      IN VARCHAR2 ,
         P_REPIDCARDISSUER  IN VARCHAR2 ,
         P_REPPOSITION      IN VARCHAR2 ,
         P_AUTHNUMBER       IN VARCHAR2 ,
         P_REPIDCARDDATE    IN DATE  ,
         P_REPIDCARDDUEDATE IN DATE  ,
         P_AUTHDUEDATE      IN DATE  ,
         /*P_FEETYPE          IN VARCHAR2 ,*/-- BIEU PHI KHAI BAO TRONG ICCTYPE BIEU PHI DEFAULT KHI MO TK ONLINE
         /*P_CASHACCOUNT      IN VARCHAR2 ,*/
         P_PRO_INVEST       IN VARCHAR2 , --NEW.NHA DAU TU CHUYEN NGHIEP, HAY KHONG CHUYEN P: CHUYEN NGHIEP, N: KHONG CHUYEN
         P_RECVSMS          IN VARCHAR2 , --NEW.DANG KY NHAN THONG BAO QUA SMS
         P_RECVEMAIL        IN VARCHAR2 , --NEW.DANG KY NHAN THONG BAO QUA EMAIL
         P_BROKERID         IN NUMBER  ,

         P_CREATED_BY       IN VARCHAR2 ,
         P_CREATED_DATE     IN DATE ,
         P_RETURN           OUT NUMBER
    )
    IS
        V_AFACCTID   NUMBER DEFAULT 0;
        V_CIMASTID   NUMBER ;
        V_AFACCTNO   VARCHAR2(16);
        V_CHECK_OPEN NUMBER ;
        V_NOT_EXITS  NUMBER DEFAULT 0;
        V_TRANID     NUMBER ;
        V_BUSDATE    DATE ;
      /*  V_IDTYPE     VARCHAR2(2) DEFAULT '';*/
        --DEFAULT MO LA DUYET LUON
        V_STATUS     VARCHAR2(1) DEFAULT 'A';
        V_FEETYPE    VARCHAR2(20)  ;

        V_REPIDCARDDATE      DATE    ;
        V_REPIDCARDDUEDATE   DATE    ;
        V_AUTHDUEDATE        DATE    ;

        V_MINDATE  VARCHAR(10) DEFAULT  '01/01/0001';
    BEGIN
        V_NOT_EXITS:=0 ;
        /*V_FEETYPE:= P_FEETYPE ;*/

        IF(TO_CHAR(P_REPIDCARDDATE,'DD/MM/YYYY')= V_MINDATE) THEN
            V_REPIDCARDDATE:=NULL ;
        END IF ;

        IF(TO_CHAR(P_REPIDCARDDUEDATE,'DD/MM/YYYY')= V_MINDATE) THEN
            V_REPIDCARDDUEDATE:=NULL ;
        END IF ;

        IF(TO_CHAR(P_AUTHDUEDATE,'DD/MM/YYYY')= V_MINDATE) THEN
            V_AUTHDUEDATE:=NULL ;
        END IF ;

       /* IF(P_FEETYPE IS NULL) THEN
            SELECT NVL(MAX(ICCFID),'_') INTO  V_FEETYPE FROM ICCFTYPE WHERE FEETYPE ='OPE'  AND ISDEFAULT ='Y' ;
        END IF;*/

        SELECT  TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_BUSDATE FROM SYSPARAMS WHERE   PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';

        SELECT COUNT(1) INTO  V_CHECK_OPEN FROM  CFMAST WHERE  CIFNO = P_CIFNO ;
        IF( V_CHECK_OPEN = V_NOT_EXITS) THEN
                -------------------CF-------------------
                INSERT INTO CFMAST  ( CIFNO,    FULLNAME,  ADDRESS, POSTCODE,  PROVINCE,  TAXCODE,  PHONE,  FAX, EMAIL,
                        IDCARDNO,  IDCARDISSUER,  TRADINGCODE,  CIFTYPE,  BRID, DORF,  COUNTRY,  IDTYPE,  STATUS,  IDCARDDATE,
                        IDCARDDUEDATE,  CELLPHONE,  CONTACTS,  SEX,  MARITALSTATUS, EDUCATION,  OCCUPATION,
                        RESIDENT,  DOB,  CAPITAL,  REPCIFNO,  REPNAME,  REPIDCARDNO, REPIDCARDISSUER, REPPOSITION,  AUTHNUMBER,REPIDCARDDATE,  REPIDCARDDUEDATE,
                        AUTHDUEDATE,  OCNO,  ACTIVETIME,  OCISSUER,  FMCIFNO, FUNDTYPE,  FUNDSCOPE,  INVESTCRITERIA,  BUSINESSLINE,
                        INVESTSCALE,  ISSUERID,  OCDATE,  NOTES,  DELETED,
                        CREATED_BY,  CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE, REPBIRTHDATE,   TRADINGDATE,  TRADINGISSUER,
                        LISENCESTS, INVESTERQTTY,  SHAREHOLDERDATE,  SURVEILLANCE,
                        CAPITALFINISH,  IS_OTHERBANK,  OPENBRID ,TRADINGONLINE,RECVSMS  , RECVEMAIL ,BROKERID ,REPIDTYPE ,LASTISSUERDATE  )
                VALUES( P_CIFNO,P_FULLNAME,P_ADDRESS,NULL,P_PROVINCE,NULL,P_PHONE,P_FAX,P_EMAIL,
                        P_IDCARDNO,P_IDCARDISSUER,NULL,P_CIFTYPE,P_BRID,P_DORF,P_COUNTRY,P_IDTYPE,V_STATUS,P_IDCARDDATE,
                        P_IDCARDDUEDATE, P_CELLPHONE,P_CONTACTS,P_SEX,P_MARITALSTATUS,'02','01' ,'01',P_BIRTHDAY,NULL,P_REPCIFNO,P_REPNAME,
                        P_REPIDCARDNO,P_REPIDCARDISSUER,P_REPPOSITION,P_AUTHNUMBER,  V_REPIDCARDDATE,V_REPIDCARDDUEDATE,
                        V_AUTHDUEDATE,NULL,NULL,NULL,NULL,NULL,'M','01','01','01',NULL,NULL,NULL,0,
                        P_CREATED_BY, P_CREATED_DATE,NULL,NULL, NULL, NULL,NULL,
                        'Y',NULL,NULL,'Y', NULL,0,NULL, 'Y', P_RECVSMS, P_RECVEMAIL , P_BROKERID , P_REPIDTYPE, P_LASTISSUERDATE);

                --GHI NHAN VAO CFTRAN
                SELECT CFTRAN_SEQ.NEXTVAL INTO V_TRANID FROM DUAL;
                INSERT INTO CFTRAN
                (
                     TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKGRPID, CHKID,
                     CIFNO, AFACCTID, TXDESC, DELETED, CREATED_BY, CREATED_DATE, IDCARDNO
                )
                VALUES (
                    V_TRANID, V_BUSDATE, 'CIF.' || V_TRANID, '1101', V_BUSDATE, 2, 0, P_BRID, P_CREATED_BY, NULL, P_CREATED_BY, P_CIFNO, NULL,
                    UNISTR('M\1EDE T\00C0I KHO\1EA2N KH\00C1CH H\00C0NG GIAO D\1ECACH TR\00C1I CH\1EE6 ') || P_CIFNO, 0, P_CREATED_BY, TO_DATE(V_BUSDATE, 'DD/MM/YYYY'),
                    P_IDCARDNO
                );
            END IF;


        -- PKG_TS_OPEN_ACCTNO.PROC_OPEN_AF_CI_ACCOUNT (P_CIFNO,P_FULLNAME,P_FEETYPE,P_CASHACCOUNT,P_IDCARDNO,P_CREATED_BY,P_CREATED_DATE,P_BRID,V_BUSDATE,V_IDTYPE,P_RETURN);

        --COMMIT;
          P_RETURN:=0;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG('PROC_OPEN_ACCOUNT:' || SUBSTR(SQLERRM,0,500)) ;
        P_RETURN:= -1;

    END;


    PROCEDURE PROC_OPEN_AF_CI_ACCOUNT
    (
        P_CIFNO         IN VARCHAR2 ,
        P_FULLNAME      IN VARCHAR2 ,
        P_FEETYPE       IN VARCHAR2 ,
        P_CASHACCOUNT   IN VARCHAR2 ,
        P_IDCARDNO      IN VARCHAR2 ,
        P_CREATED_BY    IN VARCHAR2 ,
        P_CREATED_DATE  IN DATE  ,
        P_BRID          IN VARCHAR2  ,
        P_BUSDATE       IN DATE  ,
        P_IDTYPE        IN VARCHAR2 ,
        P_RETURN OUT NUMBER
    )
    IS
        V_AFACCTID   NUMBER DEFAULT 0;
        V_CIMASTID   NUMBER ;
        V_AFACCTNO   VARCHAR2(16);
        V_CHECK_OPEN NUMBER ;
        V_NOT_EXITS  NUMBER DEFAULT 0;
        V_TRANID     NUMBER ;
        --DEFAULT MO LA DUYET LUON
    BEGIN
        V_NOT_EXITS:=0 ;
        --KIEM TRA XEM TAI KHOAN TIEN CO CHUA, DK RANG BUOC 1AF - 1CF
        SELECT NVL(MAX(A.AFACCTID),0) INTO   V_AFACCTID  FROM AFMAST A  INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO  AND  B.CIFNO =P_CIFNO;
        --DOI VS TK TIEN 1 SO CIF CUA KH CO THE MO NHIEU TAI KHOAN TIEN DE GIAO DICH
        SELECT COUNT(1) INTO  V_CHECK_OPEN FROM  CIMAST WHERE  AFACCTID = V_AFACCTID AND BANKACCOUNT =P_CASHACCOUNT ;

        IF(V_CHECK_OPEN=V_NOT_EXITS) THEN

            SELECT AFMAST_SEQ.NEXTVAL INTO V_AFACCTID FROM DUAL;

            SELECT FUNC_GEN_AFNO() INTO V_AFACCTNO FROM DUAL;

                        INSERT INTO AFMAST (AFACCTID,  CIFNO,  AFACCTNO,  AFNAME,  AFLEVEL,  AFTYPECD,
                                     CIFTYPE,  DORF,  DORC,  STMCYCLE,  MINBAL,  DORMDAY, ICCFID,
                                     REFAFACCTID,  TRUSTTERM,  FIRMID,
                                     CASHACCOUNT, LANGUAGE,  TRADETERM,  GL,
                                     LASTDATE,  STATUS,  NOTES,
                                     DELETED,  CREATED_BY,  CREATED_DATE,  MODIFIED_BY,
                                     MODIFIED_DATE,  IDTYPE,  IDCARDNO,  CONTRACTNO,  FROMDATE,
                                     TODATE,  ENTRUSTEDTYPE,  FIRSTVALUE,  SFRACCTNO,  STACCTNO,
                                     TRADINGCODE,  TRADINGDATE,  TRADINGISSUER,  FEAFACCTNO,
                                     AGENCYFEE,  OVERDRAFT,  GLTYPE,  TRADINGT0,  CFDTLID,
                                     ISINTENAL)
                        VALUES(V_AFACCTID,P_CIFNO,V_AFACCTNO,P_FULLNAME,1,NULL,'001','D','C','D',0,NULL,P_FEETYPE,NULL,NULL,NULL,P_CASHACCOUNT,
                            NULL,NULL,'N',
                            P_CREATED_DATE,'2','',0, P_CREATED_BY, P_CREATED_DATE,
                           NULL,NULL,'01',NULL,NULL,
                           NULL,  NULL,'01',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'Y','N',1,'N',0,0);

            SELECT CFTRAN_SEQ.NEXTVAL INTO V_TRANID FROM DUAL;
                       INSERT INTO CFTRAN
                       (
                         TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKGRPID, CHKID, CIFNO,
                         TXDESC, DELETED, CREATED_BY, CREATED_DATE, IDCARDNO, CASHACCOUNT, AFACCTID, IDTYPE
                       )
                       VALUES (
                       V_TRANID, P_BUSDATE, 'CIF.' || V_TRANID, '1102', P_BUSDATE, 2, 0, P_BRID, P_CREATED_BY, NULL, P_CREATED_BY, P_CIFNO,
                        UNISTR('M\1EDE T\00C0I KHO\1EA2N KH\00C1CH H\00C0NG GIAO D\1ECACH TR\00C1I CH\1EE6 ') || V_AFACCTNO, 0, P_CREATED_BY, TO_DATE(P_CREATED_DATE, 'DD/MM/YYYY'),
                        P_IDCARDNO, P_CASHACCOUNT, V_AFACCTID, P_IDTYPE
                       );

             SELECT CIMAST_SEQ.NEXTVAL INTO V_CIMASTID FROM DUAL;
                      INSERT INTO CIMAST (CIACCTID,  AFACCTID,  CCYCD,  OPNDATE,  CLSDATE,   DORMDATE,  LASTDATE,  TRADEAMT,  BLOCKAMT,  SECUREDAMT,  NETTINGAMT,  RECEIVEAMT,  CAAMT,  AAMT,  LOANAMT,
                            TRUSTEDAMT,  CRAMT,  DRAMT,  AVGBAL,  BANKACCOUNT,  BANKBAL,  BANKHOLDBAL,  DELETED,  CREATED_BY,
                            CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE,  ODRBLOCKAMT,  SIBSSYN,  ODOLBLOCKAMT,  OVDF_LIMIT,  OVDF_FR_DATE,
                            OVDF_TO_DATE,  OVDF_BLOCK,  OVDF_REAL,  OVDR_INDAY,  OVERDRAFT,  LAST_MODIFIED_DATE,  LAST_MODIFIED_TIME,
                            BUYSEC_BLOCKAMT)
                      VALUES(V_CIMASTID,V_AFACCTID,'00',P_CREATED_DATE,NULL,NULL,NULL,0,0,0,0,0,0,0,0,0,0,0,
                            0,P_CASHACCOUNT,0,0,0,P_CREATED_BY,P_CREATED_DATE,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,0,0,0,0,NULL,NULL,0);
        END IF ;

        P_RETURN:=1 ;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG('PROC_OPEN_AF_CI_ACCOUNT:' || SUBSTR(SQLERRM,0,500)) ;
        P_RETURN:= -1;
    END  ;

   PROCEDURE PKG_CHECK_BEFORE_IMPORT
        (
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN VARCHAR2,
          P_RESTRICTED_QTTY     IN VARCHAR2,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_CREATED_BY          IN VARCHAR2,
          P_CREATED_DATE        IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_code         IN VARCHAR2 ,
          P_SALE_CODE             IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_RETURN              OUT VARCHAR2,
          P_ERROR_TEXT          OUT VARCHAR2,
          P_CHECKTYPE           IN VARCHAR2,
          P_CIFTYPE              IN VARCHAR2,
          P_BUYBB                IN VARCHAR2
        )
    IS
         V_COUNT NUMBER;
         V_QTT              NUMBER DEFAULT 0;
         V_RESTRICTED_QTT   NUMBER DEFAULT 0;
         V_SECID            NUMBER;
         V_USERNAME         VARCHAR2(50);
         V_SECTYPE          VARCHAR2(10) ;
         V_CIFNO            VARCHAR2(20) DEFAULT '';
         V_CHECK_EXIST      NUMBER DEFAULT 0;
         V_CFIDCARDNO        VARCHAR2(50);
         V_ISSUEDQTTY    NUMBER;
         V_LOGQTTY    NUMBER;
         V_SEQTTY    NUMBER;
         v_tranqtty number ;
         v_2210_qtty number ;
         v_sum  number ;
    begin
         P_RETURN := 0;
         P_ERROR_TEXT:='OK';

        IF P_CHECKTYPE ='I'THEN
             SELECT COUNT(1) INTO V_COUNT FROM
           (  select OWNCODE from TS_CF_BOND_OWNER WHERE  OWNCODE =p_OWNERCODE AND  STATUS ='A' AND  DELETED =0
              union all
              select OWNCODE from import_bond_trans a WHERE  a.OWNCODE =p_OWNERCODE and   a.STATUS ='N' AND  a.DELETED =0 )   ;
             IF V_COUNT > 0 THEN
                 P_RETURN := C_TRUNGMATRAICHU;
                  P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_TRUNGMATRAICHU);
                 RETURN;
             END IF;
        END IF;


        IF P_CHECKTYPE ='I'THEN
            select count(1) into V_COUNT from import_bond_trans where SYMBOL = P_SYMBOL
            and PRODUCT_code  =P_PRODUCT_code and CIFNO = P_CIFNO and deleted =0 and status ='N';
            if V_COUNT >0 then
                P_RETURN:= -131010;
               P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(-131010);
                return;
            end if;
        END IF;
         V_CIFNO := P_CIFNO;



       /* SELECT A.TLNAME INTO V_USERNAME FROM TLPROFILES A WHERE A.TLID = P_CREATED_BY AND NVL(A.DELETED,0) = 0;
         -- CHECK CHI NHANH P_BRID
        SELECT COUNT(0) INTO V_COUNT FROM BRGRP A WHERE A.BRID = TRIM(P_BRID) AND NVL(A.DELETED,0) = 0;
        IF V_COUNT = 0 THEN
             P_RETURN := C_BRID_INVALID;
              P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_BRID_INVALID);
             RETURN;
        END IF;

        SELECT COUNT(0) INTO V_COUNT FROM BRGRP A WHERE A.BRID = TRIM(P_BRID_OPEN_ACCOUNT) AND NVL(A.DELETED,0) = 0 and status  ='A';
        IF V_COUNT = 0 THEN
             P_RETURN := C_BRID_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_BRID_INVALID);
             RETURN;
        END IF;*/

        -- KIEM TRA CHUNG KHOAN
        SELECT COUNT(0) INTO V_COUNT FROM SECURITIES A WHERE A.SYMBOL = TRIM(P_SYMBOL) AND NVL(A.DELETED,0) = 0;
        IF V_COUNT = 0 THEN
             P_RETURN := C_SEC_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_SEC_INVALID);
             RETURN;
        END IF;

         -- LAY SECID
        SELECT A.SECID, TYPE  INTO V_SECID, V_SECTYPE   FROM SECURITIES A WHERE A.SYMBOL = TRIM(P_SYMBOL) AND NVL(A.DELETED,0) = 0;
        IF V_SECTYPE NOT IN ('032', '031', '022', '021', '034', '033', '014', '035', '013', '012', '011')  THEN
             P_RETURN := C_SEC_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_SEC_INVALID);
             RETURN;
        END IF;


         --KIEM TRA KL NHAP VAO CO DUNG DANG SO KO?
        BEGIN
          V_QTT := TO_NUMBER(P_QUANTITY);
        EXCEPTION WHEN OTHERS THEN
             P_RETURN := C_QTT_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_QTT_INVALID);
             RETURN;
        END;
         --KIEM TRA KL NHAP VAO CO DUNG DANG SO KO?
        BEGIN
          V_RESTRICTED_QTT := TO_NUMBER(P_RESTRICTED_QTTY);
        EXCEPTION WHEN OTHERS THEN
             P_RETURN := C_BLOCK_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_BLOCK_INVALID);
             RETURN;
        END;

        IF V_QTT < 0  THEN
             P_RETURN := C_QTT_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_QTT_INVALID);
             RETURN;
        END IF;

        IF  V_RESTRICTED_QTT <  0 THEN
             P_RETURN := C_BLOCK_INVALID;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_BLOCK_INVALID);
             RETURN;
        END IF;

        IF V_QTT + V_RESTRICTED_QTT <= 0 THEN
            P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_QTT_INVALID);
             P_RETURN := C_QTT_INVALID;
             RETURN;
        END IF;

        IF LENGTH (P_FULLNAME) > 400 THEN
          P_RETURN := C_MAXLENGTH_FULLNAME ;
          P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENGTH_FULLNAME);
          RETURN;
        END IF;

        IF LENGTH (P_IDCARDNO) > 50 THEN
          P_RETURN := C_MAXLENG_IDCARDNO  ;
          P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_IDCARDNO);
          RETURN;
        END IF;

        if nvl(P_FEEID ,'__')<> '__' then
            SELECT  COUNT(1) INTO  V_CHECK_EXIST    FROM ICCFTYPE  WHERE  UPPER(ICCFID)  =  UPPER(P_FEEID)  and status = 'A' and deleted = 0 ;
            --KIEM TRA XEM CO KO DA
            IF V_CHECK_EXIST =0  THEN
              P_RETURN := C_FEEID_NOT_EXITS  ;
              P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_FEEID_NOT_EXITS);
              RETURN;
            END IF;
        end if;



        IF LENGTH (P_CARDPLACE) > 100 THEN
          P_RETURN := C_MAXLENG_CARDPLACE  ;
          P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_CARDPLACE);
          RETURN;
        END IF;

        IF LENGTH (P_ADDRESS) > 400 THEN
         P_RETURN := C_MAXLENG_ADDRESS ;
         P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_ADDRESS);
         RETURN;
        END IF;

        IF LENGTH (P_TELNO) > 50 THEN
          P_RETURN := C_MAXLENG_TELLNO  ;
           P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_TELLNO);
          RETURN;
        END IF;

        IF LENGTH (P_FAX) > 50 THEN
         P_RETURN := C_MAXLENG_FAX;
         P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_FAX);
         RETURN;
        END IF;

        IF LENGTH (P_EMAIL) > 100 THEN
            P_RETURN := C_MAXLENG_EMAIL ;
            P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_EMAIL);
            RETURN;
        END IF;

        IF LENGTH (P_BANKACCOUNT) > 50 THEN
         P_RETURN := C_MAXLENG_BANKACCOUNT ;
         P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_BANKACCOUNT);
         RETURN;
        END IF;

        IF LENGTH (P_NOTES) > 200 THEN
         P_RETURN := C_MAXLENG_NOTES ;
         P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_MAXLENG_NOTES);
         RETURN;
        END IF;

        IF NOT(P_CIFTYPE IN ( '010',  '009') AND P_BUYBB ='N')  THEN
            SELECT COUNT(0) INTO V_COUNT FROM ts_product A WHERE  a.code= P_PRODUCT_code   and a.status='A';
            IF V_COUNT = 0 THEN
                 P_RETURN := '-130009';
                 P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION('-130009');
                 RETURN;
            END IF;
        END IF;



         if nvl(P_SALE_CODE,'__')<> '__' then
             SELECT COUNT(0) INTO V_COUNT FROM ts_broker A WHERE  a.STAFF_CODE= P_SALE_CODE and a.deleted=0  and a.status='A';
                IF V_COUNT = 0 THEN
                     P_RETURN := '-131013';
                     P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION('-131013');
                     RETURN;
                END IF;
         end if;



       /*  SELECT  COUNT(0) INTO V_COUNT  FROM CFMAST A WHERE A.CIFNO = p_CIFNO    AND A.DELETED = 0;
         if V_COUNT  >0 then
              SELECT A.IDCARDNO INTO V_CFIDCARDNO  FROM CFMAST A WHERE A.CIFNO = p_CIFNO    AND A.DELETED = 0;
               IF UPPER(P_IDCARDNO) <> UPPER( V_CFIDCARDNO) THEN
                P_RETURN := PKG_AFBOND.C_IDCARDNOKHONGKHOP;
                 P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(PKG_AFBOND.C_IDCARDNOKHONGKHOP);
               RETURN;
              END IF;
         end if;*/

          -- KIEM TRA IDCARD NO
        SELECT COUNT(0) INTO V_COUNT FROM CFMAST A WHERE A.IDCARDNO = TRIM(P_IDCARDNO) AND A.CIFNO <> TRIM(V_CIFNO);
        IF V_COUNT > 0 THEN
             P_RETURN := C_IDCARDNO_DUPLICATE;
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION(C_IDCARDNO_DUPLICATE);
             RETURN;
        END IF;
       SELECT ISSUEDQTTY ,CIRCULATIONQTTY INTO V_ISSUEDQTTY ,V_SEQTTY FROM SECURITIES WHERE SYMBOL =P_SYMBOL;   
        select nvl(sum(qtty),0) into v_logqtty from import_bond_qtty_temp a where a.symbol = P_SYMBOL and approved ='N';
        select nvl(sum(quantity) , 0) into v_tranqtty from import_bond_trans a where symbol =P_SYMBOL and a.status='N' and deleted = 0;
        select nvl(sum(transfer_qtty) , 0) into v_2210_qtty from ts_setran a where  tltxcd = '2210' and symbol =P_SYMBOL and a.status='N' and deleted = 0;

         v_sum:= P_QUANTITY + v_logqtty + v_seqtty + v_tranqtty + v_2210_qtty ;
         PKG_LOG.LOGMSG( ' v_sum:'||v_sum || ',v_issuedqtty:'||v_issuedqtty);
        if v_sum > v_issuedqtty then
             P_RETURN := '-131014';
             P_ERROR_TEXT:= F_GET_ERR_DESCRIPTION('-131014');
             RETURN;
        end if;
       insert into import_bond_qtty_temp a ( a.symbol,a.qtty,a.approved,a.OWNCODE)
        values(P_SYMBOL,P_QUANTITY,'N',P_OWNERCODE);
    EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
            PKG_LOG.LOGMSG('PKG_CHECK_BEFORE_IMPORT:' || SUBSTR(SQLERRM,0,500)) ;
            P_RETURN:= -1;
    END;



     PROCEDURE PKG_IMPORT_ACCOUNT_INSERT
        (
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN VARCHAR2,
          P_RESTRICTED_QTTY     IN VARCHAR2,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_CREATED_BY          IN VARCHAR2,
          P_CREATED_DATE        IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_CODE        IN VARCHAR2 ,
          P_SALE_CODE           IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_CIFTYPE             IN VARCHAR2,
          P_IDTYPE              IN VARCHAR2,
          P_IDCARDDUEDATE       IN DATE ,
          P_SEX                 IN VARCHAR2,
          P_DOB                 IN DATE ,
          P_REPNAME             IN VARCHAR2,
          P_REPIDCARDNO         IN VARCHAR2,
          P_REPIDCARDISSUER     IN VARCHAR2,
          P_REPIDCARDDATE       IN DATE,
          P_REPIDCARDDUEDATE    IN DATE,
          P_PRO_EXPDATE         IN DATE ,
          P_BUYDATE             IN DATE ,
          P_BUYBB               IN VARCHAR2,
          P_BB_COSTPRICE        IN number,
          P_TAXCODE             IN VARCHAR2,
          P_RETURN              OUT VARCHAR2
        )
    IS
    V_COUNT NUMBER;
    v_busdate date;
    v_IDCARDDUEDATE  date;
    v_REPIDCARDDATE date ;
    v_REPIDCARDDUEDATE date ;
    v_buy_date      date;
    v_PRO_EXPDATE_temp     DATE ;
    begin


    if TO_CHAR(P_IDCARDDUEDATE,'dd/mm/rrrr') ='01/01/0001' then

        v_IDCARDDUEDATE := to_date( '01/01/2099','dd/mm/rrrr');
    else
        v_IDCARDDUEDATE:=P_IDCARDDUEDATE;
    end if;

    if TO_CHAR(P_REPIDCARDDATE,'dd/mm/rrrr') ='01/01/0001' then

        v_REPIDCARDDATE :=to_date( P_CARDDATE,'dd/mm/rrrr');
    else
        v_REPIDCARDDATE := P_REPIDCARDDATE;
    end if;

     if TO_CHAR(P_REPIDCARDDUEDATE,'dd/mm/rrrr') ='01/01/0001' then

        v_REPIDCARDDUEDATE := v_IDCARDDUEDATE;
     else
        v_REPIDCARDDUEDATE := P_REPIDCARDDUEDATE;
    end if;

     if TO_CHAR(P_BUYDATE,'dd/mm/rrrr') <> '01/01/0001' and  TO_CHAR(P_BUYDATE,'dd/mm/rrrr') <> '01/01/1900' then
      v_buy_date := P_BUYDATE;
      else
       v_buy_date := to_date ('01/01/1900','dd/mm/rrrr');
     end if;

      if TO_CHAR(P_PRO_EXPDATE,'dd/mm/rrrr') <> '01/01/0001' and  TO_CHAR(P_PRO_EXPDATE,'dd/mm/rrrr') <> '01/01/1900' then
         v_PRO_EXPDATE_temp := P_PRO_EXPDATE;
      else
         v_PRO_EXPDATE_temp := to_date ('01/01/1900','dd/mm/rrrr');
     end if;

         SELECT COUNT(1) INTO V_COUNT FROM
       (  select OWNCODE from TS_CF_BOND_OWNER WHERE  OWNCODE =p_OWNERCODE AND  STATUS ='A' AND  DELETED =0
          union all
          select OWNCODE from import_bond_trans a WHERE  a.OWNCODE =p_OWNERCODE and   a.STATUS ='N' AND  a.DELETED =0 )   ;
         IF V_COUNT > 0 THEN
             P_RETURN := C_TRUNGMATRAICHU;
             RETURN;
         END IF;

        SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_BUSDATE FROM SYSPARAMS A WHERE A.PARAMNAME LIKE 'BUSDATE';
        INSERT INTO import_bond_trans ( TRANID,TXDATE,TXNUM,STATUS,OWNCODE,SYMBOL,FULLNAME,IDCARDNO,CARDPLACE,CARDDATE,ADDRESS,TELNO,
                    FAX,EMAIL,BANKACCOUNT,BRID_OPEN_ACCOUNT,QUANTITY,RESTRICTED_QTTY,BRID,NOTES,CIFNO,
                    PASSWORD_ENCRYPT,PRODUCT_code,sale_code ,PRO_INVEST,BANKDEFAULT,FEEID,DELETED,CREATED_BY,CREATED_DATE ,
                    CIFTYPE,IDTYPE,IDCARDDUEDATE,SEX,DOB, REPNAME,REPIDCARDNO,REPIDCARDISSUER,REPIDCARDDATE,REPIDCARDDUEDATE,
                    PRO_EXPDATE,BUYDATE,BUYBB, BB_COSTPRICE,taxcode
                    )
        VALUES      (
                     SEQ_IMPORT_TRAIPHIEU_TRANS.NEXTVAL,V_BUSDATE,NULL,'N',P_OWNERCODE, P_SYMBOL,P_FULLNAME,P_IDCARDNO,P_CARDPLACE,to_date(P_CARDDATE,'dd/mm/rrrr'),
                     P_ADDRESS,P_TELNO, P_FAX,P_EMAIL,P_BANKACCOUNT,nvl(P_BRID_OPEN_ACCOUNT,P_BRID),P_QUANTITY,P_RESTRICTED_QTTY,P_BRID,P_NOTES,
                     P_CIFNO, P_PASSWORD_ENCRYPT,P_PRODUCT_code,P_SALE_CODE ,P_PRO_INVEST,P_BANKDEFAULT,P_FEEID ,0,P_CREATED_BY, to_date(P_CREATED_DATE,'dd/mm/rrrr'),
                     P_CIFTYPE,P_IDTYPE,v_IDCARDDUEDATE,P_SEX,P_DOB, P_REPNAME,P_REPIDCARDNO,P_REPIDCARDISSUER,v_REPIDCARDDATE,
                     v_REPIDCARDDUEDATE,v_PRO_EXPDATE_temp,V_BUY_DATE,P_BUYBB,P_BB_COSTPRICE,p_taxcode);
        P_RETURN :=0;
    EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
            PKG_LOG.LOGMSG('PKG_IMPORT_ACCOUNT_INSERT:' || SUBSTR(SQLERRM,0,500)) ;
            P_RETURN:= -1;
    END;

     PROCEDURE PKG_IMPORT_ACCOUNT_UPDATE
        (
          P_TRANID              IN NUMBER,
          P_OWNERCODE           IN VARCHAR2,
          P_SYMBOL              IN VARCHAR2,
          P_FULLNAME            IN VARCHAR2,
          P_IDCARDNO            IN VARCHAR2,
          P_CARDPLACE           IN VARCHAR2,
          P_CARDDATE            IN VARCHAR2,
          P_ADDRESS             IN VARCHAR2,
          P_TELNO               IN VARCHAR2,
          P_FAX                 IN VARCHAR2,
          P_EMAIL               IN VARCHAR2,
          P_BANKACCOUNT         IN VARCHAR2,
          P_BRID_OPEN_ACCOUNT   IN VARCHAR2,
          P_QUANTITY            IN NUMBER,
          P_RESTRICTED_QTTY     IN NUMBER,
          P_BRID                IN VARCHAR2,
          P_NOTES               IN VARCHAR2,
          P_MODIFIED_BY          IN VARCHAR2,
          P_MODIFIED_DATE        IN VARCHAR2,
          P_CIFNO               IN VARCHAR2,
          P_PASSWORD_ENCRYPT    IN VARCHAR2,
          P_PRODUCT_CODE          IN VARCHAR2 ,
          P_SALE_CODE             IN VARCHAR2 ,
          P_PRO_INVEST          IN VARCHAR2 ,
          P_BANKDEFAULT         IN VARCHAR2 ,
          P_FEEID               IN VARCHAR2 ,
          P_CIFTYPE             IN VARCHAR2,
          P_IDTYPE              IN VARCHAR2,
          P_IDCARDDUEDATE       IN date ,
          P_SEX                 IN VARCHAR2,
          P_DOB                 IN date ,
          P_REPNAME             IN VARCHAR2,
          P_REPIDCARDNO         IN VARCHAR2,
          P_REPIDCARDISSUER     IN VARCHAR2,
          P_REPIDCARDDATE       IN date,
          P_REPIDCARDDUEDATE    IN date,
          P_PRO_EXPDATE         IN date ,
          P_BUYDATE             IN date ,
          P_BUYBB               IN VARCHAR2,
          P_BB_COSTPRICE        IN number,
           P_TAXCODE             IN VARCHAR2,
          P_RETURN              OUT VARCHAR2
        )
    IS
    V_COUNT NUMBER;
    v_busdate date;
    begin
        select count(1) into V_COUNT from import_bond_trans where  TRANID =P_TRANID and deleted =0 and status ='N';
        if V_COUNT <= 0 then
            P_RETURN:= -131012;
            return;
        end if;
        SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_BUSDATE FROM SYSPARAMS A WHERE A.PARAMNAME LIKE 'BUSDATE';
        update import_bond_trans set OWNCODE =P_OWNERCODE ,SYMBOL =P_SYMBOL,FULLNAME=P_FULLNAME,IDCARDNO=P_IDCARDNO,
               CARDPLACE=P_CARDPLACE,CARDDATE=TO_DATE(P_CARDDATE,'DD/MM/RRRR') ,ADDRESS=P_ADDRESS,TELNO=P_TELNO, FAX=P_FAX,EMAIL=P_EMAIL,BANKACCOUNT=P_BANKACCOUNT,
               BRID_OPEN_ACCOUNT=P_BRID_OPEN_ACCOUNT,QUANTITY=P_QUANTITY, RESTRICTED_QTTY=P_RESTRICTED_QTTY,BRID=P_BRID,NOTES=P_NOTES,
               CIFNO=P_CIFNO, PASSWORD_ENCRYPT=P_PASSWORD_ENCRYPT,PRODUCT_code=P_PRODUCT_CODE, SALE_code= P_SALE_CODE,PRO_INVEST=P_PRO_INVEST,
               BANKDEFAULT=P_BANKDEFAULT,FEEID=P_FEEID, MODIFIED_BY=P_MODIFIED_BY, MODIFIED_DATE  =to_date(P_MODIFIED_DATE,'dd/mm/rrrr'),
               CIFTYPE = P_CIFTYPE,IDTYPE= P_IDTYPE,IDCARDDUEDATE = P_IDCARDDUEDATE,SEX = P_SEX,DOB = P_DOB,REPNAME = P_REPNAME, REPIDCARDNO= P_REPIDCARDNO,
                REPIDCARDISSUER= P_REPIDCARDISSUER, REPIDCARDDATE= P_REPIDCARDDATE, REPIDCARDDUEDATE= P_REPIDCARDDUEDATE,PRO_EXPDATE = P_PRO_EXPDATE,
                BUYDATE = P_BUYDATE,BUYBB = P_BUYBB,BB_COSTPRICE= P_BB_COSTPRICE, taxcode = p_taxcode
        WHERE TRANID = P_TRANID AND STATUS ='N';

    P_RETURN:=0;
    EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
            PKG_LOG.LOGMSG('PKG_IMPORT_ACCOUNT_UPDATE:' || SUBSTR(SQLERRM,0,500)) ;
            P_RETURN:= -1;
    END;

     PROCEDURE PKG_IMPORT_ACCOUNT_DELETE  (
      P_TRANID               IN   NUMBER,
      P_MODIFIED_BY          IN   VARCHAR2,
      P_MODIFIED_DATE        IN   VARCHAR2 ,
      P_RETURN               OUT  NUMBER
      )
    IS
        V_COUNT  NUMBER;
    begin
    select count(1) into V_COUNT from import_bond_trans where  TRANID =P_TRANID and deleted =0 and status ='N';
        if V_COUNT <= 0 then
            P_RETURN:= -131012;
            return;
        end if;
    update import_bond_trans set DELETED =0, MODIFIED_BY=P_MODIFIED_BY,
           MODIFIED_DATE  =to_date (P_MODIFIED_DATE,'dd/mm/rrrr') WHERE TRANID = P_TRANID AND STATUS ='N';
    EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
            PKG_LOG.LOGMSG('PKG_IMPORT_ACCOUNT_DELETE:' || SUBSTR(SQLERRM,0,500)) ;
            P_RETURN:= -1;
    END;


      PROCEDURE PKG_IMPORT_ACCOUNT_REJECT  (
      P_TRANID           IN   NUMBER,
      P_Reject_BY        IN   VARCHAR2,
      P_Reject_DATE      IN   VARCHAR2 ,
      P_RETURN           OUT  NUMBER
      )
    IS
        V_COUNT  NUMBER;
    begin
    select count(1) into V_COUNT from import_bond_trans where  TRANID =P_TRANID and deleted =0 and status ='N';
        if V_COUNT <=0 then
            P_RETURN:= -131012;
            return;
        end if;
    update import_bond_trans set STATUS ='J', REJECT_BY=P_Reject_BY, REJECT_DATE  = to_date(P_Reject_DATE,'dd/mm/rrrr') WHERE TRANID = P_TRANID AND STATUS ='N';
    P_RETURN := 0;
    EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
            PKG_LOG.LOGMSG('PKG_IMPORT_ACCOUNT_DELETE:' || SUBSTR(SQLERRM,0,500)) ;
            P_RETURN:= -1;
    END;

    PROCEDURE PKG_IMPORT_ACCOUNT_APRV
        (
          P_TRANID               IN   NUMBER,
          P_APPROVE_BY           IN   VARCHAR2,
          P_APPROVE_DATE         IN   VARCHAR2 ,
          P_RETURN               OUT  NUMBER
        )
    IS
         V_COUNT            NUMBER;
         V_OWNERCODE        VARCHAR2(100);
         V_SYMBOL           VARCHAR2(50);
         V_FULLNAME         VARCHAR2(100);
         V_IDCARDNO         VARCHAR2(20);
         V_CARDPLACE        VARCHAR2(100);
         V_CARDDATE         DATE;
         V_ADDRESS          VARCHAR2(200);
         V_TELNO            VARCHAR2(20);
         V_FAX              VARCHAR2(20);
         V_EMAIL            VARCHAR2(50);
         V_BANKACCOUNT      VARCHAR2(20);
         V_BRID_OPEN_ACCOUNT VARCHAR2(20);
         V_QUANTITY         NUMBER DEFAULT 0;
         V_RESTRICTED_QTTY  NUMBER DEFAULT 0;
         V_BRID             VARCHAR2(20);
         V_NOTES            VARCHAR2(100);
         V_PASSWORD_ENCRYPT VARCHAR2(200);
         V_PRODUCT_ID       number := 0;
         V_PRODUCT_CODE     VARCHAR2(20);
         V_SALE_CODE        VARCHAR2(20);
         V_SALE_ID          VARCHAR2(20):= '' ;
         V_PRO_INVEST       VARCHAR2(10);

         V_BANKDEFAULT      VARCHAR2(20);
         V_FEEID            VARCHAR2(20);

         V_AFACCTID         NUMBER DEFAULT 0;
         V_ICCFID           VARCHAR2(100) ;

         V_RESTRICTED_QTT   NUMBER DEFAULT 0;
         V_SECID            NUMBER;
         V_AFACCTNO         VARCHAR2(20);

         V_BUSDATE          DATE := F_BUSDATE;
         V_TRANID           NUMBER;
         V_USERNAME         VARCHAR2(50);
         V_IDTYPE           VARCHAR2(2) DEFAULT '01';
         V_SECTYPE          VARCHAR2(10) ;
         V_CFIDCARDNO       VARCHAR2(100);

         V_CIFNO            VARCHAR2(20) DEFAULT '';
         V_OWNCODE          VARCHAR2(20);
         V_PRE_FIX          VARCHAR2(20) ;
         V_SEQ              NUMBER DEFAULT 0 ;

         V_TS_SEMAST_ID     NUMBER DEFAULT 0 ;
         V_STATUS           VARCHAR2(1) DEFAULT 'A' ;
         V_CHECK_EXIST      NUMBER DEFAULT 0;

         --2020.07.25

         V_CIFTYPE          VARCHAR2(3);
         V_IDCARDDUEDATE    date ;
         v_SEX              VARCHAR2(5);
         v_DOB              date ;
         v_REPNAME          VARCHAR2(500);
         v_REPIDCARDNO      VARCHAR2(50);
         v_REPIDCARDISSUER  VARCHAR2(100);
         v_REPIDCARDDATE    date ;
         v_REPIDCARDDUEDATE  date ;
         v_PRO_EXPDATE      date ;
         v_PRO_EXPDATE_temp   date ;
         v_BUYDATE          date ;
         v_BUYBB            VARCHAR2(1);
         V_CATA_ID          NUMBER ;
         v_taxcode          varchar2(100);

         V_BANKCODE     VARCHAR2(100);
         V_CITAD_CODE   VARCHAR2(50);
         V_CFDORF       VARCHAR2(10);
         V_PHONE        VARCHAR2(50) ;
         V_CELLPHONE    VARCHAR2(50) ;

        V_CFBON_CF     VARCHAR2(10) :='CT';
        V_PHONE_BOND   VARCHAR2(50);
        V_PRIOR        NUMBER ;
        V_BB_COSTPRICE NUMBER ;

        v_RETURN_ERROR VARCHAR2(200);
        v_OUT_IS_STANDARD VARCHAR2(200);
        v_OUT_PRO_EXPDATE date ;
        v_OUT_PRO_AMOUNT_TMP NUMBER;
        v_OUT_PRO_RIGHT_AMOUNT_TMP NUMBER;
        v_OUT_PRO_TAXAMOUNT NUMBER;
        v_PERIOD  NUMBER;
        V_BUY_DATE_temp date;

         V_CHECKEXITS  NUMBER := -1;
       v_loop number := 0 ;
    BEGIN
        /*pkg_log.LOGMSG('BEGIN P_TRANID:'||P_TRANID);*/

      SELECT COUNT(1) INTO V_COUNT FROM IMPORT_BOND_TRANS WHERE  TRANID =P_TRANID AND DELETED =0 AND STATUS ='N';
        IF V_COUNT < 0 THEN
            P_RETURN:= -131012;
            ROLLBACK ;
            RETURN;
        END IF;



        SELECT OWNCODE,SYMBOL,FULLNAME,IDCARDNO,CARDPLACE,CARDDATE,ADDRESS,TELNO,
                    FAX,EMAIL,BANKACCOUNT,BRID_OPEN_ACCOUNT,QUANTITY,RESTRICTED_QTTY,BRID,NOTES,CIFNO,
                    PASSWORD_ENCRYPT,PRODUCT_CODE,SALE_CODE ,PRO_INVEST,BANKDEFAULT,FEEID,CIFTYPE,IDTYPE,IDCARDDUEDATE,SEX,DOB,
                    REPNAME,REPIDCARDNO,REPIDCARDISSUER,REPIDCARDDATE,REPIDCARDDUEDATE,PRO_EXPDATE,BUYDATE,BUYBB,BB_COSTPRICE,TAXCODE
        INTO V_OWNERCODE,V_SYMBOL,V_FULLNAME,V_IDCARDNO,V_CARDPLACE,V_CARDDATE,V_ADDRESS,V_TELNO,
                    V_FAX,V_EMAIL,V_BANKACCOUNT,V_BRID_OPEN_ACCOUNT,V_QUANTITY,V_RESTRICTED_QTTY,V_BRID,V_NOTES,V_CIFNO,
                    V_PASSWORD_ENCRYPT,V_PRODUCT_CODE,V_SALE_CODE ,V_PRO_INVEST,V_BANKDEFAULT,V_FEEID,V_CIFTYPE,V_IDTYPE,V_IDCARDDUEDATE,v_SEX,v_DOB,
                    v_REPNAME,v_REPIDCARDNO,v_REPIDCARDISSUER,v_REPIDCARDDATE,v_REPIDCARDDUEDATE,v_PRO_EXPDATE_temp,V_BUY_DATE_temp,v_BUYBB,V_BB_COSTPRICE,v_TAXCODE
          FROM IMPORT_BOND_TRANS  WHERE  TRANID =P_TRANID AND DELETED =0 AND STATUS ='N';


        if TO_CHAR(v_PRO_EXPDATE_temp ,'dd/mm/rrrr') <> '01/01/1900' and TO_CHAR(v_PRO_EXPDATE_temp ,'dd/mm/rrrr') <> '01/01/0001' then
          v_PRO_EXPDATE:= v_PRO_EXPDATE_temp;
        end if ;

         if TO_CHAR(V_BUY_DATE_temp ,'dd/mm/rrrr') <> '01/01/1900' and TO_CHAR(V_BUY_DATE_temp ,'dd/mm/rrrr') <> '01/01/0001' then
         v_BUYDATE := V_BUY_DATE_temp;
        end if ;


        IF NOT(v_CIFTYPE IN ( '010',  '009') AND v_BUYBB ='N')  THEN
            BEGIN
            SELECT PRODUCTID ,PERIOD INTO V_PRODUCT_ID ,V_PRIOR FROM TS_PRODUCT WHERE CODE= V_PRODUCT_CODE;
            EXCEPTION WHEN OTHERS THEN
                ROLLBACK ;
                P_RETURN:= -770083;
              RETURN  ;
            END;
        end if;


        SELECT COUNT(0)  INTO V_COUNT FROM CFMAST A WHERE A.CIFNO =  V_CIFNO AND NVL(A.DELETED,0) = 0;
        -- KIEM TRA CFMAST CO DL LIEU CHUA


        IF V_COUNT = 0  THEN

            if nvl(V_SALE_CODE,'__') <> '__' then
                 BEGIN
                      select id into V_SALE_ID from useronline a where a.staff_code =  V_SALE_CODE and status ='A' and deleted =0;
                EXCEPTION WHEN OTHERS THEN
                ROLLBACK ;
                    V_SALE_ID:='';
                  RETURN  ;
                END;

            end if ;


          -- CHUA CO THI INSERT CFMAST
           INSERT INTO CFMAST ( CIFNO, FULLNAME, ADDRESS, PROVINCE, PHONE,CellPhone, FAX, EMAIL,
           IDCARDNO, IDCARDISSUER ,  IDCARDDATE ,CIFTYPE, BRID,
           DORF, COUNTRY, IDTYPE, STATUS,  CONTACTS, DELETED, CREATED_BY , CREATED_DATE,  IS_OTHERBANK,
           IDCARDDUEDATE,SEX,DOB,REPNAME,REPIDCARDNO,REPIDCARDISSUER,REPIDCARDDATE,REPIDCARDDUEDATE , TAXCODE,
           MARITALSTATUS , EDUCATION, OCCUPATION, RESIDENT , CAPITAL ,  FUNDSCOPE ,INVESTCRITERIA,
           BUSINESSLINE , INVESTSCALE , LISENCESTS , SURVEILLANCE , OPENBRID , TRADINGONLINE ,REPIDTYPE,
           RECVSMS , RECVEMAIL , NOTES,BROKERID, PRO_INVEST

           --THEM MOI 25.07.2020 , V_CIFTYPE
           --, SEX ,IDCARDDUEDATE ,DOB  ,PRO_INVEST ,TAXCODE
           )
           VALUES
           (
            V_CIFNO, V_FULLNAME, V_ADDRESS, '00', V_TELNO,V_TELNO, V_FAX, V_EMAIL,  TRIM(V_IDCARDNO), V_CARDPLACE ,
            V_CARDDATE ,V_CIFTYPE , '11', 'D', 'VN', V_IDTYPE, 'A', V_ADDRESS,
            0, P_APPROVE_BY ,TO_DATE(P_APPROVE_DATE, 'DD/MM/YYYY')  , 0,V_IDCARDDUEDATE,V_SEX,V_DOB
            ,V_REPNAME,V_REPIDCARDNO,V_REPIDCARDISSUER,V_REPIDCARDDATE,V_REPIDCARDDUEDATE ,v_TAXCODE,
            'S' , '01' ,'01' ,'01' ,  0 , 'M', '01' ,'01' ,'01'  ,'Y' ,'N' ,11,'Y','01' ,'Y','Y' , ' CONVERT SSI',V_SALE_ID,V_PRO_INVEST
           );

        --SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_BUSDATE FROM SYSPARAMS A WHERE A.PARAMNAME LIKE 'BUSDATE';
           -- INSERT CFTRAN
           SELECT CFTRAN_SEQ.NEXTVAL INTO V_TRANID FROM DUAL;
           INSERT INTO CFTRAN
           (
              TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
              OVRSTS, BRID, TLID, CHKGRPID, CHKID,
              CIFNO, AFACCTID,
              TXDESC, DELETED, CREATED_BY, CREATED_DATE,
              IDCARDNO, CASHACCOUNT
           )
           VALUES (
               V_TRANID, V_BUSDATE, 'CIF.' || V_TRANID, '1101', V_BUSDATE, 2,
               0, V_BRID, P_APPROVE_BY, NULL, P_APPROVE_BY, V_CIFNO, NULL,
               'IMPORT KHACH HANG TRAI PHIEU CIF:' || V_CIFNO, 0, P_APPROVE_BY,  TO_DATE(P_APPROVE_DATE, 'DD/MM/YYYY'),
               V_IDCARDNO, V_BANKACCOUNT
           );
        /* ELSE
          -- NEU CO ROI THI LAY RA IDCARNO DE CHECK
          SELECT A.IDCARDNO INTO V_CFIDCARDNO  FROM CFMAST A WHERE A.CIFNO = V_CIFNO AND A.DELETED = 0;
          IF UPPER(V_IDCARDNO) <> UPPER( V_CFIDCARDNO) THEN
            P_RETURN := PKG_AFBOND.C_IDCARDNOKHONGKHOP;
            ROLLBACK ;
           RETURN;
          END IF;*/

        END IF;

        -- CHECK TAI KHOAN
        SELECT COUNT(0) INTO V_COUNT FROM AFMAST A WHERE A.CIFNO =  V_CIFNO AND NVL(A.DELETED,0) = 0 AND NVL(A.ISINTENAL,0) = 1 AND A.STATUS =2;

        IF V_COUNT = 0 THEN
            -- LAY RA MA BIE -- CHUA CO THI TAO AFMASTU PHI
            V_AFACCTID:= AFMAST_SEQ.NEXTVAL  ;


                WHILE  V_CHECKEXITS < 0 and v_loop < 100
                LOOP

                   begin

                     v_loop := v_loop + 1;
                        V_AFACCTNO:= FUNC_GEN_AFNO();
                        INSERT INTO AFMAST
                        (
                          AFACCTID, CIFNO, AFACCTNO, AFNAME, AFLEVEL, CIFTYPE, DORF, DORC, ICCFID, CASHACCOUNT,
                          STATUS, NOTES, DELETED, CREATED_BY, CREATED_DATE, STMCYCLE,   GL, ISINTENAL,
                          AGENCYFEE, GLTYPE, LASTDATE, IDCARDNO
                        )
                        VALUES
                        (
                          V_AFACCTID, V_CIFNO, V_AFACCTNO, V_FULLNAME, 1, v_ciftype, 'D', 'C', V_FEEID, V_BANKACCOUNT , 2, V_NOTES, 0, P_APPROVE_BY,
                          TO_DATE(P_APPROVE_DATE, 'DD/MM/YYYY') , 'W',    'N', 1, 'N', 1, V_BUSDATE, V_IDCARDNO
                        );
                        V_CHECKEXITS :=1;
                   exception WHEN others then
                     V_CHECKEXITS :=-1;
                     pkg_log.LOGMSG('PKG_IMPORT_ACCOUNT_APRV:V_CHECKEXITS:'||V_CHECKEXITS||',V_AFACCTID'||V_AFACCTID||',P_CIFNO:'||V_CIFNO||',V_AFACCTNO:'||V_AFACCTNO   );
                     PKG_LOG.LOGMSG(':PKG_IMPORT_ACCOUNT_APRV:V_CHECKEXITS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;

                   end;

                END LOOP ;

                if V_CHECKEXITS < 0  then
                  P_RETURN := -1;
                  rollback;
                  return;
                end if;


              -- INSERT CFTRAN
           V_TRANID:= CFTRAN_SEQ.NEXTVAL  ;
           INSERT INTO CFTRAN
           (
              TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS,
              OVRSTS, BRID, TLID, CHKGRPID, CHKID,
              CIFNO,  TXDESC, DELETED, CREATED_BY, CREATED_DATE,
              IDCARDNO, CASHACCOUNT, AFACCTID, IDTYPE
           )
           VALUES (
               V_TRANID, V_BUSDATE, 'CIF.' || V_TRANID, '1102', V_BUSDATE, 2,
               0, V_BRID, P_APPROVE_BY, NULL, P_APPROVE_BY, V_CIFNO,
               'IMPORT TAI KHOAN KHACH HANG TRAI PHIEU:' || V_AFACCTNO, 0, P_APPROVE_BY, TO_DATE(P_APPROVE_DATE, 'DD/MM/YYYY'),
               V_IDCARDNO, V_BANKACCOUNT, V_AFACCTID, V_IDTYPE
           );
        ELSE
          SELECT AFACCTNO ,AFACCTID  INTO V_AFACCTNO , V_AFACCTID FROM AFMAST A WHERE A.CIFNO = V_CIFNO AND  NVL(A.DELETED,0) = 0;
        END IF;

        IF V_AFACCTID = 0 THEN
            SELECT AFACCTID INTO V_AFACCTID FROM AFMAST A WHERE A.AFACCTNO = V_AFACCTNO AND NVL(A.DELETED,0) = 0;
        END IF;
        /*pkg_log.logmsg('approve pos.0');*/
        --CHI GHI NHAN TAI KHOAN THANH TOAN DEFAULT VAO CIMAST CAC TK KHAC THI DAY VAO TS_CIMAST_DETAIL
        SELECT COUNT(1) INTO V_COUNT  FROM CIMAST WHERE AFACCTID =   V_AFACCTID ;
        IF(V_COUNT =0  ) THEN
            --KIEM TRA TAI KHOAN TIEN XEM CO KO?
            INSERT INTO CIMAST (CIACCTID,  AFACCTID,  CCYCD,  OPNDATE,  CLSDATE,
                 DORMDATE,  LASTDATE,  TRADEAMT,  BLOCKAMT,  SECUREDAMT, NETTINGAMT,  RECEIVEAMT,  CAAMT,  AAMT,  LOANAMT,
                 TRUSTEDAMT,  CRAMT,  DRAMT,  AVGBAL,  BANKACCOUNT, BANKBAL,  BANKHOLDBAL,  DELETED,  CREATED_BY,
                 CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE,  ODRBLOCKAMT, SIBSSYN,  ODOLBLOCKAMT,  OVDF_LIMIT,  OVDF_FR_DATE,
                 OVDF_TO_DATE,  OVDF_BLOCK,  OVDF_REAL,  OVDR_INDAY, OVERDRAFT,  LAST_MODIFIED_DATE,  LAST_MODIFIED_TIME,
                 BUYSEC_BLOCKAMT,  MORTAGEVALUE)
            VALUES(CIMAST_SEQ.NEXTVAL,V_AFACCTID,'00',V_BUSDATE,NULL,NULL,V_BUSDATE,
                 0,0,0,0,0,0,0,0,0,0,0,0,V_BANKACCOUNT,0,0,0,P_APPROVE_BY ,
                 V_BUSDATE,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,0,0,0,0,NULL,NULL,0,0);
        END IF ;
        --END*/

        -- CHECK TRUNG MA TRAI CHU
         SELECT COUNT(0) INTO V_COUNT FROM TS_CF_BOND_OWNER WHERE  OWNCODE =V_OWNERCODE AND  STATUS ='A' AND  DELETED =0 ;
         IF V_COUNT > 0 THEN
             P_RETURN := C_TRUNGMATRAICHU;
             ROLLBACK ;
             RETURN;
         END IF;
        /*pkg_log.logmsg('approve pos.1');*/
        -- KIEM TRA SEMAST GD2 MAC DINH THEM MOI TRONG SE MOI LAN IMPORT

            SELECT CATA_ID INTO V_CATA_ID  FROM SECURITIES_CATALOGUE
            WHERE CATA_SYMBOL = ( SELECT  CATA_SYMBOL FROM  SECURITIES WHERE SYMBOL =  V_SYMBOL AND DELETED =0 ) AND DELETED =0 ;

            --INSERT VAO TS_SEMAST
            V_TS_SEMAST_ID:= TS_SEQ_SEMAST.NEXTVAL ;
           INSERT INTO TS_SEMAST (TS_SEACCTID,  AFACCTNO,  SYMBOL,  OPNDATE,  CLSDATE,
                            LASTDATE,  STATUS,  LISTEDQTTY,  TRADEQTTY, RESTRICTEDQTTY,  MORTAGEQTTY,  MORTAGEVALUE,  BLOCKEDQTTY,
                            ODBLOCKQTTY,  SECUREDQTTY,  WITHDRAWQTTY,  TRANSFERQTTY,  CAQTTY,  NETTINGQTTY,  LISTINGQTTY,  RELISTINGQTTY,
                            KEEPINGQTTY,  COSTPRICE,  COSTDATE,  PRODUCTID,  RATE,
                            DELETED,  CREATED_BY,  CREATED_DATE,  MODIFILED_BY,
                            MODIFILED_DATE  , BANKACCOUNT ,BUYBB, BUYDATE, PRO_EXPDATE, BB_COSTPRICE ,CATA_ID ,ch_product_date, saleid
                            --2020.07.25
                            --, BUYDATE, BUYBB ,CATA_ID  ,BB_COSTPRICE

                            )

          VALUES(V_TS_SEMAST_ID,V_AFACCTNO,V_SYMBOL, V_BUSDATE ,NULL,
                            V_BUSDATE,V_STATUS, 0 ,NVL(V_QUANTITY,0),NVL(V_RESTRICTED_QTTY,0)  ,0,0,0,
                            0,0,0,0,0,0,0,0,
                            0,V_BB_COSTPRICE,NULL,V_PRODUCT_ID,0,0,PKG_TS_COMMON.C_DB_ACTION_BY,V_BUSDATE,NULL,NULL, V_BANKACCOUNT ,V_BUYBB ,
                            v_BUYDATE , V_PRO_EXPDATE,V_BB_COSTPRICE ,V_CATA_ID ,v_BUYDATE, V_SALE_ID
                             );

           UPDATE  SECURITIES SET  CIRCULATIONQTTY = NVL(CIRCULATIONQTTY,0)  + (NVL(V_QUANTITY,0) + NVL(V_RESTRICTED_QTTY,0))
           WHERE SYMBOL =V_SYMBOL  AND DELETED =0 ;

           /* pkg_log.logmsg('approve pos.2');*/

            IF V_BUYBB='Y' THEN

                     PKG_TS_PROD_PAYMENT.PROC_PROC_CALC_VALUE_CONVERT_4_SSI(P_RETURN,V_RETURN_ERROR,V_SYMBOL,v_BUYDATE,V_QUANTITY,V_BB_COSTPRICE,V_PRODUCT_ID,
                    V_OUT_IS_STANDARD,V_PRO_EXPDATE,V_OUT_PRO_AMOUNT_TMP,V_OUT_PRO_RIGHT_AMOUNT_TMP,V_OUT_PRO_TAXAMOUNT);

                    IF(P_RETURN <0) THEN
                        ROLLBACK ;
                      RETURN ;
                    ELSE
                      UPDATE TS_SEMAST SET PRO_AMOUNT_TMP = V_OUT_PRO_AMOUNT_TMP WHERE TS_SEACCTID = V_TS_SEMAST_ID;
                    END IF;
            END IF;



           /* pkg_log.logmsg('approve pos.3');*/

          PKG_TS_CONVERTDATA.PKG_INSERT_SETRAN(V_CIFNO,TO_DATE( P_APPROVE_DATE,'dd/MM/RRRR'),11, P_APPROVE_BY,V_TS_SEMAST_ID,V_AFACCTNO,V_SYMBOL,NVL(V_QUANTITY,0), V_BB_COSTPRICE, NVL(V_RESTRICTED_QTTY,0),V_SALE_ID, 0,''
          ,'[2210-DATA CONVERT FROM SSI]' ,V_PRODUCT_ID,V_CATA_ID ,P_RETURN );
          IF(P_RETURN <0) THEN

            ROLLBACK ;
            RETURN ;
          END IF;

        --VOI TRAI PHIEU OTC MOI DAY VAO DETAIL CON LAI THI KO DAY
        SELECT COUNT(1) INTO V_COUNT FROM SECURITIES WHERE  TYPE IN ('012','014','022','032','034','035','262','272','282') AND SYMBOL = V_SYMBOL;

        IF(V_COUNT >0) THEN
                SELECT A.CITAD_CODE , B.SHORT_NAME INTO V_CITAD_CODE , V_BANKCODE FROM AFMAST A
                LEFT JOIN TPCP_ACCOUNT_MEMBER B ON A.CITAD_CODE   = B.CITAD_CODE
                WHERE A.CIFNO = V_CIFNO AND A.ISINTENAL =1 AND A.STATUS =2 AND A.DELETED =0  ;

                 SELECT  CIFTYPE  ,  DORF , PHONE , CELLPHONE INTO
                V_CIFTYPE, V_CFDORF , V_PHONE , V_CELLPHONE
                 FROM CFMAST   WHERE   CIFNO = V_CIFNO  AND STATUS ='A' AND DELETED  = 0 ;
                 IF    (V_CIFTYPE ='001' AND  V_CFDORF ='D') THEN
                        V_CFBON_CF:='CT' ;
                        V_PHONE_BOND:= V_CELLPHONE ;
                 ELSIF (V_CIFTYPE ='001' AND  V_CFDORF ='F') THEN
                        V_CFBON_CF:='CN' ;
                        V_PHONE_BOND:= V_CELLPHONE ;
                 ELSIF (V_CIFTYPE !='001' AND  V_CFDORF ='D') THEN
                        V_CFBON_CF:='PT' ;
                        V_PHONE_BOND:= V_PHONE ;
                 ELSIF (V_CIFTYPE !='001' AND  V_CFDORF ='F') THEN
                         V_CFBON_CF:='PN' ;
                         V_PHONE_BOND:= V_PHONE ;
                 END IF;


            --IMPORT THONG TIN TRAI CHU
            --BEN TREN CHECK ROI NEN DOAN NAY KO CAN CHECK TON TAI HAY KO NUA/
             --QUI TAC MSB THONG NHAT MA TRAI CHU 15 KY TU, 5 KY TU LAY TU TRAI PHIEU , 10 KY TU SAU TANG DAN DUY NHAT
            V_SEQ:= SEQ_TS_CF_BOND_OWNER.NEXTVAL ;
             INSERT INTO  TS_CF_BOND_OWNER
                    (
                         ID,  CIFNO,  CFNAME,  CFTYPE,  RECVCIFNO,  IDTYPE,
                         IDCODE,  IDCARDISSUER,  IDDATE,  IDDUEDATE,  BIRTHDAY,
                         SEX,  COUNTRY,  ADDRESS,  CONTACT,  ADDRESS_RECV_EMAIL,
                         EMAIL,  PHONE,  FAX,    TS_SEACCTID,
                         OWNCODE ,     STATUS,  DELETED ,BANKACCOUNT ,CHAR01 ,CHAR02
                          ,PERIOD ,BANKCODE , CITAD_CODE
                     )
            SELECT  V_SEQ , CIFNO ,V_FULLNAME,'','',IDTYPE,
                        IDCARDNO,IDCARDISSUER,IDCARDDATE,IDCARDDUEDATE,DOB,
                        SEX,COUNTRY,ADDRESS,'', '',
                        EMAIL,PHONE,FAX, V_TS_SEMAST_ID, V_OWNERCODE ,'A',0 ,V_BANKACCOUNT , C_BANKCODE, ''
                        ,V_PRIOR ,V_BANKCODE,V_CITAD_CODE
                         FROM CFMAST
                        WHERE  CIFNO = V_CIFNO  AND STATUS ='A' AND DELETED  = 0 ;
        END IF;


        SELECT COUNT(0) INTO V_COUNT FROM AFMAST A WHERE A.AFACCTNO <> V_AFACCTNO AND NVL(A.DELETED,0) = 0
        AND NVL(A.ISINTENAL,0) = 1 AND A.CASHACCOUNT = TRIM(V_BANKACCOUNT) AND A.STATUS =2 ;
        IF P_RETURN <> '0' THEN
            ROLLBACK ;
           RETURN;
        END IF;

       /* SELECT COUNT(0) INTO V_COUNT FROM AFMAST A WHERE A.IDCARDNO = TRIM(V_IDCARDNO)  AND A.AFACCTNO <> V_AFACCTNO AND NVL(A.DELETED,0) = 0
        AND NVL(A.ISINTENAL,0) = 1 AND A.STATUS =2  ;

        IF V_COUNT > 0 THEN
         P_RETURN := C_IDCARDNO_DUPLICATE;
         ROLLBACK ;
         RETURN;
        END IF;
     */

        UPDATE IMPORT_BOND_TRANS  SET STATUS ='A' ,APPROVE_BY = P_APPROVE_BY,APPROVE_DATE =TO_DATE(P_APPROVE_DATE, 'DD/MM/YYYY')   WHERE TRANID =P_TRANID AND DELETED =0 AND STATUS ='N';
        UPDATE import_bond_qtty_temp a set a.approved= 'Y' where a.owncode = V_OWNERCODE;
        P_RETURN := 0;
     /*    pkg_log.logmsg('approve pos.end');*/
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK ;
     P_RETURN := '-1';
     PKG_LOG.LOGMSG('PKG_IMPORT_ACCOUNT_APRV TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
     RAISE;
    END;


   PROCEDURE PROC_GET_IMPORT_BY_TRANID
    (   P_TRANID IN NUMBER,
        P_CURSOR   OUT PKG_COMMON.TCURSOR)
   IS

   BEGIN
    OPEN P_CURSOR FOR SELECT   A.* FROM import_bond_trans A WHERE A.TRANID = P_TRANID;
   EXCEPTION
      WHEN OTHERS THEN
      PKG_LOG.LOGMSG('PROC_GET_import_by_tranid TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
   END;

   function F_GET_ERR_DESCRIPTION  (   p_ERRNUM in number  ) return varchar2
   IS
        V_DESCRIPTION VARCHAR2(200);
   BEGIN
        SELECT vn_errdesc INTO V_DESCRIPTION FROM deferror WHERE ERRNUM =p_ERRNUM;
        return V_DESCRIPTION;
   EXCEPTION WHEN OTHERS THEN
      V_DESCRIPTION:= p_ERRNUM||'- Loi chua khai bao trong deferror';
      return V_DESCRIPTION;
   END;


END;
/
