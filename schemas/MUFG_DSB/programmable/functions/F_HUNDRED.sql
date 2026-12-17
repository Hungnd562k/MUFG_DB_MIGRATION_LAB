CREATE OR REPLACE FUNCTION               f_hundred (d in varchar2) RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   tmp varchar2(500);
   d1 varchar(1);
   d2 varchar2(1);
   d3 varchar2(1);

BEGIN
    d1 := substr(d, 1, 1);
    d2 := substr(d, 2, 1);
    d3 := substr(d, 3, 1);

    if length(d) <> 3 then
        tmp := 'Error';
    else
        if d2 = '0' then
            if d3 = '0' then
                tmp := F_UNIT(d1)||TO_CHAR(UNISTR('tr\0103m '));
            elsif d3 = '1' then
                tmp := F_UNIT(d1)|| TO_CHAR(UNISTR('tr\0103m l\1EBB m\1ED9t '));
            elsif d3 = '4' then
                tmp := F_UNIT(d1)|| TO_CHAR(UNISTR('tr\0103m l\1EBB b\1ED1n '));
            else
                tmp := F_UNIT(d1)|| TO_CHAR(UNISTR('tr\0103m l\1EBB ')) ||F_UNIT(d3);
            end if;
        elsif d2 = '1' then
            if d3 = '0' then
                tmp := F_UNIT(d1)||  TO_CHAR(UNISTR('tr\0103m m\01B0\01A1\0300i '));
            else
                tmp := F_UNIT(d1)||TO_CHAR(UNISTR('tr\0103m '))||F_TEEN(d2||d3);
            end if;
        else
            tmp := F_UNIT(d1)||TO_CHAR(UNISTR('tr\0103m '))||F_TEEN(d2||d3);
        end if;
    end if;

    RETURN tmp;
EXCEPTION
   WHEN OTHERS THEN
       Return '';
END;
/
