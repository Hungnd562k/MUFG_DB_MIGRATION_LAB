CREATE OR REPLACE FUNCTION               fn_cut_number
(
    p_value IN VARCHAR,
    p_number IN NUMBER
)
RETURN  number
IS
    v_value VARCHAR2(100);
BEGIN

    IF p_number = 1 THEN 
        SELECT CASE WHEN instr(p_value, ':' ) > 0  then SUBSTR(p_value, 0, INSTR(p_value,':', 1) - 1 ) ELSE to_char(p_value) END INTO v_value FROM dual;
    ELSE 
        SELECT CASE WHEN instr(p_value, ':' ) > 0  then SUBSTR(p_value, INSTR(p_value,':', 1) +1, LENGTH(p_value) ) ELSE to_char(p_value) END INTO v_value FROM dual; 
    END IF;

    RETURN TO_NUMBER(v_value);
EXCEPTION
   WHEN OTHERS THEN
       RAISE;
END;
/
