CREATE OR REPLACE PACKAGE               pkg_zzookeeper_control
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below

   PROCEDURE proc_Register_Service
    ( pZoneName IN VARCHAR2 ,
      pServiceName IN VARCHAR2 ,
      pSequenOut OUT NUMBER);

   PROCEDURE proc_UpdateAndCheck_Level(pZoneName IN VARCHAR2 , pSequenceNum IN NUMBER , pLevel OUT NUMBER);

END;
/

CREATE OR REPLACE PACKAGE BODY               pkg_zzookeeper_control
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE proc_Register_Service
    ( pZoneName IN VARCHAR2 ,
      pServiceName IN VARCHAR2 ,
      pSequenOut OUT NUMBER)
    IS
      -- Enter the procedure variables here. As shown below
    v_currentTime NUMBER(15);

   BEGIN
        SELECT EXTRACT(HOUR FROM CURRENT_TIMESTAMP) * 3600 +
                EXTRACT(MINUTE FROM CURRENT_TIMESTAMP) * 60 + EXTRACT(SECOND FROM CURRENT_TIMESTAMP)
        INTO v_currentTime FROM dual ;
       --xoa dlieu cu neu co
       DELETE  ZZOOKEEPER_DATA_CONTROL
        WHERE zone_name = pZoneName AND
                (  service_name = pServiceName
                OR date_update < TRUNC(SYSDATE)
                OR ( date_update = TRUNC(SYSDATE) AND time_update < v_currentTime - 15));     -- xoa ca service trong zone ma 15s trc chua t?ng update trang thai

       SELECT seq_zzookeeper_data_control.NEXTVAL INTO pSequenOut FROM dual ;

       INSERT INTO ZZOOKEEPER_DATA_CONTROL(zone_name, service_name,
                    sequence_num,date_update,time_update)
       VALUES (pZoneName, pServiceName, pSequenOut, TRUNC(SYSDATE),
            EXTRACT(HOUR FROM CURRENT_TIMESTAMP) * 3600 + EXTRACT(MINUTE FROM CURRENT_TIMESTAMP) * 60 + EXTRACT(SECOND FROM CURRENT_TIMESTAMP));

       COMMIT;
   EXCEPTION
      WHEN OTHERS THEN
        pSequenOut := -1;
        RAISE ;
   END;

   PROCEDURE proc_UpdateAndCheck_Level(pZoneName IN VARCHAR2 , pSequenceNum IN NUMBER , pLevel OUT NUMBER)
   IS
       v_currentTime NUMBER(15);
       v_minseq NUMBER(15);
   BEGIN
       SELECT EXTRACT(HOUR FROM CURRENT_TIMESTAMP) * 3600 +
                EXTRACT(MINUTE FROM CURRENT_TIMESTAMP) * 60 + EXTRACT(SECOND FROM CURRENT_TIMESTAMP)
        INTO v_currentTime FROM dual ;

       --Lay ra thang co seq min trong khoang 9 giay gan nhat (sau 3 chu ky check)
       SELECT NVL(MIN (sequence_num),0) INTO  v_minseq FROM ZZOOKEEPER_DATA_CONTROL
            WHERE zone_name =  pZoneName AND date_update = TRUNC(SYSDATE) AND time_update >= v_currentTime - 9;

       --Câp nh?t tr?ng thái
       UPDATE ZZOOKEEPER_DATA_CONTROL SET  date_update = TRUNC(SYSDATE) ,
               time_update =  EXTRACT(HOUR FROM CURRENT_TIMESTAMP) * 3600 +
                        EXTRACT(MINUTE FROM CURRENT_TIMESTAMP) * 60 + EXTRACT(SECOND FROM CURRENT_TIMESTAMP)
       WHERE zone_name =  pZoneName AND sequence_num = pSequenceNum;

       IF (v_minseq = pSequenceNum)
            THEN pLevel := 1;       --Leader
       ELSE pLevel := 0;            -- Not Leader
       END IF ;

   COMMIT ;
   EXCEPTION
      WHEN OTHERS THEN
        pLevel := -1;
        RAISE ;
   END ;

   -- Enter further code below as specified in the Package spec.
END;
/
