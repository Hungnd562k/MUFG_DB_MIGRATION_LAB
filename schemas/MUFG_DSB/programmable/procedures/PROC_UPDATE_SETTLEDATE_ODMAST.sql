CREATE OR REPLACE PROCEDURE proc_update_settledate_odmast
   IS
--
-- To modify this template, edit file PROC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Update settledate ra 1 bảng riêng
--
-- MODIFICATION HISTORY
-- Hungnd   22/1/2025
-- ---------   ------  -------------------------------------------
   v_count NUMBER DEFAULT 0;
   v_settledate DATE;
BEGIN
    FOR v_r IN (
        SELECT od.orderid, od.txdate, od.clearday FROM odmast od WHERE
        od.orderid NOT IN (SELECT od1.orderid FROM odmast_settledate od1) AND od.deleted = 0 AND od.status = 2
    )
    LOOP
        IF v_r.clearday <> 0 THEN
            v_settledate := func_get_trading_date(v_r.txdate, v_r.clearday, '01');
            INSERT INTO odmast_settledate(orderid, txdate, clearday, settledate) VALUES(v_r.orderid, v_r.txdate, v_r.clearday, v_settledate);
        ELSE
            INSERT INTO odmast_settledate(orderid, txdate, clearday, settledate) VALUES(v_r.orderid, v_r.txdate, v_r.clearday, v_r.txdate);
        END IF;
    END LOOP;
    COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG('proc_update_settledate_odmast TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    ROLLBACK;
END; -- Procedure
/
