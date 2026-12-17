CREATE OR REPLACE FORCE VIEW "VIEW_COMPARE_CI_ACCTNOLEVEL" AS
SELECT AFNAME, AFACCTNO, CRNAME, BRID, GD_LV1, GD_LV2, PTDL_LV1, PTDL_LV2, PT_LV1, PT_LV2, KQ_LV1, KQ_LV2, MCTT_LV1, MCTT_LV2, BCV_LV1, BCV_LV2, UTTB_LV1,
UTTB_LV2, GD_SL, PTDL_SL, PT_SL, KQ_SL, MCTT_SL, BCV_SL, UTTB_SL
FROM (
SELECT D.AFNAME,D.AFACCTNO,D.CRNAME,D.BRID,SUM(D.GD_LV1)GD_LV1,SUM(D.GD_LV2)GD_LV2,SUM(D.PTDL_LV1)PTDL_LV1,SUM(D.PTDL_LV2)PTDL_LV2,
SUM(D.PT_LV1)PT_LV1,SUM(D.PT_LV2)PT_LV2,SUM(D.KQ_LV1)KQ_LV1,SUM(D.KQ_LV2)KQ_LV2,SUM(D.MCTT_LV1)MCTT_LV1,SUM(D.MCTT_LV2)MCTT_LV2,
SUM(D.BCV_LV1)BCV_LV1,SUM(D.BCV_LV2)BCV_LV2,SUM(D.UTTB_LV1) UTTB_LV1,SUM(D.UTTB_LV2) UTTB_LV2,
ABS((SUM(D.GD_LV1) - SUM(D.GD_LV2))) GD_SL,ABS((SUM(D.PTDL_LV1) - SUM(D.PTDL_LV2))) PTDL_SL,ABS((SUM(D.PT_LV1)- SUM(D.PT_LV2)))PT_SL,ABS((SUM(D.KQ_LV1) - SUM(D.KQ_LV2)))KQ_SL,
ABS((SUM(D.MCTT_LV1)-SUM(D.MCTT_LV2))) MCTT_SL,ABS((SUM(D.BCV_LV1)- SUM(D.BCV_LV2)))BCV_SL,ABS((SUM(D.UTTB_LV1)-SUM(D.UTTB_LV2)))UTTB_SL
FROM (
SELECT A.CIFNO, A.AFNAME,A.AFACCTNO,CR.NAME CRNAME,CF.BRID BRID,NVL(C.TRADEAMT,0) GD_LV1,NVL(C.ODRBLOCKAMT,0) PTDL_LV1,NVL(C.BLOCKAMT,0) PT_LV1,NVL(C.SECUREDAMT,0) KQ_LV1,NVL(C.NETTINGAMT,0) MCTT_LV1,
NVL(C.RECEIVEAMT,0) BCV_LV1,NVL(C.AAMT,0) UTTB_LV1,0 GD_LV2,0 PTDL_LV2,0 PT_LV2,0 KQ_LV2,0 MCTT_LV2,0 BCV_LV2,0 UTTB_LV2
 FROM AFMAST A, CIMAST C, CFMAST CF, CURRENCIES CR
 WHERE A.AFACCTID = C.AFACCTID
 AND A.CIFNO = CF.CIFNO
 AND A.AFACCTID IN (SELECT REFAFACCTID  FROM AFMAST WHERE AFLEVEL = 2 AND REFAFACCTID IS NOT NULL)
 AND A.AFLEVEL = 1
 AND C.DELETED = 0
 AND A.DELETED = 0
 AND A.CASHACCOUNT IS NULL
 AND C.CCYCD(+) = CR.CCYCD
UNION ALL
SELECT cifno, afname, afacctno, crname, brid, NVL (SUM (gd_lv1), 0) gd_lv1, NVL (SUM (ptdl_lv1), 0) ptdl_lv1, NVL (SUM (pt_lv1), 0) pt_lv1,
       NVL (SUM (kq_lv1), 0) kq_lv1, NVL (SUM (mctt_lv1), 0) mctt_lv1, NVL (SUM (bcv_lv1), 0) bcv_lv1, NVL (SUM (uttb_lv1), 0) uttb_lv1,
       NVL (SUM (gd_lv2), 0) gd_lv2, NVL (SUM (ptdl_lv2), 0) ptdl_lv2, NVL (SUM (pt_lv2), 0) pt_lv2, NVL (SUM (kq_lv2), 0) kq_lv2,
       NVL (SUM (mctt_lv2), 0) mctt_lv2, NVL (SUM (bcv_clv2), 0) bcv_clv2, NVL (SUM (uttb_lv2), 0) uttb_lv2
FROM (SELECT DISTINCT a1.cifno, a1.afname, A2.AFNAME AS AFNAME2,  a1.afacctno ,  cr.name crname, cf.brid brid, 0 gd_lv1, 0 ptdl_lv1, 0 pt_lv1, 0 kq_lv1, 0 mctt_lv1,
             0 bcv_lv1, 0 uttb_lv1, NVL (c2.tradeamt, 0) gd_lv2, NVL (c2.odrblockamt, 0) ptdl_lv2, NVL (c2.blockamt, 0) pt_lv2,
             NVL (c2.securedamt, 0) kq_lv2, NVL (c2.nettingamt, 0) mctt_lv2, NVL (c2.receiveamt, 0) bcv_clv2, NVL (c2.aamt, 0) uttb_lv2
      FROM   afmast a1, afmast a2, cfmast cf, cimast c2, cimast c1, currencies cr
      WHERE  a1.cifno = a2.cifno
        AND  a1.cifno = cf.cifno
        AND  SUBSTR (a2.afacctno, 1, 10) = a1.afacctno
        AND  a2.afacctid = c2.afacctid
        AND  a1.afacctid = c1.afacctid
        AND  a1.aflevel = 1
        AND  a2.aflevel = 2
        AND  a1.cashaccount IS NULL
        AND  a1.deleted = 0
        AND  a2.deleted = 0
        AND  c1.deleted = 0
        AND  c2.deleted = 0
          AND a2.status = 2
        AND  c2.ccycd(+) = cr.ccycd)
GROUP BY  cifno, afacctno, afname, crname, brid) D
GROUP BY D.AFACCTNO, D.AFNAME, D.CRNAME, D.BRID
) E
WHERE E.GD_LV1 <> 0
 OR E.PTDL_LV1 <> 0
 OR E.PT_LV1 <> 0
 OR E.KQ_LV1 <> 0
 OR E.MCTT_LV1 <> 0
 OR E.BCV_LV1 <> 0
 OR E.UTTB_LV1 <> 0
 ORDER BY E.AFACCTNO
;
