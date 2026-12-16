CREATE OR REPLACE PACKAGE                             pkg_manual_cancel_order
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
 PROCEDURE pkg_cancel_order_by_id
    ( P_ORDERID IN NUMBER  );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_manual_cancel_order
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE pkg_cancel_order_by_id
    ( P_ORDERID IN NUMBER)
    IS
     V_COUNT NUMBER;
    V_OD_TRAN_ID NUMBER;
    V_BUSDATE DATE DEFAULT F_BUSDATE();

    -- THONG TIN CUA LENH CU
    V_OD_STATUS VARCHAR2(1) DEFAULT '';
    V_SIDE VARCHAR2(1) DEFAULT '';
    V_SYMBOL VARCHAR2(50) DEFAULT '';
    V_PRODUCT_ID  NUMBER;
    V_SE_MAST_ID NUMBER;
    V_CIFNO NUMBER;
    V_ACCOUNT_NO VARCHAR2(30) DEFAULT '';
    V_REMAIN_QTTY NUMBER;                               -- KL CON LAI CUA LENH GOC
    --V_ORDER_QTTY NUMBER;
    V_ORDER_PRICE  NUMBER;                                    -- GIA LENH GOC
    V_PRICE_TYPE VARCHAR2(1) DEFAULT '';
    V_YIELD             NUMBER;
    V_REF_YIELD         NUMBER ;
    V_ORDERID           NUMBER ;
    V_REF_ORDERID       NUMBER ;

    V_BRID NUMBER; -- ID CUA CHI NHANH
    V_BROKER_ID NUMBER;

   BEGIN

    SELECT STATUS, A.SIDE, A.CIFNO, A.AFACCTNO, SYMBOL, A.PRODUCTID,A.REMAIN_QTTY, A.ORDER_PRICE, A.PRICE_TYPE, A.SEACCTID, NVL(A.YIELD,0)
    INTO V_OD_STATUS, V_SIDE, V_CIFNO, V_ACCOUNT_NO, V_SYMBOL, V_PRODUCT_ID, V_REMAIN_QTTY, V_ORDER_PRICE,V_PRICE_TYPE, V_SE_MAST_ID, V_YIELD
    FROM TS_ODMAST A WHERE A.ORDERID = P_ORDERID AND A.STATUS <> 'C';


       UPDATE TS_ODMAST A SET A.CANCEL_QTTY = A.ORDER_QTTY, A.REMAIN_QTTY = 0, A.STATUS = 'C' ,
       REAL_CANCEL_QTTY = REAL_CANCEL_QTTY + ORDER_QTTY  ,REJECTDATE = f_busdate, REJECTDES ='HUY MANUAL THEO YC CUA CHI HUYEN'
       WHERE A.ORDERID = P_ORDERID;

       UPDATE TS_ODTRAN A SET A.STATUS = 'C' ,REJECTDATE = f_busdate, REJECTDES ='HUY MANUAL THEO YC CUA CHI HUYEN'  WHERE A.ORDERID = P_ORDERID;

        IF V_SIDE = 'S' THEN
            -- GHI TANG TRU?NG KL KY QU?
            UPDATE TS_SEMAST A SET A.SECUREDQTTY = A.SECUREDQTTY - V_REMAIN_QTTY, A.TRADEQTTY = A.TRADEQTTY + V_REMAIN_QTTY
            WHERE A.TS_SEACCTID = V_SE_MAST_ID;
            --THEM LOG
            PKG_LOG.LOGMSG('[2020.09.23]  HUY = TAY CHI HUYEN YC P_ORDERID:' || TO_CHAR(P_ORDERID) || ' V_SE_MAST_ID:' || TO_CHAR(V_SE_MAST_ID) || ' V_REMAIN_QTTY:'
            || TO_CHAR(V_REMAIN_QTTY) || ' V_CIFNO:' || TO_CHAR(V_CIFNO));
        ELSE
            PKG_LOG.LOGMSG('[2020.09.23] LENH MUA  P_ORDERID:' || TO_CHAR(P_ORDERID));
        END IF;
    COMMIT ;

   EXCEPTION WHEN OTHERS THEN
          ROLLBACK  ;
   END;

   -- Enter further code below as specified in the Package spec.
END;
/
