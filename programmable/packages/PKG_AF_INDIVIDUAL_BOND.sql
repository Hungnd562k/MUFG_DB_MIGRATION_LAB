CREATE OR REPLACE PACKAGE                             pkg_af_individual_bond
  IS
  -- HIEUDT

  -- 23_05_2023

  -- CAC NGHIEP VU CỦA TAI KHOAN TRAI PHIEU RIENG LE
PROCEDURE PRC_1114_1115
    (
      P_TRANID IN  NUMBER,
      P_RETURN  OUT NUMBER
      );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_af_individual_bond
IS
  -- HIEUDT

  -- 23_05_2023

  -- CAC NGHIEP VU CỦA TAI KHOAN TRAI PHIEU RIENG LE
   PROCEDURE PRC_1114_1115
    (
      P_TRANID IN  NUMBER,
      P_RETURN  OUT NUMBER
      )
    IS
     V_AUTOID NUMBER := 0;
   BEGIN
            UPDATE CFTRAN SET STATUS = 11 WHERE TRANID = P_TRANID AND STATUS = 1 AND DELETED = 0;
            P_RETURN := 0;

   EXCEPTION WHEN OTHERS THEN
   P_RETURN := -1;
  PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
  RAISE;
 END;

   -- Enter further code below as specified in the Package spec.
END;
/
