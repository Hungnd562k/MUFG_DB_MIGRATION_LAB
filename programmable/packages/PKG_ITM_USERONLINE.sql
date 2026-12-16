CREATE OR REPLACE PACKAGE               pkg_itm_useronline
  IS type tcursor is ref cursor;

    PROCEDURE proc_insert
    (
        p_staff_name IN it_useronline.staff_name % TYPE,
        p_position IN it_useronline.position % TYPE,
        p_phone IN it_useronline.phone % TYPE,
        p_email IN it_useronline.email % TYPE,
        p_username IN it_useronline.username % TYPE,
        p_password IN it_useronline.PASSWORD % TYPE,
        p_actype IN it_useronline.actype % TYPE,
        p_is_active IN it_useronline.is_active % TYPE,
        p_created_by IN it_useronline.createby % TYPE,
        p_created_date IN it_useronline.createdate % TYPE,

        p_result OUT NUMBER
    );

    PROCEDURE proc_edit
    (
        p_id IN it_useronline.id % TYPE,
        p_staff_name IN it_useronline.staff_name % TYPE,
        p_position IN it_useronline.position % TYPE,
        p_phone IN it_useronline.phone % TYPE,
        p_email IN it_useronline.email % TYPE,
        p_actype IN it_useronline.actype % TYPE,
        p_is_active IN it_useronline.is_active % TYPE,
        p_modifiedby IN it_useronline.modifiedby % TYPE,

        p_result OUT NUMBER
    );

    PROCEDURE proc_delete
    (
    p_id IN it_useronline.id % TYPE,
    p_modifiedby IN it_useronline.modifiedby % TYPE,
    p_result OUT NUMBER
    );

    PROCEDURE proc_GetById
    (
         p_id IN it_useronline.id % TYPE,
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

    PROCEDURE PROC_LOGIN
    (
         P_USERNAME IN VARCHAR2,
         P_PASSWORD IN VARCHAR2,
         P_CURSOR OUT tcursor
    );

    PROCEDURE proc_signIn
    (
         p_username IN VARCHAR2,
         p_password IN VARCHAR2,
         p_cursor OUT tcursor
    );
    PROCEDURE proc_newUser
    (
         p_username IN VARCHAR2,
         p_password IN VARCHAR2,

         p_result OUT NUMBER
    );
END; -- Package spec;
/

CREATE OR REPLACE PACKAGE BODY               pkg_itm_useronline
IS

    PROCEDURE proc_insert
    (
        p_staff_name IN it_useronline.staff_name % TYPE,
        p_position IN it_useronline.position % TYPE,
        p_phone IN it_useronline.phone % TYPE,
        p_email IN it_useronline.email % TYPE,
        p_username IN it_useronline.username % TYPE,
        p_password IN it_useronline.PASSWORD % TYPE,
        p_actype IN it_useronline.actype % TYPE,
        p_is_active IN it_useronline.is_active % TYPE,
        p_created_by IN it_useronline.createby % TYPE,
        p_created_date IN it_useronline.createdate % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_id NUMBER;
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM it_useronline WHERE UPPER(username) = UPPER(p_username) AND deleted = 0;
        IF v_existed > 0 THEN
            p_result := -1002;
            RETURN;
        END IF;

        SELECT seq_useronline_id.NEXTVAL INTO v_id FROM dual;

        INSERT INTO it_useronline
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
        p_id IN it_useronline.id % TYPE,
        p_staff_name IN it_useronline.staff_name % TYPE,
        p_position IN it_useronline.position % TYPE,
        p_phone IN it_useronline.phone % TYPE,
        p_email IN it_useronline.email % TYPE,
        p_actype IN it_useronline.actype % TYPE,
        p_is_active IN it_useronline.is_active % TYPE,
        p_modifiedby IN it_useronline.modifiedby % TYPE,

        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM it_useronline WHERE id = p_id AND deleted = 0;
        IF v_existed <> 1 THEN
            p_result := -1012;
            RETURN;
        END IF;

        UPDATE it_useronline SET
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
        p_id IN it_useronline.id % TYPE,
        p_modifiedby IN it_useronline.modifiedby % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(*) INTO v_existed FROM it_useronline WHERE id = p_id AND deleted = 0;
        IF v_existed <> 1 THEN
            p_result := -1022;
            RETURN;
        END IF;

        UPDATE it_useronline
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
         p_id IN it_useronline.id % TYPE,
         p_cursor OUT tcursor
    )
    IS
    BEGIN
         OPEN p_cursor FOR
         SELECT * FROM it_useronline
         WHERE id = p_id AND deleted = 0 ;

    END;

    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM it_useronline
         WHERE deleted = 0;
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
        SELECT * FROM it_useronline a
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

    PROCEDURE PROC_LOGIN
    (
         P_USERNAME IN VARCHAR2,
         P_PASSWORD IN VARCHAR2,
         P_CURSOR OUT tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM it_useronline A
        WHERE UPPER(A.USERNAME) =  UPPER(P_USERNAME) AND A.PASSWORD = P_PASSWORD;
    END;

    PROCEDURE proc_signIn
    (
         p_username IN VARCHAR2,
         p_password IN VARCHAR2,
         p_cursor OUT tcursor
    )
    IS
        v_md5_hash VARCHAR2(200);
    BEGIN
        v_md5_hash := hash_sha256(UPPER(p_username) || p_password);
        OPEN p_cursor FOR SELECT * FROM it_useronline a
        WHERE UPPER(a.username) =  UPPER(p_username) AND a.password = v_md5_hash;
    END;

    PROCEDURE proc_newUser
    (
         p_username IN VARCHAR2,
         p_password IN VARCHAR2,
         p_result OUT NUMBER
    )
    IS
        v_md5_hash VARCHAR2(200);
        v_id NUMBER;
    BEGIN
        v_md5_hash := hash_sha256(UPPER(p_username) || p_password);
        SELECT seq_useronline_id.NEXTVAL INTO v_id FROM dual;
        INSERT INTO it_useronline
        (
            id, username, password
        )
        VALUES
        (
            v_id, p_username, v_md5_hash
        );
        p_result := v_id;
    END;
END;
/
