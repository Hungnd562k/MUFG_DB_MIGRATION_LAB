CREATE OR REPLACE FUNCTION               f_convert_two_digit_number_to_char(p_number NUMBER) RETURN VARCHAR2 IS
  v_ones CONSTANT VARCHAR2(200) := 'một,hai,ba,bốn,năm,sáu,bảy,tám,chín';
  v_tens CONSTANT VARCHAR2(300) := ',mười,hai mươi,ba mươi,bốn mươi,năm mươi,sáu mươi,bảy mươi,tám mươi,chín mươi';
  v_result VARCHAR2(100);
  v_mod number;
  v_mod_char varchar2(100);
BEGIN
    PKG_LOG.LOGMSG('f_convert_two_digit_number_to_char P_NUMBER: ' || p_number);
  IF p_number < 10 THEN
    select CASE WHEN p_number = 1 THEN 'một'
                WHEN p_number = 2 THEN 'hai'
                when p_number = 3 then 'ba'
                when p_number = 4 then 'bốn'
                when p_number = 5 then 'năm'
                when p_number = 6 then 'sáu'
                when p_number = 7 then 'bảy'
                when p_number = 8 then 'tám'
                when p_number = 9 then 'chín' END into v_result from dual;
  ELSE
    select CASE WHEN FLOOR(p_number / 10) = 1 THEN 'mười'
                WHEN FLOOR(p_number/10) = 2 THEN 'hai mươi'
                when floor(p_number/10) = 3 then 'ba mươi'
                when floor(p_number/10) = 4 then 'bốn mươi'
                when floor(p_number/10) = 5 then 'năm mươi'
                when floor(p_number/10) = 6 then 'sáu mươi'
                when floor(p_number/10) = 7 then 'bảy mươi'
                when floor(p_number/10) = 8 then 'tám mươi'
                when floor(p_number/10) = 9 then 'chín mươi' END into v_result from dual;

    select mod(p_number, 10) into v_mod from dual;

    select CASE WHEN v_mod = 1 THEN 'mốt'
                WHEN v_mod = 2 THEN 'hai'
                when v_mod = 3 then 'ba'
                when v_mod = 4 then 'tư'
                when v_mod = 5 then 'năm'
                when v_mod = 6 then 'sáu'
                when v_mod = 7 then 'bảy'
                when v_mod = 8 then 'tám'
                when v_mod = 9 then 'chín'
                ELSE '' END into v_mod_char from dual;

    v_result := v_result || ' ' || v_mod_char;

  END IF;

  RETURN TRIM(v_result);
END;
/
