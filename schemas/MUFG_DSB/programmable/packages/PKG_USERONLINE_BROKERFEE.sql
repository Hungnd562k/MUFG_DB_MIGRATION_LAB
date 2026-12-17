CREATE OR REPLACE PACKAGE                             pkg_useronline_brokerfee
  IS
    TYPE TCURSOR IS REF CURSOR ;

  PROCEDURE PROC_LIST_BROKERFEE(
    P_FEE_CODE IN ts_brokerfee.fee_code %type,
    P_CURSOR    OUT PKG_REPORT.REF_CURSOR
  );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_useronline_brokerfee
IS
    PROCEDURE PROC_LIST_BROKERFEE(
      P_FEE_CODE IN ts_brokerfee.fee_code %type,
      P_CURSOR    OUT PKG_REPORT.REF_CURSOR
     )
     IS
     BEGIN
        OPEN P_CURSOR FOR
            SELECT A.*
            FROM ts_brokerfee A
            WHERE A.status = 'A';

     EXCEPTION WHEN OTHERS THEN
         RAISE;
     END;
END;
/
