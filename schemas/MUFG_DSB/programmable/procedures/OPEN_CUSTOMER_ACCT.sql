CREATE OR REPLACE PROCEDURE                             open_customer_acct
(
--CIF  TenKH    D?a ch? HKTT    CMND/HC/CCCD/DKDN    Ngay c?p    Ngay h?t h?n
--N?i c?p    S? TK    Gi?i tinh    S? di?n tho?i    Email    Ngay sinh

       p_CIFNO in VARCHAR2  ,
       p_FULLNAME in VARCHAR2  ,
       p_ADDRESS in  VARCHAR2,
       p_IDCARDNO in  VARCHAR2,
       p_IDCARDDATE in  VARCHAR2 ,
       p_IDCARDDUEDATE in  VARCHAR2 ,
       p_IDCARDISSUER in  VARCHAR2,
       p_CASHACCOUNT in  VARCHAR2,
       p_SEX in  VARCHAR2,
       p_PHONE in  VARCHAR2, -- dien thoai
       p_EMAIL in  VARCHAR2,
       p_DOB in  VARCHAR2,
       P_RETURN out number
        )

       is

       p_CIFTYPE VARCHAR2(5) := '001'; -- loai hinh khach hang, ca nha, to chuc
       p_BRID   VARCHAR2 (10 char) := '11';
       p_FAX   VARCHAR2 (20);
       p_TAXCODE   VARCHAR2 (20); -- ma so thue
       p_IDTYPE VARCHAR2 (2) := '01';




       p_PRO_INVEST VARCHAR2 (1) := 'Y';
       p_RECVSMS   VARCHAR2 (1) := 'Y';
       p_RECVEMAIL  VARCHAR2 (1) := 'Y';
       p_ONLINETRADING VARCHAR2 (1) := 'Y';

       p_BROKERID   VARCHAR2(10);
       p_OPENBRID   VARCHAR2 (10 char) :='11';
       p_ICCFID  VARCHAR2 (10) :='BPCN';
       --p_CS_SIGNATURE in  CLOB,
       --p_flag  in varchar2,
       p_REPCIFNO VARCHAR2 (30);
       p_REPNAME    VARCHAR2 (20);
       p_REPIDTYPE   VARCHAR2 (20);
       p_REPIDCARDNO   VARCHAR2 (20);
       p_REPIDCARDDATE    VARCHAR2 (20);
       p_REPIDCARDISSUER   VARCHAR2 (20);
       p_REPADDRESS   VARCHAR2 (20);
       p_REPPOSITION  VARCHAR2 (20);
       p_REPEMAIL   VARCHAR2 (20);
       p_REPPHONE   VARCHAR2 (20);
       P_APPROVEBY VARCHAR2 (20) := '1111';
       P_APPROVEDATE DATE := trunc(sysdate);


        P_IS_OTHERBANK VARCHAR2 (3) := '0';

        V_AFACCTID VARCHAR2(20) ;
       V_AFACCTNO VARCHAR2(20) ;
       v_BUSDATE date := f_busdate();
       v_count NUMBER;
       v_useronlineID number;
       p_PROVINCE  VARCHAR2 (2) := '00';
       p_COUNTRY  VARCHAR2 (5) := 'VN';
       p_DORF   VARCHAR2(2):='D'; -- D trong nuoc, F nuoc ngoai
       v_count_CIFNO    number default 0;



    begin
    P_RETURN:=0;


             /*pkg_log.LOGMSG( p_CIFNO ||','||p_FULLNAME ||','||p_ADDRESS ||','||p_PROVINCE ||','||p_PHONE ||','||p_FAX ||','||p_EMAIL ||','||
             p_IDCARDNO ||','||p_IDCARDISSUER ||','||p_IDCARDDATE ||','||p_CIFTYPE ||','||p_BRID ||','||p_DORF ||','||p_COUNTRY ||','||p_IDTYPE ||','||p_ADDRESS
             ||','||P_APPROVEBY ||','||P_APPROVEDATE ||','||p_PRO_INVEST ||','||p_RECVSMS ||','||p_RECVEMAIL ||','||p_ONLINETRADING ||','
             ||p_OPENBRID ||','||p_BROKERID ||','||p_REPCIFNO ||','|| p_REPNAME ||','||p_REPIDTYPE ||','||p_REPIDCARDNO ||','||p_REPIDCARDDATE ||','||
             p_REPIDCARDISSUER ||','||p_REPADDRESS ||','||p_REPPOSITION ||','||p_REPEMAIL ||','||p_REPPHONE);*/

             -- kiem tra xem da ton tai CIFNO chua
        begin
            select count(CIFNO) into v_count_CIFNO from cfmast where CIFNO = p_CIFNO AND NVL(DELETED, 0) = 0;
            if v_count_CIFNO > 0 then
                P_RETURN:=-440124;
                return;

            end if;
        EXCEPTION
            WHEN OTHERS THEN  RETURN;
        end;

         INSERT INTO CFMAST ( CIFNO, FULLNAME, ADDRESS, PROVINCE, PHONE, FAX, EMAIL, TAXCODE, IDCARDNO, IDCARDISSUER ,  IDCARDDATE ,CIFTYPE, BRID,
               DOB,DORF, COUNTRY, IDTYPE, STATUS,  CONTACTS, DELETED, CREATED_BY , CREATED_DATE,  IS_OTHERBANK, PRO_INVEST,RECVSMS,RECVEMAIL,TRADINGONLINE
              , OPENBRID, BROKERID,REPCIFNO ,REPNAME ,REPIDTYPE,REPIDCARDNO,  REPIDCARDDATE,REPIDCARDISSUER,REPADDRESS,REPPOSITION,REPEMAIL,REPPHONE,IDCARDDUEDATE,
              SEX,MARITALSTATUS,EDUCATION,OCCUPATION,RESIDENT,CELLPHONE,SHORTNAME   )
               VALUES
               (
                  p_CIFNO, p_FULLNAME, p_ADDRESS, p_PROVINCE, p_PHONE, p_FAX, p_EMAIL,p_TAXCODE,  TRIM(p_IDCARDNO), p_IDCARDISSUER ,
                  to_date(p_IDCARDDATE,'DD/MM/YYYY') ,p_CIFTYPE , p_BRID,to_date(p_DOB,'DD/MM/YYYY'), p_DORF, p_COUNTRY,p_IDTYPE, 'A', p_ADDRESS, 0, P_APPROVEBY ,P_APPROVEDATE  ,
                  P_IS_OTHERBANK,p_PRO_INVEST,p_RECVSMS,  p_RECVEMAIL, p_ONLINETRADING  ,p_OPENBRID ,p_BROKERID,p_REPCIFNO ,
                  p_REPNAME ,p_REPIDTYPE,p_REPIDCARDNO,p_REPIDCARDDATE,p_REPIDCARDISSUER,p_REPADDRESS,p_REPPOSITION,p_REPEMAIL,p_REPPHONE,to_date(p_IDCARDDUEDATE,'DD/MM/YYYY'),
                  p_SEX,'M','01','01','01',p_PHONE,p_FULLNAME  );
        -- INSERT VAO CFRAN
        INSERT INTO CFTRAN (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKGRPID, CIFNO, TXDESC, DELETED, CREATED_BY, CREATED_DATE)
        SELECT CFTRAN_SEQ.NEXTVAL, trunc(sysdate), 'CIF.'||TO_CHAR(CFTRAN_TXNUM_SEQ.NEXTVAL), '1101',
        trunc(sysdate), 2, 0, '11', 1111, 1111, p_CIFNO,
        'Them m?i khach hang CIF:' || p_CIFNO, 0, '1111', trunc(sysdate)  FROM dual ;

                v_AFACCTID:= AFMAST_SEQ.NEXTVAL  ;
                v_AFACCTNO:= FUNC_GEN_AFNO();
               INSERT INTO AFMAST
                (  AFACCTID, CIFNO, AFACCTNO, AFNAME, AFLEVEL, CIFTYPE, DORF, DORC, ICCFID, CASHACCOUNT,
                  STATUS, NOTES, DELETED, CREATED_BY, CREATED_DATE, STMCYCLE,   GL, ISINTENAL,
                  AGENCYFEE, GLTYPE, LASTDATE, IDCARDNO,IDTYPE)
                VALUES
                (
                  v_AFACCTID, p_CIFNO, v_AFACCTNO, p_FULLNAME, 1, p_CIFTYPE, p_DORF, 'C', p_ICCFID,p_CASHACCOUNT , 2, '' , 0, P_APPROVEBY,
                  TO_DATE(P_APPROVEDATE, 'DD/MM/YYYY') , 'W',    'N', 1, 'Y', 1, v_BUSDATE, p_IDCARDNO,'01' );

               INSERT INTO CIMAST (CIACCTID,  AFACCTID,  CCYCD,  OPNDATE,  CLSDATE,
                     DORMDATE,  LASTDATE,  TRADEAMT,  BLOCKAMT,  SECUREDAMT, NETTINGAMT,  RECEIVEAMT,  CAAMT,  AAMT,  LOANAMT,
                     TRUSTEDAMT,  CRAMT,  DRAMT,  AVGBAL,  BANKACCOUNT, BANKBAL,  BANKHOLDBAL,  DELETED,  CREATED_BY,
                     CREATED_DATE,  MODIFIED_BY,  MODIFIED_DATE,  ODRBLOCKAMT, SIBSSYN,  ODOLBLOCKAMT,  OVDF_LIMIT,  OVDF_FR_DATE,
                     OVDF_TO_DATE,  OVDF_BLOCK,  OVDF_REAL,  OVDR_INDAY, OVERDRAFT,  LAST_MODIFIED_DATE,  LAST_MODIFIED_TIME,
                     BUYSEC_BLOCKAMT,  MORTAGEVALUE)
                VALUES(CIMAST_SEQ.NEXTVAL,v_AFACCTID,'00',v_BUSDATE,NULL,NULL,v_BUSDATE,
                     0,0,0,0,0,0,0,0,0,0,0,0,p_CASHACCOUNT,0,0,0,P_APPROVEBY ,
                     v_BUSDATE,NULL,NULL,NULL,NULL,NULL,0,NULL,NULL,0,0,0,0,NULL,NULL,0,0);


    --commit; ' khong commit - sd insert theo lo ( dung transaction )
    EXCEPTION
      WHEN OTHERS THEN
        P_RETURN:=-1;
          PKG_LOG.LOGMSG('Do_Approve_customer TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
          ROLLBACK;
   END;
/
