CREATE OR REPLACE PACKAGE                             pkg_ol_reports
  IS

   PROCEDURE PROC_mohopdong
  (
   P_exorderid   IN  VARCHAR2 ,
   P_RETURN IN OUT PKG_COMMON.TCURSOR  );

  PROCEDURE PROC_GET_CONFIG_BY_ID
    (  P_SECID   IN  VARCHAR2 ,
       P_RETURN IN OUT PKG_COMMON.TCURSOR    );

  PROCEDURE PROC_GET_CONFIG_BY_TRANID
    (  P_SECID   IN  VARCHAR2 ,
       P_RETURN IN OUT PKG_COMMON.TCURSOR    );

  PROCEDURE GET_ARGMENT
    (
        PPKGNAME    VARCHAR2,
        PPKGOBJECT VARCHAR2,
        PV_REFCURSOR  IN OUT PKG_COMMON.TCURSOR
    );

 PROCEDURE GET_TS_SEMAST_BY_ID
(
    P_SEACCTID IN number,
    PV_REFCURSOR  OUT PKG_COMMON.TCURSOR
);

PROCEDURE GET_REPORT_LIST
    (
        P_USERID    VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
PROCEDURE GET_REPORTLIST
    (
        P_USERID    VARCHAR2,
        P_MODCODE  VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
PROCEDURE GET_REPORT_PARAMS
    (
        P_RPTID    VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
PROCEDURE GET_REPORT_DETAIL
    (
        P_RPTID    VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
  PROCEDURE GETUSARRGMENT
    (
        PPKGNAME    VARCHAR2,
        PPKGOBJECT VARCHAR2,
        PV_REFCURSOR  OUT PKG_COMMON.TCURSOR
    );
    PROCEDURE GET_REPORT_AREA
    (
        P_RPTID    VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
    PROCEDURE GET_REPORT_THAMSO
    (
        P_FROMDATE VARCHAR2,
        P_TODATE VARCHAR2,
        P_IDATE VARCHAR2,
        P_ISSUERID VARCHAR2,
        P_CIFNO VARCHAR2,
        P_CATASYMBOL VARCHAR2,
        P_SYMBOL VARCHAR2,
        P_BRANCH VARCHAR2,
        P_USERID VARCHAR2,

        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );
    PROCEDURE EXCUTESEARCHCODE
    (
        P_USERID VARCHAR2,
        P_SEACHCODE VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    );


END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ol_reports
IS
   V_QRWITH NUMBER:=250;
   V_QRMARGIN NUMBER:=0;
    PROCEDURE PROC_MOHOPDONG
    (  P_EXORDERID   IN  VARCHAR2 ,
       P_RETURN IN OUT PKG_COMMON.TCURSOR    )
    IS
   V_FEE VARCHAR2(500):='';
   V_TAX VARCHAR2(500):='';
   V_GTFEE NUMBER:=0;
   V_GTTAX NUMBER:=0;
   V_ARR_PARAM STRING_FNC.T_ARRAY;
   V_COUNT_ID NUMBER:=0;
   V_TS_SEACCTID VARCHAR(50):='';
   V_PRODUCTID VARCHAR(50):='';
   V_BUSDATE DATE:= func_get_busdate('');
   V_USERID VARCHAR(20);
   V_MAPHOI VARCHAR(50);
   V_PRT_BRNAME VARCHAR2(200);
   V_PRT_ADD VARCHAR2(500);
   V_PRT_MK VARCHAR2(200);
   V_PRT_CVU VARCHAR2(200);
   V_PRT_STAFFCODE VARCHAR(20);
      V_PREVDATE DATE;
         V_TRANBUSDATE DATE;
         V_CK_SEACCTID  VARCHAR(50):='';
         V_OPDATE DATE;
   BEGIN
   pkg_log.logmsg('report :' || P_EXORDERID) ;

   V_ARR_PARAM:=STRING_FNC.NVS_SPLIT(P_EXORDERID,'#');
   if (substr(P_EXORDERID,0,3)='CSP') then
      V_TS_SEACCTID:=V_ARR_PARAM(2);
      V_PRODUCTID:=V_ARR_PARAM(3);

      if (V_PRODUCTID='0') then
       SELECT trunc(CREATED_DATE),SEACCTID into V_TRANBUSDATE,V_CK_SEACCTID from(
                    select CREATED_DATE,SEACCTID from ts_setran_hist where TLTXCD = '8100' and deleted=0 and TRANID=V_TS_SEACCTID
                    union
                    select CREATED_DATE,SEACCTID from ts_setran  where TLTXCD = '8100'  and deleted=0 and TRANID=V_TS_SEACCTID
               ) ;
        SELECT OPNDATE INTO V_OPDATE FROM ts_semast WHERE TS_SEACCTID=V_CK_SEACCTID AND STATUS='A' AND DELETED=0;
         SELECT MAX(CLDRDATE) into V_PREVDATE FROM calendars WHERE BUSDAY='Y' AND CLDRTYPE='02'
                            AND CLDRDATE<=V_TRANBUSDATE AND CLDRDATE>=V_OPDATE and cldrdate<trunc(sysdate);
        -- gia han san pham khi den han
           OPEN P_RETURN FOR
               SELECT OW.CIFNO,OW.CFNAME FULLNAME,OW.IDCODE IDCARDNO, OW.IDCARDISSUER IDCARDISSUER,
              TO_CHAR(OW.IDDATE,'DD/MM/YYYY') IDCARDDATE,OW.ADDRESS, OW.BANKACCOUNT ,OW.OWNCODE,
              S.CATA_SYMBOL, UPPER(ISSUERS.ISSUERNAME) ISSUERNAME, TO_CHAR(S.ISSUEDATE,'DD/MM/YYYY') ISSUEDATE,TO_CHAR(S.EXPIRE_DATE,'DD/MM/YYYY') EXPIRE_DATE,
              TO_CHAR(SE.BUYDATE,'DD/MM/YYYY') BUYDATE,(SE.TRADEQTTY + SE.BLOCKEDQTTY + SE.RELISTINGQTTY + SE.MORTAGEQTTY+ SE.SECUREDQTTY + SE.WITHDRAWQTTY + SE.TRANSFERQTTY + SE.KEEPINGQTTY + SE.CAQTTY + SE.MORTAGEQTTY_WAITING)  MATCH_QTTY
              , LTRIM(TO_CHAR((SE.TRADEQTTY + SE.BLOCKEDQTTY + SE.RELISTINGQTTY + SE.MORTAGEQTTY+ SE.SECUREDQTTY + SE.WITHDRAWQTTY + SE.TRANSFERQTTY + SE.KEEPINGQTTY + SE.CAQTTY + SE.MORTAGEQTTY_WAITING)*S.PARVALUE,'999,999,999,999')) MATCHVAL ,
               0 SECID
              ,TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') PRINTTIME,
              'D:'||TO_CHAR(A.BUSDATE,'DD/MM/YY')||'|MSBBONDDSB'||chr(13)||
                'CF:'||OW.CIFNO||CHR(13)||
                'ID:'||OW.IDCODE||CHR(13)||
                'SH:'||OW.OWNCODE||CHR(13)||
                'B:'||OW.BANKACCOUNT||CHR(13)||
                'SM:'||S.CATA_SYMBOL||CHR(13)||
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:GHSP:'||TO_CHAR(V_TS_SEACCTID) QRCODEINFO,
                V_QRWITH QRWITH, V_QRMARGIN QRMARGIN  ,
              CASE WHEN SEOLD.PRO_EXPDATE IS NOT NULL THEN TO_CHAR(SEOLD.PRO_EXPDATE,'DD/MM/YYYY') ELSE
                TO_CHAR(FUNC_ADD_MONTH(SEOLD.BUYDATE,B.PERIOD,B.PTYPE),'DD/MM/YYYY') END NGAYBANLAI_CU,
              TO_CHAR(FUNC_ADD_MONTH(
              (CASE WHEN SEOLD.PRO_EXPDATE IS NOT NULL THEN SEOLD.PRO_EXPDATE ELSE
                FUNC_ADD_MONTH(SEOLD.BUYDATE,B.PERIOD,B.PTYPE) END)
              ,P2.PERIOD,P2.PTYPE),'DD/MM/YYYY')  NGAYBANLAI_MOI,
               TRIM(TO_CHAR(SE.BB_COSTPRICE*(SE.TRADEQTTY + SE.BLOCKEDQTTY + SE.RELISTINGQTTY + SE.MORTAGEQTTY+ SE.SECUREDQTTY + SE.WITHDRAWQTTY + SE.TRANSFERQTTY + SE.KEEPINGQTTY + SE.CAQTTY + SE.MORTAGEQTTY_WAITING),'999,999,999,999,999'))
              DAUTU_UNC,
              LTRIM(TO_CHAR(ROUND(( (SE.BB_COSTPRICE+(SE.BB_COSTPRICE*TS_PRODUCT_SYMBOL.RATE/100/365)*
              (TRUNC(FUNC_ADD_MONTH(
              (CASE WHEN SEOLD.PRO_EXPDATE IS NOT NULL THEN SEOLD.PRO_EXPDATE ELSE
                FUNC_ADD_MONTH(SEOLD.BUYDATE,B.PERIOD,B.PTYPE) END)
              ,P2.PERIOD,P2.PTYPE))

              -TRUNC(SE.BUYDATE)))*(SE.TRADEQTTY + SE.BLOCKEDQTTY + SE.RELISTINGQTTY + SE.MORTAGEQTTY+ SE.SECUREDQTTY + SE.WITHDRAWQTTY + SE.TRANSFERQTTY + SE.KEEPINGQTTY + SE.CAQTTY + SE.MORTAGEQTTY_WAITING)),0) ,'999,999,999,999,999')) GIABANLAI_MOI,
                P2.PERIOD+
                NVL(
                    func_month_plus(SE.buydate,to_date( CASE WHEN SEOLD.PRO_EXPDATE IS NOT NULL THEN TO_CHAR(SEOLD.PRO_EXPDATE,'DD/MM/YYYY') ELSE
                TO_CHAR(FUNC_ADD_MONTH(SEOLD.BUYDATE,B.PERIOD,B.PTYPE),'DD/MM/YYYY') END,'DD/MM/YYYY'))
                ,B.PERIOD)
                 KYHANSP,
                NVL(
                    func_month_plus(SE.buydate,to_date( CASE WHEN SEOLD.PRO_EXPDATE IS NOT NULL THEN TO_CHAR(SEOLD.PRO_EXPDATE,'DD/MM/YYYY') ELSE
                TO_CHAR(FUNC_ADD_MONTH(SEOLD.BUYDATE,B.PERIOD,B.PTYPE),'DD/MM/YYYY') END,'DD/MM/YYYY'))
                ,B.PERIOD) KYHANSP_CU,
               TS_PRODUCT_SYMBOL.RATE,
                PS.RATE RATE_CU,
               TRIM(TO_CHAR(round(NVL(SEOLD.PRO_AMOUNT_TMP,0)*(SE.TRADEQTTY + SE.BLOCKEDQTTY + SE.RELISTINGQTTY + SE.MORTAGEQTTY+ SE.SECUREDQTTY + SE.WITHDRAWQTTY + SE.TRANSFERQTTY + SE.KEEPINGQTTY + SE.CAQTTY + SE.MORTAGEQTTY_WAITING)),'999,999,999,999,999'))
              GIABANLAI_CU,TO_CHAR(SYSDATE,'DD') DD,TO_CHAR(SYSDATE,'MM') MM,TO_CHAR(SYSDATE,'YYYY') YYYY
               FROM
               (
                    select * from ts_setran_hist where TLTXCD = '8100' and deleted=0 and TRANID=V_TS_SEACCTID
                    union
                    select * from ts_setran  where TLTXCD = '8100'  and deleted=0 and TRANID=V_TS_SEACCTID
               )
                A INNER JOIN TS_PRODUCT B ON A.PRODUCTID = B.PRODUCTID AND B.STATUS = 'A'
                   INNER JOIN TS_CF_BOND_OWNER OW ON A.SEACCTID = OW.TS_SEACCTID
                   INNER JOIN TS_SEMAST SE ON A.SEACCTID = SE.TS_SEACCTID
                   inner join ts_semast_hist SEOLD ON A.SEACCTID = SEOLD.TS_SEACCTID AND SEOLD.HISTDATE=V_PREVDATE

                   INNER JOIN TS_PRODUCT_SYMBOL PS ON A.SYMBOL = PS.SYMBOL AND A.PRODUCTID = PS.PRODUCTID
                   INNER JOIN SECURITIES S ON S.SYMBOL=A.SYMBOL
                   INNER JOIN ISSUERS ON ISSUERS.ISSUERID=S.ISSUERID
                   LEFT JOIN TS_SEMAST_CHANGE_PROD CP ON CP.REF_TRANID= A.TRANID AND CP.TRAN_TYPE='0' and CP.STATUS in ('A','N')
                   LEFT JOIN TS_PRODUCT P2 ON CP.PROD_ID_NEW = P2.PRODUCTID AND NVL(CP.DELETED, 0) = 0
                   LEFT JOIN TS_PRODUCT_SYMBOL ON TS_PRODUCT_SYMBOL.PRODUCTID = P2.PRODUCTID  AND TS_PRODUCT_SYMBOL.SYMBOL= S.SYMBOL

               WHERE A.TLTXCD = '8100'-- AND A.CHAR04 IN(1,2,11,12,13)
               and TRANID=V_TS_SEACCTID;
      else
        -- chuyen san pham trong han
          OPEN P_RETURN FOR
              SELECT B.CIFNO,B.CFNAME FULLNAME,B.IDCODE IDCARDNO, B.IDCARDISSUER IDCARDISSUER,
              TO_CHAR(B.IDDATE,'DD/MM/YYYY') IDCARDDATE,B.ADDRESS, B.BANKACCOUNT ,B.OWNCODE,
              SE.CATA_SYMBOL, ISSUERS.issuername, TO_CHAR(SE.ISSUEDATE,'DD/MM/YYYY') ISSUEDATE,TO_CHAR(SE.EXPIRE_DATE,'DD/MM/YYYY') EXPIRE_DATE,
              ts_product_symbol.RATE,TO_CHAR(T.BUYDATE,'DD/MM/YYYY') BUYDATE,T.TRADEQTTY  MATCH_QTTY
              , lTRIM(TO_CHAR(T.TRADEQTTY*SE.PARVALUE,'999,999,999,999')) MATCHVAL ,
              to_char(FUNC_ADD_MONTH(T.buydate,P2.period,P2.PTYPE),'DD/MM/YYYY')  NGAYBANLAI, P2.period KYHANSP,
              lTRIM(TO_CHAR(ROUND( (T.BB_COSTPRICE+(T.BB_COSTPRICE*ts_product_symbol.rate/100/365)* (TRUNC(FUNC_ADD_MONTH(T.buydate,P2.period, p2.ptype))-TRUNC(T.buydate)))*T.TRADEQTTY,0) ,'999,999,999,999,999')) GIABANLAI, P_EXORDERID SECID
              ,to_char(sysdate,'DD/MM/YYYY HH24:mi:ss') PRINTTIME,
              'D:'||TO_CHAR(C.CREATED_DATE,'DD/MM/YY')||'|MSBBONDDSB'||chr(13)||
                'CF:'||B.CIFNO||chr(13)||
                'ID:'||B.IDCODE||chr(13)||
                'SH:'||B.OWNCODE||chr(13)||
                'B:'||B.BANKACCOUNT||chr(13)||
                'SM:'||SE.CATA_SYMBOL||chr(13)||
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:CSP:'||TO_CHAR(C.id) QRCODE,
                V_QRWITH QRWITH, V_QRMARGIN QRMARGIN
              FROM TS_SEMAST_CHANGE_PROD C
                                INNER JOIN TS_SEMAST T ON T.TS_SEACCTID = C.TS_SEACCTID AND NVL(T.DELETED, 0) =0
                                INNER JOIN SECURITIES SE ON T.SYMBOL= SE.SYMBOL
                                INNER JOIN ISSUERS ON ISSUERS.issuerid = SE.issuerid
                                LEFT JOIN TS_PRODUCT P ON C.PROD_ID = P.PRODUCTID AND NVL(C.DELETED, 0) = 0 AND P.STATUS = 'A'
                                LEFT JOIN TS_PRODUCT P2 ON C.PROD_ID_NEW = P2.PRODUCTID AND NVL(C.DELETED, 0) = 0 AND P.STATUS = 'A'
                                LEFT JOIN ts_product_symbol ON ts_product_symbol.productid = P2.productid  AND ts_product_symbol.symbol= SE.SYMBOL
                                LEFT JOIN TS_CF_BOND_OWNER B ON C.TS_SEACCTID = B.TS_SEACCTID AND NVL(B.DELETED, 0) = 0 AND NVL(C.DELETED, 0) = 0
                            WHERE NVL(C.DELETED, 0) = 0 AND C.STATUS in('A', 'N') AND C.TRAN_TYPE=1
                            AND C.ts_seacctid=V_TS_SEACCTID AND C.prod_id=V_PRODUCTID;
        end if;
   elsif (substr(P_EXORDERID,0,4)='BLSP') then

         V_TS_SEACCTID:=V_ARR_PARAM(2);
         V_PRODUCTID:=V_ARR_PARAM(3);
        OPEN P_RETURN FOR
              SELECT A.tranid EXORDERID,OW.CIFNO CIF_SELL,OW.CFNAME FULLNAME_SELL,OW.IDCODE IDCARDNO_SELL, OW.IDCARDISSUER IDCARDISSUER_SELL,
              TO_CHAR(OW.IDDATE,'DD/MM/YYYY') IDCARDDATE_SELL,OW.ADDRESS ADDRESS_SELL, OW.BANKACCOUNT CASHACCOUNT_S,OW.OWNCODE,
              S.CATA_SYMBOL, ISSUERS.issuername, TO_CHAR(S.ISSUEDATE,'DD/MM/YYYY') ISSUEDATE,TO_CHAR(S.EXPIRE_DATE,'DD/MM/YYYY') EXPIRE_DATE,
              ts_product_symbol.RATE,TO_CHAR(SE.BUYDATE,'DD/MM/YYYY') BUYDATE,tsqtty.TRADE_QTTY  MATCH_QTTY
              , lTRIM(TO_CHAR(tsqtty.TRADE_QTTY*S.PARVALUE,'999,999,999,999')) PARMATCH ,
              lTRIM(TO_CHAR(tsqtty.PRO_REAL_AMOUNTVALUE,'999,999,999,999')) MATCHVAL,
              to_char(FUNC_ADD_MONTH(SE.buydate,P2.period,P2.ptype ),'DD/MM/YYYY')  NGAYBANLAI, P2.period KYHANSP,
              A.tranid||' - '||OW.CIFNO  QRCODE, P_EXORDERID SECID,
              TO_CHAR(A.txdate,'DD') DD,TO_CHAR(A.txdate,'MM') MM,TO_CHAR(A.txdate,'YYYY') YYYY,TO_CHAR(A.txdate,'DD/MM/YYYY') TXDATE,
              OW.PHONE PHONE_SELL, OW.EMAIL EMAIL_SELL,CFMAST.taxcode TAXCODE_SELL,AG.name BRANCHNAME,
               NVL(CFMAST.REPNAME,'') REP_SELL,CFMAST.repidcardissuer REPCARDISSUER_SELL, (CASE WHEN NVL(CFMAST.repidcardno,'#')='#' THEN '' ELSE TO_CHAR(CFMAST.repidcarddate,'DD/MM/YYYY') END)  REPCARDDATE_SELL,
               lTRIM(TO_CHAR(S.PARVALUE,'999,999,999,999')) PARVALUE,
               CFBUY.FULLNAME FULLNAME_BUY,CFBUY.IDCARDNO IDCARDNO_BUY,TO_CHAR(CFBUY.IDCARDDATE,'DD/MM/YYYY') IDCARDDATE_BUY
               ,CFBUY.IDCARDISSUER IDCARDISSUER_BUY,CFBUY.ADDRESS ADDRESS_BUY
               ,CFBUY.PHONE PHONE_BUY,CFBUY.EMAIL EMAIL_BUY, AFBUY.CASHACCOUNT CASHACCOUNT_B,UPPER(CFBUY.FULLNAME) FULLNAME_BUY_UPPER,
               CFBUY.REPNAME REPNAME_BUY, UPPER(CFBUY.REPNAME) REPNAME_BUY_UPPER,
               lTRIM(TO_CHAR(tsqtty.PRO_TAXVALUE,'999,999,999,999')) TAX_AMOUNT,
               TO_CHAR(A.TXDATE,'DD/MM/YYYY') NGAYTT,
                lTRIM(TO_CHAR(tsqtty.PRO_AMOUNTVALUE,'999,999,999,999'))GTCN_SAUTHUE,
                lTRIM(TO_CHAR(tsqtty.NUM01,'999,999,999,999')) MATCH_PRICE,
                issuers.address ISSUERADDRESS, CFBUY.TAXCODE TAXCODE_BUY,
                CFBUY.REPPOSITION REPPOSITION_BUY,NVL(CFBUY.repidcardno,'') REP_BUY,
                (CASE WHEN NVL(CFBUY.repidcardno,'#')='#' THEN '' ELSE TO_CHAR(CFBUY.repidcarddate,'DD/MM/YYYY') END)  REPCARDDATE_BUY,
                CFBUY.repidcardissuer REPISSUER_BUY,
                lTRIM(TO_CHAR(A.NUM02*A.TRADE_QTTY,'999,999,999,999')) LAI_DANHAN,
                CK.STAFF_NAME CK_NAME,U.STAFF_NAME MK_NAME,NVL(U.PHONE,' ') MK_SDT,NVL(U.EMAIL,' ') MK_EMAIL,AG.ADDRESS BRANCHADDRESS,


                'D:'||TO_CHAR(A.TXDATE,'DD/MM/YY')||'|MSBBONDDSB'||chr(13)||
                'CF:'||OW.CIFNO||chr(13)||
                'ID:'||OW.IDCODE||chr(13)||
                'SH:'||OW.OWNCODE||chr(13)||
                'B:'||OW.BANKACCOUNT||chr(13)||
                'SM:'||S.CATA_SYMBOL||chr(13)||
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:SE:'||TO_CHAR(V_TS_SEACCTID) QRCODEINFO,
                V_QRWITH QRWITH, V_QRMARGIN QRMARGIN,
                to_char(a.created_date,'DD/MM/YYYY') CREATEDATE,
                to_char(a.BUSDATE,'DD/MM/YYYY') BUSDATE,to_char(sysdate,'DD/MM/YYYY HH24:mi:ss') PRINTTIME,
                 nvl(CF1.FULLNAME,'......................') AUTHNAME_SELL,
                 nvl(CF1.POSITION,'......................') AUTHPOSITION_SELL,
                 nvl(CF1.AUTHORIZE,'......................') AUTHORIZE_SELL,
                 nvl(to_char(CF1.AUTHDATE,'DD/MM/YYYY'),'......................') AUTHDATE_SELL,
                 nvl(CF2.FULLNAME,'......................') AUTHNAME_BUY,
                 nvl(CF2.POSITION,'......................') AUTHPOSITION_BUY,
                 nvl(CF2.AUTHORIZE,'......................') AUTHORIZE_BUY,
                 nvl(to_char(CF2.AUTHDATE,'DD/MM/YYYY'),'......................') AUTHDATE_BUY,
                 tsqtty.TRANID TRANID8101

               FROM (
                    select * from ts_setran_hist where TLTXCD = '8100' and deleted=0
                    union
                    select * from ts_setran  where TLTXCD = '8100'  and deleted=0
               ) A INNER JOIN TS_PRODUCT B ON A.PRODUCTID = B.PRODUCTID AND B.STATUS = 'A'
                   INNER JOIN TS_CF_BOND_OWNER OW ON A.SEACCTID = OW.TS_SEACCTID
                   LEFT JOIN cfauth CF1 ON CF1.CIFNO=OW.cifno
                   INNER JOIN TS_SEMAST SE ON A.SEACCTID = SE.TS_SEACCTID
                   INNER JOIN TS_PRODUCT_SYMBOL PS ON A.SYMBOL = PS.SYMBOL AND A.PRODUCTID = PS.PRODUCTID
                   left JOIN CFMAST CFBUY ON CFBUY.CIFNO = PS.CIFNO
                   LEFT JOIN AFMAST AFBUY ON CFBUY.CIFNO=AFBUY.CIFNO
                   LEFT JOIN cfauth CF2 ON CFBUY.CIFNO=CF2.cifno

                   INNER JOIN SECURITIES S ON S.SYMBOL=A.symbol
                   INNER JOIN issuers ON issuers.issuerid=S.issuerid
                   INNER JOIN CFMAST ON OW.CIFNO=CFMAST.CIFNO
                   LEFT JOIN USERONLINE U ON to_Char(U.ID)=to_Char(A.modified_by)
                   LEFT JOIN ts_agency_info AG ON to_Char(AG.CODE) =to_Char(U.branch_code)
                   LEFT JOIN USERONLINE CK ON CK.ID=A.APPROVEID
                   left join ts_semast_change_prod CP on CP.REF_TRANID= A.TRANID and CP.TRAN_TYPE='0'
                   LEFT JOIN TS_PRODUCT P2 ON CP.PROD_ID_NEW = P2.PRODUCTID AND NVL(CP.DELETED, 0) = 0-- AND P.STATUS = 'A'
                   LEFT JOIN ts_product_symbol ON ts_product_symbol.productid = P2.productid  AND ts_product_symbol.symbol= S.SYMBOL
                   left join  (
                    select * from ts_setran_hist where TLTXCD = '8101' and STATUS in ('A','N') and deleted=0
                    union
                    select * from ts_setran  where TLTXCD = '8101' and STATUS in ('A','N') and deleted=0
                   ) tsqtty on tsqtty.TLTXCD = '8101' and tsqtty.STATUS in ('A','N') and tsqtty.deleted=0
                   and tsqtty.REFTRANID=A.tranid
               WHERE A.TLTXCD = '8100'  and A.CHAR04 in(1,2,3,11,12,13)
               and a.TRANID=V_TS_SEACCTID
               and CFMAST.ciftype in ('001') -- 15/08/2021, thaiht2: Huyenbtt yeu cau khong cho in doi voi To chuc
               ;
   elsif (substr(P_EXORDERID,0,4)='SERI') then
        V_TS_SEACCTID:=V_ARR_PARAM(2);
        V_USERID:=V_ARR_PARAM(3);
       SELECT B.NAME PRT_BRNAME,   B.address PRT_ADD, A.staff_name PRT_MK, A.POSITION,A.STAFF_CODE
       INTO V_PRT_BRNAME,V_PRT_ADD,V_PRT_MK, V_PRT_CVU,V_PRT_STAFFCODE
         FROM useronline A
        INNER JOIN ts_agency_info B ON A.branch_code=B.code
         WHERE TO_CHAR(A.ID) =V_USERID;
        OPEN P_RETURN FOR

        SELECT ROWNUM AS STT ,CUR.* FROM (
                                  SELECT

        A.OWNCODE AS MA_TRAICHU, CA.CATA_SYMBOL AS MA_TP, A.OWNCODE, S.SYMBOL,S.TERMS,Replace(to_char(S.FIRST_RATE),'.',',') LAISUAT,
                Replace(to_char(S.MARGIN_RATE),'.',',') BIENDO,
                TO_NUMBER(SUBSTR(NVL(S.EXPIRE_DATE,TRUNC(SYSDATE)),8,12)) - TO_NUMBER(SUBSTR(NVL(S.ISSUEDATE,TRUNC(SYSDATE)),8,12)) THOIHAN,
                S.ISSUEDATE, TO_CHAR(S.ISSUEDATE, 'DD/MM/YYYY') NGAYPHATHANH, S.EXPIRE_DATE, TO_CHAR(S.EXPIRE_DATE, 'DD/MM/YYYY') NGAYDAOHAN,
                CF.FULLNAME, CF.IDCARDNO, CF.IDCARDDATE, TO_CHAR(CF.IDCARDDATE, 'DD/MM/YYYY') NGAYCAP, CF.IDCARDISSUER,
                AL.VN_CDCONTENT CIFTYPE, CF.ADDRESS,
                DECODE(B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY, 0, IOD.MATCH_QTTY, B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY)  AS QTTY,
                UPPER(ISS.ISSUERNAME) ISSUERNAME, NVL(S.ISSUEDQTTY,0) ISSUEDQTTY, NVL(S.CIRCULATIONQTTY,0) CIRCULATIONQTTY, LTRIM(TO_CHAR(NVL(S.PARVALUE,0),'999,999,999,999')) PARVALUE,  A.BANKACCOUNT ,
                LTRIM(TO_CHAR(DECODE(B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY, 0, IOD.MATCH_QTTY, B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY)  * NVL(S.PARVALUE,0),'999,999,999,999')) SUMVALUE,
                F_NUMBERTOCHAR(DECODE(B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY, 0,IOD.MATCH_QTTY, B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY) * NVL(S.PARVALUE,0)) THANHTIEN,
                'TRANID:'||TO_CHAR(V_TS_SEACCTID)|| ' CIFNO: '||CF.CIFNO|| '  IDCODE: '|| CF.IDCARDNO QRCODE,V_TS_SEACCTID SECID,
                'D:'||TO_CHAR(B.buydate,'DD/MM/YY')||'|MSBBONDDSB'||chr(13)||
                'CF:'||A.cifno||chr(13)||
                'ID:'||CF.IDCARDNO||chr(13)||
                'SH:'|| A.OWNCODE||chr(13)||
                'B:'||A.bankaccount||chr(13)||
                'SM:'||S.CATA_SYMBOL||chr(13)||
                'Q:'||to_Char(DECODE(B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY, 0, IOD.MATCH_QTTY, B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY))||chr(13)||
                'T:'||to_Char(ts_product.period)||chr(13)||
                'RT:'||to_Char(ts_product_symbol.Rate)||chr(13)||
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:SE:'||TO_CHAR(B.TS_SEACCTID)
                 QRCODEINFO, V_QRWITH QRWITH, V_QRMARGIN QRMARGIN,
                 TO_CHAR(V_BUSDATE,'DD') DD,TO_CHAR(V_BUSDATE,'MM') MM,TO_CHAR(V_BUSDATE,'YYYY') YYYY,
                 NVL(V_PRT_BRNAME,' ') PRT_BRNAME,NVL(V_PRT_ADD,' ') PRT_ADD,NVL(V_PRT_MK,' ') MK_NAME,NVL(V_PRT_CVU,' ') PRT_MK_CVU,NVL(V_PRT_STAFFCODE,'') PRT_MK_STAFFCODE
                 ,to_char(sysdate,'DD/MM/YYYY HH24:mi:ss') PRINTTIME,
                 nvl(CF1.AUTHNAME,'......................') AUTHNAME,
                 nvl(CF1.AUTHPOSITION,'......................') AUTHPOSITION,
                 nvl(CF1.AUTHORIZE,'......................') AUTHORIZE,
                 nvl(to_char(CF1.AUTHDATE,'DD/MM/YYYY'),'......................') AUTHDATE

        FROM TS_CF_BOND_OWNER A
        join cfview CF1 on a.cifno=CF1.cifno and CF1.ts_seacctid=a.ts_seacctid
        JOIN TS_SEMAST B ON A.TS_SEACCTID = B.TS_SEACCTID
        JOIN ts_product ON B.productid= ts_product.productid
        JOIN SECURITIES S ON B.SYMBOL=S.SYMBOL JOIN SECURITIES_CATALOGUE CA ON CA.CATA_ID = B.CATA_ID
        JOIN ts_product_symbol ON ts_product_symbol.productid=B.productid AND ts_product_symbol.symbol=S.SYMBOL
        JOIN CFMAST CF ON A.CIFNO=CF.CIFNO JOIN ALLCODE AL ON CF.CIFTYPE = AL.CDVAL AND CDTYPE ='CFMAST' AND CDNAME ='CIFTYPE'
        JOIN ISSUERS ISS ON S.ISSUERID = ISS.ISSUERID
        JOIN AFMAST AF ON B.AFACCTNO = AF.AFACCTNO AND AF.CIFTYPE NOT IN ('009') AND B.DELETED = 0
        LEFT JOIN TS_IOD IOD ON (IOD.SEACCTID = A.TS_SEACCTID AND IOD.SIDE = 'B') OR (IOD.REF_SEACCTID = A.TS_SEACCTID AND IOD.SIDE = 'S')
        WHERE B.TS_SEACCTID = V_TS_SEACCTID
        ORDER BY A.OWNCODE)CUR ;
    elsif (substr(P_EXORDERID,0,12)='DNCAPLAICNSH') then
        V_MAPHOI:=V_ARR_PARAM(2);
        V_USERID:=V_ARR_PARAM(3);
        SELECT B.NAME PRT_BRNAME,   B.address PRT_ADD, A.staff_name PRT_MK, A.POSITION,A.STAFF_CODE
        INTO V_PRT_BRNAME,V_PRT_ADD,V_PRT_MK, V_PRT_CVU,V_PRT_STAFFCODE
        FROM useronline A INNER JOIN ts_agency_info B ON A.branch_code=B.code
        WHERE TO_CHAR(A.ID) =V_USERID;
        OPEN P_RETURN FOR
            SELECT V_MAPHOI SECID,C.CIFNO,C.CFNAME FULLNAME,C.IDCODE IDCARDNO,TO_CHAR(C.IDDATE,'DD/MM/YYYY') IDDATE,
            C.IDCARDISSUER IDISSUER,C.ADDRESS,C.PHONE,C.FAX,C.EMAIL,C.BANKACCOUNT,
            CF.REPNAME, CF.REPIDCARDNO REP_ID,DECODE(REPIDCARDNO,'','', TO_CHAR(CF.REPIDCARDDATE,'DD/MM/YYYY')) REP_IDDATE,CF.REPIDCARDISSUER REP_IDISSUER
            ,ISR.ISSUERNAME
            ,SE.SYMBOL, LTRIM(TO_CHAR(SE.PARVALUE,'999,999,999,999'))PARVALUE,
            SE.TERMS, TO_CHAR(SE.ISSUEDATE,'DD/MM/YYYY') NGAYPHATHANH, TO_CHAR(SE.EXPIRE_DATE,'DD/MM/YYYY') NGAYDAOHAN,
            B.TRADEQTTY + B.BLOCKEDQTTY + B.RELISTINGQTTY + B.MORTAGEQTTY+ B.SECUREDQTTY + B.WITHDRAWQTTY + B.TRANSFERQTTY + B.KEEPINGQTTY + B.CAQTTY + B.MORTAGEQTTY_WAITING QTTY,
            LTRIM(TO_CHAR((B.TRADEQTTY + B.BLOCKEDQTTY + B.RELISTINGQTTY + B.MORTAGEQTTY+ B.SECUREDQTTY + B.WITHDRAWQTTY + B.TRANSFERQTTY + B.KEEPINGQTTY + B.CAQTTY + B.MORTAGEQTTY_WAITING)*SE.PARVALUE             ,'999,999,999,999'))PARVAL,
            F_NUMBERTOCHAR((B.TRADEQTTY + B.BLOCKEDQTTY + B.RELISTINGQTTY + B.MORTAGEQTTY+ B.SECUREDQTTY + B.WITHDRAWQTTY + B.TRANSFERQTTY + B.KEEPINGQTTY + B.CAQTTY + B.MORTAGEQTTY_WAITING)*SE.PARVALUE)                PARVAL_BCHU,
            A.SERINO,V_PRT_BRNAME BRANCHNAME,
            TO_CHAR(V_BUSDATE,'DD') DD,TO_CHAR(V_BUSDATE,'MM') MM,TO_CHAR(V_BUSDATE,'YYYY') YYYY,
         /*   'D:'||TO_CHAR(B.buydate,'DD/MM/YY')||chr(13)||
            'CF:'||A.cifno||chr(13)||
            'ID:'||CF.IDCARDNO||chr(13)||
            'SH:'|| A.OWNCODE||chr(13)||
            'B:'||A.bankaccount||chr(13)||
            'SM:'||S.CATA_SYMBOL||chr(13)||
            'Q:'||to_Char(DECODE(B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY, 0, IOD.MATCH_QTTY, B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY))||chr(13)||
            'T:'||to_Char(ts_product.period)||chr(13)||
            'RT:'||to_Char(ts_product_symbol.Rate)||chr(13)||*/
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:SR:'||TO_CHAR(A.id)
                 QRCODEINFO, V_QRWITH QRWITH, V_QRMARGIN QRMARGIN

            FROM TC_SEMAST_SERI A
            INNER JOIN TS_SEMAST  B ON A.TS_SEACCTID =B.TS_SEACCTID
            INNER JOIN TS_CF_BOND_OWNER C ON B.TS_SEACCTID = C.TS_SEACCTID
            INNER JOIN CFMAST CF ON CF.STATUS='A' AND CF.DELETED=0 AND CF.CIFNO=C.CIFNO
            INNER JOIN SECURITIES SE ON SE.SYMBOL = B.SYMBOL
            INNER JOIN ISSUERS ISR ON ISR.ISSUERID=SE.ISSUERID
             WHERE
               B.STATUS='A' AND B.DELETED=0 AND C.STATUS='A' AND C.DELETED=0
             AND ((A.STATUS IN ('P','A') AND  A.SERINO=V_MAPHOI)
             OR (A.STATUS IN ('N') AND  A.serino_old=V_MAPHOI) )
         ;


   else
    begin
      FOR ITEM IN (
        SELECT C.VN_cDCONTENT,B.feeamt+TAX+VAT_AMT FEEAMT, C.CDVAL
         FROM view_iod_hist A
        left join ts_fee_tran b on a.exorderid = b.tranid
        left join allcode c on cdtype='ICCFRULES' and cdname='ICCFTYPE' and b.iccftype=c.cdval
         where-- status in('A','D')
         --and b.trantype ='S'
         a.exorderid =P_EXORDERID

        )
        loop
            IF (ITEM.CDVAL='661' OR ITEM.CDVAL='663') THEN
                V_TAX:=V_TAX||ITEM.VN_CDCONTENT||': '||TO_CHAR(ITEM.FEEAMT,'999,999,999')||CHR(10);
                V_GTTAX:=V_GTTAX+ITEM.FEEAMT;
           else
                V_FEE:=V_FEE||LPAD(ITEM.VN_CDCONTENT||': '||TO_CHAR(ITEM.FEEAMT,'999,999,999')||CHR(10)||CHR(13),90,' ');
                V_GTFEE:=V_GTFEE+ITEM.FEEAMT;
            END IF;
        END LOOP;


    --vi_ts_iod

        OPEN P_RETURN FOR
        WITH VIEW_IOD AS (
         SELECT CASE WHEN A.SIDE ='S' THEN A.CIFNO ELSE '' END CIF_SELL,
              CASE WHEN A.SIDE ='B' THEN A.CIFNO ELSE '' END CIF_BUY,
              A.MATCH_QTTY, A.MATCH_PRICE,A.SYMBOL,
              CASE WHEN TSSELL.CIFNO=CFMAST.CIFNO THEN  TS_SEMAST.buydate ELSE A.TXDATE END TXDATE,
              REPLACE(C.EMAIL,'@msb.com.vn') MK_BY,
              C.STAFF_NAME MK_NAME,
              replace(REPLACE(D.EMAIL,'@msb.com.vn'),'mobile','      ') CK_BY,
              replace(D.STAFF_NAME,'mobile','  ') CK_NAME, (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END) SEACCTID,
              ( CASE WHEN A.SIDE ='S' THEN  A.SEACCTID ELSE A.REF_SEACCTID END) REF_SEACCTID,AGC.NAME BRANCHNAME,
              AGC.code BRANCHCODE,
              AGC.ADDRESS BRANCHADDRESS, C.PHONE MK_PHONE,C.EMAIL MK_EMAIL,
              TO_CHAR(TS_SEMAST.buydate,'DD/MM/YYYY') BUYDATE,
             case when TS_SEMAST.PRO_EXPDATE is not null then to_char(TS_SEMAST.PRO_EXPDATE,'DD/MM/YYYY') else  to_char(FUNC_ADD_MONTH(TS_SEMAST.buydate,ts_product.period,ts_product.PTYPE),'DD/MM/YYYY') end NGAYBANLAI,
             NVL(func_month_plus(TS_SEMAST.buydate,case when TS_SEMAST.PRO_EXPDATE is not null then TS_SEMAST.PRO_EXPDATE else  FUNC_ADD_MONTH(TS_SEMAST.buydate,ts_product.period,ts_product.PTYPE) end),
              TO_CHAR(ts_product.period)) KYHANSP,
              case when nvl(TS_SEMAST.PRO_AMOUNT_TMP,0)<>0 then
              nvl(TS_SEMAST.PRO_AMOUNT_TMP,0)
              else
               (A.MATCH_PRICE+(A.MATCH_PRICE*ts_product_symbol.rate/100/365)
                * (TRUNC(FUNC_ADD_MONTH(TS_SEMAST.buydate,ts_product.period,ts_product.PTYPE))-TRUNC(TS_SEMAST.buydate))) end
              GIABANLAI,
                 TSBUY.OWNCODE OWNCODEBUY, TSSELL.OWNCODE OWNCODESELL,
                securities.cata_symbol, CFMAST.IDCARDNO ISCARDNO,
                CFMAST.fullname issuername, cfmast.address issueraddress,
                to_Char(securities.issuedate,'DD/MM/YYYY')  issuedate,
                 a.char03 -- gi? approve lenh
                 ,ts_product_symbol.rate,E.STAFF_NAME TENCBBH, E.EMAIL EMAILCBBH, E.PHONE SDTCBBH,
                 issuers.REPNAME,
                issuers.REPPOSITION,
                issuers.SHORTNAME,nvl(TSSELL.PRO_AMOUNT_TMP,0) GIABANLAISELL,
                to_char(TSSELL.PRO_EXPDATE,'DD/MM/YYYY') NGAYBANLAISELL,
                TSSELL.BB_COSTPRICE

         FROM view_iod_hist A
         LEFT JOIN view_ts_odmast B ON (A.ORDERID = B.ORDERID AND A.SIDE='B') OR (A.REF_ORDERID = B.ORDERID AND A.SIDE='S')
         LEFT JOIN USERONLINE C ON to_Char(B.CREATED_BY) = to_Char(C.ID)
         LEFT JOIN USERONLINE D ON to_char(B.aprroveby) = to_char(D.email)
         LEFT JOIN USERONLINE E ON to_Char(B.brokerid) = to_Char(E.ID)
         LEFT JOIN ts_agency_info AGC ON AGC.CODE =nvl(b.AGENCYCODE,D.BRANCH_CODE)
         LEFT JOIN TS_SEMAST ON (ts_semast.ts_seacctid = A.SEACCTID  AND A.SIDE='B') or  (ts_semast.ts_seacctid = A. REF_SEACCTID  AND A.SIDE='S')
         left join TS_SEMAST TSSELL ON (TSSELL.ts_seacctid = A.SEACCTID  AND A.SIDE='S') or  (TSSELL.ts_seacctid = A. REF_SEACCTID  AND A.SIDE='B')
         LEFT JOIN ts_product ON TS_SEMAST.productid = ts_product.productid
         LEFT JOIN ts_product_symbol ON ts_product_symbol.productid = ts_product.productid  AND ts_product_symbol.symbol= A.SYMBOL
         left join ts_cf_bond_owner TSBUY on TSBUY.TS_SEACCTID = (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
         left join ts_cf_bond_owner TSSELL on TSSELL.TS_SEACCTID = ( CASE WHEN A.SIDE ='S' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
         left join securities ON securities.symbol=A.SYMBOL
         left join issuers ON securities.issuerid=issuers.issuerid
         left join CFMAST ON issuers.issuerid = CFMAST.issuerid and CFMAST.ciftype='009'
         WHERE A.EXORDERID = P_EXORDERID

        )
        SELECT od.CIF_SELL,od.CIF_BUY, CF1.FULLNAME FULLNAME_SELL, CF1.IDCARDNO IDCARDNO_SELL,CF1.IDCARDISSUER IDCARDISSUER_SELL,CF1.PHONE PHONE_SELL, CF1.IDCARDDATE IDCARDDATE_SELL,
                 CF1.EMAIL EMAIL_SELL,CF1.ADDRESS ADDRESS_SELL, CF1.CONTACTS CONTACTS_SELL,CF1.CASHACCOUNT CASHACCOUNT_S,CF1.CASHACCOUNT CASHACCOUNT_SELL,CF1.BANK_NAME BANK_NAME_SELL
                 ,CF1.CITAD_BRANCH CITAD_BRANCH_SELL,CF1.REPNAME  REPNAME_SELL,CF1.REPPOSITION REPPOSITION_SELL,CF1.FAX FAX_SELL,
                 CF2.FULLNAME  FULLNAME_BUY, CF2.IDCARDNO IDCARDNO_BUY,CF2.IDCARDISSUER IDCARDISSUER_BUY,CF2.PHONE PHONE_BUY, CF2.IDCARDDATE IDCARDDATE_BUY,
                 CF2.EMAIL EMAIL_BUY,CF2.ADDRESS ADDRESS_BUY, CF2.CONTACTS CONTACTS_BUY,CF2.CASHACCOUNT CASHACCOUNT_B,CF2.CASHACCOUNT CASHACCOUNT_BUY,CF2.BANK_NAME BANK_NAME_BUY
                 ,CF2.CITAD_BRANCH CITAD_BRANCH_BUY,
                 OD.MATCH_QTTY,LTRIM(TO_CHAR(OD.MATCH_PRICE,'999,999,999,999,999')) MATCH_PRICE,se.secid,
                'TRANID:'||to_Char(P_EXORDERID)|| ' CIFNO: '||od.CIF_BUY|| '  IDCODE: '|| CF2.IDCARDNO QRCODE,
                LTRIM(TO_CHAR(od.MATCH_QTTY*od.MATCH_PRICE,'999,999,999,999,999')) MATCHVAL,
                P_EXORDERID EXORDERID, TO_CHAR(OD.TXDATE,'DD/MM/YYYY') TXDATE,
                MK_BY,MK_NAME,CK_BY,CK_NAME,OD.SYMBOL,
                V_FEE FEETEXT, V_TAX TAXTEXT,
                TO_CHAR(OD.TXDATE,'DD') DD,
                TO_CHAR(OD.TXDATE,'MM') MM,
                TO_CHAR(OD.TXDATE,'YYYY') YYYY,
                OD.BRANCHNAME,od.BRANCHCODE,  BUYDATE,NGAYBANLAI,KYHANSP
                ,TO_cHAR(round(od.MATCH_QTTY*GIABANLAI,0),'999,999,999,999') GIABANLAI,
                od.char03 TIMEORDER,
                 od.OWNCODEBUY, od.OWNCODESELL,
                od.cata_symbol,od.ISCARDNO,
                od.issuername,od.issuedate,OD.issueraddress,
                 od.BRANCHADDRESS, od.MK_PHONE,od.MK_EMAIL,
                 f_numbertochar(od.MATCH_QTTY*od.MATCH_PRICE) MATCHVAL_BCHU
                , od.Rate, od.TENCBBH, OD.EMAILCBBH, OD.SDTCBBH,
                CF1.TAXCODE TAXCODE_SELL,CF2.TAXCODE TAXCODE_BUY, LTRIM(TO_CHAR(SE.PARVALUE,'999,999,999,999,999')) PARVALUE,
                TO_CHAR(SE.ISSUEDATE,'DD/MM/YYYY') ISSUEDATE,TO_CHAR(SE.EXPIRE_DATE,'DD/MM/YYYY') EXPIRE_DATE,
                LTRIM(TO_CHAR(od.MATCH_QTTY*SE.PARVALUE,'999,999,999,999,999')) PARMATCH,
                TO_CHAR(V_GTFEE,'999,999,999,999,999') GTFEE,TO_CHAR(V_GTTAX,'999,999,999,999,999') GTTAX,
                CF1.AUTHNUMBER AUTHNUMBER_SELL,CF2.AUTHNUMBER AUTHNUMBER_BUY ,
                NVL(CF1.repidcardno,'') REP_SELL,CF1.repidcardissuer REPCARDISSUER_SELL, CF1.REPCARDDATE REPCARDDATE_SELL,
                NVL(CF2.repidcardno,'') REP_BUY,CF2.repidcardissuer REPISSUER_BUY, CF2.REPCARDDATE REPCARDDATE_BUY,
                CF2.REPNAME  REPNAME_BUY,CF2.REPPOSITION REPPOSITION_BUY,
                 REPLACE(f_numbertochar(od.MATCH_QTTY),'d?ng ch?n','trai phi?u') MATCH_QTTY_BCHU,
                 f_numbertochar(od.MATCH_PRICE) MATCH_PRICE_BCHU,
                 CF1.QTTY TRADE_SELL,CF2.QTTY TRADE_BUY,
                 UPPER(od.issuername) ISSUERNAME_UPPER,
                 od.REPNAME,
                 upper(od.REPNAME) REPNAME_UPPER,
                od.REPPOSITION, SHORTNAME,
                CF1.QTTY-od.MATCH_QTTY QTTY_CONLAI,
                LTRIM(TO_CHAR((CF1.QTTY-od.MATCH_QTTY)*SE.PARVALUE,'999,999,999,999,999')) VALCONLAI,
                LTRIM(TO_cHAR(round((CF1.QTTY-od.MATCH_QTTY)*GIABANLAISELL,0),'999,999,999,999')) GIABANLAI_SELL,
                LTRIM(TO_cHAR(round(od.MATCH_QTTY*GIABANLAISELL,0),'999,999,999,999')) GIABANLAI_BUY,NGAYBANLAISELL,


                'D:'||TO_CHAR(od.TXDATE,'DD/MM/YY')||'|MSBBONDDSB'||chr(13)||
                'CF:'||od.CIF_BUY||chr(13)||
                'ID:'||cf2.IDCARDNO||chr(13)||
                'SH:'||od.OWNCODEBUY||chr(13)||
                'B:'||cf2.CASHACCOUNT||chr(13)||
                'SM:'||OD.CATA_SYMBOL||chr(13)||
                'Q:'||to_Char(od.MATCH_QTTY)||chr(13)||
                'PR:'||ltrim(TO_CHAR(od.MATCH_PRICE,'999,999,999,999'))||chr(13)||
                'T:'||to_Char(od.KYHANSP)||chr(13)||
                'RT:'||to_Char(od.Rate)||chr(13)||
                '{DOCID}:{CRPAGE}:{TOTALPAGE}:IOD:'||TO_CHAR(P_EXORDERID)
                 QRCODEINFO, V_QRWITH QRWITH, V_QRMARGIN QRMARGIN,
                 nvl(CF1.AUTHNAME,'......................') AUTHNAME_SELL,
                 nvl(CF1.AUTHPOSITION,'......................') AUTHPOSITION_SELL,
                 nvl(CF1.AUTHORIZE,'......................') AUTHORIZE_SELL,
                 nvl(to_char(CF1.AUTHDATE,'DD/MM/YYYY'),'......................') AUTHDATE_SELL,
                 nvl(CF2.AUTHNAME,'......................') AUTHNAME_BUY,
                 nvl(CF2.AUTHPOSITION,'......................') AUTHPOSITION_BUY,
                 nvl(CF2.AUTHORIZE,'......................') AUTHORIZE_BUY,
                 nvl(to_char(CF2.AUTHDATE,'DD/MM/YYYY'),'......................') AUTHDATE_BUY
                  ,to_char(sysdate,'DD/MM/YYYY HH24:mi:ss') PRINTTIME,
                 LTRIM(TO_cHAR(BB_COSTPRICE,'999,999,999,999')) BB_COSTPRICE,
                 LTRIM(TO_cHAR(od.MATCH_QTTY*BB_COSTPRICE,'999,999,999,999')) BB_VAL



        FROM    CFVIEW CF1,
                CFVIEW CF2,SECURITIES SE ,

                (SELECT * FROM VIEW_IOD )OD

               WHERE CF2.CIFNO= OD.CIF_BUY and
                CF2.TS_SEACCTID=OD.SEACCTID
                AND CF1.CIFNO= OD.CIF_SELL
                AND CF1.TS_SEACCTID=OD.REF_SEACCTID
                and od.symbol= se.symbol;


        end;

   end if;
    pkg_log.logmsg('done DB report :' || P_EXORDERID) ;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG('PKG_OL_REPORTS  TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   END;

    PROCEDURE PROC_GET_CONFIG_BY_ID
    (  P_SECID   IN  VARCHAR2 ,-- THAM SO TRUYEN VAO LA ID LENH KHOP (EXORDERID)
       P_RETURN IN OUT PKG_COMMON.TCURSOR )
    IS
    V_COUNT NUMBER:=0;
    V_ISSUERID number:=0;
    V_CHECK NUMBER:=0;
    V_ARR_PARAM STRING_FNC.T_ARRAY;
    V_COUNT_ID NUMBER:=0;
    V_TS_SEACCTID VARCHAR(50):='';
    V_PRODUCTID VARCHAR(50):='';
   BEGIN
   --INSERT INTO AAAA VALUES (P_SECID,P_SECID);
  -- COMMIT;BLSP#14877#0

    if (substr(P_SECID,0,3)='CSP') then
        -- ph?n nay l?y rieng cho chuy?n s?n ph?m trong h?n
        V_ARR_PARAM:=STRING_FNC.NVS_SPLIT(P_SECID,'#');
        V_TS_SEACCTID:=V_ARR_PARAM(2);
        V_PRODUCTID:=V_ARR_PARAM(3);
        if (V_PRODUCTID=0) then
             SELECT S.issuerid INTO V_ISSUERID FROM
             (select * from TS_SETRAN a WHERE A.TLTXCD = '8100'
             union select * from ts_setran_hist a WHERE A.TLTXCD = '8100'
             ) A
             INNER JOIN SECURITIES S ON S.SYMBOL=A.symbol
             left join ts_semast_change_prod CP on CP.REF_TRANID= A.TRANID and CP.TRAN_TYPE='0'  and CP.STATUS in ('A','N')
             WHERE A.TLTXCD = '8100' --and A.CHAR04 in(1,2,11,12,13)
             and TRANID=V_TS_SEACCTID;
        else
             SELECT SE.ISSUERID INTO V_ISSUERID
             FROM TS_SEMAST_CHANGE_PROD C
             INNER JOIN TS_SEMAST T ON T.TS_SEACCTID = C.TS_SEACCTID AND NVL(T.DELETED, 0) =0
             INNER JOIN SECURITIES SE ON T.SYMBOL= SE.SYMBOL
             WHERE NVL(C.DELETED, 0) = 0-- AND C.STATUS = 'N'
             AND C.ts_seacctid=V_TS_SEACCTID AND C.prod_id=V_PRODUCTID AND C.TRAN_TYPE=1  and C.STATUS in ('A','N');
        end if;
    elsif (substr(P_SECID,0,4)='BLSP') then
         V_ARR_PARAM:=STRING_FNC.NVS_SPLIT(P_SECID,'#');
        V_TS_SEACCTID:=V_ARR_PARAM(2);
        V_PRODUCTID:=V_ARR_PARAM(3);
               SELECT S.issuerid into V_ISSUERID
               FROM (

                    select * from ts_setran_hist where TLTXCD = '8100'  and deleted=0
                    union
                    select * from ts_setran  where TLTXCD = '8100'  and deleted=0

               ) A
               INNER JOIN SECURITIES S ON S.SYMBOL=A.symbol

               WHERE A.TLTXCD = '8100' and A.CHAR04 in(1,2,3,11,12,13)
               and TRANID=V_TS_SEACCTID;
    elsif (substr(P_SECID,0,4)='SERI') then
        V_ARR_PARAM:=STRING_FNC.NVS_SPLIT(P_SECID,'#');
        V_TS_SEACCTID:=V_ARR_PARAM(2);
               SELECT S.issuerid into V_ISSUERID
               FROM ts_semast A
               INNER JOIN SECURITIES S ON S.SYMBOL=A.symbol
               WHERE A.TS_SEACCTID = V_TS_SEACCTID   ;
    elsif (substr(P_SECID,0,12)='DNCAPLAICNSH') then
        V_ARR_PARAM:=STRING_FNC.NVS_SPLIT(P_SECID,'#');
        V_TS_SEACCTID:=V_ARR_PARAM(2);
        SELECT B.issuerid INTO V_ISSUERID FROM tc_archive_details A
        INNER JOIN tc_archive B ON A.ARCHIVEID=B.id
        AND A.serino=V_TS_SEACCTID
         AND ROWNUM=1;
    else
        V_TS_SEACCTID:=P_SECID;
         select count(1) into V_CHECK from view_ts_iod where exorderid= P_SECID;
         if (v_CHECK>0) then
             select issuers.issuerid INTO V_ISSUERID FROM view_ts_iod A
             left join securities ON securities.symbol=A.SYMBOL
             left join issuers ON securities.issuerid=issuers.issuerid
             where  A.exorderid= P_SECID;
         else
             select issuers.issuerid INTO V_ISSUERID FROM (select symbol,tranid from ts_setran
             union all select symbol,tranid from ts_setran_hist)  A
             left join securities ON securities.symbol=A.symbol
             left join issuers ON securities.issuerid=issuers.issuerid
             where  A.tranid= P_SECID;
         end if;
    end if;

    SELECT COUNT(1) INTO V_COUNT FROM ts_openacct_config WHERE SECID = NVL(V_ISSUERID,0);
    IF (V_COUNT>0)
    THEN
         OPEN P_RETURN FOR
           -- SELECT V_ISSUERID,V_PRODUCTID FROM DUAL;
            SELECT * FROM ts_openacct_config WHERE SECID = V_ISSUERID
            AND (TRANTYPE IS NULL OR TRANTYPE=FUNC_GET_TRANTYPE(V_TS_SEACCTID))
            order by POSITION;
    ELSE
        -- NEU KO CO MAU HOP DONG RIENG CHO TCPH THI LAY TAM MAU CHUNG
        OPEN P_RETURN FOR
                SELECT * FROM ts_openacct_config WHERE SECID = 0
                 AND (TRANTYPE IS NULL OR TRANTYPE=FUNC_GET_TRANTYPE(V_TS_SEACCTID))
                 order by POSITION;
    END IF;

    EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG('PKG_OL_REPORTS  TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   END;

   PROCEDURE PROC_GET_CONFIG_BY_TRANID
    (  P_SECID   IN  VARCHAR2 ,-- THAM SO TRUYEN VAO LA TS_SETRAN_ID
       P_RETURN IN OUT PKG_COMMON.TCURSOR )
    IS
    V_COUNT NUMBER:=0;
    V_ISSUERID number:=0;
    V_CHECK NUMBER:=0;
   BEGIN

     select issuers.issuerid INTO V_ISSUERID FROM (select symbol,tranid from ts_setran
     union all select symbol,tranid from ts_setran_hist)
      A
     left join securities ON securities.symbol=A.symbol
     left join issuers ON securities.issuerid=issuers.issuerid
     where  A.tranid= P_SECID;


    SELECT COUNT(1) INTO V_COUNT FROM ts_openacct_config WHERE SECID = NVL(V_ISSUERID,0);
    IF (V_COUNT>0)
    THEN
         OPEN P_RETURN FOR
            SELECT * FROM ts_openacct_config WHERE SECID = V_ISSUERID
            AND TRANTYPE IS NULL--(TRANTYPE IS NULL OR TRANTYPE=FUNC_GET_TRANTYPE(P_SECID))
            order by POSITION;
    ELSE
        -- NEU KO CO MAU HOP DONG RIENG CHO TCPH THI LAY TAM MAU CHUNG
        OPEN P_RETURN FOR
                SELECT * FROM ts_openacct_config WHERE SECID = 0
              AND TRANTYPE IS NULL----  AND (TRANTYPE IS NULL OR TRANTYPE=FUNC_GET_TRANTYPE(P_SECID))
                 order by POSITION;
    END IF;

    EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG('PKG_OL_REPORTS  TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   END;

PROCEDURE GET_ARGMENT
(
    PPKGNAME    VARCHAR2,
    PPKGOBJECT VARCHAR2,
    PV_REFCURSOR  IN OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
        SELECT ARGUMENT_NAME, DATA_TYPE,IN_OUT, PLS_TYPE FROM USER_ARGUMENTS WHERE UPPER(PACKAGE_NAME)=UPPER(PPKGNAME)
            AND UPPER(OBJECT_NAME)=UPPER(PPKGOBJECT)
            ORDER BY POSITION ASC;
EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;

PROCEDURE GET_TS_SEMAST_BY_ID
(
    P_SEACCTID IN number,
    PV_REFCURSOR  OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
        SELECT ROWNUM AS STT ,CUR.* FROM (
                                  SELECT
                                   CASE WHEN S.type IN ('011','012','013','014','021','022','031','032','033','034','035')
                                    THEN UNISTR('TR\00CDCH L\1EE4C S\1ED4 \0110\0102NG K\00DD NG\01AF\1EDCI S\1EDE H\1EEEU TR\00C1I PHI\1EBEU')
                                    WHEN S.type IN ('262') THEN
                                      UNISTR('TR\00CDCH L\1EE4C S\1ED4 \0110\0102NG K\00DD NG\01AF\1EDCI S\1EDE H\1EEEU CH\1EE8NG CH\1EC8 TI\1EC0N G\1EECI')
                                    WHEN S.type IN ('272') THEN
                                      UNISTR('TR\00CDCH L\1EE4C S\1ED4 \0110\0102NG K\00DD NG\01AF\1EDCI S\1EDE H\1EEEU K\1EF2 PHI\1EBEU')
                                    WHEN S.type IN ('282') THEN
                                      UNISTR('TR\00CDCH L\1EE4C S\1ED4 \0110\0102NG K\00DD NG\01AF\1EDCI S\1EDE H\1EEEU T\00CDN PHI\1EBEU')
                                    ELSE  UNISTR('TR\00CDCH L\1EE4C S\1ED4 \0110\0102NG K\00DD NG\01AF\1EDCI S\1EDE H\1EEEU GI\1EA4Y T\1EDC C\00D3 GI\00C1') END AS RPTNAME ,
        A.OWNCODE AS MA_TRAICHU,/*SUBSTR(B.SYMBOL,1,19)*/ CA.CATA_SYMBOL AS MA_TP,
                TO_NUMBER(SUBSTR(NVL(S.EXPIRE_DATE,TRUNC(SYSDATE)),8,12)) - TO_NUMBER(SUBSTR(NVL(S.ISSUEDATE,TRUNC(SYSDATE)),8,12)) THOI_HAN,
                S.ISSUEDATE, S.EXPIRE_DATE , CF.FULLNAME,CF.IDCARDNO,CF.IDCARDDATE ,CF.IDCARDISSUER,AL.VN_CDCONTENT CIFTYPE, CF.ADDRESS ,
                B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY  AS QTTY,ISS.ISSUERNAME,
                NVL(S.ISSUEDQTTY,0) ISSUEDQTTY, NVL(S.CIRCULATIONQTTY,0) CIRCULATIONQTTY,NVL(S.PARVALUE,0) PARVALUE,  A.BANKACCOUNT ,
                f_numbertochar((B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY) * NVL(S.PARVALUE,0) ) THANH_TIEN, P_SEACCTID SECID ,
                'TRANID:'||to_Char(P_SEACCTID)|| ' CIFNO: '||CF.CIFNO|| '  IDCODE: '|| CF.IDCARDNO QRCODE
        FROM TS_CF_BOND_OWNER A JOIN TS_SEMAST B ON A.TS_SEACCTID = B.TS_SEACCTID JOIN SECURITIES S ON B.SYMBOL=S.SYMBOL JOIN SECURITIES_CATALOGUE CA ON CA.CATA_ID = B.cata_id
        JOIN CFMAST CF ON A.CIFNO=CF.CIFNO JOIN ALLCODE AL ON CF.CIFTYPE = AL.CDVAL AND CDTYPE ='CFMAST' AND CDNAME ='CIFTYPE'
        JOIN ISSUERS ISS ON S.ISSUERID = ISS.ISSUERID
        JOIN AFMAST AF ON B.AFACCTNO = AF.AFACCTNO AND AF.CIFTYPE NOT IN ('009') AND B.DELETED = 0
        WHERE B.ts_seacctid = P_SEACCTID
        AND B.TRADEQTTY + B.RESTRICTEDQTTY + B.MORTAGEQTTY >0 ORDER BY A.OWNCODE)CUR ;
EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;
-------------------------------------------------------------
PROCEDURE GET_REPORT_LIST
(
     P_USERID    VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
      select   ROW_NUMBER() OVER (ORDER BY RPTID asc) STT,t.* from (
            select distinct RPTID,MODCODE,RPTNAME,EN_RPTNAME,STOREDNAME
           FROM  rptmaster
           INNER JOIN ts_functions ON rptmaster.rptid= ts_functions.fun_code
           INNER JOIN ts_group_function ON ts_functions.id = ts_group_function.id_function
           INNER JOIN ts_group_user ON ts_group_user.ID_GROUP=ts_group_function.id_group
            where modcode='FO'  AND ts_group_user.id_user=P_USERID
        ) t
       ORDER BY RPTID asc;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;
PROCEDURE GET_REPORTLIST
(
     P_USERID    VARCHAR2,
     P_MODCODE  VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
V_COUNT NUMBER ;
BEGIN

    IF UPPER(P_MODCODE) = 'LISTEDSECACCT' THEN
    -- danh rieng cho tk chung khoan niem yet online
      OPEN PV_REFCURSOR FOR
              select   ROW_NUMBER() OVER (ORDER BY RPTID asc) STT,t.* from (
                    select distinct RPTID,MODCODE,RPTNAME,EN_RPTNAME,STOREDNAME
                    , CASE WHEN RPTID = 'SU0030' THEN 'DOCX' ELSE 'XLS' END AS ONLINEDOCTYPE
                   FROM  rptmaster  where RPTID IN ('SE0042', 'SV0001', 'SU0030')
                ) t
               ORDER BY RPTID asc;
    ELSE
        SELECT COUNT(1) INTO V_COUNT FROM useronline WHERE ID = P_USERID AND ACTYPE =13;
        IF V_COUNT = 0 THEN
            OPEN PV_REFCURSOR FOR
              select   ROW_NUMBER() OVER (ORDER BY RPTID asc) STT,t.* from (
                    select distinct RPTID,MODCODE,RPTNAME,EN_RPTNAME,STOREDNAME
                   FROM  rptmaster
                   INNER JOIN ts_functions ON rptmaster.rptid= ts_functions.fun_code
                   INNER JOIN ts_group_function ON ts_functions.id = ts_group_function.id_function
                   INNER JOIN ts_group_user ON ts_group_user.ID_GROUP=ts_group_function.id_group
                    where modcode=upper(P_MODCODE)  AND ts_group_user.id_user=P_USERID
                ) t
               ORDER BY RPTID asc;
        else
         OPEN PV_REFCURSOR FOR
              select   ROW_NUMBER() OVER (ORDER BY RPTID asc) STT,t.* from (
                    select distinct RPTID,MODCODE,RPTNAME,EN_RPTNAME,STOREDNAME
                   FROM  rptmaster  where modcode=upper(P_MODCODE)
                ) t
               ORDER BY RPTID asc;
        END IF;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;
PROCEDURE GET_REPORT_PARAMS
(
     P_RPTID    VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
V_BUSDATE VARCHAR(20);
BEGIN
    V_BUSDATE:=TO_CHAR( func_get_busdate(),'DD/MM/YYYY');
    OPEN PV_REFCURSOR FOR
     select  FLDNAME,CAPTION,EN_CAPTION,FLDTYPE,FLDMASK, FLDFORMAT,FLDLEN,LLIST,
     REPLACE(DEFVAL,'<$BUSDATE>',V_BUSDATE) DEFVAL,VISIBLE,DISABLE,DATATYPE,LOOKUPNAME,SEARCHCODE, DEFAULTFILTER
    from rptfields where-- modcode='FO'
    OBJNAME=P_RPTID
     order by ODRNUM asc;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;

PROCEDURE GET_REPORT_DETAIL
(
     P_RPTID    VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
           select ROW_NUMBER() OVER (ORDER BY RPTID asc) STT, RPTID,MODCODE,RPTNAME,EN_RPTNAME,STOREDNAME
           FROM  rptmaster
           where  rptid=P_RPTID;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;

PROCEDURE GETUSARRGMENT
(
    PPKGNAME    VARCHAR2,
    PPKGOBJECT VARCHAR2,
    PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
        SELECT ARGUMENT_NAME, DATA_TYPE,IN_OUT, PLS_TYPE FROM USER_ARGUMENTS WHERE UPPER(PACKAGE_NAME)=UPPER(PPKGNAME)
            AND UPPER(OBJECT_NAME)=UPPER(PPKGOBJECT)
            ORDER BY POSITION ASC;
EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;
PROCEDURE GET_REPORT_AREA
(
     P_RPTID    VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
BEGIN
    OPEN PV_REFCURSOR FOR
          SELECT * fROM rptarea where rptid=P_RPTID order by ord asc ;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;
PROCEDURE GET_REPORT_THAMSO
    (
        P_FROMDATE VARCHAR2,
        P_TODATE VARCHAR2,
        P_IDATE VARCHAR2,
        P_ISSUERID VARCHAR2,
        P_CIFNO VARCHAR2,
        P_CATASYMBOL VARCHAR2,
        P_SYMBOL VARCHAR2,
        P_BRANCH VARCHAR2,
        P_USERID VARCHAR2,
        PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
    )
IS
BEGIN


    OPEN PV_REFCURSOR FOR
         SELECT
         STAFF_CODE, STAFF_NAME TENNGUOIDUNG, EMAIL, BRANCH_CODE, B.name NAME, B.address,B.phone,
         TO_CHAR(func_get_busdate(),'YYYYMMDD') BUSDATE,
         DECODE(NVL(P_FROMDATE,'#'),'#','',TO_CHAR(TO_DATE(P_FROMDATE,'DD/MM/YYYY'),'YYYYMMDD')) TU_NGAY,
         DECODE(NVL(P_TODATE,'#'),'#','',TO_CHAR(TO_DATE(P_TODATE,'DD/MM/YYYY'),'YYYYMMDD')) DEN_NGAY,
         DECODE(NVL(P_IDATE,'#'),'#','',TO_CHAR(TO_DATE(P_IDATE,'DD/MM/YYYY'),'YYYYMMDD')) NGAY_DL,
         NVL(P_CIFNO,'') CIFNO,
         NVL((SELECT CFMAST.fullname FROM CFMAST WHERE TO_CHAR(CIFNO)=NVL(P_CIFNO,'0') AND ROWNUM=1),'ALL') CIFNAME,
         NVL(P_CATASYMBOL,'') MANHOM,
         NVL(P_SYMBOL,'') SYMBOL,
         DECODE(P_ISSUERID,'ALL','ALL', NVL((SELECT issuers.ISSUERNAME FROM issuers where issuerid = P_ISSUERID),'')) TENTCPH,

         DECODE(P_BRANCH,'ALL','ALL', NVL((SELECT ts_agency_info.name FROM ts_agency_info WHERE ID=P_BRANCH AND ROWNUM=1),'')) BRANCH_NAME

         FROM USERONLINE A
         LEFT JOIN ts_agency_info B ON A.branch_code=B.code
         WHERE A.ID =P_USERID;


EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;

PROCEDURE EXCUTESEARCHCODE
(
     P_USERID VARCHAR2,
     P_SEACHCODE VARCHAR2,
     PV_REFCURSOR   OUT PKG_COMMON.TCURSOR
)
IS
V_CIFNO VARCHAR(10);
V_SQL NVARCHAR2(4000);
BEGIN
    SELECT NVL(CIFNO,0) INTO V_CIFNO FROM useronline WHERE ID= P_USERID;
    SELECT SEARCHCMDSQL||ORDERBYCMDSQL INTO V_SQL fROM SEARCH WHERE search.searchcode=P_SEACHCODE;
    V_SQL:= REPLACE(V_SQL,'{CIFNO}',V_CIFNO);
    V_SQL:= REPLACE(V_SQL,'{P_USERID}',P_USERID);

    OPEN PV_REFCURSOR FOR V_SQL;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
END;


end;
/
