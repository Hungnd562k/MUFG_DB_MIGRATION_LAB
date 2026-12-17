CREATE OR REPLACE PACKAGE                             pkg_test_transaction
  IS

PROCEDURE PKG_HO_APPROVE_ODER_NEW
 (
     P_EXORDERID            IN NUMBER   ,
     P_ODTRAND              IN NUMBER ,   --ID BANG TS_ODTRAN
     P_RETURN               OUT NUMBER
 );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_test_transaction
IS

PROCEDURE PKG_HO_APPROVE_ODER_NEW
 (
     P_EXORDERID            IN NUMBER   ,
     P_ODTRAND       IN NUMBER ,   --ID BANG TS_ODTRAN
     P_RETURN               OUT NUMBER
 )
 IS

 BEGIN
    P_RETURN:=0;
    UPDATE TS_IOD SET  STATUS ='D' , char03 ='STEP 3' ,  HO_APPROVE_BY ='xxx' , HO_APPROVE_DATE  =f_busdate
            WHERE  EXORDERID =P_EXORDERID  AND  STATUS ='A' ;

    UPDATE  TS_ODTRAN SET STATUS= 'A' ,CHAR03= 'STEP 3' WHERE  ODTRAN_ID = P_ODTRAND ;


 EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN:= -1;
 END  ;

   -- Enter further code below as specified in the Package spec.
END;
/
