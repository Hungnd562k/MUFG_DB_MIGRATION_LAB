CREATE OR REPLACE PROCEDURE                             proc_write_cimast_ext_logtran
   (p_afacctid NUMBER, p_tradeamt NUMBER, p_Oldtradeamt NUMBER,
    p_blockamt NUMBER,       p_Oldblockamt NUMBER,
    p_securedamt NUMBER,     p_Oldsecuredamt NUMBER,
    p_receiveamt NUMBER,     p_Oldreceiveamt NUMBER,
    p_nettingamt NUMBER,     p_Oldnettingamt NUMBER,
    p_odrblockamt NUMBER,    p_Oldodrblockamt NUMBER,
    p_odolblockamt NUMBER,   p_Oldodolblockamt NUMBER,
    p_buysec_blockamt NUMBER,p_Oldbuysec_blockamt NUMBER,
    p_mortagevalue NUMBER,   p_Oldmortagevalue NUMBER,p_BankAccount NUMBER)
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
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'TRADEAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change TradeAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'TRADEAMT','cimast_ext','D',v_BusDate,SYSDATE ,'Change TradeAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_blockamt - NVL(p_Oldblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BLOCKAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change BLOCKAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BLOCKAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change BLOCKAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_securedamt - NVL(p_Oldsecuredamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'SECUREDAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change SECUREDAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'SECUREDAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change SECUREDAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_receiveamt - NVL(p_Oldreceiveamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'RECEIVEAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change RECEIVEAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'RECEIVEAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change RECEIVEAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_nettingamt - NVL(p_Oldnettingamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'NETTINGAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change NETTINGAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'NETTINGAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change NETTINGAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_odrblockamt - NVL(p_Oldodrblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODRBLOCKAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change ODRBLOCKAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODRBLOCKAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change ODRBLOCKAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_odolblockamt - NVL(p_Oldodolblockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODOLBLOCKAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change ODOLBLOCKAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'ODOLBLOCKAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change ODOLBLOCKAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_buysec_blockamt - NVL(p_buysec_blockamt,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BUYSEC_BLOCKAMT','cimast_ext','C',v_BusDate,SYSDATE,'Change BUYSEC_BLOCKAMT',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'BUYSEC_BLOCKAMT','cimast_ext','D',v_BusDate,SYSDATE,'Change BUYSEC_BLOCKAMT',p_BankAccount);
    END IF ;

    v_changeAMT := p_mortagevalue - NVL(p_Oldmortagevalue,0);
    IF(v_changeAMT > 0) THEN
        INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'MORTAGEVALUE','cimast_ext','C',v_BusDate,SYSDATE,'Change MORTAGEVALUE',p_BankAccount);
    ELSIF(v_changeAMT < 0) THEN
         INSERT INTO CITRAN_EXT_LOG (AUTOID,TXDATE,ACCTNO,AFACCTID,NAMT,
                FIELD,TABLENAME,TXTYPE,BUSDATE,CREATED_DATE,TXDESC,BANKACCOUNT)
        VALUES (CITRAN_EXT_LOG_SEQ.NEXTVAL , v_BusDate,v_affacctno, p_afacctid,v_changeAMT,
            'MORTAGEVALUE','cimast_ext','D',v_BusDate,SYSDATE,'Change MORTAGEVALUE',p_BankAccount);
    END IF ;



EXCEPTION
    WHEN OTHERS  THEN
        PKG_LOG.LOGMSG('proc_write_cimast_ext_logtran:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
END; -- Procedure
/
