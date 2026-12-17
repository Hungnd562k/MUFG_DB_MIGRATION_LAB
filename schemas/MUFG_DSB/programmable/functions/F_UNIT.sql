CREATE OR REPLACE FUNCTION               f_unit (p_Unit in varchar2) RETURN varchar2 IS
--
-- Purpose: Chuyen chu so hang don vi thanh ky tu
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   v_numTmp number;
   v_strReturn varchar2(10);
BEGIN
    v_numTmp := length(p_Unit);
    if v_numTmp = 0 then
        v_strReturn := ' ';
    else
        if substr(p_Unit, 1, 1) = '0' then
            v_strReturn := TO_CHAR(UNISTR('kh\00F4ng ')) ;
        elsif substr(p_Unit, 1, 1) = '1' then
            v_strReturn := TO_CHAR(UNISTR('m\1ED9t '));
        elsif substr(p_Unit, 1, 1) = '2' then
            v_strReturn := 'hai ';
        elsif substr(p_Unit, 1, 1) = '3' then
            v_strReturn := 'ba ';
        elsif substr(p_Unit, 1, 1) = '4' then
            v_strReturn :=  TO_CHAR(UNISTR('b\1ED1n '));
        elsif substr(p_Unit, 1, 1) = '5' then
            v_strReturn := TO_CHAR(UNISTR('n\0103m '));
        elsif substr(p_Unit, 1, 1) = '6' then
            v_strReturn := TO_CHAR(UNISTR('s\00E1u ')) ;
        elsif substr(p_Unit, 1, 1) = '7' then
            v_strReturn := TO_CHAR(UNISTR('b\1EA9y ')) ;
        elsif substr(p_Unit, 1, 1) = '8' then
            v_strReturn := TO_CHAR(UNISTR('t\00E1m '));
        elsif substr(p_Unit, 1, 1) = '9' then
            v_strReturn := TO_CHAR(UNISTR('ch\00EDn '));
        else
            v_strReturn := ' ';
        end if;
    end if;

    RETURN v_strReturn;
EXCEPTION
   WHEN OTHERS THEN
       return '';
END;
/
