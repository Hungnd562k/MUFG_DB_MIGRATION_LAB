CREATE OR REPLACE FUNCTION               func_get_sibs_date

  RETURN   NUMBER
  IS
    V_tran_time NUMBER DEFAULT 0;
    V_tran_date NUMBER DEFAULT 0;
BEGIN
    V_tran_date := to_number(to_char(SYSDATE,'yyyyDDD'));
    V_tran_time := 0;
    SELECT 0 as date1, 0 as time1 INTO V_tran_date, V_tran_time FROM  dual;
    if V_tran_date = 0 then
     V_tran_date := to_number(to_char(SYSDATE,'yyyyDDD'));
    end if;

    RETURN V_tran_date ;
EXCEPTION
   WHEN OTHERS THEN
   -- loi tra ve ngay hien tai
      RETURN to_number(to_char(SYSDATE,'yyyyDDD'));
END;
/
