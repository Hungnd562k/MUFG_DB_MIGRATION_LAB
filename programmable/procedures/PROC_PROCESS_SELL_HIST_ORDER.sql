CREATE OR REPLACE PROCEDURE                   proc_process_sell_hist_order (  P_ORDERID IN NUMBER , OUTPUTERRLOG OUT NUMBER )
IS

  V_TRADEQTTY   NUMBER:= 0;
  V_T1          NUMBER:= 0;
  V_T2          NUMBER:= 0;
  V_KQTRADE     NUMBER:= 0;
  V_KQ          NUMBER:= 0;
  V_KQT1        NUMBER:= 0;
  V_KQT2        NUMBER:= 0;
  V_ST1        VARCHAR2 (50);
  V_ST2        VARCHAR2 (50);
  V_CURRENTDATE DATE;
  V_AFACCTID    NUMBER;
  V_AFACCTNO    VARCHAR2(30);
  V_SECID       NUMBER;
  V_SYMBOL      VARCHAR2(50);
  V_SEACCTID    NUMBER;
  V_ORDERQTTY   NUMBER;
  V_SUCBAN      NUMBER;
  STR_ALLOWT1T2   VARCHAR2(3);
  V_ODTYPE      VARCHAR2(3);
  V_REF_CURSOR  PKG_REPORT.REF_CURSOR;
  STR_TEMP1     VARCHAR2 (5);
  V_NUMBERTEMP NUMBER DEFAULT 0;
  V_SETTLE_DATE   DATE DEFAULT TO_DATE('01-JUN-0001');
  V_PREDATE DATE;
  V_CLEARDAY NUMBER;
  V_NEXT_DATE  DATE;

BEGIN

OUTPUTERRLOG :=0;



/*
QUY DINH:
 ST1: CK VO VE CUA NGAY HOM SAU (TUC LA 1 HOM NUA VE)
 ST2: CK CHO VE CUA NGAY HOM NAY

*/
-- BUOC 0: LAY CAC THONG TIN CAN LAY

 SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_CURRENTDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';
 SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_PREDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'PREDATE';
 SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_NEXT_DATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'NEXTDATE';
    BEGIN
    -- LAY THONG TIN LENH DA DUOC INSERT VAO ODMAST, CHI LAY LENH BAN
        SELECT AFACCTID, AFACCTNO, SECID, SYMBOL, SEACCTID, ORDERQTTY,ODTYPE, TXDATE, CLEARDAY
        INTO V_AFACCTID, V_AFACCTNO, V_SECID, V_SYMBOL, V_SEACCTID, V_ORDERQTTY,V_ODTYPE, V_SETTLE_DATE, V_CLEARDAY
        FROM ODMAST WHERE ORDERID = P_ORDERID
         AND DELETED = 0 AND STATUS =1;
    EXCEPTION
    WHEN OTHERS THEN
     OUTPUTERRLOG := 000001; -- KHONG TON TAI DU LIEU TRONG ODMAST
        RETURN;
    END;
-- LAY LAI NGAY THANH TOAN
  V_SETTLE_DATE := FUNC_GET_TRADING_DATE(V_SETTLE_DATE,V_CLEARDAY);
    IF V_ODTYPE = 'S' THEN -- DAY LA XU LY CHO LENH BAN
    -- LAY RA SO LUONG CHUNG KHOAN TRONG SEMAST
        BEGIN
        -- LAY THONG TIN LENH DA DUOC INSERT VAO ODMAST, CHI LAY LENH BAN
            SELECT NVL(TRADEQTTY,0) TRADEQTTY , NVL(T1,0) T1, NVL(T2,0) T2,  NVL(ST1,0) ST1, NVL(ST2,0) ST2
            INTO V_TRADEQTTY,  V_T1, V_T2,  V_ST1,V_ST2
            FROM SEMAST WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;
        EXCEPTION
        WHEN OTHERS THEN
         OUTPUTERRLOG := 000001; -- KHONG TON TAI DU LIEU TRONG ODMAST
            ROLLBACK;
            RETURN;
        END;


        -- LAY LAI SUC BAN CUA TAI KHOAN

      BEGIN
      -- LAY RA SUC BAN
           PKG_LOAN_SE.PROC_CHECK_QTT_HIST_ORDER(V_REF_CURSOR, V_AFACCTNO, V_SYMBOL, '', '', TO_CHAR(V_SETTLE_DATE,'dd/MM/yyyy'));
           FETCH V_REF_CURSOR INTO V_SUCBAN, STR_TEMP1;

      EXCEPTION
          WHEN OTHERS THEN
          V_SUCBAN := 0;
      END;

          -- KIEM TRA MA CHUNG KHOAN CO DANG KY BAN CHO VE KHONG
            BEGIN
                  SELECT   ALLOWT1T2
                  INTO    STR_ALLOWT1T2
                  FROM   SECURITIES_INFO
                  WHERE   SECID = V_SECID;
            EXCEPTION
            WHEN OTHERS THEN
                    STR_ALLOWT1T2 := 'N';
            END;
         IF V_ORDERQTTY > V_SUCBAN THEN
                    -- KIEM TRA LAI XEM SUC BAN CO DU KHONG
                    OUTPUTERRLOG := 000002;
                    RETURN;
         END IF;
         -- M?C DINH KY QUY = SO LUONG BAN LUON
        V_KQTRADE := V_ORDERQTTY;

          IF   NVL(STR_ALLOWT1T2,'N') = 'N' THEN
                  -- TRUONG HOP KO DC GIAO DICH T0 T1 T2 THI LAY TRADE THOI
                V_KQTRADE   := V_ORDERQTTY;
          END IF;


        IF  STR_ALLOWT1T2 = 'Y' THEN
        -- TH TAI KHOAN KHONG DUOC PHEP GIAO DICH T1T2
             V_KQTRADE := 0;
               IF V_ORDERQTTY <= V_TRADEQTTY THEN -- NEU SO LUONG BAN BANG HOAC NHO HON SO GIAO DICH
                        V_KQTRADE := V_ORDERQTTY;
                        V_ST1   := 0 ;
                        V_ST2   := 0 ;
                    ELSIF    TRUNC(V_SETTLE_DATE) = TRUNC(V_CURRENTDATE)  THEN
                     ---NEU KHOI LUONG BAN > TRADE VA NGAY THANH TOAN = NGAY HIEN TAI THI CHI DUOC TRU VAO TRADE VA T2
                        V_KQ := NVL(V_ORDERQTTY,0) - NVL(V_TRADEQTTY,0);
                        V_KQTRADE := NVL(V_TRADEQTTY,0);
                        IF  V_KQ > 0 THEN
                        -- CON LAI BAO NHIEU DAY HET VAO ST2
                            V_KQTRADE  := V_TRADEQTTY;
                                V_KQT1     := 0;
                                V_KQ       := 0;
                                V_KQT2     := 0;
                            IF V_CLEARDAY = 2 THEN
                                 V_KQT2     := V_KQ;
                            ELSIF V_CLEARDAY = 1 THEN
                                 V_KQT1     := V_KQ;
                            END IF;


                        END IF;

                   ELSIF   TRUNC(V_SETTLE_DATE) = TRUNC(V_NEXT_DATE)  THEN
                     --   NEU KHOI LUONG BAN > TRADE VA NGAY THANH TOAN = NGAY HIEN TAI + 1 THI CHI DUOC TRU VAO TRADE T1 VA T2
                     V_KQ := NVL(V_ORDERQTTY,0) - NVL(V_TRADEQTTY,0);
                        V_KQTRADE := NVL(V_TRADEQTTY,0);
                        IF (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) >= V_KQ AND V_KQ > 0 THEN -- NEU CHO VE T2 > 0 VA >= KY QUY
                            V_KQTRADE  := V_TRADEQTTY;
                            V_KQT2     := V_KQ ;
                            V_KQT1     := 0;
                            V_KQ       := 0;
                        ELSIF  (V_T2 - V_ST2) > 0 AND (V_T2 - V_ST2) < V_KQ AND V_KQ > 0 THEN
                            V_KQTRADE   := V_TRADEQTTY;
                            V_KQT2     := (V_T2 - V_ST2);
                            V_KQT1     := 0;
                            V_KQ       := V_KQ - (V_T2 - V_ST2);
                        END IF;

                         IF   V_KQ > 0 THEN
                         -- CON LAI BAO NHIEU DAY HET VAO ST1
                            V_KQTRADE  := V_TRADEQTTY;
                            V_KQT1     := V_KQ;
                            V_KQ       := 0;
                        END IF;
                    END IF;

            END IF;

           BEGIN
                --CAP NHAT SO DU VAO SEMAST
                UPDATE SEMAST SET TRADEQTTY = NVL(TRADEQTTY,0) - V_KQTRADE,
                -- lenh qua khu khong cong ky quy
                --SECUREDQTTY = NVL(SECUREDQTTY,0) + V_KQTRADE,
                ST1 = NVL(ST1,0) + V_KQT1, ST2 = NVL(ST2,0) + V_KQT2
                WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;

                -- CAP NHAT VAO OD MAST
                UPDATE ODMAST SET TRADE = V_KQTRADE, ST1 =  V_KQT1, ST2 =  V_KQT2
                WHERE ORDERID = P_ORDERID;
                 EXCEPTION
                 WHEN OTHERS THEN
                  OUTPUTERRLOG := 880006;
                  ROLLBACK;
                  RETURN;
            END ;

    -- Hungnd không update thêm vào T1 vì đã update vào số dư chờ về rồi (semast.receivingqtty) => tính số lượng sai
    ELSIF V_ODTYPE = 'B' THEN --- XU LY LENH MUA
     BEGIN
        pkg_log.logmsg('### DEBUG ### V_SETTLE_DATE: ' || V_SETTLE_DATE);
         IF TRUNC(V_SETTLE_DATE) = TRUNC(V_CURRENTDATE) THEN
         -- NEU NGAY THANH TOAN = NGAY HIEN TAI THI CHUNG KHOAN MUA + VAO T2
         IF V_CLEARDAY = 2 THEN
            pkg_log.logmsg('### DEBUG ### CLEARDAY 2 CURRENTDATE');
            --CAP NHAT SO DU VAO SEMAST
                /*UPDATE SEMAST SET T2 = NVL(T2,0) + V_ORDERQTTY
                WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;*/
            -- CAP NHAT VAO OD MAST
                UPDATE ODMAST SET T2 =  NVL(T2,0) + V_ORDERQTTY
                WHERE ORDERID = P_ORDERID;
         ELSIF V_CLEARDAY = 1 THEN
            pkg_log.logmsg('### DEBUG ### CLEARDAY 1 CURRENTDATE');
            --CAP NHAT SO DU VAO SEMAST
                /*UPDATE SEMAST SET T1 = NVL(T1,0) + V_ORDERQTTY
                WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;*/
            -- CAP NHAT VAO OD MAST
                UPDATE ODMAST SET T1 =  NVL(T1,0) + V_ORDERQTTY
                WHERE ORDERID = P_ORDERID;
         END IF;

         ELSIF TRUNC(V_SETTLE_DATE) = TRUNC(V_NEXT_DATE)  THEN
            pkg_log.logmsg('### DEBUG ### CLEARDAY 1 NEXTDATE');
            -- NEU NGAY THANH TOAN = NGAY HIEN TAI + 1 THI UPDATE VAO T1
                /*UPDATE SEMAST SET T1 = NVL(T1,0) + V_ORDERQTTY
                WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND SEACCTID = V_SEACCTID;*/
            -- CAP NHAT VAO OD MAST
                UPDATE ODMAST SET T1 =  NVL(T1,0) + V_ORDERQTTY
                WHERE ORDERID = P_ORDERID;
        ELSE
          --- NEU KHAC THI BAO LOI
               OUTPUTERRLOG := 880006;
               ROLLBACK;
               RETURN;
        END IF;
        EXCEPTION
          WHEN OTHERS   THEN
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
