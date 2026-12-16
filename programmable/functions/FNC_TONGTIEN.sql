CREATE OR REPLACE FUNCTION               fnc_tongtien (
   P_AFACCTID     IN NUMBER,
   v_to_date      IN VARCHAR2
)
   RETURN NUMBER
IS
    v_date VARCHAR2(50);
    v_int NUMBER(10);
    v_songay NUMBER(10);
    v_sotien number(30,10);
    v_loai NUMBER(5);
    v_total_amount NUMBER;
    v_afacctno VARCHAR2(20);
    v_prate     NUMBER;
    V_TXdate    DATE;
    V_COUNT_DATE NUMBER;
    v_cashaccount VARCHAR2(20);
    v_dauky NUMBER;
    v_tkktID NUMBER;
    v_PeriodD VARCHAR2(20);
    v_TONG_NO NUMBER;
    V_TONG_CO NUMBER;
    v_cuoi_ky NUMBER;
    V_MA        VARCHAR2(20);
    v_tongtien NUMBER;
    CURSOR v_curTEST (v_afacctid IN number) IS
    -- lay tong tai san, tai khoan dau 1 tru thang co phieu
    SELECT A.afacctid, abs(A.DU_NO - A.DU_CO)DAU_KY,A.tkkt_id,A.period_d,B.Ma MA FROM (
    SELECT a.afacctid, a.tkkt_id,MAX(DU_NO) DU_NO, MAX(DU_CO) DU_CO, max
    (a.period_d) period_d FROM period_r a WHERE a.afacctid = v_afacctid AND a.tkkt_id NOT IN (241,242,243,244,245)
    AND A.period_d <= TO_DATE(v_to_date,'DD/MM/YYYY')
    GROUP BY a.afacctid, a.tkkt_id) A, TAIKHOAN B
    WHERE a.tkkt_id = b.id AND b.LoaiTaiKhoan = 0;

    row_v_curTEST v_curTEST%ROWTYPE;

    -- lay ra tong chi phi
    CURSOR v_chiphi_amount (P_AFACCTID IN NUMBER) is
        SELECT A.afacctid, abs(A.DU_NO - A.DU_CO)DAU_KY,A.tkkt_id,A.period_d,B.Ma MA FROM (
        SELECT a.afacctid, a.tkkt_id,MAX(DU_NO) DU_NO, MAX(DU_CO) DU_CO, max
        (a.period_d) period_d FROM period_r a WHERE a.afacctid = P_AFACCTID AND a.tkkt_id IN (195,196,197,198,199,200,201,202,203,204,435,454)
        AND A.period_d <= TO_DATE(v_to_date,'DD/MM/YYYY')
        GROUP BY a.afacctid, a.tkkt_id) A, TAIKHOAN B
        WHERE a.tkkt_id = b.id AND b.LoaiTaiKhoan = 4;
    row_chiphi_amount v_chiphi_amount%ROWTYPE;

BEGIN
        v_TONG_NO := 0;
        V_TONG_CO := 0;
        v_cuoi_ky := 0;
--    v_int := 1;
        SELECT to_date(paramvalue,'DD/MM/RRRR') into V_TXdate  from sysparams where paramname = 'BUSDATE' and paramgrp = 'SYSTEM';
        --V_COUNT_DATE := TO_DATE(v_to_date,'DD/MM/RRRR') - TO_DATE(v_from_date,'DD/MM/RRRR') ;
        V_COUNT_DATE := 30; -- CHOI LUON 30 NGAY
        DELETE NAV_TEMP WHERE AFACCTID = P_AFACCTID;
       /* FOR row_v_curafacctid IN v_curafacctid loop
            BEGIN
                P_AFACCTID := row_v_curafacctid.afacctid;*/

                FOR row_curTEST IN v_curTEST(P_AFACCTID) LOOP
                BEGIN
                    v_dauky := row_curTEST.DAU_KY;
                    v_tkktID := row_curTEST.tkkt_id;
                    v_PeriodD := TO_CHAR(row_curtest.period_d,'DD/MM/YYYY');
                    V_MA      := row_curtest.MA;

-- lay tong phat sinh no trong ky

                    /*SELECT nvl(SUM(a.PsNo),0) TONG_NO INTO v_TONG_NO FROM ct00 a WHERE a.NgayChungTu > TO_DATE(v_PeriodD,'DD/MM/YYYY')
                    AND a.TaiKhoanID = v_tkktID AND a.KhachHangID = P_AFACCTID
                    AND a.NgayChungTu <= TO_DATE(v_to_date,'DD/MM/YYYY');*/

                    SELECT nvl(SUM(a.PsNo),0) TONG_NO INTO v_TONG_NO FROM ct00 a WHERE a.NgayChungTu > TO_DATE(v_PeriodD,'DD/MM/YYYY')
                    AND a.TaiKhoanID = v_tkktID AND a.KhachHangID = P_AFACCTID
                    AND a.NgayChungTu <= TO_DATE('23/10/2012','DD/MM/YYYY');
-- lay tong phat sinh co trong ky
                    SELECT nvl(SUM(a.PsNo),0) TONG_NO INTO V_TONG_CO FROM ct00 a WHERE a.NgayChungTu > TO_DATE(v_PeriodD,'DD/MM/YYYY')
                    AND a.TaiKhoanDuID = v_tkktID AND a.KhachHangID = P_AFACCTID
                    AND a.NgayChungTu <= TO_DATE(v_to_date,'DD/MM/YYYY');
-- tinh ra so du dau ky cua tai khoan chi tiet
                    v_cuoi_ky := v_dauky + v_TONG_NO - V_TONG_CO;
                    INSERT INTO NAV_TEMP (t_date, afacctid, ps_no, ps_co,TKKTID,MA)
                    VALUES (TO_DATE(v_to_date,'DD/MM/YYYY'),P_AFACCTID,v_cuoi_ky,0,v_tkktID,V_MA);
                    COMMIT;

                END;
                END LOOP;
-- lai phai lay ra tong chi phi
            v_dauky := 0;
            v_tkktID := 0;
            v_TONG_NO := 0;
            V_TONG_CO      := 0;
            v_cuoi_ky := 0;
            FOR row_chiphi_amount IN v_chiphi_amount(P_AFACCTID) LOOP
                BEGIN
                    v_dauky := row_chiphi_amount.DAU_KY;
                    v_tkktID := row_chiphi_amount.tkkt_id;
                    v_PeriodD := TO_CHAR(row_chiphi_amount.period_d,'DD/MM/YYYY');
                    V_MA      := row_chiphi_amount.MA;
-- lay tong phat sinh no trong ky
                    SELECT nvl(SUM(a.PsNo),0) TONG_NO INTO v_TONG_NO FROM ct00 a WHERE a.NgayChungTu > TO_DATE(v_PeriodD,'DD/MM/YYYY')
                    AND a.TaiKhoanID = v_tkktID AND a.KhachHangID = P_AFACCTID
                    AND a.NgayChungTu <= TO_DATE(v_to_date,'DD/MM/YYYY');
-- lay tong phat sinh co trong ky
                    SELECT nvl(SUM(a.PsNo),0) TONG_NO INTO V_TONG_CO FROM ct00 a WHERE a.NgayChungTu > TO_DATE(v_PeriodD,'DD/MM/YYYY')
                    AND a.TaiKhoanDuID = v_tkktID AND a.KhachHangID = P_AFACCTID
                    AND a.NgayChungTu <= TO_DATE(v_to_date,'DD/MM/YYYY');

                    v_cuoi_ky := v_dauky + V_TONG_CO - V_TONG_nO;

                    INSERT INTO NAV_TEMP (t_date, afacctid, ps_no, ps_co,TKKTID,MA)
                    VALUES (TO_DATE(v_to_date,'DD/MM/YYYY'),P_AFACCTID,0,v_cuoi_ky,v_tkktID,V_MA);
                    COMMIT;
                END;
            END LOOP;
-- gio ta lai lay tong no tru di tong co de tra ra con so cuoi cung
            SELECT nvl(nvl(SUM(ps_no),0) - nvl(SUM (ps_co),0),0) INTO v_TONGtien FROM NAV_TEMP WHERE afacctid = P_AFACCTID;
    RETURN v_tongtien;

EXCEPTION
   WHEN OTHERS
   THEN
      RETURN 0;
END;
/
