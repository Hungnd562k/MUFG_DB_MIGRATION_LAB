CREATE OR REPLACE PROCEDURE proc_validate_ca_distribute(
    P_AFACCTNOS IN VARCHAR2,
    P_SYMBOL IN VARCHAR2,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
)
IS
    --
    -- To modify this template, edit file PROC.TXT in TEMPLATE
    -- directory of SQL Navigator
    -- Version 4.0.0515
    -- Purpose: Check các tài khoản phân bổ có đang tồn tại số dư cầm cố hay phong toả tại ngày ĐKCC không
    --
    -- MODIFICATION HISTORY
    -- Hungnd      15.05.2025    Comments
    -- ---------   ------  -------------------------------------------
    v_count NUMBER DEFAULT 0;
    v_check_sum NUMBER DEFAULT 0;
    -- Declare program variables as shown above
BEGIN
    FOR v_r IN (
        SELECT * FROM (
            SELECT ROWNUM AS rn, column_value FROM TABLE(split(P_AFACCTNOS, ','))
        ) a
    )
    LOOP
        SELECT se.mortageqtty + se.blockedqtty INTO v_check_sum FROM semast se
        WHERE 0=0
            AND se.afacctid = (SELECT af.afacctid FROM afmast af WHERE af.afacctno = v_r.column_value)
            AND se.secid = (SELECT s.secid FROM securities s WHERE s.symbol = P_SYMBOL);

        IF v_check_sum > 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Tồn tại số dư cầm cố/ Phong toả tại ngày ĐKCC. Yêu cầu kiểm tra lại số dư';
            RETURN;
        END IF;
    END LOOP;

    P_RETURN := 0;
    RETURN;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL('PROC_VALIDATE_CA_DISTRIBUTE TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN := -1;
    P_RETURN_ERROR := 'Lỗi không xác định.';
    RETURN;
END; -- Procedure
/
