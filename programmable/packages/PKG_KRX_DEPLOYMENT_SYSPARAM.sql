CREATE OR REPLACE PACKAGE                                                                                  pkg_krx_deployment_sysparam
  IS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');

END;
/

CREATE OR REPLACE PACKAGE BODY                   pkg_krx_deployment_sysparam
IS
 PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN

    DELETE sysparams a where a.paramname = 'VSDGATEDB_KRX';

    INSERT INTO sysparams (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC,BANK_FROMCIF,BANK_ACC_NAME)
    VALUES('SYSTEM','VSDGATEDB_KRX','HDB_DSB_OWNER_KRX','Db vsd Gateway KRX',NULL,NULL);

    DELETE sysparams a where a.paramname = 'VSDGATEDB';

    INSERT INTO sysparams (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC,BANK_FROMCIF,BANK_ACC_NAME)
    VALUES('SYSTEM','VSDGATEDB','HDB_VSD_GW_OWNER_KRX','Db vsd Gateway',NULL,NULL);

    PKG_LOG.LOG_DEPLOY(' pkg_krx_deployment_sysparam.PROC_DEPLOY');
    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;


END;
/
