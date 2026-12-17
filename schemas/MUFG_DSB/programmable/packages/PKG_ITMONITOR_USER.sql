CREATE OR REPLACE PACKAGE pkg_itmonitor_user
  IS type tcursor is ref cursor;

    PROCEDURE proc_insert
    (
        p_staff_name IN useronline.staff_name % TYPE,
        p_position IN useronline.position % TYPE,
        p_phone IN useronline.phone % TYPE,
        p_email IN useronline.email % TYPE,
        p_username IN useronline.username % TYPE,
        p_password IN useronline.PASSWORD % TYPE,
        p_actype IN useronline.actype % TYPE,
        p_is_active IN useronline.is_active % TYPE,
        p_created_by IN useronline.createby % TYPE,
        p_created_date IN useronline.createdate % TYPE,

        p_result OUT NUMBER
    );

    PROCEDURE proc_edit
    (
        p_id IN useronline.id % TYPE,
        p_staff_name IN useronline.staff_name % TYPE,
        p_position IN useronline.position % TYPE,
        p_phone IN useronline.phone % TYPE,
        p_email IN useronline.email % TYPE,
        p_actype IN useronline.actype % TYPE,
        p_is_active IN useronline.is_active % TYPE,
        p_modifiedby IN useronline.modifiedby % TYPE,

        p_result OUT NUMBER
    );

    PROCEDURE proc_delete
    (
    p_id IN useronline.id % TYPE,
    p_modifiedby IN useronline.modifiedby % TYPE,
    p_result OUT NUMBER
    );

    PROCEDURE proc_GetById
    (
         p_id IN useronline.id % TYPE,
         p_cursor OUT tcursor
    );

    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    );

    PROCEDURE proc_search
    (
        p_staff_name IN VARCHAR2,
        p_position IN VARCHAR2,
        p_email IN VARCHAR2,
        p_startrow IN NUMBER,
        p_endrow IN NUMBER,
        p_total_record OUT NUMBER,
        p_cursor OUT tcursor
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_itmonitor_user
IS

    PROCEDURE proc_insert
    (
        p_staff_name IN useronline.staff_name % TYPE,
        p_position IN useronline.position % TYPE,
        p_phone IN useronline.phone % TYPE,
        p_email IN useronline.email % TYPE,
        p_username IN useronline.username % TYPE,
        p_password IN useronline.PASSWORD % TYPE,
        p_actype IN useronline.actype % TYPE,
        p_is_active IN useronline.is_active % TYPE,
        p_created_by IN useronline.createby % TYPE,
        p_created_date IN useronline.createdate % TYPE,

        p_result OUT NUMBER
    )
    IS
        v_id NUMBER;
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM useronline WHERE UPPER(username) = UPPER(p_username) AND deleted = 0;
        IF v_existed > 0 THEN
            p_result := -1002;
            RETURN;
        END IF;

        SELECT seq_useronline_id.NEXTVAL INTO v_id FROM dual;

        INSERT INTO useronline
        (
            id, staff_name, position, phone, email, username,
            PASSWORD, actype, is_active, createby, createdate, deleted
        )
        VALUES
        (
            v_id, p_staff_name, p_position, p_phone, p_email, p_username,
            p_password, p_actype, p_is_active, p_created_by, p_created_date, 0

        );
        p_result := v_id;
    EXCEPTION WHEN OTHERS THEN
        p_result := -1001;
        RAISE;
    END;

    PROCEDURE proc_edit
    (
        p_id IN useronline.id % TYPE,
        p_staff_name IN useronline.staff_name % TYPE,
        p_position IN useronline.position % TYPE,
        p_phone IN useronline.phone % TYPE,
        p_email IN useronline.email % TYPE,
        p_actype IN useronline.actype % TYPE,
        p_is_active IN useronline.is_active % TYPE,
        p_modifiedby IN useronline.modifiedby % TYPE,

        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM useronline WHERE id = p_id AND deleted = 0;
        IF v_existed <> 1 THEN
            p_result := -1012;
            RETURN;
        END IF;

        UPDATE useronline SET
            staff_name = p_staff_name,
            position = p_position,
            phone = p_phone,
            email = p_email,
            actype = p_actype,
            is_active = p_is_active,
            modifiedby = p_modifiedby,
            modifieddate = SYSDATE
        WHERE id = p_id;

        p_result := p_id;

        commit;
    EXCEPTION WHEN OTHERS THEN
        p_result := -1011;
        RAISE;
    END;

    PROCEDURE proc_delete
    (
        p_id IN useronline.id % TYPE,
        p_modifiedby IN useronline.modifiedby % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM useronline WHERE id = p_id AND deleted = 0;
        IF v_existed <> 1 THEN
            p_result := -1022;
            RETURN;
        END IF;

        UPDATE useronline
        SET deleted = 1,
            modifiedby = p_modifiedby,
            modifieddate = SYSDATE
        WHERE id = p_id AND deleted = 0;

        p_result := p_id;

    EXCEPTION WHEN OTHERS THEN
        p_result := -1021;
        RAISE;
    END;

    PROCEDURE proc_GetById
    (
         p_id IN useronline.id % TYPE,
         p_cursor OUT tcursor
    )
    IS
    BEGIN
         OPEN p_cursor FOR
         SELECT * FROM useronline
         WHERE id = p_id AND deleted = 0 ;

    END;

    PROCEDURE proc_getall

    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from useronline WHERE deleted = 0;
    END;

    PROCEDURE proc_search
    (
        p_staff_name IN VARCHAR2,
        p_position IN VARCHAR2,
        p_email IN VARCHAR2,
        p_startrow IN NUMBER,
        p_endrow IN NUMBER,
        p_total_record OUT NUMBER,
        p_cursor OUT tcursor
    )
    IS
        v_sql varchar2(32000);
        v_cond varchar2(32000);
        v_sql_total VARCHAR2(32000) DEFAULT '';
        v_orderby varchar2(32000);
    BEGIN

        if LENGTH(p_staff_name) > 0 then
            v_cond := v_cond || ' AND upper(a.staff_name) LIKE ''%'' || UPPER(cd.p_staff_name) || ''%'' ';
        end if;

        if LENGTH(p_position) > 0 then
            v_cond := v_cond || ' AND upper(a.position) LIKE ''%'' || UPPER(cd.p_position) || ''%'' ';
        end if;

        if LENGTH(p_email) > 0 then
            v_cond := v_cond || ' AND upper(a.email) LIKE ''%'' || UPPER(cd.p_email) || ''%'' ';
        end if;
        v_orderby := ' ORDER BY id DESC';

        v_sql := '
        WITH tbcond AS (
            SELECT :p_staff_name AS p_staff_name, :p_position AS p_position, :p_email AS p_email
            FROM dual
        )
        SELECT * FROM useronline a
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
        USING p_staff_name, p_position, p_email;

        OPEN p_cursor FOR v_sql
        USING p_staff_name, p_position, p_email, p_startrow, p_endrow;
    END;
END;
/
