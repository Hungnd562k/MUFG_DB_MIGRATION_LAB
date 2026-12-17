CREATE OR REPLACE PROCEDURE               fe0006(
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   P_AFACCTNO       IN        VARCHAR2,
   T_DATE         IN        VARCHAR2
)
IS

-- ---------   ------  -------------------------------------------
   V_STROPTION     VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);                 -- USED WHEN V_NUMOPTION > 0
    V_AFACCTNO     VARCHAR2 (16);
  V_BUSDATE DATE := F_BUSDATE;
    V_STATUS VARCHAR2(200) := UNISTR('\0110\00E3 t\00EDnh t\1EA1i DSB');
    V_LASTDATE DATE ;
    V_IN_MONTH VARCHAR2(20);
    V_SQL VARCHAR2 (10000 CHAR);
    v_count NUMBER;
    v_sum_amount NUMBER;
     v_sum_amount_2 NUMBER;
     v_t_date DATE;

BEGIN

   V_STROPTION := OPT;
   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

    IF (P_AFACCTNO <> 'A') AND (P_AFACCTNO <> 'ALL')
   THEN
      V_AFACCTNO := P_AFACCTNO;
   ELSE
      V_AFACCTNO := '%%';
   END IF;


   V_IN_MONTH :=   TO_CHAR( TO_DATE(T_DATE, 'DD/MM/YYYY'), 'MM/YYYY');
   V_LASTDATE := TO_DATE(  '01/'|| V_IN_MONTH, 'DD/MM/YYYY');
   V_LASTDATE := LAST_DAY(V_LASTDATE);
   IF V_LASTDATE > V_BUSDATE THEN
      V_LASTDATE := V_BUSDATE;
   END IF;

   /*select T_DATE into v_t_date from dual;*/

    v_t_date := TO_DATE(T_DATE, 'DD/MM/YYYY');
    SELECT SUM(amount)  INTO  v_sum_amount FROM (
    Select   A.AMOUNT,
                  case when nvl(A.NUM01,0) > 0 then a.amount else 0 end  AS AMOUNT_EXCHANGE,
                  case wheN nvl(A.NUM01,0) > 0  AND A.payfeetype = 'USD'  then a.NUM01
                     WHEN  A.payfeetype = 'DE' AND  nvl(A.NUM01,0) = 0 THEN  a.amount
                     ELSE 0 end  AS VND_AMOUNT_ORIGIN,
                   case wheN nvl(A.NUM01,0) > 0  AND A.payfeetype = 'DE'  then a.NUM02
                     WHEN A.payfeetype = 'USD' AND  nvl(A.NUM01,0) = 0 THEN  a.amount
                     ELSE 0 end  AS USD_AMOUNT_ORIGIN
                FROM FEETRAN_PAYMENT A
                INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
                INNER JOIN CFMAST ON AF.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0
                left join banktransfer_detail BD on a.tranid = BD.reftranid
                left join banktransfer B on BD.transfer_id = B.ID
                WHERE A.DELETED = 0 and A.status = 'L' AND SUBSTR(AF.afacctno,1,16)
                 like V_AFACCTNO);

   OPEN PV_REFCURSOR FOR

   select
     AA.PERIOD, AA.TXDATE,AA.PAYMENTDEADLINE, AA.afacctno, AA. AF_PERIOD,v_sum_amount as v_sum_amount,
     v_t_date as v_t_date,
    AA.CIFNO, AA.afname,AA.AFACCTNO_LV1,AA.AFACCTNO_LV2,AA.CHARGECODE,AA.CURRENCY,AA.AMOUNT_EXCHANGE,AA.AMOUNT,
    AA.VND_AMOUNT_ORIGIN,AA.USD_AMOUNT_ORIGIN,(CASE WHEN  afacctno = '%%' Then 'ALL' ELSE AA.AFNAME END) ALLNAME from
    (SELECT TO_CHAR(A.TXDATE, 'MM/yyyy') PERIOD, A.TXDATE ,B.TXDATE PAYMENTDEADLINE, A.afacctno,
                      TO_CHAR(A.TXDATE, 'MM/yyyy') ||  A.afacctno  AF_PERIOD,
        AF.CIFNO,AF.afname,
        CASE
            WHEN AF.AFLEVEL = '1' THEN  A.AFACCTNO
            WHEN AF.aflevel = '2' THEN SUBSTR(A.afacctno,1,10) END AS AFACCTNO_LV1,
        CASE WHEN AF.AFLEVEL = '2' THEN  A.AFACCTNO END AS AFACCTNO_LV2,
        A.CHARGECODE,
        A.CURRENCY,
        A.AMOUNT,
                  case when nvl(A.NUM01,0) > 0 then a.amount else 0 end  AS AMOUNT_EXCHANGE,
                  case wheN nvl(A.NUM01,0) > 0  AND A.payfeetype = 'USD'  then a.NUM01
                     WHEN  A.payfeetype = 'DE' AND  nvl(A.NUM01,0) = 0 THEN  a.amount
                     ELSE 0 end  AS VND_AMOUNT_ORIGIN,
                   case wheN nvl(A.NUM01,0) > 0  AND A.payfeetype = 'DE'  then a.NUM02
                     WHEN A.payfeetype = 'USD' AND  nvl(A.NUM01,0) = 0 THEN  a.amount
                     ELSE 0 end  AS USD_AMOUNT_ORIGIN
                FROM FEETRAN_PAYMENT A
                INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO AND AF.DELETED = 0
                INNER JOIN CFMAST ON AF.CIFNO = CFMAST.CIFNO AND CFMAST.DELETED = 0
                left join banktransfer_detail BD on a.tranid = BD.reftranid
                left join banktransfer B on BD.transfer_id = B.ID
                WHERE A.DELETED = 0 and A.status = 'L'
                AND B.TXDATE <= TO_DATE(T_DATE,'DD/MM/YYYY')
                AND  SUBSTR(AF.afacctno,1,16) like V_AFACCTNO ORDER BY CIFNO ASC) AA ORDER BY AFACCTNO DESC;


    EXCEPTION
     WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;
END;
/
