CREATE OR REPLACE PACKAGE pkg_calendar_inquiry
  IS

   PROCEDURE Proc_OnGetListDayOfMonth(
        p_strMonth IN VARCHAR2,
        p_strYear IN VARCHAR2,
        p_strCldType IN VARCHAR2,
        p_strOption IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_calendar_inquiry
IS
    PROCEDURE Proc_OnGetListDayOfMonth(
        p_strMonth IN VARCHAR2,
        p_strYear IN VARCHAR2,
        p_strCldType IN VARCHAR2,
        p_strOption IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
        v_todate VARCHAR2(50);
    BEGIN
        v_todate := '01' || '/' || p_strMonth || '/' || p_strYear;
        /*pkg_log.logmsg('Proc_OnGetListDayOfMonth trace: p_strMonth: ' || p_strMonth
                        || ', p_strYear: ' || p_strYear
                        || ', p_strCldType: ' || p_strCldType
                        || ', p_strOption: ' || p_strOption
                        || ', v_todate: ' || v_todate);*/
        OPEN p_cursor FOR
        SELECT DISTINCT TO_CHAR(CLDRDATE,'DD/MM/YYYY') CLDRDATE FROM CALENDARS WHERE CLDRDATE BETWEEN TO_DATE(v_todate, 'DD/MM/YYYY')
            AND LAST_DAY(TO_DATE(v_todate,'DD/MM/YYYY')) AND CLDRTYPE = p_strCldType AND BUSDAY = p_strOption ORDER BY CLDRDATE;
    END Proc_OnGetListDayOfMonth;
    -- Enter further code below as specified in the Package spec.
END;
/
