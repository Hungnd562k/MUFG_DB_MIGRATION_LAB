CREATE OR REPLACE PACKAGE                             pkg_batch_ca_email
  IS
PROCEDURE PROC_GET_ENDDATE_TRFTODATE
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2
  );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_batch_ca_email
IS
PROCEDURE PROC_GET_ENDDATE_TRFTODATE
 (
  P_RETURN IN OUT NUMBER,
  P_RETURN_ERROR IN OUT VARCHAR2
  )
 IS
 V_COUNT NUMBER;
 V_COUNT2 NUMBER;
  strStartTime VARCHAR2(50);
 strStopTime  VARCHAR2(50);
 V_BUSDATE VARCHAR2(50);

 BEGIN
   P_RETURN := 0;

    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
    SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;
    select f_busdate into V_BUSDATE from dual;

  SELECT COUNT(0) INTO V_COUNT FROM BATCHSTS A WHERE A.BCHDATE = V_BUSDATE AND A.BCHMDL = 'BATCH_CA_EMAIL';
   IF V_COUNT > 0 THEN
      P_RETURN := 0;
      RETURN;
   END IF;
   -- sinh email mb 31,34
   SELECT COUNT(0) INTO V_COUNT FROM camast A where A.trftodate = f_busdate;
   IF V_COUNT > 0 THEN
   -- neu khong co dl thi bo qua

        For vc in (SELECT A.caid  FROM camast A where A.trftodate = f_busdate)
        loop

                PKG_CA_EMAIL.PROC_MB31(VC.caid,P_RETURN);
                PKG_CA_EMAIL.PROC_MB34(VC.caid,P_RETURN);
        END LOOP;
   ELSE
        PKG_LOG.LOGMSG(' Bath Ngày MB31-MB34: - ' || 'Khoog có dlieu') ;
   END IF;

   -- SINH EMAIL MB24
   PKG_CA_EMAIL.PROC_MB24(f_busdate,P_RETURN);

   -- SINH EMAIL MB21
    select count(0) into V_COUNT2 from v_ca_distribute_email s where s.reportdate = f_busdate and s.status = 2;
   IF V_COUNT2 > 0 THEN
        For vc in (select s.caid from v_ca_distribute_email s where s.reportdate = f_busdate and s.status = 2 group by s.caid)
        loop
                   PKG_CA_EMAIL.PROC_MB21(VC.caid,P_RETURN);
        END LOOP;
   END IF;


   if P_RETURN = 0 then
        INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
        VALUES (V_BUSDATE, 'BATCH_CA_EMAIL', 'C', strStartTime, strStopTime);
        return;
   end if;

    EXCEPTION
       WHEN OTHERS  THEN
         P_RETURN := -1;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

 END;
END;
/
