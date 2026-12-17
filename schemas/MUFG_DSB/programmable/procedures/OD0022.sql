CREATE OR REPLACE PROCEDURE od0022(
    pv_refcursor IN OUT PKG_REPORT.REF_CURSOR,
    opt IN  VARCHAR,
    brid IN VARCHAR2,
    f_date IN varchar2,
    t_date IN varchar2,
    afacctno_lv1 IN VARCHAR,
    afacctno_lv2 IN VARCHAR,
    aftype IN VARCHAR,
    odtype IN VARCHAR,
    tradecode IN VARCHAR,
    market IN VARCHAR,
    symbol IN VARCHAR,
    billing_cycle IN VARCHAR
)
   IS
--
-- To modify this template, edit file PROC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the procedure
--
-- MODIFICATION HISTORY
-- Hungnd      01/15/2025    Báo cáo giao dịch chứng khoán
-- ---------   ------  -------------------------------------------
   v_odtype VARCHAR(10) DEFAULT '%%';
   v_aftype VARCHAR(10) DEFAULT '%%';
   v_afacctno VARCHAR(20) DEFAULT '%%';
   v_symbol VARCHAR(20) DEFAULT '%%';
   v_market VARCHAR(20) DEFAULT '%%';
   v_tradecode VARCHAR(20) DEFAULT '%%';
   v_clearday VARCHAR(10) DEFAULT '%%';
   -- Declare program variables as shown above
BEGIN
    pkg_log.logmsg('od0022: f_date: ' || f_date
        || ', t_date: ' || t_date
        || ', afacctno_lv1: ' || afacctno_lv1
        || ', afacctno_lv2: ' || afacctno_lv2
        || ', aftype: ' || aftype
        || ', odtype: ' || odtype
        || ', tradecode: ' || tradecode
        || ', market: ' || market
        || ', symbol: ' || symbol
        || ', billing_cycle: ' || billing_cycle
    );
    IF odtype <> 'ALL' THEN
        v_odtype := odtype;
    END IF;

    IF aftype <> 'ALL' THEN
        IF aftype = 'TD' THEN
            v_aftype := aftype;
        ELSIF aftype = 'DF' THEN
            v_aftype := 'TCTN';
        ELSIF aftype = 'DI' THEN
            v_aftype := 'CNTN';
        ELSIF aftype = 'FF' THEN
            v_aftype := 'TCNN';
        ELSIF aftype = 'FI' THEN
            v_aftype := 'CNNN';
        END IF;
    END IF;

    IF symbol <> 'ALL' THEN
        v_symbol := symbol;
    END IF;

    IF market <> 'ALL' THEN
        v_market := market;
    END IF;

    IF tradecode <> 'ALL' THEN
        v_tradecode := tradecode;
    END IF;

    IF billing_cycle <> 'ALL' THEN
        v_clearday := billing_cycle;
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

    pkg_log.logmsg('od0022: ' || ', v_afacctno: ' || v_afacctno
        || ', v_aftype: ' || v_aftype
        || ', v_odtype: ' || v_odtype
        || ', v_tradecode: ' || tradecode
        || ', v_market: ' || v_market
        || ', v_symbol: ' || v_symbol
        || ', v_clearday: ' || v_clearday
    );

    -- Update settledate trong odmast_settledate trước
    proc_update_settledate_odmast();
    OPEN pv_refcursor FOR
    SELECT DISTINCT f_date AS f_date, t_date AS t_date,
        od.orderno, od.txdate AS tradedate, od1.settledate AS settlementdate, f.shortname AS brokercode, a1.vn_cdcontent AS odtype, s.symbol,
        af.afacctno,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN SUBSTR(af.afacctno,1,10) ELSE af.afacctno END afacctno_lv1,
        CASE WHEN LENGTH(af.afacctno) = 16 THEN af.afacctno ELSE '' END afacctno_lv2,
        0 AS sett_value,
        CASE WHEN od.odtype = 'B' THEN od.orderqtty ELSE 0 END buy_qtty,
        CASE WHEN od.odtype = 'B' THEN od.orderprice ELSE 0 END buy_price,
        CASE WHEN od.odtype = 'S' THEN od.orderqtty ELSE 0 END sell_qtty,
        CASE WHEN od.odtype = 'S' THEN od.orderprice ELSE 0 END sell_price,
        od.feeamt AS fee_amount,
        od.tax AS income_tax_rate,
        0 AS dividend_tax,
        /*CASE WHEN SUBSTR(af.afacctno,4,1) = 'A' THEN 'TD'
        ELSE
        CASE
            WHEN cf.ciftype = '001' AND cf.dorf = 'D' THEN 'CNTN'
            WHEN cf.ciftype = '001' AND cf.dorf = 'F' THEN 'CNNN'
            WHEN cf.ciftype <> '001' AND cf.dorf = 'D' THEN 'TCTN'
            WHEN cf.ciftype <> '001' AND cf.dorf = 'F' THEN 'TCNN'
        ELSE '' END END AFTYPE,*/
        aft.aftype
    FROM v_odmast od
    INNER JOIN odmast_settledate od1 ON od.orderid = od1.orderid
    LEFT JOIN afmast af ON od.afacctid = af.afacctid
    INNER JOIN cfmast cf ON cf.cifno = af.cifno
    INNER JOIN firms f ON f.firmid = od.firmid
    INNER JOIN allcode a1 ON a1.cdtype = 'ODMAST' AND a1.cdname = 'ODTYPE' AND a1.cdval = od.odtype
    INNER JOIN allcode a2 ON a2.cdtype = 'CFMAST' AND a2.cdname = 'MAJOR_CATEGORY' AND a2.cdval = cf.major_category
    INNER JOIN securities s ON s.secid = od.secid
    INNER JOIN markets m ON m.market_id = s.marketid
    INNER JOIN (
        SELECT CASE WHEN SUBSTR(af.afacctno,4,1) = 'A' THEN 'TD'
        ELSE
        CASE
            WHEN cf.ciftype = '001' AND cf.dorf = 'D' THEN 'CNTN'
            WHEN cf.ciftype = '001' AND cf.dorf = 'F' THEN 'CNNN'
            WHEN cf.ciftype <> '001' AND cf.dorf = 'D' THEN 'TCTN'
            WHEN cf.ciftype <> '001' AND cf.dorf = 'F' THEN 'TCNN'
        ELSE '' END END AFTYPE,
        af.afacctno
        FROM afmast af LEFT JOIN cfmast cf ON af.cifno = cf.cifno
    ) AFT ON aft.afacctno = af.afacctno
    WHERE od.deleted = 0 AND od.status = 2
        AND od.txdate BETWEEN TO_DATE(f_date,'dd-MM-RRRR') AND TO_DATE(t_date,'dd-MM-RRRR')
        AND af.afacctno LIKE v_afacctno
        AND s.symbol LIKE v_symbol
        AND m.market_code LIKE v_market
        AND od.odtype LIKE v_odtype
        AND f.shortname LIKE v_tradecode
        AND od.reforderid IS NULL
        AND od.clearday LIKE v_clearday
        AND aft.aftype LIKE v_aftype
        AND af.afacctno NOT IN (SELECT DISTINCT SUBSTR(od.afacctno, 1, 10) FROM odmast od WHERE LENGTH(od.afacctno) = 16)
    ORDER BY od.txdate ASC;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG('OD0022 TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
END; -- Procedure
/
