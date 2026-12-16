CREATE OR REPLACE PROCEDURE                             se0022 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   T_DATE         IN       VARCHAR2,
   P_NOINHANPHONGTOA IN VARCHAR2
)
IS


   V_STROPTION     VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);                 -- USED WHEN V_NUMOPTION > 0
BEGIN
   V_STROPTION := OPT;


  IF (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   OPEN PV_REFCURSOR FOR
        SELECT
            CF.FULLNAME FULLNAME ,(A2.VN_CDCONTENT || ' ' || A1.VN_CDCONTENT) SECTYPE ,AF.AFACCTNO AFACCTNO,
            (
                CASE
                    WHEN (CF.CIFTYPE IN ('003','006'))  THEN CASE WHEN AF.DORF='F' THEN CF.TRADINGCODE ELSE CF.IDCARDNO END
                    ELSE
                        (
                            CASE
                                WHEN (CF.CIFTYPE ='007') THEN AF.TRADINGCODE
                            ELSE
                                CASE WHEN CF.DORF='F' THEN CF.TRADINGCODE  ELSE CF.IDCARDNO  END
                            END
                        )
                END
            )  IDCARDNO,

            (
                CASE
                    WHEN (CF.CIFTYPE IN ('003','006'))  THEN
                        CASE WHEN AF.DORF='F' THEN CF.TRADINGDATE ELSE CF.IDCARDDATE END
                    ELSE
                    (
                        CASE WHEN (CF.CIFTYPE ='007') THEN AF.TRADINGDATE
                        ELSE
                            CASE WHEN CF.DORF='F' THEN CF.TRADINGDATE ELSE CF.IDCARDDATE END
                        END
                    )
                END
            ) IDCARDDATE,

            ST.TXNUM TXNUM, ST.TXDATE TXDATE,
            ST.SYMBOL SYMBOL,( NVL(ST.QUANTITY,0) + NVL(ST.RESTRICTEDQTTY , 0)) QUANTITY,
            ST.TXDESC TXDESC, MK.MARKET_NAME MARKET_NAME , MK.MARKET_ID MARKET_ID,MK.MARKET_CODE,
            ST.DATECONTRACT, ST.OVRRQS, NNPT.NAME AS NOI_NHAN_PHONG_TOA
        FROM
            (SELECT * FROM SETRAN ) ST , CFMAST CF , AFMAST AF , MARKETS MK , SECURITIES SEC ,
            (SELECT * FROM ALLCODE WHERE CDTYPE = 'SETRAN' AND CDNAME = 'SECTYPE' ) A1 ,
            (SELECT * FROM ALLCODE WHERE CDTYPE = 'SECURITIES' AND CDNAME = 'TYPECLD') A2,
            NOI_NHAN_PHONG_TOA NNPT

        WHERE
            ST.TLTXCD = '2232'
            AND ST.STATUS IN (2, 11)
            AND A1.CDVAL = ST.TXTYPE
            AND ST.AFACCTNO = AF.AFACCTNO
            AND AF.CIFNO = CF.CIFNO
            AND SEC.MARKETID = MK.MARKET_ID
            AND SEC.SECID = ST.SECID
            AND SEC.TYPE = A2.CDVAL
            AND ST.NOI_NHAN_PHONG_TOA(+) = NNPT.CODE
            AND ST.TXDATE = TO_DATE(T_DATE ,'DD/MM/YYYY')
            AND UPPER(ST.NOI_NHAN_PHONG_TOA) = UPPER(P_NOINHANPHONGTOA)
        ;

EXCEPTION
     WHEN OTHERS
   THEN
   RAISE;
END;
/
