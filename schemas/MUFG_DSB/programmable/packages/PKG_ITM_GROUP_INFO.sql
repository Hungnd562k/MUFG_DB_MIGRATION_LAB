CREATE OR REPLACE PACKAGE pkg_itm_group_info
 IS type t_cursor is ref cursor;

    PROCEDURE proc_search
    (
        p_key_search IN VARCHAR2,
        p_startrow IN NUMBER,
        p_endrow IN NUMBER,
        p_total_record OUT NUMBER,
        p_cursor OUT t_cursor
    );

    PROCEDURE proc_insert
    (
        p_group_name IN it_groupinfo.NAME % TYPE,
        p_note IN it_groupinfo.note % TYPE,
        p_created_by IN it_groupinfo.created_by % TYPE,
        p_result OUT NUMBER
    );

    PROCEDURE proc_get_by_id
    (
        p_group_id IN it_groupinfo.id % TYPE,
        p_cursor OUT t_cursor
    );

    PROCEDURE proc_delete
    (
        p_group_id IN it_groupinfo.id % TYPE,
        p_modified_by IN it_groupinfo.modified_by % TYPE,
        p_result OUT NUMBER
    );

    PROCEDURE proc_get_users_by_groupid
    (
        p_group_id IN it_group_user.id_group % TYPE,
        p_cursor OUT t_cursor
    );

    PROCEDURE proc_add_user_to_group
    (
        p_user_id IN it_group_user.id_user % TYPE,
        p_group_id IN it_group_user.id_group % TYPE,
        p_result OUT NUMBER
    );

    PROCEDURE proc_remove_user_to_group
    (
        p_user_id IN it_group_user.id_user % TYPE,
        p_group_id IN it_group_user.id_group % TYPE,
        p_result OUT NUMBER
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_itm_group_info
IS
 PROCEDURE proc_search
    (
        p_key_search IN VARCHAR2,
        p_startrow IN NUMBER,
        p_endrow IN NUMBER,
        p_total_record OUT NUMBER,
        p_cursor OUT t_cursor
    )
    IS
        v_sql varchar2(32000);
        v_cond varchar2(32000);
        v_sql_total VARCHAR2(32000) DEFAULT '';
        v_orderby varchar2(32000);
    BEGIN

        if LENGTH(p_key_search) > 0 then
            v_cond := v_cond || ' AND upper(a.name) LIKE ''%'' || UPPER(cd.p_key_search) || ''%'' ';
        end if;

        v_orderby := ' ORDER BY ID DESC';

        v_sql := '
        WITH tbcond AS (
            SELECT :p_key_search AS p_key_search
            FROM dual
        )
        SELECT * FROM it_groupinfo a
        CROSS JOIN tbcond cd
        WHERE a.deleted = 0 and 1 = 1  ' || v_cond || ' ' || v_orderby;

        v_sql_total := 'SELECT COUNT(*) FROM (' || v_sql || ') aa';
        v_sql := 'SELECT aa.*, ROWNUM AS STT FROM (' || v_sql || ') aa';

        IF p_startrow > 0 AND p_endrow > 0 THEN
            v_sql := '
            SELECT * FROM (' || v_sql || ')a
            WHERE STT BETWEEN :p_startrow AND :p_endrow';
        ELSE
            v_sql := 'SELECT * FROM (' || v_sql || ') WHERE :p_startrow <= 0 OR :p_endrow <= 0';
        END IF;

        dbms_output.put_line(v_sql);

        EXECUTE IMMEDIATE v_sql_total into p_total_record
        USING p_key_search;

        OPEN p_cursor FOR v_sql
        USING p_key_search, p_startrow, p_endrow;
    END;

    PROCEDURE proc_insert
    (
        p_group_name IN it_groupinfo.NAME % TYPE,
        p_note IN it_groupinfo.note % TYPE,
        p_created_by IN it_groupinfo.created_by % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
        v_group_id NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed
        FROM it_groupinfo WHERE NAME = p_group_name AND deleted = 0;

        IF v_existed > 0 THEN
            p_result := -1102;
            RETURN;
        END IF;

        SELECT seq_it_groupinfo.NEXTVAL INTO v_group_id FROM dual;

        INSERT INTO it_groupinfo
        (
            id, name, note, created_by, created_date, deleted
            --modified_by, modified_date,

        )
        VALUES
        (
            v_group_id, p_group_name, p_note, p_created_by, SYSDATE, 0
        );

        p_result := v_group_id;

    EXCEPTION WHEN OTHERS THEN
        p_result := -1101;
        RAISE;
    END;

    PROCEDURE proc_get_by_id
    (
        p_group_id IN it_groupinfo.id % TYPE,
        p_cursor OUT t_cursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT * FROM it_groupinfo WHERE id = p_group_id AND deleted = 0;
    END;

    PROCEDURE proc_delete
    (
        p_group_id IN it_groupinfo.id % TYPE,
        p_modified_by IN it_groupinfo.modified_by % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM it_groupinfo WHERE id = p_group_id AND deleted = 0;
        IF v_existed = 0 THEN
            p_result := -1122;
            RETURN;
        END IF;

        UPDATE it_groupinfo
        SET deleted = 1,
            modified_by = p_modified_by,
            modified_date = SYSDATE
        WHERE id = p_group_id;

        UPDATE it_group_user SET deleted = 1 WHERE ID_GROUP = p_group_id;
        UPDATE it_group_function SET deleted = 1 WHERE ID_GROUP = p_group_id;


        p_result := p_group_id;

    EXCEPTION WHEN OTHERS THEN
        p_result := -1121;
        RAISE;

    END;

    PROCEDURE proc_get_users_by_groupid
    (
        p_group_id IN it_group_user.id_group % TYPE,
        p_cursor OUT t_cursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT u.id AS id_user, u.staff_name, g.id AS id_group, g.NAME
        FROM it_group_user gu
        JOIN it_useronline u ON gu.id_user = u.id
        JOIN it_groupinfo g ON g.id = gu.id_group
        WHERE gu.id_group = p_group_id AND gu.deleted = 0 AND u.deleted = 0;
    END;

    PROCEDURE proc_add_user_to_group
    (
        p_user_id IN it_group_user.id_user % TYPE,
        p_group_id IN it_group_user.id_group % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
        v_groupUser_id NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed
        FROM it_group_user
        WHERE id_user = p_user_id AND id_group = p_group_id;

        IF v_existed > 0 THEN
            UPDATE it_group_user
            SET it_group_user.deleted = 0
            WHERE id_user = p_user_id AND id_group = p_group_id;
            p_result := 2;
        ELSE
            SELECT seq_group_user.NEXTVAL INTO v_groupUser_id FROM dual;
            INSERT INTO it_group_user
            (
                id, id_user, id_group, deleted
            )
            VALUES
            (
                v_groupUser_id, p_user_id, p_group_id, 0
            );
            p_result := 1;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        -- -1301
        RAISE;
    END;

    PROCEDURE proc_remove_user_to_group
    (
        p_user_id IN it_group_user.id_user % TYPE,
        p_group_id IN it_group_user.id_group % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed
        FROM it_group_user
        WHERE id_user = p_user_id AND id_group = p_group_id ;

        IF v_existed = 0 THEN
            p_result := -1322;
            RETURN;
        END IF;

        UPDATE it_group_user SET deleted = 1 WHERE id_user = p_user_id AND id_group = p_group_id;

        p_result := p_user_id;
    EXCEPTION WHEN OTHERS THEN
        -- -1321
        RAISE;
    END;

END;
/
