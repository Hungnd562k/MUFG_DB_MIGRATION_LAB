CREATE OR REPLACE PROCEDURE               fe0008_1(
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   P_AFACCTNO       IN        VARCHAR2,
   T_FROMDATE         IN        VARCHAR2,
   T_LASTDATE         IN        VARCHAR2
)
IS

-- ---------   ------  -------------------------------------------
   V_STROPTION     VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID       VARCHAR2 (40);                 -- USED WHEN V_NUMOPTION > 0
    V_AFACCTNO     VARCHAR2 (16);
  V_BUSDATE DATE := F_BUSDATE;
    V_STATUS VARCHAR2(200) := UNISTR('\0110\00E3 t\00EDnh t\1EA1i DSB');
    V_FROMDATE DATE;
    V_LASTDATE DATE ;
    V_IN_MONTH VARCHAR2(20);
    V_SQL VARCHAR2 (10000 CHAR);
    v_count NUMBER;
    v_sum_amount NUMBER;
    v_allname varchar2(50);


BEGIN
    pkg_log.logmsg('P_AFACCTNO: ' || P_AFACCTNO || 'T_FROMDATE: ' || T_FROMDATE || 'T_LASTDATE: ' || T_LASTDATE);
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


   IF (P_AFACCTNO <> 'A') AND (P_AFACCTNO <> 'ALL')
   THEN
         select af.afname into v_allname
        from afmast af where af.afacctno = P_AFACCTNO;
   ELSE
      v_allname := 'ALL';
   END IF;

   OPEN PV_REFCURSOR FOR
    SELECT C.P_TRADINGDATE,
      SUM(C.sum_tranfer_quantity) as sum_tranfer_quantity,
      SUM(C.sum_des_fee_amount) as sum_des_fee_amount,
      SUM(C.sum_tranfer_fee_amount) as sum_tranfer_fee_amount,
      SUM(C.sum_des_quantity) as sum_des_quantity,
      SUM(C.TOTALFEE) as sum_TOTALFEE,
      (SUM(C.sum_tranfer_quantity) + SUM(C.sum_des_fee_amount) + SUM(C.sum_tranfer_fee_amount) + SUM(C.sum_des_quantity) + SUM(C.TOTALFEE) ) as SUM from
    (
    select B.P_TRADINGDATE, sum(B.tranfer_quantity) as sum_tranfer_quantity, sum(B.des_fee_amount) as sum_des_fee_amount, sum(B.tranfer_fee_amount) as sum_tranfer_fee_amount,
     sum(B.des_quantity) as sum_des_quantity,sum(B.DES_FEE_AMOUNT + B.TRANFER_FEE_AMOUNT ) as TOTALFEE ,B.afacctno
     from  (
        SELECT to_char( a.tradingdate , 'MM/yyyy') as P_TRADINGDATE, a.autoid, a.afacctid,  NVL(a.des_quantity, 0) des_quantity,
        NVL(a.tranfer_quantity, 0) tranfer_quantity, NVL(a.des_fee_amount, 0) des_fee_amount, NVL(a.tranfer_fee_amount, 0) tranfer_fee_amount,
            a.status, a.deleted, a.tlid, a.brid, a.created_by,
            a.created_date, a.modified_by, a.modified_date, a.tradingdate,
            a.txdate, a.busdate, a.approved_date, a.sectype,a.afacctno
       FROM fee_desposit_tranfer a
       UNION ALL
        SELECT to_char( a.tradingdate , 'MM/yyyy') as P_TRADINGDATE, a.autoid, a.afacctid, NVL(a.des_quantity, 0) des_quantity,
        NVL(a.tranfer_quantity, 0) tranfer_quantity, NVL(a.des_fee_amount, 0) des_fee_amount, NVL(a.tranfer_fee_amount, 0) tranfer_fee_amount,
            a.status, a.deleted, a.tlid, a.brid, a.created_by,
            a.created_date, a.modified_by, a.modified_date, a.tradingdate,
            a.txdate, a.busdate, a.approved_date, a.sectype,a.afacctno
       FROM FEE_DESPOSIT_TRANFER_HIST a
     ) B,AFMAST A,allcode al, allcode al2,allcode al3,cfmast cf, countries ctr WHERE
     B.DELETED=0 AND A.DELETED=0 AND A.AFACCTID=B.AFACCTID AND AL.CDTYPE='FEETRAN' AND B.STATUS=AL.CDVAL
     AND al2.CDTYPE = 'ICCFTIERS' AND al2.cdname = 'STOCK_TYPE' AND B.SECTYPE = al2.cdval
     and al3.CDTYPE='CFMAST' and al3.cdname ='CIFTYPE' and A.cifno = cf.cifno and al3.cdval = cf.ciftype
        and A.cifno = cf.cifno and cf.country = ctr.country
     AND  SUBSTR(A.afacctno,1,16) like V_AFACCTNO
     and (B.tradingdate >= TO_DATE(T_FROMDATE,'DD/MM/YYYY') and B.tradingdate <= TO_DATE(T_LASTDATE,'DD/MM/YYYY'))

     GROUP by P_TRADINGDATE,B.afacctno order by P_TRADINGDATE
    )C
    Group by C.P_TRADINGDATE order by C.P_TRADINGDATE;


    EXCEPTION
     WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;
END;
/
