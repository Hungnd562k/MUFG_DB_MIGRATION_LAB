CREATE OR REPLACE PROCEDURE                             calendar_new_last_day

   IS
    V_LAST_DAY VARCHAR2(20 CHAR) ;
    V_YEAR NUMBER;
    V_COUNT NUMBER := 0;
BEGIN
    SELECT PARAMVALUE INTO V_LAST_DAY  FROm sysparams WHERE PARAMNAME = 'LAST_DAY';
    V_YEAR := TO_NUMBER(EXTRACT(YEAR FROM TO_DATE(V_LAST_DAY,'DD/MM/YYYY')));
    pkg_log.logmsg('Calendar:V_LAST_DAY' || V_LAST_DAY || 'YEAR:' || V_LAST_DAY );
    IF(TO_CHAR(sysdate,'DD/MM/YYYY') = V_LAST_DAY) then
         pkg_log.logmsg('Calendar2:' );
         SELECT COUNT(0) INTO V_COUNT FROM calendars C WHERE V_YEAR + 1 = TO_NUMBER(EXTRACT(YEAR FROM TO_DATE(C.cldrdate,'DD/MM/YYYY')));
         IF(V_COUNT = 0) THEN
            pkg_log.logmsg('Calendar3:' );
            p_gen_cldr(V_YEAR + 1,'','0');
         END IF;

    end if;

EXCEPTION
    WHEN OTHERS
   THEN
   RETURN;
END;
/
