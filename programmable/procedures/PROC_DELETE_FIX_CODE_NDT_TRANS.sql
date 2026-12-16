CREATE OR REPLACE PROCEDURE proc_delete_fix_code_ndt_trans(
    P_TRANID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT varchar2
)
   IS
-- Purpose: Action xoá
--
-- MODIFICATION HISTORY
-- Hungnd      26.03.2025    Comments
-- ---------   ------  -------------------------------------------
   v_count  NUMBER DEFAULT 0;
   v_delete NUMBER DEFAULT 0;
   v_status NUMBER DEFAULT 0;
BEGIN
    SELECT COUNT(1) INTO v_count FROM cftran cf WHERE cf.tranid = p_tranid;
    IF v_count = 0 THEN
        P_RETURN := -1;
        P_RETURN_ERROR := 'Không tìm thấy bản ghi!';
        RETURN;
    END IF;
    SELECT cf.deleted, cf.status INTO v_delete, v_status FROM cftran cf WHERE cf.tranid = P_TRANID;
    IF v_status <> 1 OR v_delete <> 0 THEN
        P_RETURN := -1;
        P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ!';
        RETURN;
    END IF;

    UPDATE cftran cf SET cf.deleted = 1 WHERE cf.tranid = P_TRANID AND cf.deleted = 0;

    P_RETURN := 0;
    P_RETURN_ERROR := 'Xoá bản ghi thành công!';
    COMMIT;
    RETURN;
EXCEPTION WHEN others THEN
    P_RETURN := -1;
    P_RETURN_ERROR := 'Lỗi không xác định!';
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END; -- Procedure
/
