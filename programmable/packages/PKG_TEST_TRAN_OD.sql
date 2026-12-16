CREATE OR REPLACE PACKAGE                             pkg_test_tran_od
  IS
--
  PROCEDURE PKG_APPROVE_IOD (
    P_IODID         IN NUMBER ,   --ID BANG TS_IOD
    P_ODTRAND       IN NUMBER ,   --ID BANG TS_ODTRAN
    P_RETURN        OUT NUMBER
     );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_test_tran_od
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
 PROCEDURE PKG_APPROVE_IOD (
    P_IODID         IN NUMBER ,   --ID BANG TS_IOD
    P_ODTRAND       IN NUMBER ,   --ID BANG TS_ODTRAN
    P_RETURN        OUT NUMBER
     )
IS

    V_MATCH_QTTY            NUMBER  :=0  ;
    V_SIDE_IOD              VARCHAR2(1)  ;
    V_ORDERID_BUY           NUMBER  :=0  ;
    V_ORDERID_SELL          NUMBER  :=0  ;
    V_SEID_SELL             NUMBER  :=0  ;
    V_ORDERID               NUMBER  :=0 ;
    V_REF_ORDERID           NUMBER  :=0 ;

    V_SEACCTID              NUMBER  :=0 ;
    V_REF_SEACCTID          NUMBER  :=0 ;
    V_COUNT                 NUMBER  :=0 ;
    V_BUSDATE               DATE ;
    V_CHECKED               NUMBER :=0;
    V_PAYMENT_DATE          DATE ;
    V_RETURN_RETURN VARCHAR2(32000) DEFAULT '';
    V_BRANCH_ID NUMBER DEFAULT 0;
    V_BUYBB VARCHAR2(10) DEFAULT '';
    V_ODTRAN_SELL NUMBER DEFAULT '';
BEGIN
        P_RETURN:=0 ;
        V_BUSDATE := F_BUSDATE ;


            SELECT ORDERID INTO V_ORDERID FROM TS_ODTRAN WHERE  ODTRAN_ID = P_ODTRAND ;
            --NEU DUYET LENH BAN CHI UPDATE IOD VE P DE CONFIRM TIEN

           UPDATE TS_ODMAST SET STATUS = 'A' , APRROVEBY ='xxxx',APPROVEDATE = V_BUSDATE , CHAR01 ='STEP 1' WHERE ORDERID = V_ORDERID AND  STATUS ='N' ;

           -- LAY THONG TIN LENH TRONG IOD RA DE HUY
           SELECT  MATCH_QTTY ,ORDERID ,REF_ORDERID   , SEACCTID , REF_SEACCTID, SIDE, DECODE(SIDE, 'S', ODTRANID, REF_ODTRANID)
           INTO  V_MATCH_QTTY, V_ORDERID ,V_REF_ORDERID ,V_SEACCTID, V_REF_SEACCTID,V_SIDE_IOD, V_ODTRAN_SELL
           FROM TS_IOD WHERE    EXORDERID = P_IODID AND DELETED =0 ;
           --LAY ID BANG TS_SEMAST DE GIAI TOA LENH HUY
           IF(V_SIDE_IOD ='S') THEN
                V_SEID_SELL:= V_SEACCTID ;
           ELSE
                V_SEID_SELL:= V_REF_SEACCTID ;
           END IF;
          -- PKG_LOG.LOGMSG('20200412 PKG_APPROVE_IOD P_IODID:' || TO_CHAR(P_IODID)  );
           UPDATE TS_IOD SET STATUS ='A', CHAR01 = 'D' , char02='STEP 2 ',  APRROVEBY = 'xxx',APPROVEDATE = V_BUSDATE   ,NUM03=1   WHERE  EXORDERID = P_IODID ;

           --1.1.GHI NHAN LENH KHOP VAO ODMAST
           UPDATE TS_ODMAST SET  REAL_EXEC_QTTY = REAL_EXEC_QTTY + V_MATCH_QTTY , CHAR02 ='STEP 2'   WHERE ORDERID =  V_ORDERID ;

           --2.2.GHI GIAM LENH DOI UNG
           UPDATE TS_ODMAST SET  REAL_EXEC_QTTY = REAL_EXEC_QTTY + V_MATCH_QTTY    WHERE ORDERID =  V_REF_ORDERID ;
           --SINH GIAO DICH CHUYEN PHOI VE BO CUA BEN BAN


           UPDATE  TS_ODTRAN SET   CHAR02= 'STEP 2' WHERE  ODTRAN_ID = P_ODTRAND ;

EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN := -1;

END ;



   -- Enter further code below as specified in the Package spec.
END;
/
