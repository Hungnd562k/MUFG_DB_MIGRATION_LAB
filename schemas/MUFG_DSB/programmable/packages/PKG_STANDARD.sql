CREATE OR REPLACE PACKAGE                             pkg_standard
  IS
  
 PROCEDURE PKG_WARNING_ERR
    (
     P_RETURN OUT NUMBER,
     P_MSGERR OUT VARCHAR2
    );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_standard
IS


    PROCEDURE PKG_WARNING_ERR
    (
     P_RETURN OUT NUMBER ,
     P_MSGERR OUT VARCHAR2
    )
    IS
        V_STRVALUE VARCHAR2(1000);
    BEGIN
         P_RETURN := 0;
         P_MSGERR:= 'OK';

         SELECT  CDVAL  INTO V_STRVALUE   FROM allcode   WHERE cdtype ='SUMAST' AND cdname ='SUWAYTYPE' AND cdval ='0101';

    EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        P_MSGERR  := SUBSTR(SQLERRM,1,150) ;

    END;

END;
/
