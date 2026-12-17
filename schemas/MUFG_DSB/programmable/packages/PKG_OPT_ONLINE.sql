CREATE OR REPLACE PACKAGE               pkg_opt_online
    IS TYPE TCURSOR IS REF CURSOR;

    VERIFY_NEW NUMBER DEFAULT  0;
    VERIFY_CORRECT NUMBER DEFAULT  1;
    VERIFY_WRONG NUMBER DEFAULT  2;

    PROCEDURE PROC_REJECT_TRAN_OTP
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_CHECK_VERIFY_OTP
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_CHECK_VERIFY_OTP_NEW
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );

    PROCEDURE PROC_SAVE_LOG_VERIFY_OTP_NEW
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        p_status IN NUMBER,
        p_otp VARCHAR2,
        P_RETURN OUT NUMBER
    );


END;
/

CREATE OR REPLACE PACKAGE BODY               pkg_opt_online
IS
    PROCEDURE PROC_CHECK_VERIFY_OTP
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
        v_count NUMBER;
        v_NUMBER_INVALID_TRAN NUMBER;
        v_SYS_NUMBER_VERIFY_OTP_INVALID NUMBER DEFAULT 5;
    BEGIN

    pkg_log.LOGMSG('PROC_CHECK_VERIFY_OTP:' || p_tran_id); commit;

        SELECT COUNT(*) INTO v_count FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        IF v_count > 0 THEN
            SELECT TO_NUMBER(a.paramvalue) INTO v_SYS_NUMBER_VERIFY_OTP_INVALID FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        END IF;

        SELECT COUNT(*) INTO v_count FROM td_register_master_log a WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND status = VERIFY_WRONG AND deleted = 0;

        IF v_count > 0 THEN
            SELECT NUMBER_INVALID INTO v_NUMBER_INVALID_TRAN FROM
            (
                SELECT a.*, ROWNUM STT FROM
                (
                    SELECT NVL(NUMBER_INVALID,0) NUMBER_INVALID FROM td_register_master_log a
                    WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND status = VERIFY_WRONG AND deleted = 0
                    ORDER BY id DESC
                )a
            ) a WHERE a.STT = 1;
        END IF;

        IF v_NUMBER_INVALID_TRAN >= v_SYS_NUMBER_VERIFY_OTP_INVALID THEN
            P_RETURN := -200048;
        ELSE
            P_RETURN := 1;
        END IF;

    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
    END;

    PROCEDURE PROC_CHECK_VERIFY_OTP_NEW
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
        v_count NUMBER;
        v_NUMBER_INVALID_TRAN NUMBER;
        v_SYS_NUMBER_VERIFY_OTP_INVALID NUMBER DEFAULT 5;
        v_des VARCHAR2(500);
    BEGIN
        PKG_LOG.LOGMSG('PROC_CHECK_VERIFY_OTP_NEW, p_tran_id:' || p_tran_id); commit;
        SELECT COUNT(*) INTO v_count FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        IF v_count > 0 THEN
            SELECT TO_NUMBER(a.paramvalue) INTO v_SYS_NUMBER_VERIFY_OTP_INVALID FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        END IF;

        SELECT COUNT(*) INTO v_count FROM td_register_master_log a WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND status = VERIFY_WRONG AND deleted = 0;

        IF v_count > 0 THEN
            SELECT NUMBER_INVALID INTO v_NUMBER_INVALID_TRAN FROM
            (
                SELECT a.*, ROWNUM STT FROM
                (
                    SELECT NVL(NUMBER_INVALID,0) NUMBER_INVALID FROM td_register_master_log a
                    WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND status = VERIFY_WRONG AND deleted = 0
                    ORDER BY id DESC
                )a
            ) a WHERE a.STT = 1;
        END IF;

        IF v_NUMBER_INVALID_TRAN >= v_SYS_NUMBER_VERIFY_OTP_INVALID THEN

            SELECT COUNT(*) INTO v_count FROM deferror a WHERE a.errnum = '-200048';
            IF v_count > 0 THEN
                SELECT a.vn_errdesc INTO v_des FROM deferror a WHERE a.errnum = '-200048';

                P_RETURN_ERROR := '[-200048] Giao d?ch b? khóa vì b?n dã nh?p sai OTP ' || v_NUMBER_INVALID_TRAN || '/5 l?n. Vui lòng t?o l?i giao d?ch m?i ho?c duy?t giao d?ch b?ng user khác';
            ELSE
                P_RETURN_ERROR := '';
            END IF;

            P_RETURN := -200048;
        ELSE
            P_RETURN := 1;
            P_RETURN_ERROR := '';
        END IF;

         PKG_LOG.LOGMSG('PROC_CHECK_VERIFY_OTP_NEW, P_RETURN:' || P_RETURN); commit;

    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        P_RETURN_ERROR := '';
    END;

    PROCEDURE PROC_REJECT_TRAN_OTP
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
    BEGIN

        UPDATE td_register_master_log a SET LAST_APPROVE_DATE =  SYSDATE, deleted = 1
        WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND deleted = 0;

    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
    END;

    PROCEDURE PROC_SAVE_LOG_VERIFY_OTP_NEW
    (
        p_tran_id IN VARCHAR2,
        p_user_id IN VARCHAR2,
        p_status IN NUMBER,
        p_otp VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
        v_id NUMBER DEFAULT 0;
        v_NUMBER_INVALID NUMBER DEFAULT 0;
        v_count NUMBER;

        v_SYS_NUMBER_VERIFY_OTP_INVALID NUMBER DEFAULT 5;
    BEGIN

         pkg_log.LOGMSG('PROC_SAVE_LOG_VERIFY_OTP_NEW: p_tran_id ' || p_tran_id || ' p_user_id ' || p_user_id || ' p_status ' || p_status || ' p_otp ' || p_otp);
         commit;


        -- l?y s? l?n có th? verify sai (trong c?u hình)
        SELECT COUNT(*) INTO v_count FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        IF v_count > 0 THEN
            SELECT TO_NUMBER(a.paramvalue) INTO v_SYS_NUMBER_VERIFY_OTP_INVALID FROM sysparams a WHERE a.paramgrp = 'SYSTEM' AND a.paramname = 'NUMBER_VERIFY_OTP_INVALID';
        END IF;

        -- xem da co tran khác chua duy?t xong
        SELECT COUNT(*) INTO v_count FROM td_register_master_log a
        WHERE a.tran_id <> p_tran_id AND a.user_id = p_user_id AND status <> VERIFY_CORRECT AND deleted = 0 AND NVL(a.number_invalid,0) < v_SYS_NUMBER_VERIFY_OTP_INVALID;

        pkg_log.LOGMSG('------------p_tran_id ' || p_tran_id || ' p_user_id ' || p_user_id || ' p_status ' || p_status || ' v_count ' || v_count);

        IF v_count > 0 THEN
            P_RETURN := -200049;
            RETURN;
        END IF;

        pkg_log.logmsg('p_status = '||p_status);

        SELECT COUNT(*) INTO v_count FROM td_register_master_log a WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND deleted = 0;
        IF v_count > 0 THEN
            pkg_log.logmsg('v_count > 0');
            IF p_status = VERIFY_WRONG THEN
            pkg_log.logmsg('p_status = VERIFY_WRONG');
                SELECT NVL(NUMBER_INVALID,0) + 1 INTO v_NUMBER_INVALID FROM td_register_master_log a WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id AND deleted = 0;

                UPDATE td_register_master_log a SET a.status = p_status,  NUMBER_INVALID = v_NUMBER_INVALID, LAST_APPROVE_DATE =  SYSDATE
                WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id  AND deleted = 0;

            ELSIF p_status = VERIFY_CORRECT THEN
            pkg_log.logmsg('p_status = VERIFY_CORRECT');
                UPDATE td_register_master_log a SET a.status = p_status, LAST_APPROVE_DATE =  SYSDATE , deleted = 1
                WHERE a.tran_id = p_tran_id AND a.user_id = p_user_id  AND deleted = 0;

                UPDATE td_register_master a SET a.char02 = p_otp WHERE a.id = p_tran_id;
            END IF;

        ELSE  -- n?u duy?t l?n d?u
            pkg_log.logmsg('p_status = VERIFY_NEW_1');
            -- n?u chua có b?n ghi
            IF p_status = VERIFY_NEW THEN
            pkg_log.logmsg('p_status = VERIFY_NEW_2');
                v_NUMBER_INVALID := 0;
            END IF;

            SELECT seq_td_register_master_log.NEXTVAL INTO v_id FROM dual;

            INSERT INTO td_register_master_log(id, TRAN_ID, user_id, LAST_APPROVE_DATE, status, NUMBER_INVALID, deleted)
            VALUES (v_id, p_tran_id, p_user_id, SYSDATE, p_status, v_NUMBER_INVALID, 0);

        END IF;

        P_RETURN := 1;

    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
    END;

END;
/
