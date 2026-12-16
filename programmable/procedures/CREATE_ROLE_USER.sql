CREATE OR REPLACE PROCEDURE                             create_role_user(
       p_CODE in VARCHAR2  ,
       p_NHOM in VARCHAR2
        )

       is
        V_COUNT     NUMBER;
        V_ID        NUMBER;
        V_ID_NHOM   NUMBER;
        v_CODE      varchar2(20);
        v_NHOM      VARCHAR2 (100);


    begin

    v_CODE := upper(P_CODE);
    v_NHOM := upper(P_NHOM);
    pkg_log.LOGMSG('MA NV' || V_CODE );

    -- LAY ID CUA USER
        BEGIN

            SELECT ID INTO V_ID FROM useronline WHERE UPPER(STAFF_CODE) = V_CODE;
            pkg_log.LOGMSG('MA NV' || V_CODE );
        EXCEPTION
            WHEN OTHERS THEN
                RETURN;

        END;

     -- LAY ID CUA NHOM
        BEGIN
            SELECT ID INTO V_ID_NHOM FROM ts_groupinfo WHERE UPPER(NAME) = V_NHOM;
            pkg_log.LOGMSG('ts_groupinfo : NHOM' ||V_NHOM || ': MA NV' || V_CODE );
        EXCEPTION
            WHEN OTHERS THEN
                RETURN;

        END;
        -- INSERT QUYEN VAO BANG USER_GROUP

        BEGIN
            -- XOA TRUOC KHI CHAY, DE NEU CO CAP NHAT THI KO PHAI LAM NHIEU LAN
            DELETE TS_GROUP_USER WHERE ID_USER =  V_ID;

            INSERT INTO TS_GROUP_USER (ID,ID_USER,ID_GROUP,CREATEBY,CREATEDATE)
            VALUES (seq_ts_group_user.NEXTVAL,V_ID,V_ID_NHOM,'ADMIN@GMAIL.COM', TRUNC(SYSDATE)) ;
            pkg_log.LOGMSG('TS_GROUP_USER : ');
        EXCEPTION
            WHEN OTHERS THEN
                rollback;
                RETURN;

        END;

        -- INSERT QUYEN VAO BANG TS_USERFUNCTION
        BEGIN
            -- XOA TRUOC KHI CHAY, DE NEU CO CAP NHAT THI KO PHAI LAM NHIEU LAN
            DELETE TS_USERFUNCTION WHERE ID_USER =  V_ID AND ID_GROUP = V_ID_NHOM;

            INSERT INTO TS_USERFUNCTION (ID_USER,ID_FUNCTION,ID_GROUP,CREATED_BY,CREATED_DATE)
            (SELECT V_ID,ID_FUNCTION,ID_GROUP, CREATEBY, CREATEDATE  FROM TS_GROUP_FUNCTION
            WHERE ID_GROUP = V_ID_NHOM);

        EXCEPTION
            WHEN OTHERS THEN
                rollback;
                RETURN;

        END;

    commit;
    EXCEPTION
      WHEN OTHERS THEN
        --P_RETURN:=-1;
          PKG_LOG.LOGMSG('Do_Approve_customer TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
          ROLLBACK;
   END;
/
