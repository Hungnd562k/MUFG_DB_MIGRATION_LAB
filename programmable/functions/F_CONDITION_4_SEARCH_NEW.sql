CREATE OR REPLACE FUNCTION               f_condition_4_search_new
  ( p_fieldName in varchar2 default '',     --ten tr??ng dl
    p_input IN VARCHAR2 DEFAULT '|',        --chu?i "toan t? | gia tr?"
    p_inquote in boolean DEFAULT false,     --gia tr? co d?t trong d?u nhay hay khong?        VD: [like 'abc']
    p_check in varchar2 default ''          --so sanh khac v?i gia tr? nay m?i th?c hi?n k thi tr? r?ng
  )
  RETURN  VARCHAR2 IS
--
-- 2020.03.27 HPBD =))
-- ---------   ------  -------------------------------------------
   v_return                 varchar2(1000);
   V_OPERATOR               varchar2(20);
   V_VALUE                  varchar2(500);
   -- Declare program variables as shown above
BEGIN

    v_return := '';
    IF LENGTH(p_fieldName) > 0 THEN
        IF ( NVL(p_input,'|')<>'|' ) THEN
            V_OPERATOR := regexp_substr(p_input, '[^|]+', 1, 1);
            V_VALUE := regexp_substr(p_input, '[^|]+', 1,2);

            IF( NVL(V_VALUE, p_check) <> p_check ) THEN

                IF UPPER(V_OPERATOR) = 'LIKE' THEN
                    v_return := ' AND UPPER(' || p_fieldName || ') ' || UPPER(V_OPERATOR) || ' ' ||
                    CASE p_inquote WHEN p_inquote = TRUE THEN ''''  ELSE '' END
                    || '%' || UPPER(V_VALUE) || '%' ||
                    CASE p_inquote WHEN  p_inquote = TRUE THEN ''''  ELSE '' END;
                ELSIF  UPPER(V_OPERATOR) = 'IN' THEN --Them tim kiem IN
                    v_return := ' AND UPPER(' || p_fieldName || ') ' || V_OPERATOR || ' ' || V_VALUE;
                ELSE
                   v_return := ' AND ' || p_fieldName || ' ' || UPPER(V_OPERATOR) || ' ' ||
                   CASE p_inquote WHEN p_inquote = TRUE THEN ''''  ELSE '' END
                   || V_VALUE ||
                   CASE p_inquote WHEN p_inquote = TRUE THEN ''''  ELSE '' END;
                END IF;
            END IF;
        END IF;

    END IF;
    RETURN v_return ;
EXCEPTION
   WHEN OTHERS  THEN
   RAISE;
     RETURN  '' ;
END;
/
