CREATE OR REPLACE PACKAGE                             PKG_VSD_PROC_TPRL
  IS
   PROCEDURE PROC_XAC_NHAN_KQGD_TPRL
     (

      V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN VARCHAR2,
      V_RETURN OUT  VARCHAR2

     );


    PROCEDURE PROC_XAC_NHAN_KQGD_TPRL_CANCEL
     (

      V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN DATE,
      V_RETURN OUT NUMBER

     );
END;
/

CREATE OR REPLACE PACKAGE BODY               PKG_VSD_PROC_TPRL
IS
  PROCEDURE PROC_XAC_NHAN_KQGD_TPRL
     (

      V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN VARCHAR2,
      V_RETURN OUT  VARCHAR2

     )
     IS
        V_AUTOID NUMBER;
        V_COUNT NUMBER DEFAULT 0;
        V_COUNT_SEME NUMBER DEFAULT 0;
        V_MABAOCAO VARCHAR2(20);
        V_SEME VARCHAR2(20);
     BEGIN
     PKG_LOG.LOGMSG ('vPROC_XAC_NHAN_KQGD_TPRL 0 V_TRANID:' || V_TRANID || 'V_ORDERCMD:'||V_ORDERCMD || ',V_TXDATE:'|| V_TXDATE);
       SELECT COUNT(0) INTO V_COUNT FROM stplogin WHERE MTCODE = '518_TPRL'  AND  FLD11 = V_ORDERCMD;

        IF(V_COUNT > 0 )then
            V_COUNT := 0;

            FOR V In (SELECT FLD07  from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , f_busdate,
                                  f_busdate, TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_CHAR(SYSDATE, 'dd-MON-yyyy') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'CONF');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('PROC_XAC_NHAN_KQGD_TPRL 1' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        else
         V_COUNT := 0;
            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , f_busdate,
                                 f_busdate, TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_DATE(SYSDATE, 'DD/MM/YYYY') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'CONF');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('PROC_XAC_NHAN_KQGD_TPRL' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        END IF;
         EXCEPTION WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));

     END;


    PROCEDURE PROC_XAC_NHAN_KQGD_TPRL_CANCEL
     (

      V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN DATE,
      V_RETURN OUT NUMBER

     )
     IS
        V_AUTOID NUMBER;
        V_COUNT NUMBER DEFAULT 0;
        V_COUNT_SEME NUMBER DEFAULT 0;
        V_MABAOCAO VARCHAR2(20);
        V_SEME VARCHAR2(20);
     BEGIN


        SELECT COUNT(0) INTO V_COUNT FROM stplogin WHERE MTCODE = '518_TPRL'  AND  FLD11 = V_ORDERCMD;
        IF(V_COUNT > 0 )then
            V_COUNT := 0;

            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;
                  --  PKG_LOG.LOGMSG(' HIEUDT ');
                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID ,  f_busdate,
                                 f_busdate, TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_CHAR(SYSDATE, 'dd-MON-yyyy') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'REJT');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;

                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        else
         V_COUNT := 0;
            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , f_busdate,
                                f_busdate, TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',   TO_CHAR(SYSDATE, 'dd-MON-yyyy')  ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'REJT');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('hieudt_' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        END IF;
         EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));

     END;

END;
/
