CREATE OR REPLACE PACKAGE                                                                                  pkg_krx_deployment_error_code AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');
END PKG_KRX_DEPLOYMENT_ERROR_CODE;
/

CREATE OR REPLACE PACKAGE BODY                                                       pkg_krx_deployment_error_code AS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN
    PKG_LOG.LOG_DEPLOY(' pkg_krx_deployment_error_code.PROC_DEPLOY');
    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(' PKG_KRX_DEPLOYMENT_ERROR_CODE.PROC_DEPLOY :' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END PKG_KRX_DEPLOYMENT_ERROR_CODE;
/
