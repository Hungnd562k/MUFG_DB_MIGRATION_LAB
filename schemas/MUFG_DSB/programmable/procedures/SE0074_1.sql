CREATE OR REPLACE PROCEDURE se0074_1 (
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
   -- Version: 01.20250808.01
   -- Hungnd: Sửa view báo cáo se0074
   V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID      VARCHAR2 (40);
   V_AFACCTNO VARCHAR2(20) DEFAULT '%%';
   v_afacctno_lv1 VARCHAR2(20) DEFAULT '';
   v_afacctno_lv2 VARCHAR2(20) DEFAULT '';
   V_SYMBOL VARCHAR2(50) DEFAULT '%%';
   V_SECTYPE VARCHAR2(100) DEFAULT '%%';
   V_AFTYPE VARCHAR2(100) DEFAULT '%%';
   V_MARKET VARCHAR2(20) DEFAULT '%%';
   V_CIFTYPE VARCHAR2(40) DEFAULT '%%';
   v_afname_lv1 VARCHAR2(100) DEFAULT '';
   v_afname_lv2 VARCHAR2(100) DEFAULT '';
BEGIN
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
        SELECT NVL(a.VN_CDCONTENT, 'ALL') display INTO V_CIFTYPE FROM allcode a WHERE a.cdname = 'CIFTYPE' AND a.cdtype = 'AFMAST' AND a.cdval = CIFTYPE;
    ELSE
        V_CIFTYPE := CIFTYPE;
    END IF;

    IF SECTYPE <> 'ALL' THEN
        SELECT a.vn_cdcontent INTO V_SECTYPE FROM ALLCODE a WHERE CDTYPE = 'SECURITIES' AND CDNAME = 'TYPECLD' AND a.cdval = SECTYPE;
    ELSE
        V_SECTYPE := sectype;
    END IF;

    -- CD: Khách hàng (Trong nước)
    -- CF: Khách hàng (Nước ngoài)
    -- DD: Tự doanh (Trong nước)
    -- DF: Tự doanh (Nước ngoài)
    IF aftype <> 'ALL' THEN
        IF aftype = 'CD' THEN
            V_AFTYPE := 'Khách hàng (Trong nước)';
        ELSIF aftype = 'CF' THEN
            V_AFTYPE := 'Khách hàng (Nước ngoài)';
        ELSIF aftype = 'DD' THEN
            V_AFTYPE := 'Tự doanh (Trong nước)';
        ELSIF aftype = 'DF' THEN
            V_AFTYPE := 'Tự doanh (Trong nước)';
        ELSE
            V_AFTYPE := '';
        END IF;
    ELSE
        v_aftype := 'ALL';
    END IF;

    OPEN PV_REFCURSOR FOR
    SELECT I_DATE AS i_date, v_aftype AS AFTYPE,
    SUBSTR(AFACCTNO_LV1,0,10) || ' - ' || v_afname_lv1 AS AFACCTNO_LV1,
    AFACCTNO_LV2 ||  ' - ' || v_afname_lv2 AS AFACCTNO_LV2,
    symbol AS symbol,
    V_SECTYPE AS sectype,
    market AS market,
    V_CIFTYPE AS ciftype
    FROM dual;
 EXCEPTION WHEN OTHERS THEN
     PKG_LOG.LOGMSG('se0074_1_1 TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
END;
/
