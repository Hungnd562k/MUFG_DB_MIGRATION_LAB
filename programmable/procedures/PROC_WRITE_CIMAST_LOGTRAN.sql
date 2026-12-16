CREATE OR REPLACE PROCEDURE                             proc_write_cimast_logtran
   (p_afacctid NUMBER, p_tradeamt NUMBER, p_Oldtradeamt NUMBER,
    p_blockamt NUMBER,       p_Oldblockamt NUMBER,
    p_securedamt NUMBER,     p_Oldsecuredamt NUMBER,
    p_receiveamt NUMBER,     p_Oldreceiveamt NUMBER,
    p_nettingamt NUMBER,     p_Oldnettingamt NUMBER,
    p_odrblockamt NUMBER,    p_Oldodrblockamt NUMBER,
    p_odolblockamt NUMBER,   p_Oldodolblockamt NUMBER,
    p_buysec_blockamt NUMBER,p_Oldbuysec_blockamt NUMBER,
    p_mortagevalue NUMBER,   p_Oldmortagevalue NUMBER)
IS
--
-- To modify this template, edit file PROC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the procedure
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  -------------------------------------------
   v_affacctno                 VARCHAR2(50);
   v_changeAMT  NUMBER ;
   v_BusDate DATE  := F_BUSDATE;
   v_count NUMBER ;
   -- Declare program variables as shown above
BEGIN
    SELECT COUNT(*) INTO v_count FROM afmast WHERE afacctid = p_afacctid;

    IF(v_count > 0) THEN
       SELECT afacctno INTO v_affacctno FROM afmast WHERE afacctid = p_afacctid;
    END IF ;
    --SELECT
    v_changeAMT := p_tradeamt - NVL(p_Oldtradeamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'TRADEAMT','CIMAST','C',v_BusDate,SYSDATE,'Change TradeAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'TRADEAMT','CIMAST','D',v_BusDate,SYSDATE ,'Change TradeAMT');
    END IF ;

    v_changeAMT := p_blockamt - NVL(p_Oldblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BLOCKAMT','CIMAST','C',v_BusDate,SYSDATE,'Change BLOCKAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BLOCKAMT','CIMAST','D',v_BusDate,SYSDATE,'Change BLOCKAMT');
    END IF ;

    v_changeAMT := p_securedamt - NVL(p_Oldsecuredamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'SECUREDAMT','CIMAST','C',v_BusDate,SYSDATE,'Change SECUREDAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'SECUREDAMT','CIMAST','D',v_BusDate,SYSDATE,'Change SECUREDAMT');
    END IF ;

    v_changeAMT := p_receiveamt - NVL(p_Oldreceiveamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'RECEIVEAMT','CIMAST','C',v_BusDate,SYSDATE,'Change RECEIVEAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'RECEIVEAMT','CIMAST','D',v_BusDate,SYSDATE,'Change RECEIVEAMT');
    END IF ;

    v_changeAMT := p_nettingamt - NVL(p_Oldnettingamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'NETTINGAMT','CIMAST','C',v_BusDate,SYSDATE,'Change NETTINGAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'NETTINGAMT','CIMAST','D',v_BusDate,SYSDATE,'Change NETTINGAMT');
    END IF ;

    v_changeAMT := p_odrblockamt - NVL(p_Oldodrblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODRBLOCKAMT','CIMAST','C',v_BusDate,SYSDATE,'Change ODRBLOCKAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODRBLOCKAMT','CIMAST','D',v_BusDate,SYSDATE,'Change ODRBLOCKAMT');
    END IF ;

    v_changeAMT := p_odolblockamt - NVL(p_Oldodolblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODOLBLOCKAMT','CIMAST','C',v_BusDate,SYSDATE,'Change ODOLBLOCKAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODOLBLOCKAMT','CIMAST','D',v_BusDate,SYSDATE,'Change ODOLBLOCKAMT');
    END IF ;

    v_changeAMT := p_buysec_blockamt - NVL(p_buysec_blockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BUYSEC_BLOCKAMT','CIMAST','C',v_BusDate,SYSDATE,'Change BUYSEC_BLOCKAMT');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BUYSEC_BLOCKAMT','CIMAST','D',v_BusDate,SYSDATE,'Change BUYSEC_BLOCKAMT');
    END IF ;

    v_changeAMT := p_mortagevalue - NVL(p_Oldmortagevalue,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'MORTAGEVALUE','CIMAST','C',v_BusDate,SYSDATE,'Change MORTAGEVALUE');
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRANLOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC)
        VALUES (CITRANLOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'MORTAGEVALUE','CIMAST','D',v_BusDate,SYSDATE,'Change MORTAGEVALUE');
    END IF ;



EXCEPTION
    WHEN OTHERS  THEN
        PKG_LOG.LOGMSG('proc_write_cimast_logtran:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
END; -- Procedure
/
