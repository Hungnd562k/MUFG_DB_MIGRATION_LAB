CREATE OR REPLACE PACKAGE pkg_broker_info
  IS
PROCEDURE PROC_BROKER_INFO_REJECT
    (
      P_FIRMID IN VARCHAR,
      P_RETURN OUT NUMBER

      );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY PKG_BROKER_INFO
IS
PROCEDURE PROC_BROKER_INFO_REJECT
    (  P_FIRMID IN VARCHAR,
      P_RETURN OUT NUMBER
      )
    IS
    V_CLDRDATE DATE;
    V_TABLENAME VARCHAR2(100);
    V_KEYID_VALUE VARCHAR2(100);
    V_COUNT NUMBER;
    BEGIN
        P_RETURN := 0 ;
        SELECT COUNT(*) INTO V_COUNT FROM broker_info b WHERE b.firmid = P_FIRMID and  b.status = 'N' AND b.deleted = 0;
        IF (V_COUNT > 0) THEN
            update broker_info B set b.status = 'R',b.deleted = 1 where   b.firmid = P_FIRMID and  b.status = 'N' AND b.deleted = 0;
        END IF;

   EXCEPTION
      WHEN OTHERS THEN
       P_RETURN := -1 ;
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

END;
/
