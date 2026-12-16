CREATE OR REPLACE PROCEDURE               cf0036
 ( PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    -- NGAY KY NAY
    --CIFNO IN VARCHAR2,
    P_AFACCTNO IN VARCHAR2,
    P_NO IN VARCHAR2
    )
   IS
   V_COUNT NUMBER;
   V_SYSDATE DATE;
   V_DAY VARCHAR2(20);
   V_MONTH VARCHAR2(20);
   V_YEAR VARCHAR2(20);
   V_VN_TIME VARCHAR2(100);
   V_ENG_TIME VARCHAR2(100);


BEGIN

    PKG_LOG.LOGMSG('cf0036: P_AFACCTNO ' || P_AFACCTNO);

        --KIỂM TRA XEM VỚI CÁC ĐIỀU KIỆN ĐẦU VÀO CÓ DỮ LIỆU K
        SELECT COUNT(*) INTO V_COUNT FROM AFMAST A
        JOIN (
            SELECT a.tranid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.status,
                   a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
                   a.offid, a.ovrrqs, a.ibt, a.cifno, a.afacctid, a.reftranid,
                   a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
                   a.modified_date, a.idtype, a.idcardno, a.cfdtlid
            FROM CFTRAN A
            UNION
            SELECT a.tranid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.status,
                   a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
                   a.offid, a.ovrrqs, a.ibt, a.cifno, a.afacctid, a.reftranid,
                   a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
                   a.modified_date, a.idtype, a.idcardno, a.cfdtlid
            FROM CFTRANA A
        ) B ON A.AFACCTID = B.afacctid
        WHERE A.afacctno = P_AFACCTNO AND B.STATUS IN (2, 3) AND B.DELETED = 0 AND B.TLTXCD = 1105
        AND ROWNUM <= 1
        ORDER BY B.TRANID DESC
        ;
    IF V_COUNT > 0 THEN --NẾU CÓ DỮ LIỆU
    PKG_LOG.LOGMSG('cf0036: V_COUNT > 0');

    SELECT F_BUSDATE INTO V_SYSDATE FROM DUAL;
     -- Chuyển đổi giá trị DATE thành chuỗi với định dạng 'DD' để lấy ngày
   v_day := TO_CHAR(V_SYSDATE, 'DD');

   -- Chuyển đổi giá trị DATE thành chuỗi với định dạng 'MM' để lấy tháng
   v_month := TO_CHAR(V_SYSDATE, 'MM');

   -- Chuyển đổi giá trị DATE thành chuỗi với định dạng 'YYYY' để lấy năm
   v_year := TO_CHAR(V_SYSDATE, 'YYYY');

   V_VN_TIME := 'ngày ' || v_day || ' tháng ' || v_month || ' năm ' || v_year;
   V_ENG_TIME := TO_CHAR(V_SYSDATE, 'DD-MON-YYYY');
       OPEN PV_REFCURSOR FOR
        SELECT v_vn_time AS vn_time, V_ENG_TIME AS eng_time, P_NO AS NO, A.AFNAME, TO_CHAR(A.CIFNO) AS CIFNO, A.cashaccount, A.AFACCTNO,
       TO_CHAR(B.CREATED_DATE, 'DD/MM/YYYY') AS CREATED_DATE, TO_CHAR(B.MODIFIED_DATE, 'DD/MM/YYYY') AS MODIFIED_DATE
        FROM AFMAST A
        JOIN (
            SELECT a.tranid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.status,
                   a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
                   a.offid, a.ovrrqs, a.ibt, a.cifno, a.afacctid, a.reftranid,
                   a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
                   a.modified_date, a.idtype, a.idcardno, a.cfdtlid
            FROM CFTRAN A
            UNION
            SELECT a.tranid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.status,
                   a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
                   a.offid, a.ovrrqs, a.ibt, a.cifno, a.afacctid, a.reftranid,
                   a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
                   a.modified_date, a.idtype, a.idcardno, a.cfdtlid
            FROM CFTRANA A
        ) B ON A.AFACCTID = B.afacctid
        WHERE A.afacctno = P_AFACCTNO AND B.STATUS IN (2, 3) AND B.DELETED = 0 AND B.TLTXCD = 1105
        AND ROWNUM <= 1
        ORDER BY B.TRANID DESC
        ; -- Giới hạn số lượng bản ghi trả về


    ELSE
        pkg_log.LOGMSG('CF74_12 V_COUNT = 0 K CÓ p_afacctno!');
    END IF;

EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END; -- Procedure
/
