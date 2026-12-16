CREATE OR REPLACE PROCEDURE cf0039_4(
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    F_DATE IN VARCHAR2,
    T_DATE IN VARCHAR2,
    AFACCTNO_LV1 IN VARCHAR2,
    AFACCTNO_LV2 IN VARCHAR2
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

    IF afacctno_lv1 IS NOT NULL THEN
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
            AND af.afacctno = SUBSTR(af.afacctno,1,10);
    END IF;

    OPEN PV_REFCURSOR FOR
        SELECT f_date AS f_date, t_date AS t_date, afacctno_lv1 AS afacctno_lv1, afacctno_lv2 AS afacctno_lv2, v_cfname AS cfname,
            v_idcardno AS idcardno, v_idcardissuer AS idcardissuer, v_idcarddate AS idcarddate,
            v_address AS address, v_phone AS phone,
            f_busdate AS busdate
        FROM dual;
EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG('cf0039_4 trace:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END; -- Procedure
/
