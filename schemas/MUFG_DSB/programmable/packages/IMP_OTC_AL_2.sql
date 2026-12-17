CREATE OR REPLACE PACKAGE                             imp_otc_al_2
  IS
PROCEDURE PRC_GET_3303_3305 (

     P_TXDATE IN VARCHAR,
     P_RETURN   OUT PKG_REPORT.REF_CURSOR
    );
PROCEDURE PRC_IMP_OTC_AL_2 (

       P_AFACCTNO IN VARCHAR,
       P_CFNAME IN VARCHAR,
       P_SYMBOL IN VARCHAR,
       P_QTTY IN NUMBER,
       P_PRICE IN NUMBER,
       P_USER IN VARCHAR,
       P_TXDATE IN VARCHAR,
       P_VALUE IN NUMBER,
       P_ID_SETRAN IN VARCHAR,
       P_BORS IN VARCHAR,
       P_TRADEQTTY IN NUMBER,
       P_OTHERQTTY IN NUMBER,
       P_RETURN   OUT NUMBER
    );

PROCEDURE PROC_GETALL_DATA_CHECK
    (
        P_RETURN   OUT PKG_REPORT.REF_CURSOR,
        P_RETURN1   OUT PKG_REPORT.REF_CURSOR

    );

PROCEDURE PROC_GET_SETRAN_DETAIL_AL2
    (
        P_TRANID IN NUMBER,
        P_RETURN   OUT PKG_REPORT.REF_CURSOR,
        P_RETURN1   OUT PKG_REPORT.REF_CURSOR

    );

PROCEDURE PRC_IMP_OTC_AL2_APRV (


       P_RETURN   OUT VARCHAR
    );

PROCEDURE PRC_IMP_OTC_AL2_REJ (


       P_RETURN   OUT VARCHAR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY imp_otc_al_2
IS


PROCEDURE PRC_GET_3303_3305 (

       P_TXDATE IN VARCHAR,
       P_RETURN   OUT PKG_REPORT.REF_CURSOR
    )
    IS
        V_ID NUMBER;
        V_COUNT NUMBER := 0;

    BEGIN

     PKG_LOG.LOGMSG(' PRC_GET_3303_3305:P_TXDATE:'|| P_TXDATE );

        OPEN P_RETURN FOR
        SELECT distinct S.afacctno,S.symbol,(CASE S.tltxcd WHEN '3303' THEN 'B' ELSE 'S' END) AS BORS, S.quantity,S.amount, S.total_amount,S.tranid
        FROM SETRAN S
        INNER JOIN AFMAST S1 ON  S1.afacctno = S.afacctno
        INNER JOIN  AFMAST S2 ON  S2.refafacctid = S1.afacctid
        WHERE S.STATUS = '2' AND S.txdate = TO_DATE(P_TXDATE,'DD/MM/YYYY') AND S.deleted = '0' and (s.tltxcd = '3303' or s.tltxcd = '3305')
         AND S.TRANID NOT IN (SELECt I.ID_SETRAN FROM IMP_OTC_AL2 I where I.status != 'R' AND I.DELETED = 0) ;

      EXCEPTION WHEN OTHERS THEN

        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


    PROCEDURE PRC_IMP_OTC_AL_2
     (

       P_AFACCTNO IN VARCHAR,
       P_CFNAME IN VARCHAR,
       P_SYMBOL IN VARCHAR,
       P_QTTY IN NUMBER,
       P_PRICE IN NUMBER,
       P_USER IN VARCHAR,
       P_TXDATE IN VARCHAR,
       P_VALUE IN NUMBER,
       P_ID_SETRAN IN VARCHAR,
       P_BORS IN VARCHAR,
       P_TRADEQTTY IN NUMBER,
       P_OTHERQTTY IN NUMBER,
       P_RETURN   OUT NUMBER
    )
    IS
        V_ID NUMBER;
        V_COUNT NUMBER := 0;

    BEGIN
        SELECT IMP_OTC_AL2_SEQ.NEXTVAL INTO V_ID FROM dual;
        INSERT INTO IMP_OTC_AL2 a (a.id, a.afacctno, a.cfname, a.symbol, a.bors, a.qtty, a.price,
       a.value, a.txdate, a.id_setran, a.created_by, a.created_date,
       a.deleted,a.status,a.tradeqtty,a.otherqtty) VALUES (V_ID,P_AFACCTNO,P_CFNAME,P_SYMBOL,P_BORS,P_QTTY,P_PRICE,P_VALUE,TO_DATE(P_TXDATE,'dd-MM-yyyy'),P_ID_SETRAN,P_USER,sysdate,'0','N',P_TRADEQTTY,P_OTHERQTTY);
        P_RETURN := 0;
      EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;

    PROCEDURE PROC_GETALL_DATA_CHECK
    (
        P_RETURN   OUT PKG_REPORT.REF_CURSOR,
        P_RETURN1   OUT PKG_REPORT.REF_CURSOR

    )
    IS
    V_SQL VARCHAR(5000 CHAR);
    BEGIN

      OPEN P_RETURN FOR SELECT DISTINCT A.AFACCTNO FROM AFMAST A WHERE A.STATUS = '2' AND NVL(A.DELETED,0) = 0 ;
      OPEN P_RETURN1 FOR SELECT DISTINCT S.SYMBOL FROM SECURITIES S WHERE S.STATUS = 'A' AND NVL(S.DELETED,0) = 0;

    EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;

    PROCEDURE PROC_GET_SETRAN_DETAIL_AL2
    (
        P_TRANID IN NUMBER,
        P_RETURN   OUT PKG_REPORT.REF_CURSOR,
        P_RETURN1   OUT PKG_REPORT.REF_CURSOR

    )
    IS
    V_SQL VARCHAR(5000 CHAR);
    BEGIN

      OPEN P_RETURN FOR SELECT  distinct S.afacctno,S.symbol,(CASE S.tltxcd WHEN '3303' THEN 'B' ELSE 'S' END) AS BORS, S.quantity,S.amount, S.total_amount,S.tranid FROM SETRAN S WHERE S.TRANID = P_TRANID AND NVL(S.DELETED,0) = 0 ;
      OPEN P_RETURN1 FOR SELECT * FROM IMP_OTC_AL2 A WHERE A.ID_SETRAN = P_TRANID AND NVL(A.DELETED,0) = 0;

    EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;


    PROCEDURE PRC_IMP_OTC_AL2_APRV (


       P_RETURN   OUT VARCHAR
    )
    IS
        V_AFACCTID VARCHAR(20 char);
        V_SECID VARCHAR(10 char);
        V_dow_depository VARCHAR(10 char);
        V_COUNT NUMBER;
        V_SEACCTID VARCHAR(20 char);

    BEGIN

        FOR V IN (SELECT * FROM imp_otc_al2 WHERE NVL(STATUS,'N') = 'N' AND NVL(DELETED,0) = 0 )
        loop
            select AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = v.afacctno AND NVL(DELETED,0) = 0 AND STATUS != 'R';
            select SECID INTO V_SECID FROM SECURITIES WHERE SYMBOL = v.symbol AND NVL(DELETED,0) = 0 AND STATUS = 'A';
            select S.dow_depository,s.SEACCTID INTO V_dow_depository,V_SEACCTID FROM SETRAN S WHERE S.tranid = V.id_setran AND NVL(DELETED,0) = 0 ;
            SELECT COUNT(0) INTO V_COUNT FROM semast WHERE AFACCTID = V_AFACCTID AND SECID = V_SECID AND  NVL(DELETED,0) = 0;


            if (V.bors = 'B') then
                if (V_COUNT = 0) then
                    INSERT INTO SEMAST(SEACCTID,AFACCTID,SECID,OPNDATE,CLSDATE,LASTDATE,STATUS,TRADEQTTY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,RETURNREFQTTY,
                                        OTHERREFQTTY,MORTAGEQTTY,BLOCKEDQTTY,SECUREDQTTY,WITHDRAWQTTY,DEPOSITQTTY,
                                        TRANSFERQTTY,CAQTTY,LISTINGQTTY,RELISTINGQTTY,NETTINGQTTY,LOANQTTY,CUSTODYQTTY,
                                             KEEPINGQTTY,ASSETVALUE,COSTPRICE,COSTDATE,PORL,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE,RECEIVINGQTTY)
                                             VALUES
                                             (semast_seq.NEXTVAL,V_AFACCTID,V_SECID,f_busdate,'',f_busdate,'A',0,0,
                                             0,0,0,0,0,0,0,
                                             0,0,0,0,0,0,0,0,0,
                                             0,0,0,'',0,0,'',SYSDATE,'','',V.qtty);
                else
                    UPDATE SEMAST M SET M.RECEIVINGQTTY =  NVL(M.RECEIVINGQTTY,0) + V.qtty ,M.MODIFIED_DATE = sysdate WHERE M.afacctid = V_AFACCTID AND M.secid = V_SECID AND NVL(M.DELETED,0) = 0;
                end if;

            else

                if (V_dow_depository = 'Y') then
                     pkg_log.LOGMSG('HIEUDT_1_' || V.otherqtty);
                    UPDATE SEMAST SET OTHERQTTY = NVL(OTHERQTTY,0) - V.otherqtty ,
                    TRADEQTTY =NVL(TRADEQTTY,0) - V.tradeqtty  ,
                    NETTINGQTTY = NVL(NETTINGQTTY,0) + V.tradeqtty,
                     MODIFIED_DATE = sysdate
                    WHERE afacctid = V_AFACCTID AND secid = V_SECID AND NVL(DELETED,0) = 0;
                else
                   UPDATE SEMAST SET OTHERQTTY = NVL(OTHERQTTY,0) - V.otherqtty ,
                    TRADEQTTY = NVL(TRADEQTTY,0) - V.tradeqtty ,
                    NETTINGQTTY = NVL(NETTINGQTTY,0) + V.qtty,
                     MODIFIED_DATE = sysdate
                    WHERE afacctid = V_AFACCTID AND secid = V_SECID AND NVL(DELETED,0) = 0;
                END IF;
                /*UPDATE SEMAST M SET M.RECEIVINGQTTY =  NVL(M.RECEIVINGQTTY,0) + V.qtty ,M.MODIFIED_DATE = sysdate WHERE M.afacctid = V_AFACCTID AND M.secid = V_SECID AND NVL(M.DELETED,0) = 0;*/
            end if;


        END loop;

        UPDATE imp_otc_al2 SET STATUS = 'A' WHERE NVL(STATUS,'N') = 'N' AND DELETED = 0;


        P_RETURN := '0';
      EXCEPTION WHEN OTHERS THEN
        P_RETURN := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;

    PROCEDURE PRC_IMP_OTC_AL2_REJ (


       P_RETURN   OUT VARCHAR
    )
    IS


    BEGIN
        DELETE imp_otc_al2  WHERE NVL(STATUS,'N') = 'N' AND DELETED = 0;

        P_RETURN := '0';
      EXCEPTION WHEN OTHERS THEN
        P_RETURN := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


END;
/
