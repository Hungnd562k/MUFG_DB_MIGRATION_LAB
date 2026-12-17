CREATE OR REPLACE FUNCTION               get_cost (
   P_AFACCTID  IN NUMBER,
   P_SECID     IN NUMBER,
   P_DATE      IN VARCHAR2
)
   RETURN NUMBER
IS
   P_COST            NUMBER(30,9);
   V_DATE            DATE;
   V_BUSDATE         DATE;
   V_COSTDATE        DATE;
   V_COSTDATE_BEGIN  DATE;
   V_IMPORTDATE      DATE;

   V_QTTY_OLD        NUMBER;
   V_COST_OLD        NUMBER;

   V_LK_THQ          NUMBER;
   V_BAN_LK          NUMBER;
   V_MUA             NUMBER;
   V_COUNT           NUMBER;
   V_QTTY_BUY_NOW    NUMBER;
   V_QTTY_SELL_NOW   NUMBER;
   V_AMT_BUY_NOW     NUMBER;
   V_AMT_SELL_NOW    NUMBER;

    --HADNX 09/08/2012
    V_VALUES_1          NUMBER;
    V_VALUES_2          NUMBER;
    V_COST_NEW          NUMBER;
BEGIN
   --RETURN -1: NGAY NHAP VAO < NGAY CHUYEN DOI OR  NGAY NGAY VAO > NGAY HE THONG

   --GAN GIA TRI
   P_COST := 0;
   V_QTTY_OLD := 0;
   V_COST_OLD := 0;
   V_LK_THQ := 0;
   V_BAN_LK := 0;
   V_MUA := 0;
   V_COUNT := 0;

   V_QTTY_BUY_NOW :=0;
   V_QTTY_SELL_NOW :=0;
   V_AMT_BUY_NOW :=0;
   V_AMT_SELL_NOW := 0;

    --HADNX 09/08/2012
    V_VALUES_1 := 0;
    V_VALUES_2 := 0;
    V_COST_NEW := 0;

   --LAY THONG TIN CAC NGAY
   --LAY NGAY HE THONG
   SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') INTO V_BUSDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';
   --LAY NGAY CHUYEN DOI + 1
   SELECT TO_DATE(PARAMVALUE,'DD/MM/RRRR') + 1 INTO V_DATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'CONVERT_SV_DATE';
   --LAY NGAY IMPORT GIA VON VAO CANDOIVATTU
   SELECT COUNT(1) INTO V_COUNT FROM CANDOIVATTU WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND DELETED = 0 AND DATECONVERT <= TO_DATE(P_DATE,'DD/MM/RRRR');
   --NEU >0 THI KHACH HANG CO SO DU DAU KY
   IF (V_COUNT > 0) THEN
      SELECT NVL(DATECONVERT,NULL),NVL(QTTY,0),NVL(AMOUNT,0) INTO V_DATE,V_QTTY_OLD,V_COST_OLD FROM CANDOIVATTU WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND DELETED = 0 AND
         DATECONVERT = (SELECT MAX(DATECONVERT) FROM CANDOIVATTU WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND DELETED = 0 AND DATECONVERT <= TO_DATE(P_DATE,'DD/MM/RRRR'));
   END IF;
    --LAY NGAY GIA VON DA TINH TRONG BANG COST
    SELECT COUNT(1) INTO V_COUNT FROM COST  WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND COSTDATE BETWEEN V_DATE AND TO_DATE(P_DATE,'DD/MM/RRRR') AND DELETED = 0;
    IF (V_COUNT > 0) THEN
        SELECT MAX(NVL(COSTDATE,V_DATE)) INTO V_COSTDATE FROM COST WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND COSTDATE BETWEEN V_DATE AND TO_DATE(P_DATE,'DD/MM/RRRR') AND DELETED = 0;
    END IF;

   --NEU NGAY TRA CUU NAM TRONG KHOANG TU NGAY DAU KY (IMPORT) TOI NGAY HE THONG
   IF V_DATE <= TO_DATE(P_DATE,'DD/MM/RRRR') AND TO_DATE(P_DATE,'DD/MM/RRRR') <= V_BUSDATE THEN

      IF V_COSTDATE IS NOT NULL AND V_COSTDATE < TO_DATE(P_DATE,'DD/MM/RRRR') THEN  --TINH TU NGAY V_COSTDATE DEN NGAY TRA CUU
         SELECT QTTY,AMT INTO V_QTTY_OLD,V_COST_OLD FROM COST WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID
            AND COSTDATE = (SELECT MAX(COSTDATE) FROM COST
                              WHERE TO_DATE(COSTDATE,'DD/MM/RRRR') <= TO_DATE(P_DATE,'DD/MM/RRRR')
                              AND AFACCTID = P_AFACCTID AND SECID = P_SECID)  AND DELETED = 0;
      END IF;

      --NEU V_COSTDATE IS NOT NULL VA V_COSTDATE = P_DATE THI RETURN GIA TRI
      --NGUOC LAI TINH TOAN CHUNG

      --HANDX MONDIFIRE 18/09/2012
      --NEU V_COSTDATE IS NOT NULL THI GAN V_DATE = V_COSTDATE
      IF V_COSTDATE IS NOT NULL THEN
        V_DATE := V_COSTDATE + 1;
      END IF;

      IF V_COSTDATE IS NOT NULL AND V_COSTDATE = TO_DATE(P_DATE,'DD/MM/RRRR') THEN
         SELECT AMT INTO V_COST_OLD FROM COST WHERE AFACCTID = P_AFACCTID AND SECID = P_SECID AND COSTDATE = TO_DATE(P_DATE,'DD/MM/RRRR') AND DELETED = 0;
      ELSE
         WHILE TO_DATE(V_DATE,'DD/MM/RRRR') <= TO_DATE(P_DATE,'DD/MM/RRRR') LOOP
            --KIEM TRA XEM NGAY HIEN TAI CO PHAT SINH GIAO DICH HAY KHONG
            --1. GIAO DICH LK(NHAN VE: 2205,2223,2227,2273), THQ
            --2. GIAO DICH LK(CHUYEN DI: 2213,2226) + BAN CK
            --3. GIAO DICH MUA
            SELECT COUNT(1) INTO V_LK_THQ FROM CT70 WHERE KhachHangID = P_AFACCTID AND Ma_vt = P_SECID AND (MaChungTu LIKE ('2%') OR MaChungTu LIKE ('3%'))
               AND MaChungTu NOT IN ('2213','2223','2226','2288') AND NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR');
            SELECT COUNT(1) INTO V_BAN_LK FROM CT70 WHERE KhachHangID = P_AFACCTID AND Ma_vt = P_SECID AND Nxt = 2 AND MaChungTu IN ('4455')
               AND MaChungTu NOT IN ('2213','2223','2226','2288') AND NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR');
            SELECT COUNT(1) INTO V_MUA FROM CT70 WHERE KhachHangID = P_AFACCTID AND Ma_vt = P_SECID AND Nxt = 1 AND MaChungTu IN ('4455')
               AND NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR');
            /*
            --TINH KL BAN TRONG NGAY THEO KHACH HANG VS MACK
            SELECT NVL(SUM(Sl_xuat),0) INTO V_QTTY_SELL_NOW  FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID;
            --TINH TONG KL MUA TRONG NGAY
            SELECT NVL(SUM(Sl_nhap),0) INTO V_QTTY_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID;
            --TINH TONG TIEN MUA TRONG NGAY
            SELECT NVL(SUM(Tien_nhap),0) INTO V_AMT_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID;
            */
            SELECT NVL(SUM(Sl_xuat),0),NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0)
                  INTO V_QTTY_SELL_NOW,V_QTTY_BUY_NOW,V_AMT_BUY_NOW  FROM CT70
               WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID;

            --CONG THUC TINH
            --NEU HOM DO CHI CO BAN KO CO MUA THI GIA VON GIU NGUYEN BANG GIA TRUOC DO GAN NHAT
            --KIEM TRA XEM = 0 HAY KHONG
            IF ((V_QTTY_OLD - V_QTTY_SELL_NOW + V_QTTY_BUY_NOW) > 0) THEN
               --KIEM TRA TRONG NGAY CO GIAO DICH LUU KY THI TINH GIA VON RUNTIME CUA GIAO DICH LUU KY, THQ TRUOC
               --NEU NGAY KHI WHILE < BUSDATE CHUNG TO DA KET THUC NGAY LAM VIEC, TINH THEM CA MUA/MUA CP PHAT HANH THEM

                    --HANDX 09/08/2012
                    --GAN V_COST_NEW = V_COST_OLD
                    V_COST_NEW := V_COST_OLD;

               IF(TO_DATE(V_DATE,'DD/MM/RRRR') < V_BUSDATE) THEN
                  --KIEM TRA XEM TRONG NGAY V_DATE CO GIAO DICH V_LK_THQ > 0 HAY KHONG
                  --NEU CO THI PHAI TINH GIA VON RUNTIME TAI THOI DIEM NAY KHONG DUOC TINH GIA NGAY HOM TRUOC
                  IF V_LK_THQ > 0 AND V_MUA = 0 THEN
                     V_COST_OLD := (V_QTTY_OLD * V_COST_OLD + V_AMT_BUY_NOW )/(V_QTTY_OLD + V_QTTY_BUY_NOW);
                        ELSIF V_LK_THQ > 0 AND V_BAN_LK > 0 THEN
                            --HANDX 09/08/2012
                            SELECT NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0)
                            INTO V_VALUES_1,V_VALUES_2  FROM CT70
                        WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID
                                    AND MaChungTu NOT IN ('4455','2213','2223','2226','2288');

                            V_COST_NEW := (V_QTTY_OLD * V_COST_OLD + V_VALUES_2 )/(V_QTTY_OLD + V_VALUES_1);

                             --TRUONG HOP TONG QUAT
                    V_COST_OLD := (V_QTTY_OLD * V_COST_OLD - V_QTTY_SELL_NOW * V_COST_NEW + V_AMT_BUY_NOW )/(V_QTTY_OLD - V_QTTY_SELL_NOW + V_QTTY_BUY_NOW);

                        ELSE
                      --TRUONG HOP TONG QUAT
                      V_COST_OLD := (V_QTTY_OLD * V_COST_OLD - V_QTTY_SELL_NOW * V_COST_NEW + V_AMT_BUY_NOW )/(V_QTTY_OLD - V_QTTY_SELL_NOW + V_QTTY_BUY_NOW);
                        END IF;
               ELSE
                        IF (V_LK_THQ > 0) THEN
                            IF V_MUA > 0 THEN
                                --NEU CHUA THI MUA CK CHUA DUOC TINH VAO
                                SELECT NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0) INTO V_QTTY_BUY_NOW,V_AMT_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID
                                    AND MaChungTu NOT IN ('4455','2213','2223','2226','2288');
                            END IF;
                            V_COST_OLD := (V_QTTY_OLD * V_COST_OLD + V_AMT_BUY_NOW )/(V_QTTY_OLD + V_QTTY_BUY_NOW);
                        ELSE
                            IF V_MUA > 0 THEN
                                --NEU CHUA THI MUA CK CHUA DUOC TINH VAO
                                SELECT NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0) INTO V_QTTY_BUY_NOW,V_AMT_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID
                                    AND MaChungTu NOT IN ('4455','2213','2223','2226','2288');

                                V_COST_OLD := (V_QTTY_OLD * V_COST_OLD + V_AMT_BUY_NOW )/(V_QTTY_OLD + V_QTTY_BUY_NOW);
                            ELSE
                                V_COST_OLD := (V_QTTY_OLD * V_COST_OLD - V_QTTY_SELL_NOW * V_COST_NEW + V_AMT_BUY_NOW )/(V_QTTY_OLD - V_QTTY_SELL_NOW + V_QTTY_BUY_NOW);
                            END IF;
                        END IF;

               END IF;
            ELSE

                    --HANDX 22/08/2012 THEM TRUONG HOP HOM DO VUA LK, NHAN VE ROI BAN HET
               --V_QTTY_OLD := 0;
               --V_COST_OLD := 0;
                    IF (TO_DATE(V_DATE,'DD/MM/RRRR') = V_BUSDATE) THEN
                        IF (V_LK_THQ > 0) THEN
                                IF V_MUA > 0 THEN
                                    --NEU CHUA THI MUA CK CHUA DUOC TINH VAO
                                    SELECT NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0) INTO V_QTTY_BUY_NOW,V_AMT_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID
                                        AND MaChungTu NOT IN ('4455','2213','2223','2226','2288');
                                END IF;
                                V_COST_OLD := (V_QTTY_OLD * V_COST_OLD + V_AMT_BUY_NOW )/(V_QTTY_OLD + V_QTTY_BUY_NOW);
                        ELSE
                            IF V_MUA > 0 THEN
                                --NEU CHUA THI MUA CK CHUA DUOC TINH VAO
                                SELECT NVL(SUM(Sl_nhap),0),NVL(SUM(Tien_nhap),0) INTO V_QTTY_BUY_NOW,V_AMT_BUY_NOW FROM CT70 WHERE NgayChungTu = TO_DATE(V_DATE,'DD/MM/RRRR') AND KhachHangID = P_AFACCTID AND Ma_vt = P_SECID
                                    AND MaChungTu NOT IN ('4455','2213','2223','2226','2288');

                                V_COST_OLD := (V_QTTY_OLD * V_COST_OLD + V_AMT_BUY_NOW )/(V_QTTY_OLD + V_QTTY_BUY_NOW);
                            END IF;
                        END IF;
                    ELSE
                        V_QTTY_OLD := 0;
                V_COST_OLD := 0;
                    END IF;

            END IF;
            -- V_VALUES GIA TRI TINH, V_QTTY_OLD GIA_VON HOM TRUOC
            V_QTTY_OLD := (V_QTTY_OLD - V_QTTY_SELL_NOW + V_QTTY_BUY_NOW);

            --NGAY TANG THEM 1
            V_DATE := (TO_DATE(V_DATE,'DD/MM/RRRR') + 1);
         END LOOP;
      END IF;

      P_COST := V_COST_OLD;

   ELSE
      P_COST := -1;
   END IF;

   RETURN P_COST;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN P_COST;
END;
/
