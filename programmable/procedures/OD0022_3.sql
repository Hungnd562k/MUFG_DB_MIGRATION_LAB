CREATE OR REPLACE PROCEDURE od0022_3(
    pv_refcursor IN OUT PKG_REPORT.REF_CURSOR,
    opt IN  VARCHAR,
    brid IN VARCHAR2,
    f_date IN varchar2,
    t_date IN varchar2,
    afacctno_lv1 IN varchar,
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
   v_afacctno_lv1 VARCHAR(20) DEFAULT '%%';
   v_afacctno_lv2 VARCHAR(20) DEFAULT '%%';
   -- Declare program variables as shown above
BEGIN
    OPEN pv_refcursor FOR
    SELECT NVL(billing_cycle, 'ALL') AS CYCLE,
        CASE WHEN aftype = 'ALL' THEN 'Tất cả' WHEN aftype = 'TD' THEN 'Tự doanh' ELSE a1.vn_cdcontent END aftype,
        a2.vn_cdcontent AS odtype,
        CASE WHEN market = 'ALL' THEN 'Tất cả' ELSE market END market
        FROM dual
    LEFT JOIN allcode a1 ON aftype = a1.cdval AND a1.cdtype = 'CFMAST' AND a1.cdname = 'MAJOR_CATEGORY'
    LEFT JOIN allcode a2 ON odtype = a2.cdval AND a2.cdtype = 'ODMAST' AND a2.cdname = 'ODTYPE';
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
END; -- Procedure
/
