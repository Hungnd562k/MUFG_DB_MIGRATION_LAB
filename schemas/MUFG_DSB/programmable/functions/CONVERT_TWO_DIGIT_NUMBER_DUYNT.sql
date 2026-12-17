CREATE OR REPLACE FUNCTION convert_two_digit_number_DUYNT(p_number NUMBER) RETURN VARCHAR2 IS
  v_ones CONSTANT VARCHAR2(20) := 'một,hai,ba,bốn,năm,sáu,bảy,tám,chín';
  v_tens CONSTANT VARCHAR2(30) := ',mười,hai mươi,ba mươi,bốn mươi,năm mươi,sáu mươi,bảy mươi,tám mươi,chín mươi';
  v_result VARCHAR2(100);
BEGIN
  IF p_number < 10 THEN
    v_result := SUBSTR(v_ones, p_number, 1);
  ELSE
    v_result := SUBSTR(v_tens, FLOOR(p_number / 10) + 1, 9);
    IF MOD(p_number, 10) > 0 THEN
      v_result := v_result || ' ' || SUBSTR(v_ones, MOD(p_number, 10), 1);
    END IF;
  END IF;

  -- Xử lý chuyển đổi sang dạng chữ
  FOR i IN 1..LENGTH(v_result) LOOP
    IF SUBSTR(v_result, i, 1) = ',' THEN
      v_result := REPLACE(v_result, ',' || SUBSTR(v_result, i + 1, 1), ' ');
    END IF;
  END LOOP;

  RETURN TRIM(v_result);
END;
/
