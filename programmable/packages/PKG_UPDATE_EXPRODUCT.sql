CREATE OR REPLACE PACKAGE                             pkg_update_exproduct
  IS
--


END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_update_exproduct
IS


  PROCEDURE PROC_GET_DATA_UPDATE
  IS
  BEGIN

    --kiem tra ben chuyen , ben nhan

    COMMIT ;
  EXCEPTION WHEN OTHERS THEN
    ROLLBACK ;
  END ;
END;
/
