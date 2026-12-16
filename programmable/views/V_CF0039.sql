CREATE OR REPLACE FORCE VIEW "V_CF0039" AS
SELECT a.txdate,
    a.tranid, a.tltxcd, a.txtype_check, a.incr_or_decr, a.balance_check,
    a.afacctno_lv1, a.afacctno_lv2, a.txdesc, a.symbol, a.txtype, a.sec_incr, a.sec_decr, a.afacctno,
    0 ghico, '0' ghino, 0 sdck, 0 sdkd FROM (
    ------------------------------------------ COPY PASTE NHỚ BỎ ĐIỀU KIỆN ĐI, LẤY FULL NHÉ ------------------------------------------
    SELECT
        se.txdate, se.tranid, se.tltxcd,
        se.txtype AS txtype_check,
        t.incr_or_decr,
        (NVL(se.quantity,0) - NVL(se.restrictedqtty,0)) AS balance_check,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN SUBSTR(af.afacctno,1,10) ELSE af.afacctno END afacctno_lv1,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN af.afacctno ELSE '' END afacctno_lv2,
        '[' || se.tltxcd || ']' || se.txdesc as txdesc,
        CASE WHEN se.tltxcd IN ('2353','2330') THEN se.symbol ELSE s.symbol END symbol,
         get_balance_type(se.tltxcd, se.txtype, t.incr_or_decr, NVL(se.quantity,0), NVL(se.restrictedqtty,0)) AS txtype,
         CASE WHEN t.incr_or_decr = 'INCR' THEN (NVL(se.quantity,0) + NVL(se.restrictedqtty,0))
         WHEN t.incr_or_decr = 'DECR' THEN 0 END AS sec_incr,
         CASE WHEN t.incr_or_decr = 'INCR' THEN 0
         WHEN t.incr_or_decr = 'DECR' THEN (NVL(se.quantity,0) + NVL(se.restrictedqtty,0)) END AS sec_decr,
         af.afacctno
    FROM v_setran se
        INNER JOIN afmast af ON af.afacctid = se.afacctid
        LEFT JOIN securities s ON (s.secid = se.secid OR s.symbol = se.symbol)
        INNER JOIN tltxcd_rule t ON t.tltxcd = se.tltxcd
    WHERE se.deleted = 0 AND se.status = 2
        AND s.deleted = 0 AND af.deleted = 0 AND af.status = 2
    ------------------------------------------ COPY PASTE ------------------------------------------
) a
-- Author: Hungnd
-- Purpose: view báo cáo chứng
-- Version: 4.20251014.1
;
