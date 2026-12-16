CREATE OR REPLACE PROCEDURE                   se0074 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    I_DATE IN VARCHAR2,
    AFACCTNO_LV1 IN VARCHAR2,
    AFACCTNO_LV2 IN VARCHAR2,
    SYMBOL IN VARCHAR2,
    SECTYPE IN VARCHAR2,
    AFTYPE IN VARCHAR2,
    MARKET IN VARCHAR2,
    CIFTYPE IN VARCHAR2
)
IS
   -- Version: 01.20250714.01
   -- Hungnd sửa view báo cáo
   V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_AFACCTNO VARCHAR2(20) DEFAULT '%%';
   V_SYMBOL VARCHAR2(50) DEFAULT '%%';
   V_SECTYPE VARCHAR2(10) DEFAULT '%%';
   V_AFTYPE VARCHAR2(20) DEFAULT '%%';
   V_MARKET VARCHAR2(20) DEFAULT '%%';
   V_CIFTYPE VARCHAR2(20) DEFAULT '%%';
BEGIN
    pkg_log.logmsg('@@@ I_DATE: ' || I_DATE || ', AFACCTNO_LV1: ' || AFACCTNO_LV1 || ', AFACCTNO_LV2: ' || AFACCTNO_LV2 || ', SYMBOL: ' || SYMBOL || ', SECTYPE: ' || SECTYPE || ', AFTYPE: ' || AFTYPE || ', MARKET: ' || MARKET || ', CIFTYPE: ' || CIFTYPE);
    V_STROPTION := OPT;

    IF (V_STROPTION <> 'A') OR (BRID <> 'ALL')
    THEN
      V_STRBRID := BRID;
    ELSE
      V_STRBRID := '%%';
    END IF;

    IF afacctno_lv2 IS NOT NULL THEN
        IF afacctno_lv2 = 'ALL' THEN
            v_afacctno := '%%';
        ELSE
            v_afacctno := '%' || afacctno_lv2 || '%';
        END IF;
    ELSIF afacctno_lv2 IS NULL AND afacctno_lv1 IS NOT NULL THEN
        IF afacctno_lv1 = 'ALL' THEN
            v_afacctno := '%%';
        ELSE
            v_afacctno := '%' || afacctno_lv1 || '%';
        END IF;
    END IF;

    IF symbol <> 'ALL' THEN
        v_symbol := symbol;
    END IF;

    IF market <> 'ALL' THEN
        v_market := market;
    END IF;

    IF CIFTYPE <> 'ALL' THEN
        V_CIFTYPE := CIFTYPE;
    END IF;

    IF SECTYPE <> 'ALL' THEN
        V_SECTYPE := sectype;
    END IF;

    IF aftype <> 'ALL' THEN
        v_aftype := aftype;
    END IF;

    OPEN PV_REFCURSOR FOR
        SELECT a.afacctno, a.afacctno_lv1, a.afacctno_lv2, a.fullname, a.address, a.symbol,
            a.acctype, a.parvalue, a.sectype, a.secname, a.tradeqtty, a.restrictedqtty, a.nettingqtty,
            a.mortageqtty, a.withdrawqtty, a.listingqtty, a.relistingqtty, a.blockedqtty, a.depositqtty,
            a.receivingqtty, a.aftype, a.market, a.ciftype, a.market_code, a.i_date
        FROM (
            SELECT
                a.histdate,
                a.afacctid AS afacctno,
                CASE WHEN LENGTH(a.afacctid) = 16 THEN SUBSTR(a.afacctid,1,10) ELSE a.afacctid END afacctno_lv1,
                CASE WHEN LENGTH(a.afacctid) = 16 THEN a.afacctid ELSE '' END afacctno_lv2,
                af.afname AS fullname,
                cf.address AS address,
                a.secid AS symbol,
                CASE WHEN af.dorf = 'D' THEN 'MGTN' ELSE 'MGNN' END acctype,
                s.parvalue AS parvalue,
                s.type AS sectype,
                s.name AS secname,
                a.tradeqtty,
                a.restrictedqtty,
                a.nettingqtty + a.securedqtty AS nettingqtty,
                a.mortageqtty,
                a.withdrawqtty,
                a.listingqtty,
                a.relistingqtty,
                a.blockedqtty,
                a.depositqtty,
                a.receivingqtty,
                af.dorc || af.dorf AS aftype,
                m.market_name AS market,
                m.market_code,
                cf.ciftype AS ciftype,
                I_DATE AS I_DATE
            FROM view_semast_inq a
                LEFT JOIN afmast af ON a.afacctid = af.afacctno
                LEFT JOIN cfmast cf ON cf.cifno = af.cifno
                LEFT JOIN securities s ON a.secid = s.symbol
                LEFT JOIN markets m ON m.market_id = s.marketid
            WHERE a.histdate = TO_DATE(I_DATE,'DD/MM/RRRR')
        ) a
        WHERE afacctno LIKE V_AFACCTNO
            AND symbol LIKE v_symbol
            AND ciftype LIKE v_ciftype
            AND AFTYPE LIKE V_AFTYPE
            AND market_code LIKE V_MARKET
            AND sectype LIKE V_SECTYPE
            AND (tradeqtty + restrictedqtty + nettingqtty +
                 mortageqtty + listingqtty +
                 relistingqtty + blockedqtty +
                 receivingqtty) <> 0;
 EXCEPTION WHEN OTHERS THEN
     PKG_LOG.LOGMSG('SE0074 TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
END;
/
