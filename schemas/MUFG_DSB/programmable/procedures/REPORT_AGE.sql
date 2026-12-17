CREATE OR REPLACE PROCEDURE                             report_age
   ( P_BUSDATE      IN VARCHAR2,
     P_DATE         IN VARCHAR2,
     P_DATE_OLD     IN VARCHAR2,
     P_AFACCTID     IN NUMBER,
     P_TKID         IN NUMBER,
     P_STM          IN VARCHAR2,
     P_IN_PERIOD_R  IN NUMBER,
     P_IN_CDKH      IN NUMBER
   )
   IS

   V_BUSDATE        DATE;
   V_DATE           DATE;
   V_DATE_OLD       DATE;
   V_AFACCTID       NUMBER(10);
   V_TKKTID         NUMBER(10);
   V_STM            VARCHAR2(10);
   V_IN_PERIOD_R    VARCHAR2(10);
   V_IN_CDKH        VARCHAR2(10);
   V_DUNO           NUMBER(30,10);
   V_DUCO           NUMBER(30,10);
   V_DUNO_NOW       NUMBER(30,10);
   V_DUCO_NOW       NUMBER(30,10);
   V_COUNT          NUMBER(20);

   V_MAX_PERIOD_D   DATE;
   V_TEST           NUMBER(20);

BEGIN
    V_TEST := 0;

    V_BUSDATE := TO_DATE(P_BUSDATE,'DD/MM/RRRR');
    V_DATE := TO_DATE(P_DATE,'DD/MM/RRRR');
    V_DATE_OLD := TO_DATE(P_DATE_OLD,'DD/MM/RRRR');
    V_AFACCTID := P_AFACCTID;
    V_TKKTID := P_TKID;
    V_STM := P_STM;
    V_IN_PERIOD_R := P_IN_PERIOD_R;
    V_IN_CDKH := P_IN_CDKH;
    V_COUNT := 0;

    IF V_IN_PERIOD_R = 1 THEN -- Tr??ng h?p khach hang co s? d? c?a tai kho?n k? toan trong b?ng (PERRIOD_R)

        IF V_STM = 'D' THEN     -- Chu ki ch?t s? d? theo ngay
            V_DATE := V_DATE + 1;
            WHILE V_DATE <= V_BUSDATE LOOP
                  --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                  SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                  AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                  --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                  SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                  AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                  SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                  AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;

                  --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                  --NGAY TANG 1
                  V_DATE_OLD := V_DATE;
                  V_DATE := V_DATE + 1;
            END LOOP;
        ELSE    -- Chu ki ch?t s? d? theo tu?n, thang, qui, nam
            IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                V_DATE := V_DATE + 7;
            ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                V_DATE := ADD_MONTHS(V_DATE , 1);
            ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                V_DATE := ADD_MONTHS(V_DATE , 3);
            ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                V_DATE := ADD_MONTHS(V_DATE , 12);
            END IF;
            WHILE V_DATE <= V_BUSDATE LOOP
                  --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                  SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                  AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                  --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                  SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                  AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                  SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                  AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;

                  --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                 --NGAY TANG
                 V_DATE_OLD := V_DATE;
                IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                    V_DATE := V_DATE + 7;
                ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                    V_DATE := ADD_MONTHS(V_DATE , 1);
                ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                    V_DATE := ADD_MONTHS(V_DATE , 3);
                ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                    V_DATE := ADD_MONTHS(V_DATE , 12);
                END IF;
            END LOOP;
        END IF;

    ELSIF V_IN_PERIOD_R = 0 THEN -- Tr??ng h?p khach hang KHONG co s? d? c?a tai kho?n k? toan trong b?ng (PERRIOD_R)

        IF V_IN_CDKH = 1 THEN -- Tr??ng h?p khach hang co s? d? c?a tai kho?n k? toan trong b?ng (CANDOIKHACHHANG)

            IF V_STM = 'D' THEN     -- Chu ki ch?t s? d? theo ngay
                V_DATE := V_DATE + 1;
                WHILE V_DATE <= V_BUSDATE LOOP
                     --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                     SELECT COUNT(*) INTO V_COUNT FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0;

                     IF V_COUNT > 0 THEN
                         SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                         AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                     ELSIF V_COUNT = 0 THEN
                         --L?y s? d? d?u k? trong b?ng CANDOIKHACHHANG
                         SELECT NVL(SUM(DUNO),0) INTO V_DUNO FROM CANDOIKHACHHANG WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID AND DELETED = 0;
                         SELECT NVL(SUM(DUCO),0) INTO V_DUCO FROM CANDOIKHACHHANG WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID AND DELETED = 0;
                     END IF;

                     --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                     SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                     SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;

                     --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                     --NGAY TANG 1
                     V_DATE_OLD := V_DATE;
                     V_DATE := V_DATE + 1;
                END LOOP;
            ELSE    -- Chu ki ch?t s? d? theo tu?n, thang, qui, nam
                IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                    V_DATE := V_DATE + 7;
                ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                    V_DATE := ADD_MONTHS(V_DATE , 1);
                ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                    V_DATE := ADD_MONTHS(V_DATE , 3);
                ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                    V_DATE := ADD_MONTHS(V_DATE , 12);
                END IF;
                WHILE V_DATE <= V_BUSDATE LOOP
                     --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                     SELECT COUNT(*) INTO V_COUNT FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0;

                     IF V_COUNT > 0 THEN
                         SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                         AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                     ELSIF V_COUNT = 0 THEN
                         --L?y s? d? d?u k? trong b?ng CANDOIKHACHHANG
                         SELECT NVL(SUM(DUNO),0) INTO V_DUNO FROM CANDOIKHACHHANG WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID AND DELETED = 0;
                         SELECT NVL(SUM(DUCO),0) INTO V_DUCO FROM CANDOIKHACHHANG WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID AND DELETED = 0;
                     END IF;

                     --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                     SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                     SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;

                     --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                     --NGAY TANG
                     V_DATE_OLD := V_DATE;
                    IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                        V_DATE := V_DATE + 7;
                    ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                        V_DATE := ADD_MONTHS(V_DATE , 1);
                    ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                        V_DATE := ADD_MONTHS(V_DATE , 3);
                    ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                        V_DATE := ADD_MONTHS(V_DATE , 12);
                    END IF;
                END LOOP;
            END IF;

        ELSIF V_IN_CDKH = 0 THEN -- Tr??ng h?p khach hang KHONG co s? d? c?a tai kho?n k? toan trong b?ng (CANDOIKHACHHANG)

            IF V_STM = 'D' THEN     -- Chu ki ch?t s? d? theo ngay
                V_DATE := V_DATE + 1;
                WHILE V_DATE <= V_BUSDATE LOOP
                     --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                     SELECT COUNT(*) INTO V_COUNT FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0;
                     IF V_COUNT > 0 THEN
                         SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                         AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                     ELSIF V_COUNT = 0 THEN
                         V_DUNO:= 0;
                         V_DUCO:=0;
                     END IF;
                     --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                     SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                     SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                     --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                     --NGAY TANG 1
                     V_DATE_OLD := V_DATE;
                     V_DATE := V_DATE + 1;
                END LOOP;
            ELSE    -- Chu ki ch?t s? d? theo tu?n, thang, qui, nam
                IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                    V_DATE := V_DATE + 7;
                ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                    V_DATE := ADD_MONTHS(V_DATE , 1);
                ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                    V_DATE := ADD_MONTHS(V_DATE , 3);
                ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                    V_DATE := ADD_MONTHS(V_DATE , 12);
                END IF;
                WHILE V_DATE <= V_BUSDATE LOOP
                     --LAY SO DU NO, DU_CO HIEN TAI LON NHAT TRONG PERIOD_R
                     SELECT COUNT(*) INTO V_COUNT FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0;

                     IF V_COUNT > 0 THEN
                         SELECT NVL(DU_NO,0),NVL(DU_CO,0), CREATED_DATE INTO V_DUNO,V_DUCO,V_MAX_PERIOD_D FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0
                         AND PERIOD_ID =  (SELECT MAX(PERIOD_ID) FROM PERIOD_R WHERE AFACCTID = V_AFACCTID AND TKKT_ID = V_TKKTID AND DELETED = 0);
                     ELSIF V_COUNT = 0 THEN
                         V_DUNO:=0;
                         V_DUCO:=0;
                     END IF;

                     --TINH TOAN XEM TU NGAY LON NHAT - TOI NGAY LON NHAT + 1 XEM SO DU BEN NO BEN CO LA BAO NHIEU.
                     SELECT NVL(SUM(PSNO),0) INTO V_DUNO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;
                     SELECT NVL(SUM(PSNO),0) INTO V_DUCO_NOW FROM CT00 WHERE KHACHHANGID = V_AFACCTID AND TAIKHOANDUID = V_TKKTID
                     AND (NGAYCHUNGTU >= V_DATE_OLD AND NGAYCHUNGTU < V_DATE) AND DELETED = 0;

                     --INSERT VAO BANG PERIOD_R
                     IF V_DATE > V_MAX_PERIOD_D OR V_MAX_PERIOD_D IS NULL THEN
                     INSERT INTO PERIOD_R(PERIOD_ID,AFACCTID,TKKT_ID,DU_NO,DU_CO,PERIOD_D,CREATED_DATE,CREATED_BY) VALUES(PERIOD_R_SEQ.NEXTVAL,V_AFACCTID,
                     V_TKKTID,(V_DUNO + V_DUNO_NOW),(V_DUCO + V_DUCO_NOW), V_DATE-1, V_DATE, 'AUTO');
                     END IF;

                     --NGAY TANG
                     V_DATE_OLD := V_DATE;
                    IF V_STM = 'W' THEN     -- Chu ki ch?t s? d? theo tu?n
                        V_DATE := V_DATE + 7;
                    ELSIF V_STM = 'M' THEN  -- Chu ki ch?t s? d? theo thang
                        V_DATE := ADD_MONTHS(V_DATE , 1);
                    ELSIF V_STM = 'Q' THEN  -- Chu ki ch?t s? d? theo qui
                        V_DATE := ADD_MONTHS(V_DATE , 3);
                    ELSIF V_STM = 'Y' THEN  -- Chu ki ch?t s? d? theo nam
                        V_DATE := ADD_MONTHS(V_DATE , 12);
                    END IF;
                END LOOP;
            END IF;

        END IF;

    END IF;
EXCEPTION
   WHEN OTHERS
   THEN
      DBMS_OUTPUT.PUT_LINE('ERROR MSG='|| SUBSTR(SQLERRM,1,1000) || V_TKKTID || V_AFACCTID || TO_CHAR(V_DATE) || TO_CHAR(V_DATE_OLD));
      ROLLBACK;
      RETURN ;
END;
/
