CREATE OR REPLACE PROCEDURE                             sv0005 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   F_DATE         IN       VARCHAR2,
   T_DATE         IN       VARCHAR2,
   V_AFACCTNO     IN       VARCHAR2
)
IS

   V_STROPTION            VARCHAR2 (50);     -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID              VARCHAR2 (40);
   V_AFACCTID             NUMBER;

BEGIN

   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO;

   OPEN PV_REFCURSOR
       FOR

       SELECT AL.*, F_DATE TUNGAY, T_DATE DENNGAY FROM
       (
            --MUA CHUNG KHOAN
            SELECT
                S.ACCOUNTNUMBER, S.NGAYLAPCT, S.SOCT, S.SYMBOL,
                NVL(S.QTTY, 0) AS QTTY, NVL(S.PRICE, 0) AS PRICE,
                NVL(S.PSCO, 0) AS THANHTIEN,
                'MUA - ' || S.DESCRIPTION AS DESCRIPTION,
                A.AFNAME
            FROM SVTRAN S, AFMAST A
            WHERE
                S.ACCOUNTNUMBER IN ('3310601', '3310401', '3310101', '3310201', '3310301', '3310501', '3310701')
                AND S.AFACCTID = A.AFACCTID
                AND S.NGAYLAPCT >= TO_DATE(F_DATE,'DD/MM/YYYY')
                AND S.NGAYLAPCT <= TO_DATE(T_DATE,'DD/MM/YYYY')

            --BAN CHUNG KHOAN
            UNION ALL
            SELECT
                S.ACCOUNTNUMBER, S.NGAYLAPCT, S.SOCT, S.SYMBOL,
                NVL(S.QTTY, 0) AS QTTY, NVL(S.PRICE, 0) AS PRICE,
                NVL(S.PSNO, 0) AS THANHTIEN,
                'BAN - ' || S.DESCRIPTION AS DESCRIPTION,
                A.AFNAME
            FROM SVTRAN S, AFMAST A
            WHERE
                S.ACCOUNTNUMBER LIKE '131%'
                AND S.AFACCTID = A.AFACCTID
                AND S.NGAYLAPCT >= TO_DATE(F_DATE,'DD/MM/YYYY')
                AND S.NGAYLAPCT <= TO_DATE(T_DATE,'DD/MM/YYYY')
       )AL
       ORDER BY AL.SOCT DESC, AL.NGAYLAPCT DESC, AL.ACCOUNTNUMBER ASC
       ;

EXCEPTION
   WHEN OTHERS
   THEN
   DBMS_OUTPUT.PUT_LINE('ERROR MSG='|| SUBSTR(SQLERRM,1,230));
      RETURN;
END;
/
