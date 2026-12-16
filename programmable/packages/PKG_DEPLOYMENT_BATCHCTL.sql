CREATE OR REPLACE PACKAGE                                                         PKG_DEPLOYMENT_BATCHCTL AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');
END PKG_DEPLOYMENT_BATCHCTL;
/

CREATE OR REPLACE PACKAGE BODY PKG_DEPLOYMENT_BATCHCTL AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN
    -- Thực hiện các công việc cần thiết trong quá trình deploy
    -- Code của quá trình deploy sẽ được viết ở đây
    -- Ví dụ:
    -- INSERT INTO table_name (column1, column2) VALUES (value1, value2);
    -- UPDATE table_name SET column1 = value1 WHERE condition;
    -- DELETE FROM table_name WHERE condition;
    PKG_LOG.LOGMSG(' PKG_DEPLOYMENT_BATCHCTL.PROC_DEPLOY');


    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' PKG_DEPLOYMENT_BATCHCTL.PROC_DEPLOY :' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END PKG_DEPLOYMENT_BATCHCTL;
/
