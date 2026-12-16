CREATE OR REPLACE PROCEDURE proc_process_backdate_tran(
    P_EFFECTDATE IN DATE,
    P_BUSDATE IN DATE,
    P_AFACCTID IN NUMBER,
    P_SECID IN NUMBER,
    P_LISTINGQTTY IN NUMBER,
    P_RETURN OUT NUMBER,
    P_RETURN_ERROR OUT VARCHAR2
)
   IS
-- Purpose: Xử lý giao dịch backdate quyền
--
-- MODIFICATION HISTORY
-- Hungnd      03.07.2025    Comments
-- ---------   ------  -------------------------------------------
    v_seacctid NUMBER;
    v_count NUMBER DEFAULT 0;
    v_effectdate DATE;
BEGIN
    v_effectdate := P_EFFECTDATE;
    SELECT semast_seq.NEXTVAL INTO v_seacctid FROM dual;
    dbms_output.put_line('v_seacctid: ' || v_seacctid);
    SELECT COUNT(1) INTO v_count FROM semast se WHERE se.afacctid = P_AFACCTID AND se.secid = P_SECID;
    IF v_count <> 0 THEN
        UPDATE semast se SET se.listingqtty = se.listingqtty + P_LISTINGQTTY WHERE se.afacctid = P_AFACCTID AND se.secid = P_SECID;
    ELSE
        INSERT INTO SEMAST(SEACCTID, AFACCTID, SECID, LISTINGQTTY, DELETED, OPNDATE, STATUS, LASTDATE, CREATED_DATE)
        VALUES(v_seacctid, P_AFACCTID, P_SECID, P_LISTINGQTTY, 0, P_EFFECTDATE, 'A', P_EFFECTDATE, P_EFFECTDATE);
    END IF;

    WHILE (v_effectdate < P_BUSDATE)
    LOOP
        SELECT COUNT(1) INTO v_count FROM semast_hist se WHERE se.afacctid = P_AFACCTID AND se.secid = P_SECID AND se.histdate = v_effectdate;

        IF v_count <> 0 THEN
            UPDATE semast_hist se SET se.listingqtty = se.listingqtty + P_LISTINGQTTY WHERE se.afacctid = P_AFACCTID AND se.secid = P_SECID AND se.histdate = v_effectdate;
        ELSE
            INSERT INTO semast_hist(HISTDATE, SEACCTID, AFACCTID, SECID, LISTINGQTTY, DELETED, OPNDATE, STATUS, LASTDATE, CREATED_DATE)
            VALUES(v_effectdate, v_seacctid, P_AFACCTID, P_SECID, P_LISTINGQTTY, 0, v_effectdate, 'A', v_effectdate, v_effectdate);
        END IF;

        v_effectdate := v_effectdate + 1;
    END LOOP;

    P_RETURN := 0;
    P_RETURN_ERROR := 'Thành công!';
    RETURN;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL('PROC_PROCESS_BACKDATE_TRAN TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    P_RETURN := -1;
    P_RETURN_ERROR := 'Lỗi không xác định!';
    RETURN;
END; -- Procedure
/
