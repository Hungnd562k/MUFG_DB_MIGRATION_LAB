CREATE OR REPLACE PROCEDURE                             ot0007a
   (

   OPT    IN VARCHAR2,
   BRID   IN VARCHAR2,

   IDATE  IN VARCHAR2,
   P_EXORDEERID  IN VARCHAR2,
    PV_REFCURSOR  OUT PKG_REPORT.REF_CURSOR
)
IS

   V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_BUSDATE DATE ;
   V_SYMBOL        VARCHAR2 (50);
   V_CIFNO         VARCHAR2 (50);
   V_OWNCODE       VARCHAR2 (50);
   vCURRDATE DATE;

BEGIN
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL') THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;





       OPEN PV_REFCURSOR  FOR
        SELECT ROWNUM AS STT ,CUR.* FROM (
                                 SELECT IDATE AS NGAYIN,    '' RPTNAME,
        TSBUY.OWNCODE AS MA_TRAICHU, S.cata_symbol AS MA_TP,
                TO_NUMBER(SUBSTR(NVL(S.EXPIRE_DATE,TRUNC(SYSDATE)),8,12)) - TO_NUMBER(SUBSTR(NVL(S.ISSUEDATE,TRUNC(SYSDATE)),8,12)) THOI_HAN,
                S.ISSUEDATE, S.EXPIRE_DATE , TSBUY.cfname FULLNAME,TSBUY.idcode IDCARDNO,
                TSBUY.iddate IDCARDDATE ,TSBUY.idcardissuer IDCARDISSUER,AL.VN_CDCONTENT CIFTYPE,
                TSBUY.address ADDRESS ,
               TS_SEMAST.TRADEQTTY + TS_SEMAST.MORTAGEQTTY + TS_SEMAST.SECUREDQTTY + TS_SEMAST.WITHDRAWQTTY
                + TS_SEMAST.TRANSFERQTTY + TS_SEMAST.CAQTTY + TS_SEMAST.KEEPINGQTTY + TS_SEMAST.MORTAGEQTTY_WAITING AS QTTY,
                issuers.ISSUERNAME,
                NVL(S.ISSUEDQTTY,0) ISSUEDQTTY, NVL(S.CIRCULATIONQTTY,0) CIRCULATIONQTTY,
                NVL(S.PARVALUE,0) PARVALUE, TSBUY.CIFNO,TSBUY.bankaccount BANKACCOUNT,
                CASE WHEN S.COUPON_TYPE = 'FIX' THEN S.COUPON_RATE ELSE s.FIRST_RATE END LAI_SUAT,
                issuers.LICENSENO TCPH_DKKD, issuers.LICENSEDATE TCPH_NGAY_CAP,issuers.LICENSEISSUER TCPH_NOI_CAP,
                A.EXORDERID TCPH_DIA_CHI,
                f_numbertochar((TS_SEMAST.TRADEQTTY + TS_SEMAST.MORTAGEQTTY + TS_SEMAST.SECUREDQTTY + TS_SEMAST.WITHDRAWQTTY + TS_SEMAST.TRANSFERQTTY + TS_SEMAST.CAQTTY
                    + TS_SEMAST.KEEPINGQTTY + TS_SEMAST.MORTAGEQTTY_WAITING) * NVL(S.PARVALUE,0) ) THANH_TIEN,

                 REPLACE(TO_CHAR(nvl(s.margin_rate,0)),'.',',') BIEN_DO    ,
                  (BASE64_TO_BLOB( zt_qr.p_qr_as_img_base64(

                    'D:'||TO_CHAR(TS_SEMAST.buydate,'DD/MM/YY')||chr(13)||
                    'CF:'||A.cifno||chr(13)||
                    'ID:'||TSBUY.idcode||chr(13)||
                    'SH:'||TSBUY.OWNCODE||chr(13)||
                    'B:'||TSBUY.bankaccount||chr(13)||
                    'SM:'||S.CATA_SYMBOL||chr(13)||
                    'Q:'||to_Char(TS_SEMAST.TRADEQTTY + TS_SEMAST.MORTAGEQTTY + TS_SEMAST.SECUREDQTTY + TS_SEMAST.WITHDRAWQTTY + TS_SEMAST.TRANSFERQTTY + TS_SEMAST.CAQTTY
                    + TS_SEMAST.KEEPINGQTTY + TS_SEMAST.MORTAGEQTTY_WAITING)||chr(13)||
                    'T:'||to_Char(ts_product.period)||chr(13)||
                    'RT:'||to_Char(ts_product_symbol.Rate)||chr(13)||
                    '1:1:1:SE:'||TO_CHAR(TS_SEMAST.TS_SEACCTID)

                  ,'L',32))) QRCODE
         FROM  view_iod_hist A
         LEFT JOIN view_ts_odmast B ON (A.ORDERID = B.ORDERID AND A.SIDE='B') OR (A.REF_ORDERID = B.ORDERID AND A.SIDE='S')
         LEFT JOIN TS_SEMAST ON (ts_semast.ts_seacctid = A.SEACCTID  AND A.SIDE='B') or  (ts_semast.ts_seacctid = A. REF_SEACCTID  AND A.SIDE='S')
         LEFT JOIN ts_product ON TS_SEMAST.productid = ts_product.productid
         LEFT JOIN ts_product_symbol ON ts_product_symbol.productid = ts_product.productid  AND ts_product_symbol.symbol= A.SYMBOL
         left join ts_cf_bond_owner TSBUY on TSBUY.TS_SEACCTID = (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
         left JOIN CFMAST CF ON TSBUY.CIFNO=CF.CIFNO
         left JOIN ALLCODE AL ON CF.CIFTYPE = AL.CDVAL AND CDTYPE ='CFMAST' AND CDNAME ='CIFTYPE'
         left join securities  S ON S.symbol=A.SYMBOL
         left join issuers ON S.issuerid=issuers.issuerid
         left join CFMAST ON issuers.issuerid = CFMAST.issuerid and CFMAST.ciftype='009'
         WHERE A.EXORDERID = P_EXORDEERID AND A.STATUS='D'
        )CUR;


EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;
/
