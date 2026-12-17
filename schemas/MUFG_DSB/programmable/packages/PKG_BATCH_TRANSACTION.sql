CREATE OR REPLACE PACKAGE pkg_batch_transaction
  IS

   PROCEDURE PROC_INSERT_BATCH_TRANSACTION(
    P_FILENAME IN NVARCHAR2,
    P_USERID IN NUMBER,
    P_BATCH_ID OUT NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_APPROVE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_UNDO_APPROVE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_REJECT_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_DELETE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_UPDATE_DESCRIPTION(
    P_DESCRIPTION IN NVARCHAR2,
    P_BATCHID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT NVARCHAR2
   );

   PROCEDURE PROC_GET_CREATE_APPROVE_USER(
    P_BATCHID IN VARCHAR2,
    P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
    P_CURSOR OUT PKG_COMMON.TCURSOR
   );

   PROCEDURE proc_delete_td_register_master_log(
        P_TRAN_ID IN NUMBER
    );
END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_batch_transaction
IS
   PROCEDURE PROC_INSERT_BATCH_TRANSACTION(
    P_FILENAME IN NVARCHAR2,
    P_USERID IN NUMBER,
    P_BATCH_ID OUT NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   )
    IS
     v_auto_id NUMBER DEFAULT 0;
     v_username VARCHAR2(100);
     v_cifno VARCHAR2(50);
     V_BUSDATE DATE := F_BUSDATE;
     V_TLTXCD NUMBER := 9999;
   BEGIN
        pkg_log.logmsg('P_FILENAME: ' || P_FILENAME ||
                        ', P_USERID: ' || P_USERID ||
                        ', P_BATCH_ID: ' || P_USERID);
        -- get username
        SELECT a.username INTO v_username FROM useronline a WHERE a.id = P_USERID AND a.deleted = 0;
        IF v_username IS NULL THEN
            p_return := -1;
            P_RETURN_ERROR := 'Không tìm thấy user trong DB';
            PKG_LOG.LOGMSG('Không tìm thấy user trong DB') ;
            RETURN;
        END IF;

        SELECT a.cifno INTO v_cifno
        FROM useronline a
        WHERE a.id =  P_USERID  --a.username = v_username
        AND a.deleted = 0;

        IF v_cifno IS NULL THEN
            p_return := -1;
            P_RETURN_ERROR := 'Không tìm thấy cifno của user';
            PKG_LOG.LOGMSG('Không tìm thấy cifno của user') ;
            RETURN;
        END IF;

       --SELECT fa_transaction_batch_seq.NEXTVAL INTO v_auto_id FROM dual;  SEQ_TD_REGISTER_MASTER.NEXTVAL
       SELECT seq_td_register_master.NEXTVAL INTO v_auto_id FROM dual;

       INSERT INTO fa_transaction_batch(id, filename, created_by, created_date, cifno, txnum)
       VALUES(v_auto_id, P_FILENAME, TO_CHAR(P_USERID), SYSDATE(), v_cifno, v_auto_id);

       P_BATCH_ID := v_auto_id;
       pkg_log.logmsg('JDFLKCMWLC: ' || v_auto_id);

       -- Them giao dich td_register_master
       SELECT SEQ_TD_REGISTER_MASTER.NEXTVAL INTO v_auto_id FROM DUAL;
       INSERT INTO TD_REGISTER_MASTER
       (
            ID, CIFNO, TLTXCD, BUSDATE, CREATED_DATE, CREATED_BY,    TD_TXDESC,  TD_STATUS, DELETED
       )
       VALUES
       (
            v_auto_id,  V_CIFNO, V_TLTXCD, V_BUSDATE, SYSDATE, P_USERID, 'Import dữ liệu từ file Excel', 'N', 0
       );
       P_RETURN := 0;
       P_RETURN_ERROR := 'Them moi thanh cong';
       COMMIT;
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := 'Loi khong xac dinh';
       PKG_LOG.LOGMSG('@@@TEST TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_APPROVE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   )
    IS
        v_count NUMBER DEFAULT 0;
        v_status VARCHAR2(10);
   BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Khong tim thay ban ghi';
            RETURN;
        END IF;

        SELECT a.status INTO v_status
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_status <> 'N' THEN
            p_return := -1;
            P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
        END IF;
        -- end validate

        UPDATE
            fa_transaction_batch a
                SET a.status = 'A',
                a.approved_by = P_USERID,
                a.approved_date = SYSDATE
        WHERE a.id = P_BATCHID AND a.deleted = 0;

        p_return := 0;
        P_RETURN_ERROR := 'Duyệt thành công';
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := 'Lỗi không xác định';
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_UNDO_APPROVE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   )
    IS
        v_count NUMBER DEFAULT 0;
        v_status VARCHAR2(10);
   BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Khong tim thay ban ghi';
            RETURN;
        END IF;

        SELECT a.status INTO v_status
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_status <> 'N' THEN
            p_return := -1;
            P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
        END IF;
        -- end validate

        UPDATE
            fa_transaction_batch a
                SET a.status = 'N',
                a.approved_by = P_USERID,
                a.approved_date = SYSDATE
        WHERE a.id = P_BATCHID AND a.deleted = 0;

        p_return := 0;
        P_RETURN_ERROR := 'Duyệt thành công';
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := 'Lỗi không xác định';
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_REJECT_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   )
    IS
        v_count NUMBER DEFAULT 0;
        v_status VARCHAR2(10);
   BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy bản ghi';
            RETURN;
        END IF;

        SELECT a.status INTO v_status
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_status <> 'N' THEN
            p_return := -1;
            P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
        END IF;
        -- end validate

        UPDATE fa_transaction_batch a
            SET
                a.status = 'R',
                a.rejected_by = P_USERID,
                a.rejected_date = SYSDATE
        WHERE a.id = P_BATCHID AND a.deleted = 0;

        proc_delete_td_register_master_log(P_BATCHID);

        p_return := 0;
        P_RETURN_ERROR := 'Từ chối thành công';
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := 'Lỗi không xác định';
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_DELETE_BATCH_TRANSACTION(
    P_BATCHID IN NUMBER,
    P_USERID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
   )
    IS
        v_count NUMBER DEFAULT 0;
        v_status VARCHAR2(10);
   BEGIN
        -- begin validate
        SELECT COUNT(1) INTO v_count
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy bản ghi';
            RETURN;
        END IF;

        SELECT a.status INTO v_status
        FROM fa_transaction_batch a
        WHERE a.deleted = 0 AND a.id = P_BATCHID;

        IF v_status NOT IN ('R','N') THEN
            p_return := -1;
            P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
        END IF;
        -- end validate

        UPDATE fa_transaction_batch a SET a.deleted = 1 WHERE a.id = P_BATCHID AND a.deleted = 0;

        proc_delete_td_register_master_log(P_BATCHID);

        p_return := 0;
        P_RETURN_ERROR := 'Xoá bản ghi thành công';
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := 'Lỗi không xác định';
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_UPDATE_DESCRIPTION(
    P_DESCRIPTION IN NVARCHAR2,
    P_BATCHID IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT NVARCHAR2
   )
    IS
        v_count NUMBER DEFAULT 0;
        v_status VARCHAR2(10);
   BEGIN
        pkg_log.logmsg('P_DESCRIPTION: ' || P_DESCRIPTION ||
                        'P_BATCHID: ' || P_BATCHID);

        SELECT COUNT(1) INTO v_count FROM fa_transaction_batch a WHERE a.id = P_BATCHID AND a.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy bản ghi';
        END IF;

        UPDATE fa_transaction_batch a
        	SET a.description = P_DESCRIPTION
        WHERE a.id = P_BATCHID
        	AND a.deleted = 0;

        p_return := 0;
        P_RETURN_ERROR := '';
   EXCEPTION WHEN OTHERS THEN
       P_RETURN := -1;
       P_RETURN_ERROR := '';
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       ROLLBACK;
   END;

   PROCEDURE PROC_GET_CREATE_APPROVE_USER(
    P_BATCHID IN VARCHAR2,
    P_PURPOSE IN VARCHAR2 DEFAULT 'V', -- V: VIEW ON CUSTODY SCREEN, P: PUSH TO FA
    P_CURSOR OUT PKG_COMMON.TCURSOR
   )
   IS
   BEGIN
    IF P_PURPOSE = 'V' THEN
        OPEN P_CURSOR FOR SELECT * FROM (
        SELECT
            b.username AS Created_By_Name,
            c.username AS Approved_By_Name,
            a.id AS batchid
        FROM fa_transaction_batch a
        LEFT JOIN useronline b ON a.created_by = b.id
        LEFT JOIN useronline c ON a.approved_by = c.id
        WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
    ELSIF P_PURPOSE = 'P' THEN
        OPEN P_CURSOR FOR SELECT * FROM (
        SELECT
            b.username AS Created_By_Name,
            c.username AS Approved_By_Name,
            a.id AS batchid
        FROM fa_transaction_batch a
        LEFT JOIN useronline b ON a.created_by = b.id
        LEFT JOIN useronline c ON a.approved_by = c.id
        WHERE a.deleted = 0) WHERE BATCHID = P_BATCHID;
    END IF;

   EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   END;

    -- Case: KH chưa xác nhận OTP vội, đổi ý muốn huỷ duyệt hoặc xoá, thì xoá gd trong bảng td_log đi
    PROCEDURE proc_delete_td_register_master_log(
        P_TRAN_ID IN NUMBER
    )
    IS
        v_count NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(1) INTO v_count
        FROM td_register_master_log a
        WHERE a.tran_id = P_TRAN_ID
        	AND a.deleted = 0;

        IF v_count = 0 THEN
            RETURN;
        END IF;

        UPDATE td_register_master_log a
            SET a.deleted = 1
        WHERE a.tran_id = P_TRAN_ID
        	AND a.deleted = 0;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END proc_delete_td_register_master_log;
END;
/
