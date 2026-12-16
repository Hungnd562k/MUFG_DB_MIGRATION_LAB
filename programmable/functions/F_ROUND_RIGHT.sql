CREATE OR REPLACE FUNCTION f_round_right (
   P_CATYPE     IN       VARCHAR2,
   P_ROUNDUORD  IN       VARCHAR2,
   P_ROUNDTYPE  IN       VARCHAR2,
   P_RIGHTQTTY  IN       NUMBER,
   P_S_LEFT     IN       VARCHAR2,
   P_S_RIGHT    IN       VARCHAR2,
   P_EXPRICE    IN       NUMBER
)
   RETURN NUMBER
IS
   V_DECRETURN   NUMBER (20,10);
   V_S_LEFT NUMBER(20,10);
   V_S_RIGHT NUMBER(20,10);
BEGIN
   V_S_LEFT := to_number(REPLACE(P_S_LEFT,',',''));
   V_S_RIGHT := to_number(REPLACE(P_S_RIGHT,',',''));

   IF P_CATYPE = '02' OR P_CATYPE = '03' OR P_CATYPE = '08' OR P_CATYPE = '06'THEN
       IF P_ROUNDUORD IS NOT NULL AND P_ROUNDTYPE IS NOT NULL AND P_RIGHTQTTY IS NOT NULL AND P_S_LEFT IS NOT NULL AND P_EXPRICE IS NOT NULL AND P_S_RIGHT IS NOT NULL THEN
          IF P_ROUNDUORD = '001' OR P_ROUNDUORD = '002' OR P_ROUNDUORD = '004'
          THEN
            V_DECRETURN := V_DECRETURN;
            V_DECRETURN := CEIL(P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT) ;
          ELSE

            IF P_ROUNDUORD = '003' THEN
                -- LAM TRON THEO HANG DON VI
                IF P_ROUNDTYPE = '001'
                THEN
                    V_DECRETURN := FLOOR(P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT) ;
                END IF;

                -- LAM TRON THEO HANG CHUC
                IF P_ROUNDTYPE = '002'
                THEN
                    V_DECRETURN := FLOOR((P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT)/10)*10 ;
                END IF;

                -- LAM TRON THEO HANG TRAM
                IF P_ROUNDTYPE = '003'
                THEN
                    V_DECRETURN := FLOOR((P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT)/100)*100 ;
                END IF;

                -- LAM TRON THEO HANG NGAN
                IF P_ROUNDTYPE = '004'
                THEN
                    V_DECRETURN := FLOOR((P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT)/1000)*1000 ;
                END IF;

            END IF;

          END IF;

       ELSE
          V_DECRETURN := V_DECRETURN;
       END IF;
   ELSIF P_CATYPE = '12' THEN --Đối với quyền 12 số chứng khoán mới = 0
        V_DECRETURN := 0;
   ELSE
        V_DECRETURN := ROUND(P_RIGHTQTTY/V_S_LEFT*V_S_RIGHT) ;
   END IF;

   RETURN V_DECRETURN;


   EXCEPTION WHEN OTHERS THEN
       RETURN V_DECRETURN;
END;
/
