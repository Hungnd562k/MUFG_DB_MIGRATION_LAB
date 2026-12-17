CREATE OR REPLACE PACKAGE                                                                                  pkg_krx_deployment_trans_config
  IS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');

END;
/

CREATE OR REPLACE PACKAGE BODY                                                                                  pkg_krx_deployment_trans_config
IS
 PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN

    PKG_LOG.LOG_DEPLOY(' PKG_DEPLOYMENT_CMDMENU.PROC_DEPLOY');


    DELETE FROM TLTX a WHERE a.TLTXCD IN ( 
    '5513',
    '5514',
    '5515',
    '5516'
    );
    INSERT INTO TLTX 
    VALUES('5513','Request a deposit transfer','Request payment transfer','T','CS',0,'Y',2,'N',NULL,'Y','N','N','N',NULL,'N','N');
    INSERT INTO TLTX 
    VALUES('5514','Confirm margin obligations','Xac nh?n ngh?a v? ky qu?','T','CS',0,'Y',2,'N',NULL,'Y','N','N','N',NULL,'N','N');
    INSERT INTO TLTX 
    VALUES('5515','Perform margin transaction confirmation','Th?c hi?n xac nh?n giao d?ch ky qu?','T','CS',0,'Y',2,'N',NULL,'Y','N','N','N',NULL,'N','N');
    INSERT INTO TLTX 
    VALUES('5516','Cancel Perform margin transaction confirmation','Th?c hi?n hu? xac nh?n giao d?ch ky qu?','T','CS',0,'Y',2,'N',NULL,'Y','N','N','N',NULL,'N','N');


    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END;
/
