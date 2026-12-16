CREATE OR REPLACE PROCEDURE                             sv0004 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   F_DATE         IN       VARCHAR2,
   T_DATE         IN       VARCHAR2,
   V_AFACCTNO     IN       VARCHAR2,
   V_TKKTMA       IN       VARCHAR2
)
IS

   V_STROPTION            VARCHAR2 (50);     -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID              VARCHAR2 (40);
   V_AFACCTID             NUMBER;
   V_ROWNUM               NUMBER := 0;
   V_HISTDATE             DATE;

   V_FBALANCE_NO NUMBER := 0; --SO DU NO DAU KY
   V_FBALANCE_CO NUMBER := 0; --SO DU CO DAU KY

BEGIN

   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE DELETED = 0 AND AFACCTNO = V_AFACCTNO;

   /*
   I. tinh s? d? n?/co d?u k?: t?ng phat sinh n? d?n ngay fromdate ( SVTRAN )
   II. tinh s? d? n?/co cu?i k?: s? d? n?/co d?u k? + phat sinh n?/co trong k? (tinh tren bao cao flexcel c?ng d??c :] )
   III. tinh s? d?:
        1. tinh ch?t tai kho?n la n?: s? d?  = s? d? n? - s? d? co
        2. tinh ch?t tai kho?n la co/l??ng tinh: s? d? = s? d? co - s? d? n?
   */

   SELECT NVL(SUM(S.PSNO), 0) AS PSNO, NVL(SUM(S.PSCO), 0) AS PSCO
   INTO V_FBALANCE_NO, V_FBALANCE_CO
   FROM SVTRAN S
   WHERE S.NGAYLAPCT < TO_DATE(F_DATE,'DD/MM/YYYY');


    OPEN PV_REFCURSOR
       FOR
           SELECT
                S.NGAYLAPCT, S.SOCT, T.TEN, S.DESCRIPTION,
                S.REFACCOUNTNUMBER, NVL(S.PSNO, 0) AS PSNO, NVL(S.PSCO, 0) AS PSCO,
                A.AFNAME, F_DATE TUNGAY, T_DATE DENNGAY,
                NVL(V_FBALANCE_NO, 0) AS DUNODAUKY, NVL(V_FBALANCE_CO, 0) AS DUCODAUKY,
                T.TAIKHOANCONGNO
            FROM SVTRAN S, AFMAST A, TAIKHOAN T
            WHERE
                S.ACCOUNTNUMBER LIKE V_TKKTMA
                AND S.AFACCTID = A.AFACCTID
                AND S.AFACCTID = V_AFACCTID
                AND S.ACCOUNTNUMBER = T.MA
                AND S.NGAYLAPCT >= TO_DATE(F_DATE,'DD/MM/YYYY')
                AND S.NGAYLAPCT <= TO_DATE(T_DATE,'DD/MM/YYYY')
           ORDER BY S.SOCT DESC, S.NGAYLAPCT DESC, S.REFACCOUNTNUMBER ASC
           ;

EXCEPTION
   WHEN OTHERS
   THEN
   DBMS_OUTPUT.PUT_LINE('ERROR MSG='|| SUBSTR(SQLERRM,1,230));
      RETURN;
END;
/
