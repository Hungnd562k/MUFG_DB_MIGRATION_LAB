CREATE OR REPLACE PACKAGE                                                                                  pkg_krx_deployment_batchctl
  IS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');

END;
/

CREATE OR REPLACE PACKAGE BODY                                                                                  pkg_krx_deployment_batchctl
IS
 PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN

    PKG_LOG.LOG_DEPLOY(' pkg_krx_deployment_batchctl.PROC_DEPLOY');
    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END;
/
