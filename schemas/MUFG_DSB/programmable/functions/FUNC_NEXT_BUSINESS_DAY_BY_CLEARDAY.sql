CREATE OR REPLACE FUNCTION                             func_next_business_day_by_clearday
   (
    P_DATE_IN IN DATE,
    P_CLEARDATE IN NUMBER,
    P_CALENCAR_TYPE IN VARCHAR2 DEFAULT '01'
  )
RETURN DATE
IS
 V_DATE DATE;
 V_DAY NUMBER DEFAULT 0;
 V_COUNT NUMBER;
BEGIN
   V_DATE := P_DATE_IN;
   LOOP
      V_DATE := V_DATE + 1; -- Tăng ngày lên 1 ngày
      V_DAY := v_day + 1;
      SELECT COUNT(0) INTO V_COUNT FROM CALENDARS WHERE CLDRDATE = V_DATE AND CLDRTYPE = P_CALENCAR_TYPE AND BUSDAY = 'Y';
      EXIT WHEN V_COUNT > 0 AND v_day = P_CLEARDATE; -- Nếu là ngày làm việc thì thoát vòng lặp
   END LOOP;
   RETURN V_DATE; -- Trả về giá trị ngày làm việc tiếp theo
EXCEPTION
   WHEN OTHERS THEN
      RETURN NULL; -- Nếu có lỗi, trả về giá trị NULL
END;
/
