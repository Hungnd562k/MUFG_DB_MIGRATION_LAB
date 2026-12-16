CREATE OR REPLACE PROCEDURE                             se0053
   (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   P_TXDATE IN VARCHAR2
     )
   IS
    V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_BUSDATE DATE;
BEGIN

   SELECT FUNC_GET_BUSDATE INTO V_BUSDATE FROM DUAL;
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') OR (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

-- so sanh S? DU CAC LO?I GD sau
/*  SL CK Giao d?ch
SL CK t?m ng?ng GD
SL CK phong t?a
SL CK ch? rut
SL CK Ch? TT
SL CK ch? GD T? do
SL CK Ch? GD HCCN
SL CK t?m gi?*/
--CMP_DE065_TEMP
--CMP.LOAITAIKHOAN: TEN TI?U KHO?N
   OPEN PV_REFCURSOR FOR

    SELECT ROWNUM AS STT, AA.* FROM
        (
            SELECT UNIQUE * FROM
                (

                    --1. giao d?ch
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Giao d?ch') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_GD, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_GD, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND CMP.LOAITAIKHOAN = 'Giao d?ch'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Giao d?ch') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_GD, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_GD, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Giao d?ch'

                    --2. t?m ngung GD => H?n ch? CN
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'H?n ch? CN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_TAMNGUNG_GD, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_TAMNGUNG_GD, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND (CMP.LOAITAIKHOAN = 'T?m ngung giao d?ch' OR CMP.LOAITAIKHOAN = 'H?n ch? CN')

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'H?n ch? CN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_TAMNGUNG_GD, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_TAMNGUNG_GD, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'T?m ngung giao d?ch' OR CMP.LOAITAIKHOAN = 'H?n ch? CN'

                    --3. ch? GD t? do
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? GD TDCN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOGDTUDO, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOGDTUDO, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND (CMP.LOAITAIKHOAN = 'Ch? giao d?ch t? do' OR CMP.LOAITAIKHOAN = 'Ch? GD TDCN')

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? GD TDCN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOGDTUDO, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOGDTUDO, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Ch? giao d?ch t? do' OR CMP.LOAITAIKHOAN = 'Ch? GD TDCN'

                    --4. ch? GDHCCN
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? GD HCCN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOGDHCCN, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOGDHCCN, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND CMP.LOAITAIKHOAN = 'Ch? GD HCCN'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? GD HCCN') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOGDHCCN, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOGDHCCN, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Ch? GD HCCN'

                    --5. phong t?a - c?m c? VSD
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'C?m c?') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_PHONGTOA, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_PHONGTOA, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                             AND CMP.LOAITAIKHOAN = 'C?m c?'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'C?m c?') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_PHONGTOA, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_PHONGTOA, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'C?m c?'

                    --6. t?m gi? - phong t?a VSD
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Phong t?a') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_TAMGIU, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_TAMGIU, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND CMP.LOAITAIKHOAN = 'Phong t?a'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Phong t?a') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_TAMGIU, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_TAMGIU, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Phong t?a'

                    --7. ch? rut
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? rut') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHORUT, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHORUT, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND CMP.LOAITAIKHOAN = 'Ch? rut'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? rut') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHORUT, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHORUT, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Ch? rut'

                    --8. ch? thanh toan
                            UNION ALL
                            SELECT
                                A.HISTDATE HISTDATE,
                                A.AFNAME NAME,
                                A.IDCARDNO SO_DKSH,
                                A.IDCARDDATE NGAY_CAP,
                                A.NAME QUOC_TICH,
                                A.SYMBOL SYMBOL,
                                A.AFACCTNO MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? thanh toan') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOTHANHTOAN, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOTHANHTOAN, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            LEFT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                                AND CMP.LOAITAIKHOAN = 'Ch? thanh toan'

                            -- CHI CO O VSD THI BAT BUOC PHAI CO DK ( LOAITK )
                            UNION ALL
                            SELECT
                                NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,
                                NVL(A.AFNAME, CMP.NAME) NAME,
                                NVL(A.IDCARDNO, CMP.SO_DKSH) SO_DKSH,
                                NVL(A.IDCARDDATE, CMP.NGAY_CAP) NGAY_CAP,
                                NVL(A.NAME, CMP.QUOC_TICH) QUOC_TICH,
                                NVL(A.SYMBOL, CMP.MA_CK) SYMBOL,
                                NVL(A.AFACCTNO, CMP.MA_TKGD) MA_TKGD,
                                NVL(CMP.LOAITAIKHOAN, 'Ch? thanh toan') TIEUKHOAN ,
                                NVL(CMP.SO_LUONG, 0) SODU_VSD,
                                NVL(A.SLCK_CHOTHANHTOAN, 0) SODU_TTLK,
                                ( NVL(CMP.SO_LUONG, 0) - NVL(A.SLCK_CHOTHANHTOAN, 0) ) CHENHLECH,
                                NVL(CMP.GHI_CHU, ' ') GHI_CHU
                            FROM V_DATA_SE0053 A
                            RIGHT JOIN CMP_DE065_TEMP CMP ON A.AFACCTNO = CMP.MA_TKGD AND A.SYMBOL = CMP.MA_CK
                            WHERE CMP.LOAITAIKHOAN = 'Ch? thanh toan'

                )AL
            WHERE AL.CHENHLECH <> 0 AND AL.HISTDATE = TO_DATE(P_TXDATE, 'DD/MM/YYYY')
            ORDER BY AL.SYMBOL ASC, AL.MA_TKGD ASC
        ) AA


;


EXCEPTION
   WHEN OTHERS
   THEN
      RAISE;
END; -- Procedure
/
