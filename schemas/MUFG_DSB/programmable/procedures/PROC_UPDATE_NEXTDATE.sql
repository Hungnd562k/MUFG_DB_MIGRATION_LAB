CREATE OR REPLACE PROCEDURE proc_update_nextdate
   IS
-- MODIFICATION HISTORY
-- Hungnd      18/02/2025    Thực hiện update nextdate trong sysparams
-- ---------   ------  -------------------------------------------
    v_busDate DATE;
    v_date DATE;
    v_maxDate DATE;
    v_newDate DATE;
    v_nextDate DATE;
    v_count NUMBER;
BEGIN
    SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO v_busDate FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'NEXTDATE';

    v_maxDate := to_date( '31/12/'||TO_CHAR(v_busDate,'YYYY') , 'dd/MM/yyyy');
    v_date := v_busDate;
    v_newDate := to_date('31/12/'||TO_CHAR( TO_NUMBER(TO_CHAR(v_busDate, 'YYYY')) + 1), 'dd/MM/yyyy');-- nam sau

    WHILE v_date <= v_maxDate LOOP
       v_date := v_date + 1  ;
        SELECT COUNT(1) INTO v_count FROM CALENDARS WHERE CLDRDATE = v_date AND CLDRTYPE = '01' AND BUSDAY = 'Y';

        IF v_count > 0 THEN
            v_nextDate := v_date;
            EXIT WHEN v_count > 0 ;
        ELSE
            WHILE v_date <= v_nextDate LOOP
            SELECT COUNT(1) INTO v_count FROM CALENDARS WHERE CLDRDATE = v_date AND CLDRTYPE = '01' AND BUSDAY = 'Y';
                IF v_count > 0 THEN
                    dbms_output.put_line(v_count);
                    v_nextDate := v_date;
                    EXIT WHEN v_count > 0;
                    ELSE v_date := v_date + 1;
                END IF;
            END LOOP;
            EXIT WHEN v_count > 0 ;
      END IF;
    END LOOP;

    dbms_output.put_line('vNEXTDATE: ' || v_nextDate);
    UPDATE SYSPARAMS SET PARAMVALUE = TO_CHAR(v_nextDate,'DD/MM/YYYY')  WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'NEXTDATE';
    COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG('proc_update_nextdate TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END; -- Procedure
/
