CREATE OR REPLACE PACKAGE                             pkg_test_tran_check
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

PROCEDURE PKG_MARKED_TRAN_STATUS (
            P_EXORDERID     IN NUMBER ,
            P_STATUS        IN VARCHAR2 ,
            P_RETURN        OUT NUMBER  ) ;



END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_test_tran_check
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


PROCEDURE PKG_MARKED_TRAN_STATUS (
        P_EXORDERID     IN NUMBER ,
        P_STATUS        IN VARCHAR2 ,
        P_RETURN        OUT NUMBER  )
IS
        V_CHECKED  VARCHAR2(50) DEFAULT '' ;
        V_PAYMENT_DATE          DATE ;
        V_BUSDATE DATE DEFAULT F_BUSDATE();
BEGIN
    P_RETURN :=0 ;
    P_RETURN:=F_CHECK_EOD_BRANCH ;
    IF(P_RETURN !=0) THEN
        RETURN ;
    END IF;

    IF(P_STATUS ='P') THEN
        SELECT NVL(CHAR01,'N') INTO  V_CHECKED FROM TS_IOD  WHERE EXORDERID =  P_EXORDERID ;
        IF(V_CHECKED ='N') THEN
            UPDATE  TS_IOD SET CHAR01 =P_STATUS WHERE EXORDERID =  P_EXORDERID ;
        ELSE
            P_RETURN :=-770031 ;
            RETURN ;
        END IF;

    ELSIF (P_STATUS ='D') THEN
         UPDATE  TS_IOD SET CHAR01 =P_STATUS WHERE EXORDERID =  P_EXORDERID  AND CHAR01 ='P' ;
    END IF;

EXCEPTION WHEN OTHERS THEN
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     P_RETURN :=-1 ;
     RAISE;
END ;
   -- Enter further code below as specified in the Package spec.
END;
/
