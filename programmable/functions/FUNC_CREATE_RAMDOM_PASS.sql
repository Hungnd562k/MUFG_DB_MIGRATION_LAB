CREATE OR REPLACE FUNCTION                                 func_create_ramdom_pass

    RETURN VARCHAR2 IS
  v_password VARCHAR2(100);
  chars VARCHAR2(200) := 'abcdefghjkmnopqrstuvwxyzABCDEFGHJKMNOPQRSTUVWXYZ0123456789'; -- Loại bỏ i, I, l, L
  special_chars VARCHAR2(10) := '!@#$%&*';
  random_index NUMBER;
  special_char CHAR(1);
BEGIN
  random_index := CEIL(DBMS_RANDOM.VALUE(1, LENGTH(chars)));
  --special_char := CHR(TRUNC(DBMS_RANDOM.VALUE(33, 48)));
  special_char := SUBSTR(special_chars, DBMS_RANDOM.VALUE(1, LENGTH(special_chars) + 1), 1);
  -- Tạo mật khẩu ngẫu nhiên
  SELECT
    SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars) + 1), 1) ||
    SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars) + 1), 1) ||
    SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars) + 1), 1) ||
    SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars) + 1), 1) ||
    SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars) + 1), 1) ||
    DBMS_RANDOM.STRING('x', 4) ||
    special_char ||
    SUBSTR(chars, random_index, 1)
  INTO v_password
  FROM DUAL;

  -- Kiểm tra và thay thế ký tự "i", "I", "l", "L" nếu chúng xuất hiện
  v_password := REPLACE(v_password, 'i', SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars)), 1));
  v_password := REPLACE(v_password, 'I', SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars)), 1));
  v_password := REPLACE(v_password, 'l', SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars)), 1));
  v_password := REPLACE(v_password, 'L', SUBSTR(chars, DBMS_RANDOM.VALUE(1, LENGTH(chars)), 1));

  RETURN v_password;
EXCEPTION
WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN '';
END;
/
