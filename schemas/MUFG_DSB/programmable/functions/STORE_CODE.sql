CREATE OR REPLACE FUNCTION               store_code
  RETURN  VARCHAR2 IS
V_CODE VARCHAR2(100) DEFAULT '1';
V_SEQ NUMBER;
V_COUNT NUMBER := 0;
V_DATE VARCHAR2(20);


BEGIN
    SELECT TO_CHAR(f_busdate, 'DDMM/YYYY') INTO V_DATE from dual;
    /*SELECT COUNT(*) INTO V_COUNT FROM batchsts WHERE BCHDATE = f_busdate AND BCHMDL = 'CWD';
    If (V_COUNT > 0 ) then
        EXECUTE IMMEDIATE 'alter sequence store_code_seq restart start with 1';
        Select store_code_seq.NEXTVAL INTO V_CODE from dual;
    else*/
        Select store_code_seq.NEXTVAL INTO V_CODE from dual;
   /* end if;*/
   V_CODE := V_DATE || '/HDB_' || LPAD (V_CODE, 4, '0');
    RETURN V_CODE ;
EXCEPTION
   WHEN OTHERS THEN
       raise ;
       RETURN  V_CODE ;
END;
/
