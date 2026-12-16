CREATE OR REPLACE PACKAGE                             pkg_ts_validate_cwd
  IS

  --KIEM TRA GIAO DICH  CON KO? TRUOC KHI QUA NGAY HE THONG
    PROCEDURE PKG_VALIDATE_CWD
     (
         P_BUSDATE      IN  VARCHAR2 ,
         P_TLID         IN VARCHAR2 ,
         P_BRID         IN VARCHAR2 ,
         P_RETURN        OUT  NUMBER
      );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_validate_cwd
IS


     PROCEDURE PKG_VALIDATE_CWD
     (
         P_BUSDATE      IN  VARCHAR2 ,
         P_TLID         IN VARCHAR2 ,
         P_BRID         IN VARCHAR2 ,
         P_RETURN        OUT  NUMBER
      )
        IS
        V_COUNT     NUMBER :=0 ;

     BEGIN

        P_RETURN:=0 ;

        SELECT COUNT(0) INTO V_COUNT FROM TPCP_THUCHIENHTHANHTOAN A WHERE A.STATUS = 1 AND A.DELETED = 0;
        IF V_COUNT > 0 THEN
            P_RETURN:= -330066 ;
        END IF;


     EXCEPTION WHEN OTHERS THEN
            ROLLBACK;
            P_RETURN:=-1 ;
            PKG_LOG.LOGMSG('PKG_VALIDATE_CWD:' || SUBSTR(SQLERRM,0,500)) ;


     END;

   -- ENTER FURTHER CODE BELOW AS SPECIFIED IN THE PACKAGE SPEC.
END;
/
