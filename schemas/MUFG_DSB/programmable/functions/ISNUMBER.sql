CREATE OR REPLACE FUNCTION               isnumber
  ( pString in varchar)
  RETURN  int IS

   v_new_num number;
   -- Declare program variables as shown above
BEGIN
    v_new_num:=TO_NUMBER(pString) ;
    return 1;

EXCEPTION
   WHEN OTHERs THEN
       return 0;
END;
/
