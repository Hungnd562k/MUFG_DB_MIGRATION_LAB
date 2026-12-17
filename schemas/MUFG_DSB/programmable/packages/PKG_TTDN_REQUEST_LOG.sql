CREATE OR REPLACE PACKAGE pkg_ttdn_request_log
  IS
    --1.Insert
    PROCEDURE proc_ttdn_request_log_insert
    (
         p_autoid IN ttdn_request_log.autoid % TYPE,
         p_msgid IN ttdn_request_log.msgid % TYPE,
         p_revstatuscode IN ttdn_request_log.revstatuscode % TYPE,
         p_end_point IN ttdn_request_log.end_point % TYPE,
         p_url IN ttdn_request_log.url % TYPE,
         p_method IN ttdn_request_log.method % TYPE,
         p_sendtime_date IN ttdn_request_log.sendtime_date % TYPE,
         p_revtime_date IN ttdn_request_log.revtime_date % TYPE,
         p_revcontent IN ttdn_request_log.revcontent % TYPE,
         p_sentcontent IN ttdn_request_log.sentcontent % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End
END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_request_log
IS
    PROCEDURE proc_ttdn_request_log_insert
    (
         p_autoid IN ttdn_request_log.autoid % TYPE,
         p_msgid IN ttdn_request_log.msgid % TYPE,
         p_revstatuscode IN ttdn_request_log.revstatuscode % TYPE,
         p_end_point IN ttdn_request_log.end_point % TYPE,
         p_url IN ttdn_request_log.url % TYPE,
         p_method IN ttdn_request_log.method % TYPE,
         p_sendtime_date IN ttdn_request_log.sendtime_date % TYPE,
         p_revtime_date IN ttdn_request_log.revtime_date % TYPE,
         p_revcontent IN ttdn_request_log.revcontent % TYPE,
         p_sentcontent IN ttdn_request_log.sentcontent % TYPE,
         P_RESULT OUT NUMBER
    )
    IS
         v_id NUMBER;
         V_CHECKEXIST NUMBER;

    BEGIN

        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_request_log A WHERE A.msgid= p_msgid;
         IF V_CHECKEXIST=0 THEN
            SELECT ttdn_request_log_seq.nextval INTO v_id FROM dual;
            INSERT INTO ttdn_request_log
            (
                autoid, msgid, end_point, url, method, sendtime_date, sentcontent,created_date

            )
            VALUES
            (
                v_id, p_msgid, p_end_point, p_url, p_method, p_sendtime_date, p_sentcontent,sysdate

            );
        ELSE
            UPDATE ttdn_request_log SET
                revtime_date = p_revtime_date,
                revcontent = p_revcontent,
                revstatuscode=p_revstatuscode,
                updated_date=sysdate
            WHERE msgid = p_msgid;

        END IF;

        P_RESULT := v_id;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
