CREATE OR REPLACE PROCEDURE                             ot0015
   (
   PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   P_ISSUERID IN VARCHAR2,
   P_CATA_SYMBOL IN VARCHAR2,
   P_SYMBOL IN VARCHAR2,
   I_DATE IN VARCHAR2

)
IS

   V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_BUSDATE DATE ;
   V_IDATE VARCHAR(20);
   V_CATA_SYMBOL VARCHAR(20);
   V_ISSUERID VARCHAR(20);
   V_SYMBOL VARCHAR(50);
   V_TENTCPH NVARCHAR2(500);

BEGIN

   V_STROPTION := OPT;
   V_SYMBOL:=P_SYMBOL;
   V_ISSUERID:=P_ISSUERID;
   V_CATA_SYMBOL:= P_CATA_SYMBOL;
   V_BUSDATE:= func_get_busdate();
   V_IDATE:=I_DATE;
   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF (V_ISSUERID<> 'ALL')
   THEN
      V_ISSUERID := P_ISSUERID;
      SELECT issuers.issuername INTO V_TENTCPH fROM issuers WHERE issuers.issuerid=V_ISSUERID;
   ELSE
      V_ISSUERID := '%%';
      V_TENTCPH:='ALL';
   END IF;

    IF (V_SYMBOL<> 'ALL')
   THEN
      V_SYMBOL := P_SYMBOL;
   ELSE
      V_SYMBOL := '%%';
   END IF;

    IF (V_CATA_SYMBOL<> 'ALL')
   THEN
      V_CATA_SYMBOL := P_CATA_SYMBOL;
   ELSE
      V_CATA_SYMBOL := '%%';
   END IF;

   OPEN PV_REFCURSOR  FOR
        WITH V_SEMAST AS
        (
            SELECT a.ts_seacctid, a.afacctno, a.symbol, a.opndate, a.clsdate,
                 a.lastdate, a.status, a.listedqtty, a.tradeqtty,
                 a.restrictedqtty, a.mortageqtty, a.mortagevalue, a.blockedqtty,
                 a.odblockqtty, a.securedqtty, a.withdrawqtty, a.transferqtty,
                 a.caqtty, a.nettingqtty, a.listingqtty, a.relistingqtty,
                 a.keepingqtty, a.costprice, a.costdate, a.productid, a.rate,
                 a.deleted, a.created_by, a.created_date, a.modifiled_by,
                 a.modifiled_date, a.mortagedate, a.mortagecontract,
                 a.bankaccount, a.banknamemorgage, a.mortageqtty_waiting,
                 a.mortagevalue_waiting, a.mortage_interest, a.saleid,
                 a.ref_saleid, a.exorderid, a.cata_id, a.buydate, a.buybb,
                 a.ch_product_date, a.bb_costprice, a.bb_productnew_id,
                 a.pro_expdate, a.pro_amount_tmp, a.pro_right_amount_tmp,
                 a.pro_taxamount
            FROM ts_semast a  where V_BUSDATE=TO_DATE(V_IDATE,'DD/MM/YYYY') and a.deleted=0 and status ='A'
            UNION
            SELECT a.ts_seacctid, a.afacctno, a.symbol, a.opndate, a.clsdate,
                 a.lastdate, a.status, a.listedqtty, a.tradeqtty,
                 a.restrictedqtty, a.mortageqtty, a.mortagevalue, a.blockedqtty,
                 a.odblockqtty, a.securedqtty, a.withdrawqtty, a.transferqtty,
                 a.caqtty, a.nettingqtty, a.listingqtty, a.relistingqtty,
                 a.keepingqtty, a.costprice, a.costdate, a.productid, a.rate,
                 a.deleted, a.created_by, a.created_date, a.modifiled_by,
                 a.modifiled_date, a.mortagedate, a.mortagecontract,
                 a.bankaccount, a.banknamemorgage, a.mortageqtty_waiting,
                 a.mortagevalue_waiting, a.mortage_interest, a.saleid,
                 a.ref_saleid, a.exorderid, a.cata_id, a.buydate, a.buybb,
                 a.ch_product_date, a.bb_costprice, a.bb_productnew_id,
                 a.pro_expdate, a.pro_amount_tmp, a.pro_right_amount_tmp,
                 a.pro_taxamount
            FROM ts_semast_hist a where A.histdate=TO_DATE(V_IDATE,'DD/MM/YYYY') and a.deleted=0 and status ='A'
        ),
        V_COUPON AS (
            SELECT SECID,ISSUEDATE NGAYDAUKY,REALRATE_TEXT FROM  ts_securites_cashflow WHERE STATUS ='A' AND DELETED=0
            AND TO_DATE(V_IDATE,'DD/MM/YYYY') >=ts_securites_cashflow.ISSUEDATE
            AND TO_DATE(V_IDATE,'DD/MM/YYYY') <ts_securites_cashflow.EXPIREDATE
        )
        SELECT ROW_NUMBER() OVER (ORDER BY TS_SEACCTID asc) STT, CIF,MA_TRAI_CHU,TEN_KH,CMND,SOTK,SOLUONG SOLUONGMUA,GIAMUA,SO_TIENMUA
        ,TO_CHAR(NGAYMUA,'DD/MM/YYYY') NGAYMUA,MA_SANPHAM,TO_CHAR(NGAY_DEN_HAN_SP,'DD/MM/YYYY') NGAY_DEN_HAN_SP,LS_SANPHAM,
NVL(SOTIEN_LAI,0) SOTIEN_LAI,NVL(US.USERNAME, US.EMAIL) USERNAME, NVL( AG.CODE, US.BRANCH_CODE) AS CHI_NHANH,
V_IDATE NGAY,V_TENTCPH TENTCPH,P_CATA_SYMBOL CATASYMBOL,P_SYMBOL SYMBOL,TS_SEACCTID,
cata_symbol VO_CATA,symbol VO_SYMBOL,iddate idate, A.idcardissuer,TTPHONGTOA,
useronline.staff_code||'-'||NVL(useronline.email,'') CFBROKER,ISSUEDATE,EXPIRE_DATE,NVL(A1.CIFNO,0) CIFCORE,NVL(A1.STATUS,0) STATUS,

FIRST_RATE,TO_CHAR(NGAYDAUKy,'YYYY-MON-DD') NGAYDAUKY,REALRATE_TEXT,
        MASP_CU,NGAY_DEN_HAN_SP_CU,LS_SANPHAM_CU

--<#RptData.STT>    <#RptData.VO_CATA>    <#RptData.VO_SYMBOL>    <#RptData.ISSUEDATE>    <#RptData.EXPIRE_DATE>    <#RptData.MA_TRAI_CHU>    <#RptData.CIF>    <#RptData.TEN_KH>    <#RptData.CMND>    <#RptData.IDATE>    <#RptData.IDCARDISSUER>    <#RptData.SOTK>    <#RptData.CIFCORE>    <#RptData.STATUS>     <#RptData.SOLUONGMUA>      <#RptData.GIAMUA>      <#RptData.SO_TIENMUA>     <#RptData.NGAYMUA>     <#RptData.MA_SANPHAM>      <#RptData.NGAY_DEN_HAN_SP>     <#RptData.LS_SANPHAM>     <#RptData.SOTIEN_LAI>     <#RptData.USERNAME>    <#RptData.CFBROKER>    <#RptData.CHI_NHANH>    <#RptData.TTPHONGTOA>

  FROM (
        SELECT a.TS_SEACCTID,  A.SALEID AS SALEID,
         AF.CIFNO AS CIF,CFB.OWNCODE AS MA_TRAI_CHU,  CF.FULLNAME AS TEN_KH, CF.IDCARDNO AS CMND , CFB.BANKACCOUNT AS SOTK,
         (A.TRADEQTTY + A.LISTEDQTTY +  A.MORTAGEQTTY + A.SECUREDQTTY +A.TRANSFERQTTY+ A.WITHDRAWQTTY + A.CAQTTY + A.KEEPINGQTTY + A.MORTAGEQTTY_WAITING ) AS SOLUONG,
         A.BB_COSTPRICE AS GIAMUA, (A.TRADEQTTY + A.LISTEDQTTY + A.MORTAGEQTTY +A.TRANSFERQTTY+  A.SECUREDQTTY + A.WITHDRAWQTTY + A.CAQTTY + A.KEEPINGQTTY + A.MORTAGEQTTY_WAITING ) * A.BB_COSTPRICE AS SO_TIENMUA,
         A.BUYDATE AS NGAYMUA, NVL(PRO.CODE,'') AS MA_SANPHAM, A.PRO_EXPDATE AS NGAY_DEN_HAN_SP, NVL(PROS.RATE,0) AS LS_SANPHAM,
         A.PRO_AMOUNT_TMP*(A.TRADEQTTY + A.LISTEDQTTY + A.MORTAGEQTTY +A.TRANSFERQTTY+  A.SECUREDQTTY + A.WITHDRAWQTTY + A.CAQTTY + A.KEEPINGQTTY + A.MORTAGEQTTY_WAITING ) AS SOTIEN_LAI, se.cata_symbol,se.symbol,CFB.iddate, CFB.idcardissuer,
         case when A.MORTAGEQTTY+A.MORTAGEQTTY_WAITING>0 then 'X' ELSE '' END TTPHONGTOA,
         TO_CHAR(SE.ISSUEDATE,'DD/MM/YYYY') ISSUEDATE,TO_CHAR(SE.EXPIRE_DATE,'DD/MM/YYYY') EXPIRE_DATE,

         nvl(SE.FIRST_RATE,0)FIRST_RATE,V_COUPON.NGAYDAUKY,V_COUPON.REALRATE_TEXT,
         P1.CODE MASP_CU,CASE WHEN P1.CODE IS NULL THEN NULL ELSE A.CH_PRODUCT_DATE END AS NGAY_DEN_HAN_SP_CU,
         NVL(P2.RATE,0) AS LS_SANPHAM_CU

         FROM  V_SEMAST A
         INNER JOIN TS_CF_BOND_OWNER CFB ON A.TS_SEACCTID = CFB.TS_SEACCTID and CFB.status='A' and CFB.deleted=0
         INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
         INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO AND CF.DELETED = 0
         LEFT JOIN TS_PRODUCT PRO ON A.PRODUCTID = PRO.PRODUCTID
         LEFT JOIN TS_PRODUCT_SYMBOL PROS ON A.PRODUCTID = PROS.PRODUCTID AND A.SYMBOL = PROS.SYMBOL

          LEFT JOIN (
            select PROD_ID_NEW,PROD_ID,TS_SEACCTID from  (SELECT DISTINCT PROD_ID_NEW,(PROD_ID) PROD_ID,TS_SEACCTID FROM ts_semast_change_prod
                inner join TS_PRODUCT on TS_PRODUCT.productid=PROD_ID_NEW and TS_PRODUCT.isdefault='Y'
                 WHERE ts_semast_change_prod.STATUS ='A' AND DELETED=0 AND TRAN_TYPE='0'

                )
          ) CHANGEPROD ON
             CHANGEPROD.PROD_ID_NEW=PRO.PRODUCTID AND CHANGEPROD.TS_SEACCTID=A.TS_SEACCTID and PRO.isdefault='Y'--AND CHANGEPROD.TRAN_TYPE='0'
         LEFT JOIN  TS_PRODUCT P1 ON P1.PRODUCTID = CHANGEPROD.PROD_ID
         LEFT JOIN TS_PRODUCT_SYMBOL P2 ON P1.PRODUCTID = P2.PRODUCTID AND A.SYMBOL = P2.SYMBOL


         INNER JOIN securities SE ON SE.SYMBOL = A.SYMBOL
         INNER JOIN issuers ON issuers.issuerid=SE.issuerid
         INNER JOIN securities_catalogue SC ON SC.CATA_SYMBOL = SE.CATA_SYMBOL
         LEFT JOIN V_COUPON ON V_COUPON.SECID= SE.SECID

        WHERE  (A.TRADEQTTY + A.LISTEDQTTY +  A.MORTAGEQTTY + A.SECUREDQTTY +A.TRANSFERQTTY+ A.WITHDRAWQTTY + A.CAQTTY + A.KEEPINGQTTY + A.MORTAGEQTTY_WAITING ) > 0
        AND issuers.issuerid LIKE V_ISSUERID
        and sc.cata_symbol like V_CATA_SYMBOL
        AND SE.SYMBOL LIKE V_SYMBOL
        ) A
        LEFT JOIN (
        SELECT TLID as ID ,  TLID, TLNAME,ACTIVE_DIRECTORY_NAME AS USERNAME, TLFULLNAME, ACTIVE_DIRECTORY_NAME AS EMAIL ,
         '' phone,'BACK' TYPEUSER,'N' locked, brid as BRANCH_CODE
         FROM TLPROFILES
        UNION ALL
         SELECT ID, ID TLID,USERNAME TLNAME, USERNAME  , STAFF_NAME AS  TLFULLNAME, EMAIL ,
         phone, 'ONLINE' TYPEUSER ,locked, BRANCH_CODE FROM useronline
         )
         US ON A.SALEID = US.ID
         LEFT JOIN TS_AGENCY_INFO AG ON US.BRANCH_CODE =  AG.CODE
         LEFT JOIN CFMAST ON CFMAST.cifno= A.CIF
         LEFT JOIN useronline ON CFMAST.brokerid=useronline.id
         LEFT JOIN  ( select distinct accountno,CIFNO,STATUS from api_sync_balance) A1 ON A1.accountno =A.SOTK
         ORDER BY TS_SEACCTID asc
        ;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;
/
