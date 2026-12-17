CREATE OR REPLACE PACKAGE PKG_VCBGATEWAY
  IS
   type tcursor is ref cursor;
   --- //////////// START Cac thu tuc xu ly voi VCB_KEYS
   PROCEDURE proc_vcb_keys_getlist(p_cursor OUT tcursor);

   PROCEDURE proc_vcb_keys_update
   (
         p_keyname IN vcb_keys.keyname % TYPE,
         p_keyvalue IN vcb_keys.keyvalue % TYPE,
         p_updatedby IN vcb_keys.updatedby % TYPE,
         p_updatedon IN vcb_keys.updatedon % TYPE,
         p_return OUT NUMBER
   );

   --- //////////// END Cac thu tuc xu ly voi VCB_KEYS

   --- //////////// START Cac thu tuc xu ly voi VCB_TRANS
   PROCEDURE proc_vcb_trans_insert
   (
         p_apicode IN vcb_trans.apicode % TYPE,
         p_apipath IN vcb_trans.apipath % TYPE,
         p_tranid IN vcb_trans.tranid % TYPE,
         p_transactionno IN vcb_trans.transactionno % TYPE,
         p_transactiontype IN vcb_trans.transactiontype % TYPE,
         p_transactiondate IN vcb_trans.transactiondate % TYPE,
         p_accountno IN vcb_trans.accountno % TYPE,
         p_rawdatarequest IN vcb_trans.rawdatarequest % TYPE,
         p_status IN vcb_trans.status % TYPE,
         p_createdby IN vcb_trans.createdby % TYPE,
         p_createdon IN vcb_trans.createdon % TYPE,
         p_return OUT NUMBER
   );

   PROCEDURE proc_vcb_trans_update
   (
         p_tranid IN vcb_trans.tranid % TYPE,
         p_status IN vcb_trans.status % TYPE,
         p_updatedby IN vcb_trans.updatedby % TYPE,
         p_updatedon IN vcb_trans.updatedon % TYPE,
         p_return OUT NUMBER
   );

   PROCEDURE proc_vcb_trans_get_tranid
   (
        p_tranid IN vcb_trans.tranid % TYPE,
        p_cursor OUT tcursor
   );
   PROCEDURE  proc_vcb_trans_check_duplicate
    (
         p_tranid IN vcb_trans.tranid % TYPE,
         p_result out number
    );
   PROCEDURE proc_vcb_trans_auto_request
   (
        p_cursor OUT tcursor
   );
--1.End
--- //////////// END Cac thu tuc xu ly voi VCB_TRANS


--- //////////// START Cac thu tuc xu ly voi VCB_MESSAGE
--1.Insert
PROCEDURE proc_vcb_message_insert
(
     p_tranid IN vcb_message.tranid % TYPE,
     p_apicode IN vcb_message.apicode % TYPE,
     p_apipath IN vcb_message.apipath % TYPE,
     p_receivetime IN vcb_message.receivetime % TYPE,
     p_requesttime IN vcb_message.requesttime % TYPE,
     p_requestdata IN vcb_message.requestdata % TYPE,
     p_responsetime IN vcb_message.responsetime % TYPE,
     p_responsedata IN vcb_message.responsedata % TYPE,
     p_createdby IN vcb_message.createdby % TYPE,
     p_createdon IN vcb_message.createdon % TYPE,

     p_reserrorcode IN vcb_trans.reserrorcode % TYPE,
     p_reserrordesc IN vcb_trans.reserrordesc % TYPE,
     p_restransactiondate IN vcb_trans.restransactiondate % TYPE,
     p_resresult IN vcb_trans.resresult % TYPE,
     p_updatedby IN vcb_trans.updatedby % TYPE,
     p_updatedon IN vcb_trans.updatedon % TYPE,
     p_status IN vcb_trans.status % TYPE,

     p_return OUT NUMBER
);
--1.End
--- //////////// END Cac thu tuc xu ly voi VCB_MESSAGE

END;
/

CREATE OR REPLACE PACKAGE BODY PKG_VCBGATEWAY
IS
    --- //////////// Cac thu tuc xu ly voi VCB_KEYS
    PROCEDURE proc_vcb_keys_getlist
    (
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM vcb_keys;
    END proc_vcb_keys_getlist;

    PROCEDURE proc_vcb_keys_update
   (
         p_keyname IN vcb_keys.keyname % TYPE,
         p_keyvalue IN vcb_keys.keyvalue % TYPE,
         p_updatedby IN vcb_keys.updatedby % TYPE,
         p_updatedon IN vcb_keys.updatedon % TYPE,
         p_return OUT NUMBER
   )
    IS
    BEGIN
        p_return:=-1;
        UPDATE vcb_keys SET
            keyvalue=p_keyvalue,
            updatedby = p_updatedby,
            updatedon = p_updatedon
        WHERE keyname = p_keyname;
       p_return := 1;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        p_return := -1;
        RAISE;
    END proc_vcb_keys_update;

    --- //////////// Cac thu tuc xu ly voi VCB_KEYS

    --- //////////// START Cac thu tuc xu ly voi VCB_TRANS
    PROCEDURE Proc_Vcb_Trans_Insert
    (
        p_apicode IN vcb_trans.apicode % TYPE,
        p_apipath IN vcb_trans.apipath % TYPE,
        p_tranid IN vcb_trans.tranid % TYPE,
        p_transactionno IN vcb_trans.transactionno % TYPE,
        p_transactiontype IN vcb_trans.transactiontype % TYPE,
        p_transactiondate IN vcb_trans.transactiondate % TYPE,
        p_accountno IN vcb_trans.accountno % TYPE,
        p_rawdatarequest IN vcb_trans.rawdatarequest % TYPE,
        p_status IN vcb_trans.status % TYPE,
        p_createdby IN vcb_trans.createdby % TYPE,
        p_createdon IN vcb_trans.createdon % TYPE,
        p_return OUT NUMBER
    )
    IS
        v_id NUMBER;
    BEGIN

        p_return:=-1;

        SELECT seq_vcb_trans.nextval INTO v_id FROM dual;
        INSERT INTO vcb_trans
        (
            autoid, apicode, apipath, transactionno, transactiontype, transactiondate, accountno, rawdatarequest, status, createdby, createdon

        )
        VALUES
        (
            v_id, p_apicode, p_apipath, p_transactionno, p_transactiontype, p_transactiondate, p_accountno, p_rawdatarequest, p_status, p_createdby, p_createdon

        );


       p_return := 1;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        p_return := -1;
        RAISE;
    END Proc_Vcb_Trans_Insert;

    PROCEDURE proc_vcb_trans_update
   (
         p_tranid IN vcb_trans.tranid % TYPE,
         p_status IN vcb_trans.status % TYPE,
         p_updatedby IN vcb_trans.updatedby % TYPE,
         p_updatedon IN vcb_trans.updatedon % TYPE,
         p_return OUT NUMBER
   )
   IS
    BEGIN

        p_return:=-1;

         UPDATE vcb_trans SET
            status=p_status,
            updatedby = p_updatedby,
            updatedon = p_updatedon
        WHERE tranid = p_tranid;
       p_return := 1;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        p_return := -1;
        RAISE;
    END proc_vcb_trans_update;

    PROCEDURE proc_vcb_trans_get_tranid
   (
        p_tranid IN vcb_trans.tranid % TYPE,
        p_cursor OUT tcursor
   )
   IS
    BEGIN
        OPEN p_cursor FOR SELECT * FROM vcb_trans where tranid=p_tranid;
    END proc_vcb_trans_get_tranid;

    PROCEDURE  proc_vcb_trans_check_duplicate
    (
         p_tranid IN VCB_TRANS.tranid % TYPE,
         p_result out number
    )
    IS
        v_count number;
    BEGIN
        p_result := 0;
        SELECT COUNT (*) INTO v_count FROM vcb_trans a WHERE a.tranid = p_tranid and a.status not in(100,104); -- m?i t?o ch?a g?i sang vcb va g?i sang vcb error
        IF v_count > 0 THEN
            p_result := 1;
        END IF;
        return;
    END proc_vcb_trans_check_duplicate;

   PROCEDURE proc_vcb_trans_auto_request
   (
        p_cursor OUT tcursor
   )
   IS
    BEGIN
        OPEN p_cursor FOR SELECT a.* FROM vcb_trans a where a.apicode='API05' and a.status in (102,1,2,3);
    END proc_vcb_trans_auto_request;
    --- //////////// END Cac thu tuc xu ly voi VCB_TRANS

    --- //////////// START Cac thu tuc xu ly voi VCB_MESSAGE
    PROCEDURE proc_vcb_message_insert
    (
         p_tranid IN vcb_message.tranid % TYPE,
         p_apicode IN vcb_message.apicode % TYPE,
         p_apipath IN vcb_message.apipath % TYPE,
         p_receivetime IN vcb_message.receivetime % TYPE,
         p_requesttime IN vcb_message.requesttime % TYPE,
         p_requestdata IN vcb_message.requestdata % TYPE,
         p_responsetime IN vcb_message.responsetime % TYPE,
         p_responsedata IN vcb_message.responsedata % TYPE,
         p_createdby IN vcb_message.createdby % TYPE,
         p_createdon IN vcb_message.createdon % TYPE,

         p_reserrorcode IN vcb_trans.reserrorcode % TYPE,
         p_reserrordesc IN vcb_trans.reserrordesc % TYPE,
         p_restransactiondate IN vcb_trans.restransactiondate % TYPE,
         p_resresult IN vcb_trans.resresult % TYPE,
         p_updatedby IN vcb_trans.updatedby % TYPE,
         p_updatedon IN vcb_trans.updatedon % TYPE,
         p_status IN vcb_trans.status % TYPE,

         p_return OUT NUMBER
    )
    IS
        v_id NUMBER;
    BEGIN

        p_return:=-1;
        -- step 5: update vao vcb_trans
         UPDATE vcb_trans SET
            reserrorcode = p_reserrorcode,
            reserrordesc = p_reserrordesc,
            restransactiondate = p_restransactiondate,
            resresult = p_resresult,
            updatedby = p_updatedby,
            updatedon = p_updatedon,
            status=p_status
        WHERE tranid = p_tranid;

        -- step 6: insert vao vcb_message
        SELECT seq_vcb_message.nextval INTO v_id FROM dual;
        INSERT INTO vcb_message
        (
            autoid,tranid, apicode, apipath, receivetime, requesttime, requestdata, responsetime, responsedata, createdby, createdon

        )
        VALUES
        (
            v_id, p_tranid, p_apicode, p_apipath, p_receivetime, p_requesttime, p_requestdata, p_responsetime, p_responsedata, p_createdby, p_createdon

        );

        p_return := 1;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        p_return := -1;
        RAISE;
    END proc_vcb_message_insert;
    --- //////////// END Cac thu tuc xu ly voi VCB_MESSAGE

   -- Enter further code below as specified in the Package spec.
END;
/
