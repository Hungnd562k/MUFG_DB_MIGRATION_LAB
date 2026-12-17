CREATE OR REPLACE FUNCTION               fnc_get_branid_from_branch_code ( P_branch_code IN VARCHAR2)
    RETURN  number IS
   v_branid number;
BEGIN
   select id into v_branid from ts_agency_info where code = P_branch_code;
    RETURN v_branid ;
EXCEPTION
   WHEN OTHERS THEN
      RETURN 0 ;
END;
/
