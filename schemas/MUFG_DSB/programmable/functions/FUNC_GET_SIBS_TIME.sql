CREATE OR REPLACE FUNCTION               func_get_sibs_time
  RETURN   NUMBER
  IS
    V_tran_time NUMBER DEFAULT 0;
    V_tran_date NUMBER DEFAULT 0;
BEGIN
    V_tran_date := to_number(to_char(SYSDATE,'yyyyDDD'));
    V_tran_time := 0;
    SELECT 0 as date1 ,0 as time1 INTO V_tran_date, V_tran_time FROM  dual;
  if V_tran_date = 0 then
     V_tran_time := 0;
  end if;

    RETURN V_tran_time ;
EXCEPTION
   WHEN OTHERS THEN
  -- INSERT INTO wlog values('loi CSDLDC.v_tmtran@CSDLDC'); COMMIT;
      RETURN 0;
END;
/
