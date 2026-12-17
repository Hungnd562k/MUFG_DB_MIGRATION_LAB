CREATE OR REPLACE PROCEDURE               proc_process_sell_order (  P_ORDERID IN NUMBER , OUTPUTERRLOG OUT NUMBER )
IS

  V_TRADEQTTY   NUMBER:= 0;
  V_T0          NUMBER:= 0;
  V_T1          NUMBER:= 0;
  V_T2          NUMBER:= 0;


  V_KQTRADE     NUMBER:= 0;
  V_KQ          NUMBER:= 0;
  V_KQT0        NUMBER:= 0;
  V_KQT1        NUMBER:= 0;
  V_KQT2        NUMBER:= 0;
  V_ST0        VARCHAR2 (50);
  V_ST1        VARCHAR2 (50);
  V_ST2        VARCHAR2 (50);
  V_CURRENTDATE DATE;
  V_AFACCTID    NUMBER;
  V_AFACCTNO    VARCHAR2(30);
  V_SECID       NUMBER;
  V_SYMBOL      VARCHAR2(50);
  V_SEACCTID    NUMBER;
  V_ORDERQTTY   NUMBER;
  STR_TRADINGT0 VARCHAR2(2);
  V_SUCBAN      NUMBER;
  STR_ALLOWT1T2   VARCHAR2(3);
  STR_ALLOWT0   VARCHAR2(3);
  V_ODTYPE      VARCHAR2(3);
  -- HUNGTD THEM
  V_REF_CURSOR  PKG_REPORT.REF_CURSOR;
  STR_TEMP1     VARCHAR2 (5);
  STR_TEMP2     VARCHAR2 (5);
  V_NUMBERTEMP NUMBER DEFAULT 0;

BEGIN

OUTPUTERRLOG :=0;

/*
QUY DINH:
 ST0: MUA KHOP CUA NGAY HIEN T?I (TUC LA 2 HOM NUA VE)
 ST1: CK VO VE CUA NGAY HOM SAU (TUC LA 1 HOM NUA VE)
 ST2: CK CHO VE CUA NGAY HOM NAY

*/
-- BUOC 0: LAY CAC THONG TIN CAN LAY
    BEGIN
    -- LAY THONG TIN LENH DA DUOC INSERT VAO ODMAST, CHI LAY LENH BAN
        SELECT AFACCTID, AFACCTNO, SECID, SYMBOL, SEACCTID, ORDERQTTY,ODTYPE
        INTO V_AFACCTID, V_AFACCTNO, V_SECID, V_SYMBOL, V_SEACCTID, V_ORDERQTTY,V_ODTYPE
        FROM ODMAST WHERE ORDERID = P_ORDERID
      --Hungtd rem lai  AND ODTYPE = 'S'
         AND DELETED = 0 AND STATUS =1;
    EXCEPTION
    WHEN OTHERS THEN
     OUTPUTERRLOG := 000001; -- KHONG TON TAI DU LIEU TRONG ODMAST
        ROLLBACK;
        RETURN;
    END;

    IF V_ODTYPE = 'S' THEN -- DAY LA XU LY CHO LENH BAN
    -- LAY RA SO LUONG CHUNG KHOAN TRONG SEMAST
        BEGIN
        -- LAY THONG TIN LENH DA DUOC INSERT VAO ODMAST, CHI LAY LENH BAN
            SELECT NVL(TRADEQTTY,0) TRADEQTTY ,NVL(T0,0) T0, NVL(T1,0) T1, NVL(T2,0) T2, NVL(ST0,0) ST0, NVL(ST1,0) ST1, NVL(ST2,0) ST2
            INTO V_TRADEQTTY, V_T0, V_T1, V_T2, V_ST0, V_ST1,V_ST2
            FROM SEMAST WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;
        EXCEPTION
        WHEN OTHERS THEN
         OUTPUTERRLOG := 000001; -- KHONG TON TAI DU LIEU TRONG ODMAST
            ROLLBACK;
            RETURN;
        END;


        -- LAY LAI SUC BAN CUA TAI KHOAN
        --hungtd: afaccid va secid truyen vao rong
      --  V_SUCBAN := NVL(PKG_LOAN_SE.F_QTTYSE(V_REF_CURSOR, V_AFACCTNO, V_SYMBOL, '', ''),0);

      BEGIN
      -- LAY RA SUC BAN
           PKG_LOAN_SE.F_QTTYSE(V_REF_CURSOR, V_AFACCTNO, V_SYMBOL, '', '');
           FETCH V_REF_CURSOR INTO V_SUCBAN, STR_TEMP1, STR_TEMP2, V_NUMBERTEMP;

      EXCEPTION
          WHEN OTHERS THEN
          V_SUCBAN := 0;
      END;

         -- KIEM TRA TAI KHOAN CO DUOC PHEP TRADINGT0 HAY KHONG
        BEGIN
            SELECT   NVL(TRADINGT0,'N') TRADINGT0
              INTO   STR_TRADINGT0
              FROM   AFMAST
             WHERE   AFACCTID = V_AFACCTID;
        EXCEPTION
        WHEN OTHERS THEN
         STR_TRADINGT0 := 'N'; -- KHONG DUOC GIAO DICH T0
        END;

          -- KIEM TRA MA CHUNG KHOAN CO DANG KY BAN CHO VE KHONG
            BEGIN
                  SELECT   ALLOWT0, ALLOWT1T2
                  INTO   STR_ALLOWT0, STR_ALLOWT1T2
                  FROM   SECURITIES_INFO
                  WHERE   SECID = V_SECID;
            EXCEPTION
            WHEN OTHERS THEN
                    STR_ALLOWT0 := 'N';
                    STR_ALLOWT1T2 := 'N';
            END;
         IF V_ORDERQTTY > V_SUCBAN THEN
                    -- KIEM TRA LAI XEM SUC BAN CO DU KHONG
                    OUTPUTERRLOG := 000002;
                    RETURN;
         END IF;
         -- M?C DINH KY QUY = SO LUONG BAN LUON
        V_KQTRADE := V_ORDERQTTY;
        IF STR_TRADINGT0 = 'Y' AND STR_ALLOWT1T2 = 'Y' THEN -- NEU DUOC PHEP GIAO DICH T0 THI DUOC CA T1, T2
             V_KQTRADE := 0;

              IF V_ORDERQTTY <= V_TRADEQTTY THEN -- NEU SO LUONG BAN BANG HOAC NHO HON SO GIAO DICH
                        V_KQTRADE := V_ORDERQTTY;
                        V_ST0   := 0 ;
                        V_ST1   := 0 ;
                        V_ST2   := 0 ;
              ELSE  --- NEU KHOI LUONG BAN LON HON KHOI LUONG GIAO DICH THI BAT DAU TINH CHO VE
                        -- BAT DAU TINH CHUNG KHOAN NGAY T2 (VE CHIEU NGAY HOM NAY)
                        V_KQ := NVL(V_ORDERQTTY,0) - NVL(V_TRADEQTTY,0);

                        V_KQTRADE := NVL(V_TRADEQTTY,0);
                        IF (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) >= V_KQ AND V_KQ > 0 THEN -- NEU CHO VE T2 > 0 VA >= KY QUY
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT2     := V_KQ ;
                            V_KQT0     := 0;
                            V_KQT1     := 0;
                            V_KQ       := 0;
                        ELSIF  (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) < V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT2     := (V_T2 - V_ST2);
                            V_KQT0     := 0;
                            V_KQT1     := 0;
                            V_KQ       := V_KQ - (V_T2 - V_ST2);

                        END IF;

                        -- BAT DAU TINH CHUNG KHOAN NGAY T1 (VE CHIEU NGAY HOM NAY)
                        IF (V_T1 - V_ST1) > 0 AND (V_T1 - V_ST1) >= V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT1     := V_KQ;
                            V_KQT0     := 0;
                            V_KQ       := 0;
                        ELSIF  (V_T1 - V_ST1) > 0 AND (V_T1 - V_ST1) < V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT0     := 0;
                            V_KQT1     := (V_T1 - V_ST1);
                            V_KQ       := V_KQ - (V_T1 - V_ST1);
                        END IF;

                        -- BAT DAU TINH CHUNG KHOAN NGAY T0 (VE CHIEU NGAY HOM NAY)
                     -- CON LAI THI DAY VAO THANG T0
                            V_KQT0     := V_KQ;

              END IF;
        END IF;

        IF STR_TRADINGT0 = 'N' AND STR_ALLOWT1T2 = 'Y' THEN
        -- TH TAI KHOAN KHONG DUOC PHEP GIAO DICH T0
             V_KQTRADE := 0;
               IF V_ORDERQTTY <= V_TRADEQTTY THEN -- NEU SO LUONG BAN BANG HOAC NHO HON SO GIAO DICH
                        V_KQTRADE := V_ORDERQTTY;
                        V_ST0   := 0 ;
                        V_ST1   := 0 ;
                        V_ST2   := 0 ;
                    ELSE  --- NEU KHOI LUONG BAN LON HON KHOI LUONG GIAO DICH THI BAT DAU TINH CHO VE
                        -- BAT DAU TINH CHUNG KHOAN NGAY T2 (VE CHIEU NGAY HOM NAY)
                        V_KQ := NVL(V_ORDERQTTY,0) - NVL(V_TRADEQTTY,0);
                        V_KQTRADE := NVL(V_TRADEQTTY,0);
                        IF (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) >= V_KQ AND V_KQ > 0 THEN -- NEU CHO VE T2 > 0 VA >= KY QUY
                            V_KQTRADE  := V_TRADEQTTY;
                            V_KQT2     := V_KQ ;
                            V_KQT0     := 0;
                            V_KQT1     := 0;
                            V_KQ       := 0;
                        ELSIF  (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) < V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT2     := (V_T2 - V_ST2);
                            V_KQT0     := 0;
                            V_KQT1     := 0;
                            V_KQ       := V_KQ - (V_T2 - V_ST2);

                        END IF;

                        -- BAT DAU TINH CHUNG KHOAN NGAY T1 (VE CHIEU NGAY HOM NAY)
                        IF (V_T1 - V_ST1) > 0 AND (V_T1 - V_ST1) >= V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT1     := V_KQ;
                            V_KQT0     := 0;
                            V_KQ       := 0;
                        ELSIF  (V_T1 - V_ST1) > 0 AND (V_T1 - V_ST1) < V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT0     := 0;
                            V_KQT1     := (V_T1 - V_ST1);
                            V_KQ       := V_KQ - (V_T1 - V_ST1);
                        END IF;
                    END IF;

        END IF;
                  -- XU LY PH?UPDATE SEMAST :

        IF STR_TRADINGT0 = 'N' AND STR_ALLOWT1T2 = 'N' THEN
                  -- TRUONG HOP KO DC GIAO DICH T0 T1 T2 THI LAY TRADE THOI
                    V_KQTRADE   := V_ORDERQTTY;
          END IF;

           BEGIN
                --CAP NHAT SO DU VAO SEMAST
                UPDATE SEMAST SET TRADEQTTY = NVL(TRADEQTTY,0) - V_KQTRADE, SECUREDQTTY = NVL(SECUREDQTTY,0) + V_KQTRADE,
                ST0 = NVL(ST0,0) + V_KQT0,ST1 = NVL(ST1,0) + V_KQT1, ST2 = NVL(ST2,0) + V_KQT2
                WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;

                -- CAP NHAT VAO OD MAST
                UPDATE ODMAST SET TRADE = V_KQTRADE, ST0 =  V_KQT0,ST1 =  V_KQT1, ST2 =  V_KQT2
                WHERE ORDERID = P_ORDERID;
                 EXCEPTION
                 WHEN OTHERS THEN
                  OUTPUTERRLOG := 880006;
                  ROLLBACK;
                  RETURN;
            END ;


    ELSIF V_ODTYPE = 'B' THEN --- XU LY LENH MUA
        BEGIN
            --CAP NHAT SO DU VAO SEMAST
            UPDATE SEMAST SET T0 = NVL(T0,0) + V_ORDERQTTY
            WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;

        -- CAP NHAT VAO OD MAST
            UPDATE ODMAST SET T0 =  NVL(T0,0) + V_ORDERQTTY
            WHERE ORDERID = P_ORDERID;
             EXCEPTION
                WHEN OTHERS
                    THEN
                    OUTPUTERRLOG := 880006;
                        ROLLBACK;
                        RETURN;
        END ;

    END IF;

   COMMIT;





OUTPUTERRLOG :=0;
EXCEPTION
    WHEN OTHERS
    THEN

     OUTPUTERRLOG := -99999999;
        ROLLBACK;
        RETURN;
--
END;
/
