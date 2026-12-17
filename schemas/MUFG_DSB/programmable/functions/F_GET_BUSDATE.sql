CREATE OR REPLACE FUNCTION f_get_busdate
  ( input_date IN date )
  RETURN  date IS
-- Purpose: Briefly explain the functionality of the function
-- ki?m tra ngay nh?p vao co la ngay lam vi?c k, n?u la ngay ngh? => tr? v? ngay lam vi?c ti?p theo
-- MODIFICATION HISTORY
-- Person HaiNTH     Date 20191204   Comments
-- ---------   ------  -------------------------------------------
   v_bus_date   date := input_date;
   -- Declare program variables as shown above
BEGIN

    select nvl( min(cldrdate),input_date) into v_bus_date from CALENDARS c where  input_date<=  CLDRDATE  AND C.CLDRTYPE = '01' AND C.BUSDAY = 'Y';

    RETURN v_bus_date ;
EXCEPTION
   WHEN others THEN
       return v_bus_date ;
END;
/
