CREATE OR REPLACE PROCEDURE                   cf0040(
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
    -- Author: Hungnd
    -- Purpose: báo cáo tổng hợp chứng tiền
    -- Version: 4.20251014.1
-- ---------   ------  -------------------------------------------
    v_count NUMBER DEFAULT 0;
    v_afacctno VARCHAR(20) DEFAULT '%%';
    v_stroption VARCHAR2(20) DEFAULT '%%';
    V_STRBRID VARCHAR2(10) DEFAULT '%%';
    v_fdate DATE;
    v_tdate DATE;
    v_symbol VARCHAR2(20) DEFAULT '%%';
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

    IF symbol IS NOT NULL AND symbol <> 'ALL' THEN
        v_symbol := '%' || SYMBOL || '%';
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

    pkg_log.logmsg('CF0040_1: ' || ', v_afacctno: ' || v_afacctno
        || ', v_fdate: ' || v_fdate
        || ', v_tdate: ' || v_tdate
        || ', v_symbol: ' || v_symbol
    );

    SELECT COUNT(1) INTO v_count FROM (
        -- Chứng
        /*SELECT * FROM v_cf0039 a
        UNION ALL*/
        -- Tiền
        SELECT * FROM v_cf0041 b
    ) a
    WHERE a.afacctno LIKE v_afacctno
        AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
        AND a.symbol LIKE v_symbol
    ORDER BY a.txdate, a.tranid ASC;
    pkg_log.logmsg('CF0040_1 v_count: ' || v_count);

    if kind = 'ALL' then
        pkg_log.logmsg('kind: ' || kind);
        OPEN PV_REFCURSOR FOR
        SELECT * FROM (
            -- Chứng
            SELECT * FROM v_cf0039 a
            UNION ALL
            -- Tiền
            SELECT * FROM v_cf0041 b
        ) a
        WHERE a.afacctno LIKE v_afacctno
            AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
            AND a.symbol LIKE v_symbol
        ORDER BY a.txdate, a.tranid ASC;

        return;
    elsif kind = 'C' then -- Only chứng
        pkg_log.logmsg('kind: ' || kind);
        OPEN PV_REFCURSOR FOR
        SELECT * FROM (
            -- Chứng
            SELECT * FROM v_cf0039 a
        ) a
        WHERE a.afacctno LIKE v_afacctno
            AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
            AND a.symbol LIKE v_symbol
        ORDER BY a.txdate, a.tranid ASC;

        return;
    elsif kind = 'T' then -- Only tiền
        pkg_log.logmsg('kind: ' || kind);
        OPEN PV_REFCURSOR FOR
        SELECT * FROM (
            -- Chứng
            SELECT * FROM v_cf0041 a
        ) a
        WHERE a.afacctno LIKE v_afacctno
            AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
            AND a.symbol LIKE v_symbol
        ORDER BY a.txdate, a.tranid ASC;

        return;
    else -- Fallback
        pkg_log.logmsg('kind: ' || kind);
        OPEN PV_REFCURSOR FOR
        SELECT * FROM (
            -- Chứng
            SELECT * FROM v_cf0039 a
            UNION ALL
            -- Tiền
            SELECT * FROM v_cf0041 b
        ) a
        WHERE a.afacctno LIKE v_afacctno
            AND TRUNC(a.txdate) BETWEEN TRUNC(v_fdate) AND TRUNC(v_tdate)
            AND a.symbol LIKE v_symbol
        ORDER BY a.txdate, a.tranid ASC;

        return;
    end if;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG('CF0040_1 trace:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    -- Trả ra cursor default cho đỡ lỗi
    OPEN PV_REFCURSOR FOR
    SELECT '' TXDATE, 0 TRANID, '' TLTXCD, 0 TXTYPE_CHECK, '' INCR_OR_DECR, 0 BALANCE_CHECK, '' AFACCTNO_LV1, '' AFACCTNO_LV2, '' TXDESC, '' SYMBOL, '' TXTYPE, 0 SEC_INCR, 0 SEC_DECR, '' AFACCTNO FROM dual;
END;
/
