CREATE OR REPLACE FUNCTION               f_billion (d in varchar2) RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   tmp varchar2(1000);
   s1 varchar2(100);
   s2 varchar2(100);
   tmp1 varchar2(1000);
   dai numeric;
   dai1 numeric;
BEGIN
    dai := length(d);
    dai1 := dai - 9;
    s1 := substr(d, 1, dai1);
    s2 := substr(d, dai1 + 1, 9);

    if s2 = '000000000' then
        tmp1 := TO_CHAR(UNISTR('t\1EF7 '));
    else
        tmp1 := TO_CHAR(UNISTR('t\1EF7 '))||F_MILLION(s2);
    end if;

    if length(s1) = 1 then
        tmp := F_UNIT(s1)||tmp1;
    elsif length(s1) = 2 then
        tmp := F_TEEN(s1)||tmp1;
    elsif length(s1) = 3 then
        tmp := F_HUNDRED(s1)||tmp1;
    elsif (length(s1) >= 4) and (length(s1) <= 6) then
        tmp := F_THOUSAND(s1)||tmp1;
    elsif (length(s1) >= 7) and (length(s1) <= 9) then
        tmp := F_MILLION(s1)||tmp1;
    end if;

    RETURN tmp;
EXCEPTION
   WHEN OTHERS THEN
       Return '';
END;
/
