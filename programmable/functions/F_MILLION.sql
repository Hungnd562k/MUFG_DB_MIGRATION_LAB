CREATE OR REPLACE FUNCTION               f_million (d varchar2) RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   tmp varchar2(500);
   s1 varchar2(100);
   s2 varchar2(100);
   tmp1 varchar2(500);
   dai numeric;
   dai1 numeric;
BEGIN
    dai := length(d);
    dai1 := dai - 6;
    s1 := substr(d, 1, dai1);
    s2 := substr(d, dai1 + 1, 6);

    if s2 = '000000' then
        tmp1 := TO_CHAR(UNISTR('tri\1EC7u ')) ;
    else
        tmp1 := TO_CHAR(UNISTR('tri\1EC7u ')) ||F_THOUSAND(s2);
    end if;

    if length(s1) = 1 then
        tmp := F_UNIT(s1)||tmp1;
    elsif length(s1) = 2 then
        tmp := F_TEEN(s1)||tmp1;
    elsif length(s1) = 3 then
        tmp := F_HUNDRED(s1)||tmp1;
    end if;

    RETURN tmp;
EXCEPTION
   WHEN OTHERS THEN
       Return '';
END;
/
