CREATE OR REPLACE FUNCTION               func_trading_date
-- phai lay lai o prod
-- function tao tam de khong loi package
  ( p_indate in date ,
    p_inday IN NUMBER )
  RETURN  DATE  IS
  v_busdate DATE := F_BUSDATE();


BEGIN
    v_busdate := v_busdate + p_inday;
        RETURN  v_busdate;
EXCEPTION
   WHEN others THEN
          RETURN  v_busdate;
END;
/
