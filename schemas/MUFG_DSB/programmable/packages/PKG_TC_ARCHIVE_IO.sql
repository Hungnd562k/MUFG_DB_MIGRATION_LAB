CREATE OR REPLACE PACKAGE                             pkg_tc_archive_io
  IS
PROCEDURE PROC_TC_ARCHIVE_IO_INSERT
(
  P_ID          IN TC_ARCHIVE_IO.ID %TYPE,
  P_TXDATE      IN  TC_ARCHIVE_IO.TXDATE %TYPE,                                 --ngay th?c hi?n( ngay lam bi?n d?ng s? d? phoi )
  P_IO          IN TC_ARCHIVE_IO.IO %TYPE,                                      --I: nh?p kho/ O: xu?t kho
  P_BRANCHID    IN TC_ARCHIVE_IO.BRANCHID %TYPE,                                --ID: chi nhanh/ h?i s?
  P_IE          IN TC_ARCHIVE_IO.IE %TYPE,                                      --I: n?i b? msb/ E: nh?p xu?t v?i tcph
  P_ARCHIVETYPE IN TC_ARCHIVE_IO.ARCHIVETYPE %TYPE,                             --T: phoi tr?ng/ H: phoi h?y
  P_TRANID      IN TC_ARCHIVE_IO.TRANID %TYPE,
  P_AMOUNT      IN TC_ARCHIVE_IO.AMOUNT %TYPE,
  P_TLTXCD      IN tc_archive_io.tltxcd %TYPE,
  P_ISSUERID    IN TC_ARCHIVE_IO.ISSUERID %TYPE
);


PROCEDURE PROC_TC_ARCHIVE_IO_DELETE
(
  P_TRANID  IN TC_ARCHIVE_IO.TRANID % TYPE
);


PROCEDURE PROC_TC_ARCHIVE_IO_DETAILS_INSERT
(
    P_IO_ID     IN TC_ARCHIVE_IO_DETAILS.io_id %TYPE,                           --ID b?ng TC_ARCHIVE_IO
    P_TRANID    IN TC_ARCHIVE_IO_DETAILS.tranid %TYPE,                          --Tranid b?ng TC_ARCHIVE_IO
    P_SERINO    IN TC_ARCHIVE_IO_DETAILS.serino %TYPE                           --serno theo giao d?ch
);


PROCEDURE PROC_TC_ARCHIVE_IO_DETAILS_DELETE
(
  P_TRANID  IN TC_ARCHIVE_IO_DETAILS.TRANID % TYPE
);


END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_tc_archive_io
IS
--
-- tinh tr?ng xu?t nh?p t?n phoi c?a h?i s?/ chi nhanh
-- ---------   ------  ------------------------------------------
PROCEDURE PROC_TC_ARCHIVE_IO_INSERT
(
  P_ID          IN TC_ARCHIVE_IO.ID %TYPE,
  P_TXDATE      IN TC_ARCHIVE_IO.TXDATE %TYPE,                                 --ngay th?c hi?n( ngay lam bi?n d?ng s? d? phoi )
  P_IO          IN TC_ARCHIVE_IO.IO %TYPE,                                      --I: nh?p kho/ O: xu?t kho
  P_BRANCHID    IN TC_ARCHIVE_IO.BRANCHID %TYPE,                                --ID: chi nhanh/ h?i s?
  P_IE          IN TC_ARCHIVE_IO.IE %TYPE,                                      --I: n?i b? msb/ E: nh?p xu?t v?i tcph
  P_ARCHIVETYPE IN TC_ARCHIVE_IO.ARCHIVETYPE %TYPE,                             --T: phoi tr?ng/ H: phoi h?y
  P_TRANID      IN TC_ARCHIVE_IO.TRANID %TYPE,
  P_AMOUNT      IN TC_ARCHIVE_IO.AMOUNT %TYPE,
  P_TLTXCD      IN TC_ARCHIVE_IO.tltxcd %TYPE,
  P_ISSUERID    IN TC_ARCHIVE_IO.ISSUERID %TYPE
)
IS
    --V_ID NUMBER DEFAULT 0;
BEGIN
        --SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_ID FROM DUAL;
        INSERT INTO TC_ARCHIVE_IO
        (
            ID, TXDATE, IO, BRANCHID, IE, ARCHIVETYPE, TRANID, AMOUNT, TLTXCD, ISSUERID
        )
        VALUES
        (
            P_ID, P_TXDATE, P_IO, P_BRANCHID, P_IE, P_ARCHIVETYPE, P_TRANID, P_AMOUNT, P_TLTXCD, p_ISSUERID
        );
EXCEPTION
   WHEN OTHERS THEN
    ROLLBACK;
    PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT Trace: ' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END;


PROCEDURE PROC_TC_ARCHIVE_IO_DELETE
(
  P_TRANID  IN TC_ARCHIVE_IO.TRANID % TYPE
)
IS

BEGIN

        DELETE FROM TC_ARCHIVE_IO WHERE TRANID = P_TRANID;
EXCEPTION
   WHEN OTHERS THEN
    ROLLBACK;
    PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DELETE Trace: ' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END;



-------------------------
-- TC_ARCHIVE_IO_DETAILS
-- l?u them chi ti?t phoi theo giao d?ch xu?t nh?p: tr? nh?p c?a BO t? TCPH  : do nhi?u l?m - ch?u thoi =))
-------------------------

PROCEDURE PROC_TC_ARCHIVE_IO_DETAILS_INSERT
(
    P_IO_ID     IN TC_ARCHIVE_IO_DETAILS.io_id %TYPE,                           --ID b?ng TC_ARCHIVE_IO
    P_TRANID    IN TC_ARCHIVE_IO_DETAILS.tranid %TYPE,                          --Tranid b?ng TC_ARCHIVE_IO
    P_SERINO    IN TC_ARCHIVE_IO_DETAILS.serino %TYPE                           --serno theo giao d?ch
)
IS
    V_ID NUMBER DEFAULT 0;
BEGIN
        SELECT SEQ_TC_ARCHIVE_IO_DETAILS.NEXTVAL INTO V_ID FROM DUAL;
        INSERT INTO TC_ARCHIVE_IO_DETAILS
        (
            ID, IO_ID, TRANID, SERINO
        )
        VALUES
        (
            V_ID, P_IO_ID, P_TRANID, P_SERINO
        );
EXCEPTION
   WHEN OTHERS THEN
    ROLLBACK;
    PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT Trace: ' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END;


PROCEDURE PROC_TC_ARCHIVE_IO_DETAILS_DELETE
(
  P_TRANID  IN TC_ARCHIVE_IO_DETAILS.TRANID % TYPE
)
IS

BEGIN

        DELETE FROM TC_ARCHIVE_IO_DETAILS WHERE TRANID = P_TRANID;
EXCEPTION
   WHEN OTHERS THEN
    ROLLBACK;
    PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_DELETE Trace: ' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    RETURN;
END;



END;
/
