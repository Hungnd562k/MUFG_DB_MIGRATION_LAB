CREATE OR REPLACE PACKAGE               pkg_sefile AS

    -- Khai báo các thủ tục và hàm
    PROCEDURE PROC_INSERT
(
    P_TRANID IN NUMBER,
    P_FILETYPE IN VARCHAR2,
    P_FILE_NAME IN VARCHAR2,
    P_URL_FILE IN VARCHAR2,
    P_NOTE IN VARCHAR2,
    P_RESULT OUT VARCHAR2,
    P_RESULT_2 out varchar2

);

    PROCEDURE PROC_DELETE
(
    P_ID IN NUMBER,
    P_RESULT OUT VARCHAR2

);

END PKG_SEFILE;
/

CREATE OR REPLACE PACKAGE BODY               pkg_sefile IS
    -- Định nghĩa các thủ tục và hàm
    PROCEDURE PROC_INSERT
(
    P_TRANID IN NUMBER,
    P_FILETYPE IN VARCHAR2,
    P_FILE_NAME IN VARCHAR2,
    P_URL_FILE IN VARCHAR2,
    P_NOTE IN VARCHAR2,
    P_RESULT OUT VARCHAR2,
    P_RESULT_2 out varchar2)

   is
        V_ID NUMBER;
    BEGIN
    pkg_log.LOGMSG('pkg_sefile.proc_insert: P_TRANID' || P_TRANID);
        -- Thực hiện tạo mới thông tin nhân viên trong cơ sở dữ liệu
        -- ...
        SELECT SEQ_USERONLINE.NEXTVAL INTO V_ID FROM DUAL;
        INSERT INTO SEFILE (TRANID ,FILETYPE, FILE_NAME, URL_FILE, NOTES, CREATED_DATE, ID)
        VALUES (P_TRANID, P_FILETYPE, P_FILE_NAME, P_URL_FILE, P_NOTE, F_BUSDATE, V_ID);
        P_RESULT := '0';
        P_RESULT_2 := '0';

        pkg_log.LOGMSG('pkg_sefile.proc_insert: ' || v_id);

        EXCEPTION
        WHEN
            others then
            P_RESULT := '-1';
            P_RESULT_2 := '';
            raise;

    END PROC_INSERT;

    PROCEDURE PROC_DELETE
(
    P_ID IN NUMBER,
    P_RESULT OUT VARCHAR2

) IS
BEGIN
    UPDATE SEFILE
    SET DELETED = 1
    WHERE ID = P_ID;

    P_RESULT := '0';

    EXCEPTION WHEN OTHERS THEN
    P_RESULT := '-1';
    raise;
END PROC_DELETE;
END PKG_SEFILE;
/
