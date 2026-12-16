CREATE OR REPLACE PACKAGE pkg_itm_group_functions
IS type tcursor is ref cursor;

    PROCEDURE proc_GetFunctionByGroupId
    (
        p_group_id IN NUMBER,
        p_cursor OUT tcursor
    );

   /* PROCEDURE proc_DeleteFunctionFromGroup
    (
        p_groupId IN NUMBER,
        p_return OUT NUMBER
    ); */

    PROCEDURE proc_SetupFunctionToGroup
    (
        p_groupId IN NUMBER,
        p_functionId IN NUMBER,
        p_return OUT NUMBER
    );

    PROCEDURE proc_getMenu
    (
        p_cursor out tcursor
    );

 /*   PROCEDURE proc_add_function_to_group
    (
        p_group_id IN it_group_function.id_group % TYPE,
        p_function_id IN it_group_function.id_function % TYPE,
        p_created_by IN it_group_function.createby % TYPE,
        p_created_date IN it_group_function.createdate % TYPE,
        p_result OUT NUMBER
    ); */

    PROCEDURE proc_remove_functions_in_group
    (
        p_group_id IN it_group_function.id_group % TYPE,
        p_result OUT NUMBER
    );


END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_itm_group_functions
IS

    PROCEDURE proc_GetFunctionByGroupId
    (
        p_group_id IN NUMBER,
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT f.*, CASE WHEN gf.ID_FUNCTION IS NULL THEN 0 ELSE 1 END AS added_to_group
        FROM it_functions f
        LEFT JOIN it_group_function gf ON gf.ID_FUNCTION = f.id AND gf.ID_GROUP = p_group_id
        WHERE f.deleted = 0 AND f.fun_type <> '0';

        EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;
/*
    PROCEDURE proc_DeleteFunctionFromGroup
    (
        p_groupId IN NUMBER,
        p_return OUT NUMBER
    )
    IS
    BEGIN
        p_return:=-1;
        DELETE FROM it_group_function a WHERE a.id_group = p_groupId;
        p_return:= 1;
        EXCEPTION
        WHEN OTHERS THEN
            p_return:=-1;
        RAISE;
    END;
*/
    PROCEDURE proc_SetupFunctionToGroup
    (
        p_groupId IN NUMBER,
        p_functionId IN NUMBER,
        p_return OUT NUMBER
    )
    IS
    BEGIN
        p_return:=-1;
        INSERT INTO it_group_function a (a.id_group, a.id_function) VALUES (p_groupId, p_functionId);
        p_return:=1;
        EXCEPTION
        WHEN OTHERS THEN
            p_return:=-1;
        RAISE;
    END;


    PROCEDURE proc_getMenu
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from it_menuinfo WHERE deleted = 0;
    END;

/*
    PROCEDURE proc_add_function_to_group
    (
        p_group_id IN it_group_function.id_group % TYPE,
        p_function_id IN it_group_function.id_function % TYPE,
        p_created_by IN it_group_function.createby % TYPE,
        p_created_date IN it_group_function.createdate % TYPE,
        p_result OUT NUMBER
    )
    IS
        v_existed NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_existed
        FROM it_group_function WHERE id_group = p_group_id AND id_function = p_function_id;

        IF v_existed > 0 THEN
            p_result := -1402;
            RETURN;
        END IF;

        INSERT INTO it_group_function
        (
            id_group, id_function, createby, createdate
        )
        VALUES
        (
            p_group_id, p_function_id, p_created_by, p_created_date
        );

        p_result := 1;
    EXCEPTION WHEN OTHERS THEN
        p_result := -1401;
        RAISE;
    END;
*/
    PROCEDURE proc_remove_functions_in_group
    (
        p_group_id IN it_group_function.id_group % TYPE,
        p_result OUT NUMBER
    )
    IS
    BEGIN
        DELETE FROM it_group_function WHERE id_group = p_group_id;
        p_result := 1;
    EXCEPTION WHEN OTHERS THEN
        p_result := -1421;
        RAISE;
    END;
END;
/
