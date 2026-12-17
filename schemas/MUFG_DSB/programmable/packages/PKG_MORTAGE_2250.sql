CREATE OR REPLACE PACKAGE                                 pkg_mortage_2250
  IS
PROCEDURE PRC_GETSETRANDETAIL
    (
        P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY                                 pkg_mortage_2250
IS



   PROCEDURE PRC_GETSETRANDETAIL
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
BEGIN

     OPEN  P_CURSOR FOR SELECT s.secid,s.symbol,krx.qtty FROM krx_semast_custody krx inner JOIN semast se
    on krx.seacctid = se.seacctid inner join securities s on se.secid = s.secid where krx.REFID = P_TRANID and se.deleted = 0;
     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PROC_VSD_ACCOUNT_COUNT TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;


END;
/
