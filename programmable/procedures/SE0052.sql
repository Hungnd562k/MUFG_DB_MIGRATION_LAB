CREATE OR REPLACE PROCEDURE                             se0052
   (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   P_TXDATE IN VARCHAR2
     )
   IS
    V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   --V_BUSDATE DATE;
BEGIN

   --SELECT FUNC_GET_BUSDATE INTO V_BUSDATE FROM DUAL;
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') OR (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;
  -- so sanh cac s? du sau
/*  SL CK Giao d?ch
SL CK t?m ng?ng GD
SL CK phong t?a
SL CK ch? rut
SL CK Ch? TT
SL CK ch? GD T? do
SL CK Ch? GD HCCN
SL CK t?m gi?*/
--CMP_DE013_TEMP SLCK_GD  SLCK_TAMNGUNG_GD  SLCK_PHONGTOA  SLCK_CHORUT SLCK_CHOTHANHTOAN SLCK_CHOGDTUDO  SLCK_CHOGDHCCN  SLCK_TAMGIU  SL_TONG

   OPEN PV_REFCURSOR FOR

       SELECT UNIQUE * FROM
        (
            --1. giao d?ch
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Giao d?ch' TIEUKHOAN , NVL(CMP.SLCK_GD, 0) SODU_VSD, NVL(A.SLCK_GD, 0) SODU_TTLK, ( NVL(CMP.SLCK_GD, 0) - NVL(A.SLCK_GD, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --2. t?m ngung GD
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'T?m ngung giao d?ch' TIEUKHOAN , NVL(CMP.SLCK_TAMNGUNG_GD, 0) SODU_VSD, NVL(A.SLCK_TAMNGUNG_GD, 0) SODU_TTLK, ( NVL(CMP.SLCK_TAMNGUNG_GD, 0) - NVL(A.SLCK_TAMNGUNG_GD, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --3. ch? GD t? do
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Ch? giao d?ch t? do' TIEUKHOAN , NVL(CMP.SLCK_CHOGDTUDO, 0) SODU_VSD, NVL(A.SLCK_CHOGDTUDO, 0) SODU_TTLK, ( NVL(CMP.SLCK_CHOGDTUDO, 0) - NVL(A.SLCK_CHOGDTUDO, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --4. ch? GDHCCN
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Ch? GD HCCN' TIEUKHOAN , NVL(CMP.SLCK_CHOGDHCCN, 0) SODU_VSD, NVL(A.SLCK_CHOGDHCCN, 0) SODU_TTLK, ( NVL(CMP.SLCK_CHOGDHCCN, 0) - NVL(A.SLCK_CHOGDHCCN, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --5. phong t?a
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Phong t?a' TIEUKHOAN , NVL(CMP.SLCK_PHONGTOA, 0) SODU_VSD, NVL(A.SLCK_PHONGTOA, 0) SODU_TTLK, ( NVL(CMP.SLCK_PHONGTOA, 0) - NVL(A.SLCK_PHONGTOA, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --6. t?m gi?
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'T?m gi?' TIEUKHOAN , NVL(CMP.SLCK_TAMGIU, 0) SODU_VSD, NVL(A.SLCK_TAMGIU, 0) SODU_TTLK, ( NVL(CMP.SLCK_TAMGIU, 0) - NVL(A.SLCK_TAMGIU, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --7. ch? rut
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Ch? rut' TIEUKHOAN , NVL(CMP.SLCK_CHORUT, 0) SODU_VSD, NVL(A.SLCK_CHORUT, 0) SODU_TTLK, ( NVL(CMP.SLCK_CHORUT, 0) - NVL(A.SLCK_CHORUT, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL

            --8. ch? thanh toan
                    UNION ALL
                    SELECT
                        NVL(A.HISTDATE, CMP.TXDATE) HISTDATE,NVL(CMP.SYMBOL, A.SYMBOL) SYMBOL,NVL(CMP.LOAITAIKHOAN, A.LOAITK) LOAITK,
                        'Ch? thanh toan' TIEUKHOAN , NVL(CMP.SLCK_CHOTHANHTOAN, 0) SODU_VSD, NVL(A.SLCK_CHOTHANHTOAN, 0) SODU_TTLK, ( NVL(CMP.SLCK_CHOTHANHTOAN, 0) - NVL(A.SLCK_CHOTHANHTOAN, 0) ) CHENHLECH
                    FROM V_DATA_SE0052 A
                    FULL JOIN CMP_DE013_TEMP CMP
                        ON (A.LOAITK = CMP.LOAITAIKHOAN OR ( A.LOAITK = 'TD' AND CMP.LOAITAIKHOAN = 'T? doanh'))
                        AND A.SYMBOL = CMP.SYMBOL
        )AL
    WHERE AL.CHENHLECH <> 0 AND AL.HISTDATE = TO_DATE(P_TXDATE, 'DD/MM/YYYY')
    ORDER BY AL.SYMBOL ASC, AL.LOAITK ASC, AL.TIEUKHOAN ASC

;


EXCEPTION
   WHEN OTHERS
   THEN
      RAISE;
END; -- Procedure
/
