CREATE OR REPLACE PROCEDURE                             se0163
   (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    P_SYMBOL  IN VARCHAR2,
    P_FROMDATE IN VARCHAR2,
    P_AFACCTNO IN VARCHAR2,
    P_COAFACCTNO IN VARCHAR2,
    P_TRANSFER_TYPE IN NUMBER
     )
   IS
    V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_BUSDATE DATE;
   V_COUNT NUMBER;
   V_SQL VARCHAR2(4000);
   V_WHERE_CLAUSE VARCHAR(2000);
   V_AF_WHERE_CLAUSE  VARCHAR(2000);
   V_STATUS VARCHAR2(100) DEFAULT ' AND A.STATUS IN (1, 11)';
BEGIN

   SELECT FUNC_GET_BUSDATE INTO V_BUSDATE FROM DUAL;
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') OR (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF P_TRANSFER_TYPE = 1 THEN
   -- (1) Chuy?n kho?n giao d?ch CK lo l?; Tltxcd = 2251 (Lo l?)
       V_WHERE_CLAUSE := ' AND TLTXCD IN (''2251'')';
     ELSIF   P_TRANSFER_TYPE = 2 THEN
        --(2) Chuy?n kho?n bi?u, t?ng cho;
        --Tltxcd = 2221 (n?i b?) va 2224 (ra ngoai)
        --TXTYPE = 02 (CK cho, bi?u, t?ng)
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''2221'', ''2224'') AND   INSTR(TXTYPE, ''02'') > 0 ';
    ELSIF   P_TRANSFER_TYPE = 3 THEN
        /*(3) Chuy?n kho?n th?a k?, ly hon
        Tltxcd = 2221 (n?i b?) va 2224 (ra ngoai)
        Txtype = 05 (CK th?a k?, ly hon)*/
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''2221'', ''2224'') AND   INSTR(TXTYPE, ''05'') > 0 ';
     ELSIF   P_TRANSFER_TYPE = 5 THEN
       /* (5) Chuy?n kho?n chia,tach sap nh?p DN
        Tltxcd = 2221 (n?i b?) va 2224 (ra ngoai)
        Txtype = 07 (CK th?a k?, ly hon)*/
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''2221'', ''2224'') AND   INSTR(TXTYPE, ''07'') > 0 ';
     ELSIF   P_TRANSFER_TYPE = 6 THEN
        /*
        (6) Chuy?n kho?n gop v?n b?ng CK vao DN
        Tltxcd = 2221 (n?i b?) va 2224 (ra ngoai)
        Txtype = 04 CK gop v?n b?ng ch?ng khoan */
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''2221'', ''2224'') AND   INSTR(TXTYPE, ''04'') > 0 ';
     ELSIF   P_TRANSFER_TYPE = 8 THEN
        /*Chuy?n kho?n t?t toan tai kho?n
        Tltxcd = 2224 (ra ngoai) va tltxcd = 3382 (Chuy?n nhu?ng quy?n t?t toan TK ra ngoai)
        Txtype = 01 (CK t?t toan)*/
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''3382'', ''2224'') AND   INSTR(TXTYPE, ''01'') > 0 ';
         V_STATUS := ' AND STATUS IN ( 2 ) ';
     ELSIF   P_TRANSFER_TYPE = 9 THEN
        /*(9) Chuy?n kho?n toan b? CK va quy?n
        Tltxcd = 2224 (ra ngoai) va tltxcd = 3382 (Chuy?n nhu?ng quy?n t?t toan TK ra ngoai)
        Txtype = 01 (CK t?t toan)*/
         V_WHERE_CLAUSE := ' AND TLTXCD IN (''3382'', ''2224'') AND   INSTR(TXTYPE, ''01'') > 0 ';
         V_STATUS := ' AND STATUS IN ( 2 ) ';
     ELSIF   P_TRANSFER_TYPE = 12 THEN
        /*(12) Chuy?n kho?n khac
        Tltxcd = 2221 (n?i b?) va 2224 (ra ngoai)
        Txtype = 09 (CK khac)*/
        V_WHERE_CLAUSE := ' AND TLTXCD IN (''2221'', ''2224'') AND   INSTR(TXTYPE, ''09'') > 0 ';

   END IF;
   V_WHERE_CLAUSE := V_WHERE_CLAUSE ||  ' AND BUSDATE = TO_DATE('''|| P_FROMDATE || ''', ''DD/MM/YYYY'') ';
   V_AF_WHERE_CLAUSE :=   ' AND AFACCTNO = '''|| UPPER(P_AFACCTNO) ||'''  AND   CO_AFACCTNO    = '''|| UPPER(P_COAFACCTNO) ||'''' ;

   V_WHERE_CLAUSE := V_WHERE_CLAUSE || V_AF_WHERE_CLAUSE || V_STATUS;

   /*   CON THI?U 4 Chuy?n kho?n do thay d?i lo?i di?u ki?n ch?ng khoan luu ky
     7 (7)    Chuy?n kho?n x? ly CK c?m c?
     (10)    Chuy?n kho?n m?t ph?n CK va quy?n
    (11)    Chuy?n kho?n m?t ph?n CK*/




    V_SQL := '  SELECT MARKET_CODE, AFACCTNO , CO_AFACCTNO,SYMBOL,
        TXTYPE, SUM (QTTY) AS QTTY
         FROM (
         SELECT  A.AFACCTNO, A.CO_AFACCTNO,  MAR.MARKET_CODE,SEC.SYMBOL,
          CASE
          WHEN   INSTR(A.TXTYPE, ''12'') > 0 AND A.QUANTITY > 0 THEN ''CK ch? giao d?ch t? do chuy?n nhu?ng''
          WHEN   INSTR(A.TXTYPE, ''12'') > 0 AND A.RESTRICTEDQTTY  > 0 THEN ''CK ch? giao d?ch HCCN''
          WHEN   INSTR(A.TXTYPE, ''13'') > 0 AND A.QUANTITY  > 0 THEN ''CK t? do chuy?n nhu?ng''
          WHEN   INSTR(A.TXTYPE, ''13'') > 0 AND A.RESTRICTEDQTTY  > 0 THEN ''CK h?n ch? chuy?n nhu?ng''
          END AS TXTYPE,
         (A.QUANTITY + A.RESTRICTEDQTTY) AS QTTY FROM
          (
           SELECT SECID, TLTXCD, AFACCTNO,CO_AFACCTNO, TXTYPE, STATUS, BUSDATE,   QUANTITY, 0  RESTRICTEDQTTY,
           DELETED  FROM   SETRAN  WHERE  QUANTITY > 0
           UNION  ALL
            SELECT SECID, TLTXCD, AFACCTNO,CO_AFACCTNO, TXTYPE, STATUS, BUSDATE,  0 QUANTITY, RESTRICTEDQTTY,
           DELETED  FROM   SETRAN  WHERE  RESTRICTEDQTTY > 0
         ) A
         INNER JOIN SECURITIES SEC ON A.SECID = SEC.SECID  AND SEC.DELETED = 0
         INNER JOIN MARKETS MAR ON SEC.MARKETID = MAR.MARKET_ID AND MAR.DELETED = 0
         WHERE (INSTR(A.TXTYPE, ''12'') > 0 OR INSTR(A.TXTYPE, ''13'') > 0 )
         AND   A.DELETED = 0  '|| V_WHERE_CLAUSE ||'
         )  A
         GROUP BY AFACCTNO, CO_AFACCTNO, TXTYPE, MARKET_CODE,SYMBOL   ';
  PKG_LOG.LOGMSGALL('163:'||V_SQL);
  commit;

   OPEN PV_REFCURSOR FOR V_SQL;
 --PKG_LOG.LOGMSG('XONG ROI 2');

 EXECUTE IMMEDIATE 'select count(0) from ( '|| V_SQL || ')' INTO V_COUNT;

 IF V_COUNT = 0 THEN
    OPEN PV_REFCURSOR FOR
    SELECT
    '0'  MARKET_CODE  ,
    '' SYMBOL,
    ''  AFACCTNO  ,
     '0'  CO_AFACCTNO  ,
      '0' TXTYPE  ,
      '0'  QTTY
    FROM dual;
 END IF;

EXCEPTION
   WHEN OTHERS
   THEN
       RAISE;
END; -- Procedure
/
