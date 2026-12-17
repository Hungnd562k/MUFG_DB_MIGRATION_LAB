CREATE OR REPLACE FUNCTION                                 check_special_character(input_string VARCHAR2) RETURN NUMBER  IS
    v_special_characters VARCHAR2(100) := '!"#$%&''()*+,-./:;<=>?@[\\]^_`{|}~'; -- Danh sách các ký tự đặc biệt
BEGIN
    FOR i IN 1..LENGTH(v_special_characters) LOOP
        IF INSTR(input_string, SUBSTR(v_special_characters, i, 1)) > 0 THEN
            RETURN  1; -- Nếu có ký tự đặc biệt trong chuỗi, trả về 1
        END IF;
    END LOOP;

    RETURN 0; -- Nếu không có ký tự đặc biệt nào trong chuỗi, trả về 0
END check_special_character;
/
