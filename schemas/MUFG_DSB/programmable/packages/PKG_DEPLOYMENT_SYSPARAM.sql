CREATE OR REPLACE PACKAGE                             PKG_DEPLOYMENT_SYSPARAM AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');
END PKG_DEPLOYMENT_SYSPARAM;
/

CREATE OR REPLACE PACKAGE BODY PKG_DEPLOYMENT_SYSPARAM AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN
    -- Thực hiện các công việc cần thiết trong quá trình deploy
    -- Code của quá trình deploy sẽ được viết ở đây
    -- Ví dụ:
    -- INSERT INTO table_name (column1, column2) VALUES (value1, value2);
    -- UPDATE table_name SET column1 = value1 WHERE condition;
    -- DELETE FROM table_name WHERE condition;
    DELETE FROM SYSPARAMS a WHERE a.PARAMGRP = 'SYSTEM' AND a.PARAMNAME IN (
    'TIME_RUN_EOD',
    'TIME_NOTI_EOD',
    'IS_AUTO_RUN_OED'
    );
    INSERT INTO SYSPARAMS
    VALUES('SYSTEM','TIME_RUN_EOD','16:00','thời gian chạy đóng ngày hh:mm',NULL,NULL);

    INSERT INTO SYSPARAMS
    VALUES('SYSTEM','TIME_NOTI_EOD','10','thời gian thông báo chạy đóng ngày x phút trước thời gian đóng ngày',NULL,NULL);

   INSERT INTO SYSPARAMS
   VALUES('SYSTEM','IS_AUTO_RUN_OED','Y','Tự động chạy đóng ngày hay không:Y/N',NULL,NULL);



    PKG_LOG.LOGMSG(' PKG_DEPLOYMENT_SYSPARAM.PROC_DEPLOY');
    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' PKG_DEPLOYMENT_SYSPARAM.PROC_DEPLOY :' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END PKG_DEPLOYMENT_SYSPARAM;
/
