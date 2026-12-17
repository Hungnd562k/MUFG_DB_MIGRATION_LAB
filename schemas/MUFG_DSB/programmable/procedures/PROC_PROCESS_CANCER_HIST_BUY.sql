CREATE OR REPLACE PROCEDURE                             proc_process_cancer_hist_buy
    (
     P_AFACCTID IN NUMBER,
     P_SECID IN NUMBER,
     P_ORDER_ID IN NUMBER
    )
 IS
   V_REFTRANID NUMBER;-- ID ODMAST DA DUYET
   V_CURRENTDATE DATE;
   V_SETTLE_DATE   DATE DEFAULT TO_DATE('01-JUN-0001');
   V_TOTAL_BUY NUMBER;
   V_NEXT_DATE DATE;
   V_CLEARDAY NUMBER;
   V_CURR_TRADE NUMBER;
   V_CURR_ST2 NUMBER;
   V_CURR_ST1 NUMBER;
   V_CURR_ST0 NUMBER;
   V_CURR_T2 NUMBER;
   V_CURR_T1 NUMBER;
   V_CURR_T0 NUMBER;
   V_TEMP NUMBER DEFAULT 0;
   V_KQ NUMBER DEFAULT 0;
   V_ST0 NUMBER DEFAULT 0;
   V_ST1 NUMBER DEFAULT 0;
   V_ST2 NUMBER DEFAULT 0;
   V_T2 NUMBER DEFAULT 0;
   V_T1 NUMBER DEFAULT 0;
   V_T0 NUMBER DEFAULT 0;

    BEGIN  -- TRU SO LUONG TO
        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_CURRENTDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';

        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_NEXT_DATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'NEXTDATE';
     BEGIN
    -- LAY THONG TIN LENH DA DUOC INSERT VAO ODMAST, CHI LAY LENH BAN
        SELECT  TXDATE , CLEARDAY,    NVL(T0,0) +  NVL(T1,0) + NVL(T2,0) AS TOTAL,  NVL(REFORDERID,0)
        INTO   V_SETTLE_DATE, V_CLEARDAY,  V_TOTAL_BUY, V_REFTRANID
        FROM ODMAST WHERE ORDERID = P_ORDER_ID
         AND DELETED = 0 ;


         -- LAY RA ST1 CUA THANG SEMAST
         SELECT NVL(TRADEQTTY,0), NVL(ST2,0), NVL(ST1,0), NVL(ST0,0),
           NVL(T2,0), NVL(T1,0), NVL(T0,0)
          INTO  V_CURR_TRADE, V_CURR_ST2, V_CURR_ST1, V_CURR_ST0, V_CURR_T2, V_CURR_T1, V_CURR_T0
           FROM SEMAST WHERE DELETED = 0 AND AFACCTID = P_AFACCTID AND  SECID = P_SECID;
    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        RETURN;
    END;

    -- LAY LAI NGAY THANH TOAN
    V_SETTLE_DATE := FUNC_GET_TRADING_DATE(V_SETTLE_DATE,V_CLEARDAY);

    IF TRUNC(V_SETTLE_DATE) = TRUNC(V_CURRENTDATE) THEN
         -- NEU NGAY THANH TOAN = NGAY HIEN TAI THI CHUNG KHOAN MUA - VAO T2
              V_T2 := V_TOTAL_BUY;
            IF V_CURR_ST2 > 0 THEN
            V_TEMP := V_CURR_ST2;
            -- NEU ST2 < 0 THI PHAI PHAN BO LAI TU TRADE -> ST1-> ST0
              IF V_CURR_TRADE >= V_CURR_ST2 THEN
              -- DAY VAO TRADE
                    V_KQ := V_CURR_TRADE - V_CURR_ST2;
                    V_TEMP := 0;
              ELSIF V_CURR_TRADE > 0 THEN
              -- DAY TRADE = 0
                     V_TEMP := V_CURR_ST2 - V_CURR_TRADE;
                     V_KQ := V_CURR_TRADE;

            END IF;
            IF  V_TEMP  > 0 AND V_CURR_T1  > V_CURR_ST1  AND V_CURR_T1 - V_CURR_ST1 >= V_TEMP    THEN
                --  DAY VAO ST1
                V_ST1 :=  V_TEMP;
                V_TEMP := 0;

                ELSIF  V_TEMP  > 0 AND V_CURR_T1  > V_CURR_ST1  AND V_CURR_T1 - V_CURR_ST1 < V_TEMP   THEN
                 -- DAY VAO ST1 = T1
                   V_TEMP := V_TEMP - (V_CURR_T1 - V_CURR_ST1) ;
                   V_ST1 := V_CURR_T1 - V_CURR_ST1;

            END IF;

            IF  V_TEMP  > 0 AND V_CURR_T0  > V_CURR_ST0  AND V_CURR_T0 - V_CURR_ST0 >= V_TEMP    THEN
                --  DAY VAO ST0
                V_ST0 :=  V_TEMP;
                V_TEMP := 0;
            END IF;

              -- tru st2
            V_ST2 := 0 - V_TOTAL_BUY;

         END IF;

         ELSIF TRUNC(V_SETTLE_DATE) = TRUNC(V_NEXT_DATE)  THEN
            -- NEU NGAY THANH TOAN = NGAY HIEN TAI + 1 THI UPDATE VAO T1
            IF V_CLEARDAY = 2 THEN
                V_T1 := V_TOTAL_BUY;
            ELSIF V_CLEARDAY = 1 THEN
                V_T0 := V_TOTAL_BUY;
            END IF;


            IF V_CURR_ST1 > 0 THEN
            V_TEMP := V_CURR_ST1;
            -- NEU ST1 < 0 THI PHAI PHAN BO LAI TU TRADE -> ST2-> ST0
              IF V_CURR_TRADE >= V_CURR_ST1 THEN
              -- DAY VAO TRADE
                    V_KQ := V_CURR_TRADE - V_CURR_ST1;
                    V_TEMP := 0;
              ELSIF V_CURR_TRADE > 0 THEN
              -- DAY TRADE = 0
                     V_TEMP := V_CURR_ST1 - V_CURR_TRADE;
                     V_KQ := V_CURR_TRADE;

            END IF;
            IF  V_TEMP  > 0 AND V_CURR_T2  > V_CURR_ST2  AND V_CURR_T2 - V_CURR_ST2 >= V_TEMP    THEN
                --  DAY VAO ST2
                V_ST2 :=  V_TEMP;
                V_TEMP := 0;

                ELSIF  V_TEMP  > 0 AND V_CURR_T2  > V_CURR_ST2  AND V_CURR_T2 - V_CURR_ST2 < V_TEMP  THEN
                 -- DAY VAO ST2 = T2
                   V_TEMP := V_TEMP - (V_CURR_T2 - V_CURR_ST2) ;
                   V_ST2 := V_CURR_T2 - V_CURR_ST2;

            END IF;

            IF  V_TEMP  > 0 AND V_CURR_T0  > V_CURR_ST0  AND V_CURR_T0 - V_CURR_ST0 >= V_TEMP    THEN
                --  DAY VAO ST0
                V_ST0 :=  V_TEMP;
                V_TEMP := 0;
            END IF;

            -- tru st1
            V_ST1 := 0 - V_TOTAL_BUY;

      END IF;

    END IF;

      UPDATE SEMAST SET RECEIVINGQTTY = RECEIVINGQTTY - V_TOTAL_BUY,
        TRADEQTTY = TRADEQTTY - V_KQ, SECUREDQTTY = SECUREDQTTY + V_KQ,
        T2 =  NVL(T2,0) - V_T2,  T1 =  NVL(T1,0) - V_T1,    T0 =  NVL(T0,0) - V_T0,
        ST2 =  NVL(ST2,0) + V_ST2, ST1 =  NVL(ST1,0) + V_ST1, ST0 =  NVL(ST0,0) + V_ST0
             WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND DELETED = 0;

COMMIT;


    EXCEPTION
    WHEN OTHERS THEN
         ROLLBACK;
         RAISE;
END;
/
