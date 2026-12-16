CREATE OR REPLACE PROCEDURE fe0007(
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
    -- Biến Giá dv lưu ký
        -- Môi trg trong nc
        v_STCK_MTTN_CQCCQCW NUMBER;
        v_STCK_MTTN_TPDN NUMBER;
        v_STCK_MTTN_CCN NUMBER;
        -- Môi trg nước ngoài
        v_STCK_MTNN_CQCCQCW NUMBER;
        v_STCK_MTNN_TPDN NUMBER;
        v_STCK_MTNN_CCN NUMBER;
        -- Tự Doanh
        v_STCK_TD_CQCCQCW NUMBER;
        v_STCK_TD_TPDN NUMBER;
        v_STCK_TD_CCN NUMBER;
        -- Giá Dịch Vụ
        v_GDV_CQCCQCW NUMBER;
        v_GDV_TPDN NUMBER;
        v_GDV_CCN NUMBER;
    -- Biến Giá dv chuyển khoản
        v_SL_CKTTBT NUMBER;
        v_SL_CKCK NUMBER;
        v_GDVCK_CKTTBT NUMBER;
        v_GDVCK_CKCK NUMBER;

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

   -- select lấy ra v_GDVCK_CKTTBT
    select NVL(sum(NVL(RS_VALUE,0)),0) into v_GDVCK_CKTTBT from (
        select T.*,(
                case when MINVAL <= sum_amount  and sum_amount  <= MAXVAL then sum_amount
                     when sum_amount  < MINVAL then MINVAL
                     when sum_amount  > MAXVAL then MAXVAL
                     end
                )as RS_VALUE from (
             select fe.histdate,fe.afacctno,fe.secid,fe.tx_decs,sum(fe.QUANTITY * T.LRATE) as sum_amount,T.minval,T.maxval
              from fee_tranfer_sentsecurites fe
             , (
                (SELECT a.afacctno,r.lrate,r.minval,r.maxval
                 FROM ICCFRULES R,ICCFMAP M,ICCFTYPE T,AFMAST A
                 WHERE R.DELETED = 0 AND M.DELETED = 0 AND T.DELETED = 0 AND A.DELETED = 0 AND
                 UPPER(R.ICRULECD) = UPPER(M.ICRULECD) AND UPPER(M.ICCFID) = UPPER(T.ICCFID) AND UPPER(T.ICCFID) = UPPER(A.ICCFID)
                 AND T.STATUS = 'A'
                 and r.iccftype = '002'
            and a.afacctno like V_AFACCTNO) T
             )
            where fe.tx_decs = 'CHUYEN CHUNG KHOAN BAN'
            and fe.histdate >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and  fe.histdate <= TO_DATE (T_LASTDATE,'DD/MM/YYYY')
            and fe.afacctno like V_AFACCTNO
            and fe.afacctno = T.afacctno
            group by  fe.histdate,fe.afacctno,fe.secid,fe.tx_decs,T.afacctno,T.minval,T.maxval
        )T
    );

    -- select lấy ra v_GDVCK_CKCK
    select NVL(sum(NVL(RS_VALUE,0)),0) into v_GDVCK_CKCK from (
        select T.*,(
                case when MINVAL <= sum_amount  and sum_amount  <= MAXVAL then sum_amount
                     when sum_amount  < MINVAL then MINVAL
                     when sum_amount  > MAXVAL then MAXVAL
                     end
                )as RS_VALUE from (
             select fe.histdate,fe.afacctno,fe.secid,fe.tx_decs,sum(fe.QUANTITY * T.LRATE) as sum_amount,T.minval,T.maxval
              from fee_tranfer_sentsecurites fe
             , (
                (SELECT a.afacctno,r.lrate,r.minval,r.maxval
                 FROM ICCFRULES R,ICCFMAP M,ICCFTYPE T,AFMAST A
                 WHERE R.DELETED = 0 AND M.DELETED = 0 AND T.DELETED = 0 AND A.DELETED = 0 AND
                 UPPER(R.ICRULECD) = UPPER(M.ICRULECD) AND UPPER(M.ICCFID) = UPPER(T.ICCFID) AND UPPER(T.ICCFID) = UPPER(A.ICCFID)
                 AND T.STATUS = 'A'
                 and r.iccftype = '002'
            and a.afacctno like V_AFACCTNO) T
             )
            where fe.tx_decs = 'CHUYEN CHUNG KHOAN RA NGOAI'
            and fe.histdate >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and  fe.histdate <= TO_DATE (T_LASTDATE,'DD/MM/YYYY')
            and fe.afacctno like V_AFACCTNO
            and fe.afacctno = T.afacctno
            group by  fe.histdate,fe.afacctno,fe.secid,fe.tx_decs,T.afacctno,T.minval,T.maxval
        )T
    );


   -- lay du lieu do vao bien
   -- Môi trg trong nc
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTTN_CQCCQCW from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'S' and af.dorf = 'D'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTTN_TPDN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'B' and af.dorf = 'D'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTTN_CCN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'D' and af.dorf = 'D'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  -- Môi trg nc ngoài
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTNN_CQCCQCW from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'S' and af.dorf = 'F'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTNN_TPDN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'B' and af.dorf = 'F'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_MTNN_CCN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'D' and af.dorf = 'F'   and af.afacctno not like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  -- Tự doanh
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_TD_CQCCQCW from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'S'    and af.afacctno  like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_TD_TPDN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'B'    and af.afacctno  like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_QUANTITY,0)),0) INTO v_STCK_TD_CCN from ( select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_quantity,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a) a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'D'    and af.afacctno  like PKG_COMMON.C_AF_FIX_TD || '%' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  -- Giá Dịch Vụ
  select distinct NVL(sum(NVL(a.DES_FEE_AMOUNT,0)),0) INTO v_GDV_CQCCQCW from ( select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a)  a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'S' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_FEE_AMOUNT,0)),0) INTO v_GDV_TPDN from ( select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a)  a  inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'B' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.DES_FEE_AMOUNT,0)),0) INTO v_GDV_CCN from ( select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer a UNION ALL select a.afacctno, a.des_fee_amount,a.sectype,a.afacctid,a.TRADINGDATE from fee_desposit_tranfer_hist a)  a  inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'D' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  /*select NVL(sum(NVL(DES_FEE_AMOUNT,0)),0) INTO v_GDV_CCN from fee_desposit_tranfer a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.SECTYPE = 'D' and a.TRADINGDATE >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and a.TRADINGDATE <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');*/
  -- CK thanh toán bù trừ
  select distinct NVL(sum(NVL(a.QUANTITY,0)),0) INTO v_SL_CKTTBT from fee_tranfer_sentsecurites a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.tx_decs = 'CHUYEN CHUNG KHOAN BAN' and a.histdate >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and  a.histdate <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');
  select distinct NVL(sum(NVL(a.QUANTITY,0)),0) INTO v_SL_CKCK from fee_tranfer_sentsecurites a inner join afmast AF on a.afacctid = AF.afacctid where SUBSTR(af.afacctno,1,10) like V_AFACCTNO and a.tx_decs = 'CHUYEN CHUNG KHOAN RA NGOAI' and a.histdate >= TO_DATE (T_FROMDATE,'DD/MM/YYYY') and  a.histdate <= TO_DATE (T_LASTDATE,'DD/MM/YYYY');



  IF (P_AFACCTNO <> 'A') AND (P_AFACCTNO <> 'ALL')
   THEN
        select af.afname into v_allname
        from afmast af where af.afacctno = P_AFACCTNO;
   ELSE
      v_allname := 'ALL';
   END IF;

   /*select
     (CASE WHEN afacctno = '%%' Then 'ALL' ELSE AA.afname END) ALLNAME INTO v_allname from
    (SELECT distinct   AF.afacctno, AF.afname
     FROM AFMAST AF WHERE AF.DELETED = 0 AND SUBSTR(AF.afacctno,1,10)
                 like V_AFACCTNO ) AA ORDER BY AFACCTNO DESC;

        PKG_LOG.LOGMSG(' v_allname:' ||  v_allname);*/
OPEN PV_REFCURSOR FOR

 SELECT T_FROMDATE as FROMDATE,T_LASTDATE as LASTDATE, v_STCK_MTTN_CQCCQCW AS STCK_MTTN_CQCCQCW,v_STCK_MTTN_TPDN as STCK_MTTN_TPDN,v_STCK_MTTN_CCN as STCK_MTTN_CCN,
                            v_STCK_MTNN_CQCCQCW AS STCK_MTNN_CQCCQCW,v_STCK_MTNN_TPDN as STCK_MTNN_TPDN,v_STCK_MTNN_CCN as STCK_MTNN_CCN,
                            v_STCK_TD_CQCCQCW AS STCK_TD_CQCCQCW,v_STCK_TD_TPDN as STCK_TD_TPDN,v_STCK_TD_CCN as STCK_TD_CCN,
                            v_GDV_CQCCQCW AS GDV_CQCCQCW,v_GDV_TPDN as GDV_TPDN,v_GDV_CCN as GDV_CCN,
                            v_SL_CKTTBT AS SL_CKTTBT,v_SL_CKCK as SL_CKCK,v_GDVCK_CKTTBT as GDVCK_CKTTBT,v_GDVCK_CKCK as GDVCK_CKCK, v_allname as ALLNAME

FROM dual;

    EXCEPTION
     WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;
END;
/
