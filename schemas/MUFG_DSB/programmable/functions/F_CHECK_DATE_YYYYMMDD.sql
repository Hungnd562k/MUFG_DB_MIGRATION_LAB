CREATE OR REPLACE FUNCTION                             f_check_date_yyyymmdd
  (
    p_dateinput IN VARCHAR2  )
  RETURN  NUMBER  IS
 v_date DATE;
BEGIN

  v_date :=  TO_DATE(p_dateinput, 'YYYYMMDD')  ;
  RETURN 1;
EXCEPTION
   WHEN others THEN
       RETURN -1;
END;
/
