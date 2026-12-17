CREATE OR REPLACE PROCEDURE cf0039_3(
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    F_DATE IN VARCHAR2,
    T_DATE IN VARCHAR2,
    AFACCTNO_LV1 IN VARCHAR2,
    AFACCTNO_LV2 IN VARCHAR2,
    kind in varchar2,
    SYMBOL IN varchar2    
)
IS
--
-- To modify this template, edit file PROC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Fix bug nhập AFACCTNO_LV1 là 'ALL' sẽ bị lỗi
--
-- MODIFICATION HISTORY
-- Hungnd      27.08.2025    Báo cáo giao dịch chứng khoán
-- ---------   ------  -------------------------------------------
    v_afacctno VARCHAR(20) DEFAULT '%%';
    v_stroption VARCHAR2(20) DEFAULT '%%';
    V_STRBRID VARCHAR2(10) DEFAULT '%%';
    v_fdate DATE;
    v_tdate DATE;
    v_cfname VARCHAR2(200) DEFAULT '';
    v_idcardno VARCHAR2(50) DEFAULT '';
    v_idcardissuer VARCHAR2(50) DEFAULT '';
    v_idcarddate VARCHAR2(10) DEFAULT '';
    v_address VARCHAR2(200) DEFAULT '';
    v_phone VARCHAR2(20) DEFAULT '';
    v_symbol VARCHAR2(20) DEFAULT '%%';
    v_count NUMBER DEFAULT 0;
   -- Declare program variables as shown above
BEGIN
    IF AFACCTNO_LV1 IS NULL AND AFACCTNO_LV2 IS NULL THEN
        RETURN;
    END IF;

    v_stroption := OPT;
    IF (v_stroption <> 'A') AND (BRID <> 'ALL') THEN
        v_stroption := BRID;
    END IF;

    IF f_date IS NOT NULL THEN
        v_fdate := TO_DATE(F_DATE,'dd/MM/RRRR');
    END IF;

    IF t_date IS NOT NULL THEN
        v_tdate := TO_DATE(T_DATE,'dd/MM/RRRR');
    END IF;

    IF afacctno_lv2 IS NOT NULL THEN
        v_afacctno := '%' || afacctno_lv2 || '%';
    ELSIF afacctno_lv2 IS NULL AND afacctno_lv1 IS NOT NULL THEN
        IF afacctno_lv1 = 'ALL' THEN
            v_afacctno := '%%';
        ELSE
            v_afacctno := '%' || afacctno_lv1 || '%';
        END IF;
    END IF;

    IF symbol IS NOT NULL AND symbol <> 'ALL' THEN
        v_symbol := '%' || SYMBOL || '%';
    END IF;

    -- Check trước xem báo cáo có dữ liệu không, nếu không return null luôn
    SELECT COUNT(1) INTO v_count FROM (
            ----------------------------------------------------------------------
    -- TKC1 (AFLEVEL = 1)
    ----------------------------------------------------------------------
    SELECT
        se.txdate,
        se.tranid,
        se.tltxcd,
        se.txtype AS txtype_check,
        t.incr_or_decr,
        (NVL(se.quantity,0) - NVL(se.restrictedqtty,0)) AS balance_check,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN SUBSTR(af.afacctno,1,10) ELSE af.afacctno END afacctno_lv1,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN af.afacctno ELSE '' END afacctno_lv2,
        CASE WHEN se.tltxcd = '2294' THEN '[' || se.tltxcd || ']' || se.txdesc || ' - ' || AL.VN_CDCONTENT
        ELSE '[' || se.tltxcd || ']' || se.txdesc END txdesc,
        CASE WHEN se.tltxcd IN ('2353','2330') THEN se.symbol ELSE s.symbol END symbol,
        CASE
            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2357' THEN 'GIAO DỊCH'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2357' THEN 'CHỜ HỦY'
            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2358' THEN 'CHỜ HỦY'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2358' THEN 'GIAO DỊCH'

            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2206' THEN 'TDCN'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2206' THEN 'PHONG TỎA'
            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2207' THEN 'PHONG TỎA'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2207' THEN 'TDCN'
            WHEN  se.tltxcd = '2359' THEN 'CHỜ HỦY'
            WHEN  se.tltxcd = '2294' THEN 'TDCN'
            ELSE get_balance_type(se.tltxcd, se.txtype, t.incr_or_decr, NVL(se.quantity,0), NVL(se.restrictedqtty,0))
        END AS txtype,
        CASE
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2357') THEN 0
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2357') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2358') THEN 0
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2358') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))

            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2206') THEN 0
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2206') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2207') THEN 0
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2207') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN  SE.TLTXCD IN ('2294') AND SE.TXTYPE IN ('11','16','18','19') THEN 0
            WHEN  SE.TLTXCD IN ('2294')  THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))

            WHEN SE.TLTXCD IN ('2359') THEN 0
            WHEN t.incr_or_decr = 'INCR' THEN (NVL(se.quantity,0) + NVL(se.restrictedqtty,0))
            WHEN t.incr_or_decr = 'DECR' THEN 0
        END AS sec_incr,
        CASE
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2357') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2357') THEN 0
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2358') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2358') THEN 0

            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2206') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2206') THEN 0
            WHEN SE.REC_TYPE = 'ORG' AND SE.TLTXCD IN ('2207') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN SE.REC_TYPE = 'PAIR' AND SE.TLTXCD IN ('2207') THEN 0
            WHEN  SE.TLTXCD IN ('2294') AND SE.TXTYPE IN ('11','16','18','19') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN  SE.TLTXCD IN ('2294')  THEN 0
            WHEN SE.TLTXCD IN ('2359') THEN (NVL(SE.QUANTITY,0) + NVL(SE.RESTRICTEDQTTY,0))
            WHEN t.incr_or_decr = 'INCR' THEN 0
            WHEN t.incr_or_decr = 'DECR' THEN (NVL(se.quantity,0) + NVL(se.restrictedqtty,0))
        END AS sec_decr,
        af.afacctno
    FROM (
        -- dữ liệu gốc
        SELECT se.*, 'ORG' AS rec_type
        FROM v_setran se
        WHERE se.deleted = 0 AND se.status = 2
        UNION ALL
        -- sinh dòng đối ứng cho từng loại 2357, 2358
        SELECT se.*, 'PAIR' AS rec_type
        FROM v_setran se
        WHERE se.deleted = 0 AND se.status = 2 AND se.tltxcd IN ('2357','2358','2206','2207')
    ) se
        INNER JOIN afmast af ON af.afacctid = se.afacctid
        LEFT JOIN securities s ON (s.secid = se.secid OR s.symbol = se.symbol)
        INNER JOIN tltxcd_rule t ON t.tltxcd = se.tltxcd
        LEFT JOIN ALLCODE AL ON AL.CDVAL = SE.TXTYPE AND CDNAME  = 'TYPE' AND CDTYPE = 'SETRAN'
    WHERE s.deleted = 0 AND af.deleted = 0 AND af.status = 2 AND (af.aflevel = 1 AND (SELECT COUNT(*) FROM afmast a WHERE a.refafacctid = af.afacctid) = 0) OR (af.aflevel = 2 AND NVL(af.refafacctid,0) <> 0) /* (af.aflevel = 1 OR (se.tltxcd IN ('2266','2267','2288', '2289', '2206') AND af.aflevel != 1) )*/
        AND NOT EXISTS (SELECT 1 FROM v_setrandtl sed WHERE sed.deleted = 0 AND sed.tranid = se.tranid)

    ----------------------------------------------------------------------
    UNION ALL
    ----------------------------------------------------------------------

    -- TKC2 (AFLEVEL = 2)
    SELECT
        se.txdate,
        sed.trandtlid AS tranid,
        se.tltxcd,
        se.txtype AS txtype_check,
        t.incr_or_decr,
        (NVL(sed.quantity,0) - NVL(sed.restrictedqtty,0)) AS balance_check,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN SUBSTR(af.afacctno,1,10) ELSE af.afacctno END afacctno_lv1,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN af.afacctno ELSE '' END afacctno_lv2,
      /*  CASE
            WHEN se.rec_type = 'PAIR' THEN 'Lệnh đối ứng cho ' || se.tltxcd
            ELSE '[' || se.tltxcd || ']' || se.txdesc
        END AS txdesc,*/
        se.txdesc,
        CASE WHEN se.tltxcd IN ('2353','2330') THEN sed.symbol ELSE s.symbol END symbol,
        CASE
            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2357' THEN 'GIAO DỊCH'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2357' THEN 'CHỜ HỦY'
            WHEN se.rec_type = 'ORG' AND se.tltxcd = '2358' THEN 'CHỜ HỦY'
            WHEN se.rec_type = 'PAIR' AND se.tltxcd = '2358' THEN 'GIAO DỊCH'
            WHEN  se.tltxcd = '2359' THEN 'CHỜ HỦY'
            ELSE get_balance_type(se.tltxcd, se.txtype, t.incr_or_decr, NVL(sed.quantity,0), NVL(sed.restrictedqtty,0))
        END AS txtype,
        CASE
            WHEN se.rec_type = 'PAIR' AND se.tltxcd IN ('2357','2358') THEN (NVL(sed.quantity,0) + NVL(sed.restrictedqtty,0))
            WHEN se.rec_type = 'ORG'  AND se.tltxcd IN ('2357','2358') THEN 0
            WHEN t.incr_or_decr = 'INCR' THEN (NVL(sed.quantity,0) + NVL(sed.restrictedqtty,0))
            WHEN t.incr_or_decr = 'DECR' THEN 0
        END AS sec_incr,
        CASE
            WHEN se.rec_type = 'ORG'  AND se.tltxcd IN ('2357','2358') THEN (NVL(sed.quantity,0) + NVL(sed.restrictedqtty,0))
            WHEN se.rec_type = 'PAIR' AND se.tltxcd IN ('2357','2358') THEN 0
            WHEN t.incr_or_decr = 'INCR' THEN 0
            WHEN t.incr_or_decr = 'DECR' THEN (NVL(sed.quantity,0) + NVL(sed.restrictedqtty,0))
        END AS sec_decr,
        af.afacctno
    FROM (
        SELECT se.*, 'ORG' AS rec_type FROM v_setran se WHERE se.deleted = 0 AND se.status = 2
        UNION ALL
        SELECT se.*, 'PAIR' AS rec_type FROM v_setran se WHERE se.deleted = 0 AND se.status = 2 AND se.tltxcd IN ('2357','2358')
    ) se
        INNER JOIN v_setrandtl sed ON sed.tranid = se.tranid
        INNER JOIN afmast af ON af.afacctid = sed.afacctid
        LEFT JOIN securities s ON (s.secid = sed.secid OR s.symbol = sed.symbol)
        INNER JOIN tltxcd_rule t ON t.tltxcd = se.tltxcd
    WHERE se.deleted = 0 AND se.status = 2
        AND s.deleted = 0 AND af.deleted = 0 AND af.status = 2 AND af.aflevel = 2
    ) a
    WHERE a.afacctno LIKE v_afacctno
        AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
        AND a.symbol LIKE v_symbol
        --AND a.tltxcd IN ('2298')
    ORDER BY a.txdate, a.tranid ASC;

    IF v_count = 0 THEN
        RETURN;
    END IF;

    IF afacctno_lv1 IS NOT NULL AND afacctno_lv1 <> 'ALL' THEN
        SELECT cf.fullname, cf.idcardno, cf.idcardissuer, TO_CHAR(cf.idcarddate,'dd/MM/RRRR'), cf.address, cf.phone AS busdate
            INTO v_cfname, v_idcardno, v_idcardissuer, v_idcarddate, v_address, v_phone
        FROM afmast af
            LEFT JOIN cfmast cf ON cf.cifno = af.cifno
        WHERE af.deleted = 0 AND af.status = 2 AND cf.deleted = 0
            AND af.afacctno = afacctno_lv1;
    ELSIF afacctno_lv2 IS NOT NULL THEN
        SELECT cf.fullname, cf.idcardno, cf.idcardissuer, cf.idcarddate, cf.address, cf.phone
            INTO v_cfname, v_idcardno, v_idcardissuer, v_idcarddate, v_address, v_phone
        FROM afmast af
            LEFT JOIN cfmast cf ON cf.cifno = af.cifno
        WHERE af.deleted = 0 AND af.status = 2 AND cf.deleted = 0
            AND af.afacctid IN (SELECT af.refafacctid FROM afmast af WHERE af.deleted = 0 AND af.status = 2 AND af.afacctno LIKE v_afacctno);
    END IF;

    IF AFACCTNO_LV1 = 'ALL' THEN
        OPEN PV_REFCURSOR FOR
            SELECT f_date  AS f_date, t_date AS t_date, 'ALL' AS afacctno_lv1, 'ALL' AS afacctno_lv2, '_' AS cfname,
                '_' AS idcardno, '_' AS idcardissuer, '_' AS idcarddate,
                '_' AS address, '_' AS phone,
                f_busdate AS busdate,
                DECODE(kind, 'ALL', 'Tất cả', 'C', 'Chứng khoán', 'T', 'Tiền', '__') kind
            FROM dual;
    ELSE
        OPEN PV_REFCURSOR FOR
            SELECT f_date AS f_date, t_date AS t_date, afacctno_lv1 AS afacctno_lv1, afacctno_lv2 AS afacctno_lv2, v_cfname AS cfname,
                v_idcardno AS idcardno, v_idcardissuer AS idcardissuer, v_idcarddate AS idcarddate,
                v_address AS address, v_phone AS phone,
                f_busdate AS busdate,
                DECODE(kind, 'ALL', 'Tất cả', 'C', 'Chứng khoán', 'T', 'Tiền', '__') kind
            FROM dual;
    END IF;
EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG('cf0039_3 trace:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END;
/
