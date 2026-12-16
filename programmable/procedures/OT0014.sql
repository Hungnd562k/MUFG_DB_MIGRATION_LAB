CREATE OR REPLACE PROCEDURE                             ot0014
   (
   PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   P_CIFNO  IN VARCHAR2,
   P_ISSUER  IN VARCHAR2,
   P_FROM_DATE IN VARCHAR2,
   P_TO_DATE IN VARCHAR2


)
IS

   V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_BUSDATE DATE ;
   V_CIFNO VARCHAR2(50);
   v_ISSUER  VARCHAR2(50);
   v_tcph varchar2(500);
   V_CTYNAME varchar2(500);

      V_GTFEE NUMBER:=0;
   V_GTTAX NUMBER:=0;
BEGIN
   V_STROPTION := OPT;
   V_CIFNO:=P_CIFNO;
   v_ISSUER:=P_ISSUER;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF (V_CIFNO<> 'ALL')
   THEN
      V_CIFNO := P_CIFNO;
   ELSE
      V_CIFNO := '%%';
   END IF;
   IF (v_ISSUER= 'ALL') then
      v_tcph:='ALL';
      v_ISSUER := '%%';
   else
    select issuers.issuername into v_tcph From issuers where issuerid=v_ISSUER;
   end if;

    IF (V_CIFNO= 'ALL' or V_CIFNO= '%%') then
      V_CTYNAME:='ALL';
   else
    select CFMAST.fullname into V_CTYNAME From CFMAST where CIFNO=V_CIFNO;
   end if;
   OPEN PV_REFCURSOR  FOR

     WITH
    CFVIEW as (
        SELECT E.CIFNO,E.cfname FULLNAME,E.idcode IDCARDNO,E.idcardissuer IDCARDISSUER,E.PHONE,TO_CHAR(E.iddate ,'DD/MM/RRRR')  IDCARDDATE,
               E.EMAIL,E.ADDRESS,E.contact CONTACTS,E.bankaccount CASHACCOUNT,A.REPNAME ,A.REPPOSITION  ,E.FAX,
               CASE WHEN nvl(E.BANKCODE,'MSB') = 'MSB' THEN 'MSB' ELSE D.NAME END BANK_NAME,'' CITAD_BRANCH, E.TS_SEACCTID, e.OWNCODE
               FROM  CFMAST A   ,TPCP_ACCOUNT_MEMBER D,ts_cf_bond_owner E
               WHERE  E.CITAD_CODE=D.CITAD_CODE(+)
               and E.CIFNO =A.CIFNO
    )
    select t.*,ROWNUM AS STT, V_CTYNAME TENCTY from (


     select setran.cifno CIF_SELL,setran.recv_cifno CIF_BUY,
            CF1.FULLNAME FULLNAME_SELL, CF1.IDCARDNO IDCARDNO_SELL,CF1.IDCARDISSUER IDCARDISSUER_SELL,CF1.PHONE PHONE_SELL, CF1.IDCARDDATE IDCARDDATE_SELL,
            CF1.EMAIL EMAIL_SELL,CF1.ADDRESS ADDRESS_SELL, CF1.CONTACTS CONTACTS_SELL,CF1.CASHACCOUNT CASHACCOUNT_S,CF1.CASHACCOUNT CASHACCOUNT_SELL,CF1.BANK_NAME BANK_NAME_SELL
            ,CF1.CITAD_BRANCH CITAD_BRANCH_SELL,CF1.REPNAME  REPNAME_SELL,CF1.REPPOSITION REPPOSITION_SELL,CF1.FAX FAX_SELL,
            CF2.FULLNAME  FULLNAME_BUY, CF2.IDCARDNO IDCARDNO_BUY,CF2.IDCARDISSUER IDCARDISSUER_BUY,CF2.PHONE PHONE_BUY, CF2.IDCARDDATE IDCARDDATE_BUY,
            CF2.EMAIL EMAIL_BUY,CF2.ADDRESS ADDRESS_BUY, CF2.CONTACTS CONTACTS_BUY,CF2.CASHACCOUNT CASHACCOUNT_B,CF2.CASHACCOUNT CASHACCOUNT_BUY,CF2.BANK_NAME BANK_NAME_BUY
            ,CF2.CITAD_BRANCH CITAD_BRANCH_BUY,
             setran.TRADE_QTTY MATCH_QTTY,setran.NUM01 MATCH_PRICE,securities.secid,
            TO_CHAR(setran.TXDATE,'DD/MM/YYYY') TXDATE,
            mk.staff_code  MK_BY, mk.staff_name MK_NAME,ck.staff_code CK_BY,ck.staff_name CK_NAME,setran.SYMBOL,
            ts_agency_info.name BRANCHNAME, setran.TXDATE  BUYDATE
            ,CF2.OWNCODE OWNCODEBUY, CF1.OWNCODE OWNCODESELL,
            securities.cata_symbol,issuers.licenseno ISCARDNO,
            issuers.issuername, P_FROM_DATE TU_NGAY,  P_TO_DATE DEN_NGAY,
            setran.tranid EXORDERID,MK.STAFF_CODE,'' POSITION,
            useronline.staff_code MACBBH,useronline.staff_name TENCBBH,setran.tranid SHL,--, useronline.branch_code BRANCH_CODE,
            TO_CHAR(ts_product.period) KYHANSP,
            (setran.TRADE_QTTY*setran.NUM01) MATCHVAL,
            '011' MATTKHCN,'D? hoan t?t' STATUS_NAME,
            to_char(FUNC_ADD_MONTH(setran.TXDATE,ts_product.period, ts_product.PTYPE),'DD/MM/YYYY')  NGAYBANLAI
            ,setran.FEEAMT FEE,setran.TAX_OTC TAX,setran.VAT VAT, TO_CHAR(ts_product_symbol.rate) LSUAT_SPHAM,
            to_char(setran.APPROVEDATE,'DD/MM/YYYY') APPROVEDATE,

--  A.FEEAMT+REF_FEEAMT FEE, A.TAX_OTC+REF_TAX_OTC TAX, A.VAT+REF_VAT VAT
           decode(setran.tltxcd,'8102', ROUND( nvl(setran.PRO_REAL_AMOUNTVALUE,0 )),round(setran.TRANSFER_QTTY*setran.TRANSFER_PRICE)) GIATRICN,

            decode(setran.tltxcd,'8102',round(nvl(setran.pro_taxvalue,0)),setran.VAT+setran.TAX_OTC) THUECN,

            decode(setran.tltxcd,'8102',round(nvl(setran.pro_amountvalue,0)),round((setran.TRANSFER_QTTY*setran.TRANSFER_PRICE)-(setran.VAT+setran.TAX_OTC)))  GTTHUCNHAN,
            decode(setran.tltxcd,'8102',round( nvl(setran.num06,0 )),0)  LAI_DANHAN,


            securities.parvalue,round(NVL(setran.PRO_REAL_AMOUNTVALUE,0)/setran.TRADE_QTTY) PRO_REAL_AMOUNTVALUE,ts_product.code MASP,
            TO_CHAR(ts_semast.buydate,'DD/MM/YYYY') NGAY_MUA, ts_semast.BB_COSTPRICE,
            decode (setran.tltxcd,'8102','DK ban l?i','Chuy?n nh??ng') loaigd,
            CF2.CIFNO ||' - '|| CF2.FULLNAME FULLNAME_MUALAI
   from
           view_ts_setran setran
           left JOIN ts_semast ON SETRAN.seacctid= ts_semast.ts_seacctid
           left join view_ts_setran SO ON SO.TLTXCD='8100' AND SO.TRANID= TO_NUMBER(setran.CHAR03)
           left join securities on setran.symbol=securities.symbol
           left join issuers on issuers.issuerid=securities.issuerid
           left join CFVIEW CF1 on CF1.CIFNO=setran.cifno and setran.seacctid=CF1.TS_SEACCTID
           left join CFVIEW CF2 on CF2.CIFNO=setran.recv_cifno and setran.recv_seacctid  =CF2.TS_SEACCTID
           left join CFMAST ON CFMAST.ciftype in ('009','010')and CF2.cifno =CFMAST.cifno
           left join useronline mk on to_Char(mk.id)=setran.CREATED_BY
           left join ts_agency_info on mk.BRANCH_CODE= ts_agency_info.code
           left join useronline ck on ck.id = setran.tlid
           left  join useronline on useronline.id=setran.brokerid
           LEFT JOIN ts_product ON setran.PRODUCTID = ts_product.productid
           LEFT JOIN ts_product_symbol ON ts_product_symbol.productid = ts_product.productid  AND ts_product_symbol.symbol= setran.SYMBOL
           where setran.status='A' and (setran.tltxcd='8102' or (setran.tltxcd='2209' and setran.TRANSTYPE='06'))
           AND trunc(setran.APPROVEDATE) >= TO_DATE(P_FROM_DATE,'DD/MM/YYYY')
           AND trunc(setran.APPROVEDATE) <= TO_DATE(P_TO_DATE,'DD/MM/YYYY')
           and setran.recv_cifno like V_CIFNO
           and to_char(issuers.issuerid) like v_ISSUER

           ) t
           ;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;
/
