CREATE OR REPLACE PROCEDURE PROC_RECONNECT_WCF(p_result OUT VARCHAR2)
IS
    success_message VARCHAR2(100) := 'RECONNECT SUCCESS';
    error_message VARCHAR2(100) := 'RECONNECT FAIL';
BEGIN
    -- Thử thực hiện các thao tác kết nối ở đây
    -- Nếu thành công, in ra thông điệp "RECONNECT THÀNH CÔNG"
    PKG_LOG.LOGMSG('THỰC HIỆN RECCONECT TỪ API!');
    p_result:=success_message;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Xử lý ngoại lệ ở đây
        p_result:=error_message;
END PROC_RECONNECT_WCF;
/
