CREATE OR REPLACE FUNCTION               f_teen (d in varchar2) RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   v_strReturn varchar2(100);
BEGIN
    if length(d) <> 2 then
        v_strReturn := 'Error';
    else

        if substr(d, 1, 1) = '1' then

            if substr(d, 2, 1) = '0' then
                v_strReturn := TO_CHAR(UNISTR('m\01B0\01A1\0300i ')) ;
            elsif substr(d, 2, 1) = '5' then
                v_strReturn := TO_CHAR(UNISTR('m\01B0\01A1\0300i l\0103m '));
            else
                v_strReturn :=TO_CHAR(UNISTR('m\01B0\1EDDi '))  ||F_UNIT(substr(d, 2, 1));
            end if;
        else

            if substr(d, 2, 1) = '0' then
                v_strReturn := F_UNIT(substr(d, 1, 1))|| TO_CHAR(UNISTR('m\01B0\01A1i '));
            elsif substr(d, 2, 1) = '1' then
                v_strReturn := F_UNIT(substr(d, 1, 1))|| TO_CHAR(UNISTR('m\01B0\01A1i m\1ED1t '));
            elsif substr(d, 2, 1) = '4' then
                v_strReturn := F_UNIT(substr(d, 1, 1))|| TO_CHAR(UNISTR('m\01B0\01A1i b\00F4\0301n '));
            elsif substr(d, 2, 1) = '5' then
                v_strReturn := F_UNIT(substr(d, 1, 1))|| TO_CHAR(UNISTR('m\01B0\01A1i l\0103m '));
            else

                v_strReturn := F_UNIT(substr(d, 1, 1))|| TO_CHAR(UNISTR('m\01B0\01A1i ')) ||F_UNIT(substr(d, 2, 1));
            end if;
        end if;
    end if;

    RETURN v_strReturn;
EXCEPTION
   WHEN OTHERS THEN
       return '';
END ;
/
