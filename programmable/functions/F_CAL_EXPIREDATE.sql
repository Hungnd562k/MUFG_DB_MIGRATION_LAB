CREATE OR REPLACE FUNCTION               f_cal_expiredate
    ( P_ORIGIN IN date  ,
      P_PERIOD IN VARCHAR2)
      RETURN  DATE IS

     V_OPERATOR VARCHAR2(1);
     V_VALUE NUMBER;
     V_RETURN DATE;
    BEGIN
        SELECT SUBSTR(P_PERIOD,1,1) ,SUBSTR(P_PERIOD,2,1) INTO V_VALUE,V_OPERATOR FROM DUAL;
        IF (V_OPERATOR='M')THEN
            V_RETURN:= ADD_MONTHS(P_ORIGIN,V_VALUE);
        else
            V_RETURN:= ADD_MONTHS(P_ORIGIN,V_VALUE * 12);
        END IF;
        return V_RETURN;
    EXCEPTION
       WHEN others THEN
          return P_ORIGIN ;
    END;
/
