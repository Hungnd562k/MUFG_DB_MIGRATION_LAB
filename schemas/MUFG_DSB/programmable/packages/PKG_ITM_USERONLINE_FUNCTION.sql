CREATE OR REPLACE PACKAGE pkg_itm_useronline_function
  IS
type tcursor is ref cursor;
    PROCEDURE proc_getall
    (
         p_cursor out tcursor
    );

    PROCEDURE proc_get_by_userid
    (
        p_user_id IN it_useronline.id % TYPE,
        p_cursor OUT tcursor
    );
END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_itm_useronline_function
IS
    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from it_functions;
        EXCEPTION
        WHEN others THEN
        PKG_LOG.LOGMSG('TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || 'CODE:' || SQLCODE);
        RAISE;
    END;


    PROCEDURE proc_get_by_userid
    (
        p_user_id IN it_useronline.id % TYPE,
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT DISTINCT fn.*
        FROM it_functions fn
        JOIN it_group_function gf ON fn.id = gf.id_function

                AND EXISTS(
            SELECT gu.ID_GROUP FROM it_group_user gu
            WHERE gu.ID_GROUP = gf.ID_GROUP AND gu.ID_USER = p_user_id );

        EXCEPTION
        WHEN others THEN
        PKG_LOG.LOGMSG('TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || 'CODE:' || SQLCODE);
        RAISE;
    END;

END;
/
