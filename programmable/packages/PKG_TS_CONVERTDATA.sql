CREATE OR REPLACE PACKAGE                             pkg_ts_convertdata
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below

   PROCEDURE PKG_INSERT_SETRAN
   (
      P_CIFNO                   IN NUMBER ,
      P_BUSDATE                 IN DATE ,
      P_BRID                    IN VARCHAR2 ,
      P_TLID                    IN NUMBER ,
      P_SEACCTID                IN NUMBER ,
      P_ACCOUNT                 IN VARCHAR2 ,
      P_SYMBOL                  IN VARCHAR2 ,
      P_DEPOSITY_QTTY           IN NUMBER ,
      P_DEPOSITY_PRICE          IN NUMBER ,
      P_DEPOSITY_REST_QTTY      IN NUMBER ,
      --ID BROKER ID BANG USERONLINE
      P_SALEID                  IN NUMBER ,
      P_FEE_DEPOSITY            IN NUMBER ,
      P_DEPOSITYCODE            IN VARCHAR2 ,
      P_DESC                    IN VARCHAR2 ,
      P_PRODUCT_DEFAULT         IN NUMBER ,
      P_CATE_SYMBOL_ID          IN NUMBER , --CATA_ID BANG SECURITIES_CATALOGUE
      P_RETURN OUT NUMBER
   );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_convertdata
IS


   PROCEDURE PKG_INSERT_SETRAN
   (
      P_CIFNO                   IN NUMBER ,
      P_BUSDATE                 IN DATE ,
      P_BRID                    IN VARCHAR2 ,
      P_TLID                    IN NUMBER ,
      P_SEACCTID                IN NUMBER ,
      P_ACCOUNT                 IN VARCHAR2 ,
      P_SYMBOL                  IN VARCHAR2 ,
      P_DEPOSITY_QTTY           IN NUMBER ,
      P_DEPOSITY_PRICE          IN NUMBER ,
      P_DEPOSITY_REST_QTTY      IN NUMBER ,
      --ID BROKER ID BANG USERONLINE
      P_SALEID                  IN NUMBER ,
      P_FEE_DEPOSITY            IN NUMBER ,
      P_DEPOSITYCODE            IN VARCHAR2 ,
      P_DESC                    IN VARCHAR2 ,
      P_PRODUCT_DEFAULT         IN NUMBER ,
      P_CATE_SYMBOL_ID          IN NUMBER , --CATA_ID BANG SECURITIES_CATALOGUE
      P_RETURN OUT NUMBER
   )
   IS
       V_TRANID                 NUMBER DEFAULT  0  ;
       V_TLTX                   VARCHAR(4) := '2210' ;
       --KHI DUYET CONVERT MOI SINH NEN SE UPDATE = DA DUYET LUON
       V_STATUS                 VARCHAR2(1) :='A' ;
       V_FEE_TRAN               NUMBER DEFAULT  0  ;
       V_FEE_RATE_AFMAST        NUMBER DEFAULT  0  ;
       V_TAX_VALUE              NUMBER DEFAULT  0  ;
   BEGIN
    P_RETURN:=0 ;
    V_TRANID:= TS_SEQ_SETRAN.NEXTVAL ;

    INSERT INTO TS_SETRAN (TRANID,  TXDATE,  TXNUM,  TLTXCD,  BUSDATE,  STATUS,
        BRID,  TLID,  APPROVEID,  SEACCTID,  AFACCTNO, RECV_SEACCTID,  RECV_AFACCTNO,  RECV_CIACCTID,  SYMBOL,
        TRADE_QTTY,  TRANSFER_QTTY,  TRANSFER_PRICE,  REST_QTTY, REST_TRANSFER_QTTY,  TRANSFER_TYPE,  FEEAMT,
        BROKERID,    BROKER_FEE,
        TRANS_RATE,  FEE_TRANS,  FEE_DISCOUNT, VAT,  BANKNAME,  BANKACCOUNT,
        CHAR01,  CHAR02,  CHAR03, TXDESC,  DELETED,  CREATED_BY,  CREATED_DATE ,PRODUCTID ,CIFNO ,TOTALQTTY, TOTALORTHER ,CATA_ID ,
         approvedate  )

        VALUES(V_TRANID ,P_BUSDATE,NULL,V_TLTX,P_BUSDATE,V_STATUS,
        P_BRID,P_TLID,P_TLID,P_SEACCTID,P_ACCOUNT,0,'' , 0 ,P_SYMBOL,
        0,P_DEPOSITY_QTTY,P_DEPOSITY_PRICE,0,P_DEPOSITY_REST_QTTY,NULL,V_FEE_TRAN
        ,P_SALEID,0,   V_FEE_RATE_AFMAST,V_FEE_TRAN,P_FEE_DEPOSITY,V_TAX_VALUE, NULL,NULL                              -- BANKACCOUNT
        ,P_DEPOSITYCODE,NULL,NULL, P_DESC ,0,PKG_TS_COMMON.C_DB_ACTION_BY,P_BUSDATE ,P_PRODUCT_DEFAULT ,P_CIFNO ,0 , 0 ,P_CATE_SYMBOL_ID ,
         P_BUSDATE
         );

   EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN:= -1;
    RAISE;
   END ;

   -- ENTER FURTHER CODE BELOW AS SPECIFIED IN THE PACKAGE SPEC.
END;
/
