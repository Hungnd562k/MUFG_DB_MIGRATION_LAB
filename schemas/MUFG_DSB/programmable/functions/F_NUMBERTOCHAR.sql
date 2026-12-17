CREATE OR REPLACE FUNCTION               f_numbertochar (d varchar2) RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   chu varchar2(4000);
   cd varchar2(4000);
   dd varchar2(4000);
   len numeric;
BEGIN
    cd := d;
    len := length(cd);

    if len = 0 then
        chu := ' ';
    elsif len = 1 then
        chu := F_UNIT(cd);
    elsif len = 2 then
        chu := F_TEEN(cd);
    elsif len = 3 then
        chu := F_HUNDRED(cd);
    elsif (len >= 4) and (len <= 6) then
        chu := F_THOUSAND(cd);
    elsif (len >= 7) and (len <= 9) then
        chu := F_MILLION(cd);
    elsif (len >= 10) and (len <= 18) then
        chu := F_BILLION(cd);
    else
        chu := 'S? qua l?n ';
    end if;

    dd := length(chu);
    if mod(TO_NUMBER(cd),10) = 0 then
        chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)||TO_CHAR(UNISTR('\0111\1ED3ng ch\1EB5n '));
    else
        chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| TO_CHAR(UNISTR('\0111\1ED3ng '));
    end if;

    RETURN chu;
EXCEPTION
   WHEN OTHERS THEN
       Return '';
END;
/
