CREATE OR REPLACE PROCEDURE od0022_2(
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
-- Hungnd      27/11/2025    Báo cáo giao dịch chứng khoán
-- ---------   ------  -------------------------------------------
   v_odtype VARCHAR(10) DEFAULT '%%';
   v_aftype VARCHAR(10) DEFAULT '%%';
   v_afacctno_lv1 VARCHAR(20) DEFAULT '%%';
   v_afacctno_lv2 VARCHAR(20) DEFAULT '%%';
   -- Declare program variables as shown above
BEGIN
    OPEN pv_refcursor FOR
    SELECT f_date AS f_date, t_date AS t_date, sysdate FROM dual;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
END; -- Procedure
/
