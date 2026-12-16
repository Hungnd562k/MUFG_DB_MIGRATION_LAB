CREATE OR REPLACE PACKAGE                             pkg_load_test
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

--   variable_name   datatype;

   PROCEDURE Load_Test
     (vRowNum NUMBER, vAccountNo VARCHAR2, ERR OUT NUMBER);

    --PROCEDURE OD_END_SESSION1(vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, ERR OUT NUMBER);

END;
/
