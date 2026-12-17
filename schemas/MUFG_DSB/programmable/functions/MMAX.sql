CREATE OR REPLACE FUNCTION               mmax
  ( PNUM1 in NUMBER,PNUM2 NUMBER)
  RETURN  NUMBER IS

   v_new_num number;
   -- Declare program variables as shown above
BEGIN
    v_new_num:=PNUM1 ;
    IF (PNUM1<PNUM2) THEN
        v_new_num:=PNUM2 ;
    END IF;
    return v_new_num;

EXCEPTION
   WHEN OTHERs THEN
       return 0;
END;
/
