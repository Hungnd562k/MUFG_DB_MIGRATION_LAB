CREATE OR REPLACE FUNCTION               func_test_date

  RETURN  date IS


 v_date date default sysdate;
BEGIN

    RETURN v_date ;
EXCEPTION
   WHEN  others THEN
        return sysdate -1;
END;
/
