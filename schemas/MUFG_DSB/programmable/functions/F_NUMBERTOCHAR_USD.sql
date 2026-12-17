CREATE OR REPLACE FUNCTION                             f_numbertochar_usd (d VARCHAR2, p_currency IN VARCHAR2 DEFAULT 'VND') RETURN varchar2 IS
--
-- Purpose: Briefly explain the functionality of the function
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   chu varchar2(4000);
   cd varchar2(4000);
   dd varchar2(4000);
   v_mod number;
   len numeric;
BEGIN
    PKG_LOG.LOGMSG('D: '|| d);

        cd := d;


    IF MOD(cd, 10) > 0 THEN
        PKG_LOG.LOGMSG('MOD(CD, 10): ' || MOD(CD, 10));
        cd := to_char(floor(to_number(cd)));
        len := length(cd);
        v_mod := (TO_NUMBER(d) - FLOOR(TO_NUMBER(D))) * 100;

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

        IF cd = 0 THEN
            RETURN '';
        END IF;

        IF p_currency = 'VND' THEN
              if mod(TO_NUMBER(cd),10) = 0 then
            chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)||TO_CHAR(UNISTR('\0111\1ED3ng ch\1EB5n '));
        else
            chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| TO_CHAR(UNISTR('\0111\1ED3ng '));
        end if;
        ELSE
            IF p_currency = 'USD' THEN
                -- xu ly phan du v_mod

                if mod(TO_NUMBER(cd),10) = 0 then
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| 'Ðô la M? và ' || f_convert_two_digit_number_to_char(v_mod) || ' xu' ;
                else
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| 'Ðô la M? và ' || f_convert_two_digit_number_to_char(v_mod) || ' xu';
                end if;

            ELSE
                if mod(TO_NUMBER(cd),10) = 0 then
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| p_currency ;
                else
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)||  p_currency;
                end if;
            END IF;

        END IF;

        RETURN chu;


    else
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

        IF cd = 0 THEN
            RETURN '';
        END IF;

        IF p_currency = 'VND' THEN
              if mod(TO_NUMBER(cd),10) = 0 then
            chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)||TO_CHAR(UNISTR('\0111\1ED3ng ch\1EB5n '));
        else
            chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| TO_CHAR(UNISTR('\0111\1ED3ng '));
        end if;
        ELSE
            IF p_currency = 'USD' THEN
                -- xu ly phan du v_mod

                if mod(TO_NUMBER(cd),10) = 0 then
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| 'Ðô la M?';
                else
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| 'Ðô la M?';
                end if;

            ELSE
                if mod(TO_NUMBER(cd),10) = 0 then
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)|| p_currency ;
                else
                    chu := Upper(substr(chu, 1, 1))||substr(chu, 2, dd - 1)||  p_currency;
                end if;
            END IF;
        END IF;


        RETURN chu;
    END IF;
EXCEPTION
   WHEN OTHERS THEN
       Return '';
END;
/
