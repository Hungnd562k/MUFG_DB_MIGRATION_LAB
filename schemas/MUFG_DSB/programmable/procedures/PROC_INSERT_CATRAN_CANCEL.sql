CREATE OR REPLACE PROCEDURE                   proc_insert_catran_cancel(
    P_CATYPE IN VARCHAR2,
    P_CANAME IN VARCHAR2,
    P_SECID IN NUMBER,
    P_REFSECID IN NUMBER,
    P_REPORTDATE IN VARCHAR2,
    P_ROFROMDATE IN VARCHAR2,
    P_ROTODATE IN VARCHAR2,
    P_ACTIONDATE IN VARCHAR2,
    P_RTOCRATE IN VARCHAR2,
    P_RTOSRATE IN VARCHAR2,
    P_RETAIL IN VARCHAR2,
    P_EXPRICE IN NUMBER,
    P_ROUNDTYPE IN VARCHAR2,
    P_ROUNDUORD IN VARCHAR2,
    P_ROPRICE IN NUMBER,
    P_TRANSFER IN VARCHAR2,
    P_TRFFROMDATE IN VARCHAR2,
    P_TRFTODATE IN VARCHAR2,
    P_LASTDATE IN VARCHAR2,
    P_IORP IN VARCHAR2,
    P_INTRATE IN NUMBER,
    P_TAXCOLLECT IN VARCHAR2,
    P_TAXRATE IN NUMBER,
    P_COPRICE IN NUMBER,
    P_TYPESHARE IN VARCHAR2,
    P_CREATED_BY IN VARCHAR2,
    P_RETURN OUT NUMBER
)
IS
    v_count NUMBER DEFAULT 0;
    v_tranid NUMBER;
    v_txnum NUMBER;
    v_txdesc VARCHAR2(200);
    v_secid NUMBER;
    v_symbol VARCHAR2(20);
    v_caid NUMBER;
    v_refsecid NUMBER;
    v_tlid NUMBER;
BEGIN
    pkg_log.logmsg('PROC_INSERT_CATRAN_CANCEL TRACE PARAMS: P_CATYPE: ' || P_CATYPE
                || ', P_CANAME: ' || P_CANAME
                || ', P_SECID: ' || P_SECID
                || ', P_REFSECID: ' || P_REFSECID
                || ', P_REPORTDATE: ' || P_REPORTDATE
                || ', P_ROFROMDATE: ' || P_ROFROMDATE
                || ', P_ROTODATE: ' || P_ROTODATE
                || ', P_ACTIONDATE: ' || P_ACTIONDATE
                || ', P_RTOCRATE: ' || P_RTOCRATE
                || ', P_RTOSRATE: ' || P_RTOSRATE
                || ', P_RETAIL: ' || P_RETAIL
                || ', P_EXPRICE: ' || P_EXPRICE
                || ', P_ROUNDTYPE: ' || P_ROUNDTYPE
                || ', P_ROUNDUORD: ' || P_ROUNDUORD
                || ', P_ROPRICE: ' || P_ROPRICE
                || ', P_TRANSFER: ' || P_TRANSFER
                || ', P_TRFFROMDATE: ' || P_TRFFROMDATE
                || ', P_TRFTODATE: ' || P_TRFTODATE
                || ', P_LASTDATE: ' || P_LASTDATE
                || ', P_IORP: ' || P_IORP
                || ', P_INTRATE: ' || P_INTRATE
                || ', P_TAXCOLLECT: ' || P_TAXCOLLECT
                || ', P_TAXRATE: ' || P_TAXRATE
                || ', P_TYPESHARE: ' || P_TYPESHARE
                );

    SELECT COUNT(1) INTO v_count FROM camast ca WHERE 0=0
        AND (P_CATYPE IS NULL OR (P_CATYPE IS NOT NULL AND ca.catype = P_CATYPE))
        AND (P_CANAME IS NULL OR (P_CANAME IS NOT NULL AND ca.caname = P_CANAME))
        AND (P_SECID IS NULL OR (P_SECID IS NOT NULL AND ca.secid = P_SECID))
        AND (P_REFSECID IS NULL OR (P_REFSECID IS NOT NULL AND (ca.refsecid = P_REFSECID OR ca.refsecid IS NULL)))
        AND (P_REPORTDATE IS NULL OR (P_REPORTDATE IS NOT NULL AND ca.reportdate = TO_DATE(P_REPORTDATE,'dd/MM/RRRR')))
        -- AND (P_ROFROMDATE IS NULL OR (P_ROFROMDATE IS NOT NULL AND ca.rofromdate = TO_DATE(P_ROFROMDATE,'dd/MM/RRRR')))
        -- AND (P_ROTODATE IS NULL OR (P_ROTODATE IS NOT NULL AND ca.rotodate = TO_DATE(P_ROTODATE,'dd/MM/RRRR')))
        -- AND (P_ACTIONDATE IS NULL OR (P_ACTIONDATE IS NOT NULL AND ca.actiondate = TO_DATE(P_ACTIONDATE,'dd/MM/RRRR')))
        AND (P_RTOCRATE IS NULL OR (P_RTOCRATE IS NOT NULL AND ca.rtocrate = P_RTOCRATE))
        AND (P_RTOSRATE IS NULL OR (P_RTOSRATE IS NOT NULL AND ca.rtosrate = P_RTOSRATE))
        AND (P_RETAIL IS NULL OR (P_RETAIL IS NOT NULL AND ca.retail = P_RETAIL))
        AND (P_EXPRICE IS NULL OR (P_EXPRICE IS NOT NULL AND (ca.exprice = P_EXPRICE OR ca.exprice IS NULL)))
        AND (P_ROUNDTYPE IS NULL OR (P_ROUNDTYPE IS NOT NULL AND ca.roundtype = P_ROUNDTYPE))
        AND (P_ROUNDUORD IS NULL OR (P_ROUNDUORD IS NOT NULL AND ca.rounduord = P_ROUNDUORD))
        AND (P_ROPRICE IS NULL OR (P_ROPRICE IS NOT NULL AND (ca.roprice = P_ROPRICE OR ca.roprice IS NULL)))
        AND (P_TRANSFER IS NULL OR (P_TRANSFER IS NOT NULL AND ca.transfer = P_TRANSFER))
        -- AND (P_TRFFROMDATE IS NULL OR (P_TRFFROMDATE IS NOT NULL AND ca.trffromdate = TO_DATE(P_TRFFROMDATE, 'dd/MM/RRRR')))
        -- AND (P_TRFTODATE IS NULL OR (P_TRFTODATE IS NOT NULL AND ca.trftodate = TO_DATE(P_TRFTODATE, 'dd/MM/RRRR')))
        -- AND (P_LASTDATE IS NULL OR (P_LASTDATE IS NOT NULL AND ca.lastdate = TO_DATE(P_LASTDATE, 'dd/MM/RRRR')))
        AND (P_IORP IS NULL OR (P_IORP IS NOT NULL AND ca.iorp = P_IORP))
        AND (P_INTRATE IS NULL OR (P_INTRATE IS NOT NULL AND (ca.intrate = P_INTRATE OR ca.intrate IS NULL)))
        AND (P_TAXCOLLECT IS NULL OR (P_TAXCOLLECT IS NOT NULL AND ca.taxcollect = P_TAXCOLLECT))
        AND (P_TAXRATE IS NULL OR (P_TAXRATE IS NOT NULL AND ca.taxrate = P_TAXRATE))
        AND (P_COPRICE IS NULL OR (P_COPRICE IS NOT NULL AND (ca.coprice = P_COPRICE OR ca.coprice IS NULL)))
        AND (P_TYPESHARE IS NULL OR (P_TYPESHARE IS NOT NULL AND ca.type_share = P_TYPESHARE))
    AND ca.deleted = 0;

    IF v_count = 1 THEN
        SELECT ca.caid INTO v_caid FROM camast ca WHERE 0=0
            AND (P_CATYPE IS NULL OR (P_CATYPE IS NOT NULL AND ca.catype = P_CATYPE))
            AND (P_CANAME IS NULL OR (P_CANAME IS NOT NULL AND ca.caname = P_CANAME))
            AND (P_SECID IS NULL OR (P_SECID IS NOT NULL AND ca.secid = P_SECID))
            AND (P_REFSECID IS NULL OR (P_REFSECID IS NOT NULL AND (ca.refsecid = P_REFSECID OR ca.refsecid IS NULL)))
            AND (P_REPORTDATE IS NULL OR (P_REPORTDATE IS NOT NULL AND ca.reportdate = TO_DATE(P_REPORTDATE,'dd/MM/RRRR')))
            -- AND (P_ROFROMDATE IS NULL OR (P_ROFROMDATE IS NOT NULL AND ca.rofromdate = TO_DATE(P_ROFROMDATE,'dd/MM/RRRR')))
            -- AND (P_ROTODATE IS NULL OR (P_ROTODATE IS NOT NULL AND ca.rotodate = TO_DATE(P_ROTODATE,'dd/MM/RRRR')))
            -- AND (P_ACTIONDATE IS NULL OR (P_ACTIONDATE IS NOT NULL AND ca.actiondate = TO_DATE(P_ACTIONDATE,'dd/MM/RRRR')))
            AND (P_RTOCRATE IS NULL OR (P_RTOCRATE IS NOT NULL AND ca.rtocrate = P_RTOCRATE))
            AND (P_RTOSRATE IS NULL OR (P_RTOSRATE IS NOT NULL AND ca.rtosrate = P_RTOSRATE))
            AND (P_RETAIL IS NULL OR (P_RETAIL IS NOT NULL AND ca.retail = P_RETAIL))
            AND (P_EXPRICE IS NULL OR (P_EXPRICE IS NOT NULL AND (ca.exprice = P_EXPRICE OR ca.exprice IS NULL)))
            AND (P_ROUNDTYPE IS NULL OR (P_ROUNDTYPE IS NOT NULL AND ca.roundtype = P_ROUNDTYPE))
            AND (P_ROUNDUORD IS NULL OR (P_ROUNDUORD IS NOT NULL AND ca.rounduord = P_ROUNDUORD))
            AND (P_ROPRICE IS NULL OR (P_ROPRICE IS NOT NULL AND (ca.roprice = P_ROPRICE OR ca.roprice IS NULL)))
            AND (P_TRANSFER IS NULL OR (P_TRANSFER IS NOT NULL AND ca.transfer = P_TRANSFER))
            -- AND (P_TRFFROMDATE IS NULL OR (P_TRFFROMDATE IS NOT NULL AND ca.trffromdate = TO_DATE(P_TRFFROMDATE, 'dd/MM/RRRR')))
            -- AND (P_TRFTODATE IS NULL OR (P_TRFTODATE IS NOT NULL AND ca.trftodate = TO_DATE(P_TRFTODATE, 'dd/MM/RRRR')))
            -- AND (P_LASTDATE IS NULL OR (P_LASTDATE IS NOT NULL AND ca.lastdate = TO_DATE(P_LASTDATE, 'dd/MM/RRRR')))
            AND (P_IORP IS NULL OR (P_IORP IS NOT NULL AND ca.iorp = P_IORP))
            AND (P_INTRATE IS NULL OR (P_INTRATE IS NOT NULL AND (ca.intrate = P_INTRATE OR ca.intrate IS NULL)))
            AND (P_TAXCOLLECT IS NULL OR (P_TAXCOLLECT IS NOT NULL AND ca.taxcollect = P_TAXCOLLECT))
            AND (P_TAXRATE IS NULL OR (P_TAXRATE IS NOT NULL AND ca.taxrate = P_TAXRATE))
            AND (P_COPRICE IS NULL OR (P_COPRICE IS NOT NULL AND (ca.coprice = P_COPRICE OR ca.coprice IS NULL)))
            AND (P_TYPESHARE IS NULL OR (P_TYPESHARE IS NOT NULL AND ca.type_share = P_TYPESHARE))
        AND ca.deleted = 0;
    ELSE
        p_return := -2; -- Không map được quyền tương ứng
    END IF;
    pkg_log.logmsg('PROC_INSERT_CATRAN_CANCEL TRACE v_caid: ' || v_caid);
    SELECT catran_seq.NEXTVAL INTO v_tranid FROM dual;
    SELECT catran_txnum_seq.NEXTVAL INTO v_txnum FROM dual;
    SELECT t.vn_txdesc INTO v_txdesc FROM tltx t WHERE t.tltxcd = '3353';
    -- secid
    SELECT s.secid, s.symbol INTO v_secid, v_symbol FROM securities s WHERE s.secid = (
        SELECT ca.secid FROM camast ca WHERE ca.caid = v_caid AND ca.deleted = 0
    );
    -- refsecid
    IF P_REFSECID IS NOT NULL AND P_REFSECID <> 0 THEN
        SELECT s.secid INTO v_refsecid FROM securities s WHERE s.secid = (
            SELECT ca.refsecid FROM camast ca WHERE ca.caid = v_caid AND ca.deleted = 0
        );
    END IF;

    -- SELECT t.tlid INTO v_tlid FROM tlprofiles t WHERE t.tlname = P_CREATED_BY;

    INSERT INTO catran(
        TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKID, CAID, SECID, SYMBOL, REFSECID, DETAIL, TXDESC, DELETED, CREATED_BY, CREATED_DATE
    ) VALUES(
        v_tranid, f_busdate, v_txnum, '3353', f_busdate, 1, 0, '001', f_get_sys_user(), f_get_sys_user(), v_caid, v_secid, v_symbol, v_refsecid, 'N', v_txdesc, 0, P_CREATED_BY, f_busdate
    );

    P_RETURN := 0;
    COMMIT;
    RETURN;
EXCEPTION WHEN OTHERS THEN
    P_RETURN := -1;
     PKG_LOG.LOGMSG('PROC_INSERT_CATRAN_CANCEL TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     RETURN;
END;
/
