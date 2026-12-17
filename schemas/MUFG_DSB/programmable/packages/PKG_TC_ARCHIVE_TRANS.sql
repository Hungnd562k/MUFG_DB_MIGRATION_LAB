CREATE OR REPLACE PACKAGE                             pkg_tc_archive_trans
  IS
    TYPE TCURSOR IS REF CURSOR ;

   -- --------- ------ ------------------------------------------
    --GD CHUYEN PHOI CHO CHI NHANH 7761
    PROCEDURE PROC_TRANS_7761_CHECKADD
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_TRANS_7761_ADD
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );


     PROCEDURE PROC_TRANS_7761_ADD_BATCH
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_SUM_AMOUNT IN NUMBER, --so luong phoi cong don
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_TRANS_7761_UPDATE
    (
        P_TRANID IN NUMBER,
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2, --danh sach so seri cap cho chi nhanh

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_TC_ARCHIVE_TRANS_DELETE
    (
        P_TRANID IN NUMBER,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_TRANS_7761_APPR
    (
        P_TRANID IN NUMBER,
        P_STATUS IN VARCHAR2, -- SELECT * FROM ALLCODE A WHERE A.cdtype = 'TC_ARCHIVE_TRANS' AND A.CDNAME = 'STATUS'

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE TC_ARCHIVE_DETAIL_BYQTTY
    (
        P_TRANID IN NUMBER, --TH them moi ( P_TRANID = -1 ) / TH sua gd P_TRANID = id gd
        P_ISSUEID IN NUMBER,
        P_QUANTITY IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE TC_ARCHIVE_DETAILS_GETBY_7761ID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE TC_ARCHIVE_DETAILS_BALANCE
    (
        P_PENDING IN NUMBER, -- check ca sl dang cho Duyet (0/1)
        P_RETURN OUT NUMBER
    );

    --END: GD CHUYEN PHOI CHO CHI NHANH 7761
    -- --------- ------ ------------------------------------------




    -- --------- ------ ------------------------------------------
    -- CHI TIET PHOI

    PROCEDURE TC_ARCHIVE_DETAIL_BYID
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE TC_ARCHIVE_DETAILS_UPDATE_STS
    (
        P_ID IN NUMBER,
        P_TRANID IN NUMBER,
        P_ISSUE_STATUS IN VARCHAR2, --tt phat hanh
        P_STATUS IN VARCHAR2, --trang thai luu kho
        P_TRANSTS IN VARCHAR2, -- trang thai giao dich
        P_BRANCHID IN VARCHAR2, --id chi nhanh moi

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );
    --END: CHI TIET PHOI
    -- --------- ------ ------------------------------------------



    -- --------- ------ ------------------------------------------
    -- QUAN LY PHOI HUY
     PROCEDURE TC_ARCHIVE_DETAILS_GETBY_7770ID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE TC_TRANS_7770_UPDATE_DETAILS_STS
    (
        P_TRANID IN NUMBER,
        P_STATUS IN VARCHAR2, --trang thai: Da nhap kho tai BO/ Da huy tai BO
        P_REJECTREASON IN VARCHAR2,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    );
    --END: QUAN LY PHOI HUY
    -- --------- ------ ------------------------------------------

     PROCEDURE PROC_TS_AGENCY_INFO_GET
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

     PROCEDURE PROC_TC_AR_DETAILS_INQ
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE PROC_TC_AR_DETAILS_BY_7762_7764
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE PROC_CONFIRM_EP_TRAN_DETAIL
    (
        P_TRANID        IN NUMBER,
        P_CURSOR    OUT PKG_REPORT.REF_CURSOR,
        P_CURSOR_DETAIL    OUT PKG_REPORT.REF_CURSOR
    );

    PROCEDURE TC_7700_BYID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_tc_archive_trans
IS

-- --------- ------ ------------------------------------------
--GD CHUYEN PHOI CHO CHI NHANH 7761
    PROCEDURE PROC_TRANS_7761_CHECKADD
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    )
    IS
        V_COUNT NUMBER DEFAULT 0;
        V_AMOUNT NUMBER DEFAULT 0;
        V_TLTXCD VARCHAR2(4 CHAR) DEFAULT '7761';

    BEGIN
        P_RETURN:= 0;

        --chi nhanh khong hop le
        SELECT COUNT(1) INTO V_COUNT FROM ts_agency_info B WHERE B.CODE = P_BRANCHID AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A';
        IF V_COUNT = 0 THEN
            P_RETURN := -180102;
            return;
        END IF;

        --ktra ma TCPH co dung k
        SELECT COUNT(1) INTO V_COUNT FROM ISSUERS I WHERE I.ISSUERID = P_ISSUEID AND NVL(I.DELETED, 0) = 0;
        IF V_COUNT = 0 THEN
            P_RETURN := -111120;
            return;
        END IF;

        --so luong phoi trong kho khong du
        SELECT COUNT(1) INTO V_AMOUNT FROM TC_ARCHIVE_DETAILS D
            INNER JOIN TC_ARCHIVE AR ON AR.ID  = D.ARCHIVEID AND AR.STATUS = 'A' AND NVL(AR.DELETED, 0) = 0 AND AR.ISSUERID = P_ISSUEID
            WHERE NVL(D.DELETED, 0) = 0 AND D.ISSUE_STATUS = 'N' AND D.STATUS = 'S' AND NVL(D.BRANCHID, 0) = 0 AND NVL(D.NUM01, 0) = 0;
        IF V_AMOUNT < P_AMOUNT THEN
            P_RETURN := -180101;
            return;
        END IF;

        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('TC_ARCHIVE.PROC_TRANS_7761_CHECKADD TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;


    PROCEDURE PROC_TRANS_7761_ADD
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2, --danh sach so seri cap cho chi nhanh

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich ( CHI NHANH H?I S? )
        P_RETURN OUT NUMBER
    )
    IS
        V_BRANCHID NUMBER DEFAULT 0; -- TS.AGENCY_INFO.ID (P_BRANCHID = TS_AGENCY.CODE)
        V_BUSDATE DATE DEFAULT f_busdate;
        V_TRANID NUMBER DEFAULT 0;

        V_STATUS VARCHAR2(1 CHAR) DEFAULT 'N';
        V_TRANSTS VARCHAR2(1 CHAR) DEFAULT 'N';
        V_FLAG VARCHAR2(1 CHAR) DEFAULT 'N';
        V_TLTXCD VARCHAR2(4 CHAR) DEFAULT '7761';

        V_NAME VARCHAR2(100 CHAR) DEFAULT 'Chuy\1EC3n ph\00F4i cho chi nh\00E1nh';
        V_STATES VARCHAR2(1 CHAR) DEFAULT 'S';

        V_COUNT NUMBER DEFAULT 0;

    BEGIN
        P_RETURN:= 0;
        SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;

        --LAY ID TU MA CHI NHANH
        SELECT ID INTO V_BRANCHID FROM ts_agency_info B WHERE B.CODE = P_BRANCHID AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A' AND ROWNUM = 1;

        INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT, TRAN_DATE, RECV_DATE, TRANCODE, TXDESC,
                STATUS, TRANSTS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, STATES, ISSUERID, CHAR01, LASTTIME
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, P_AMOUNT, TO_DATE(P_TRAN_DATE, 'DD/MM/YYYY'), TO_DATE(P_RECV_DATE, 'DD/MM/YYYY'), P_TRANCODE, P_TXDESC,
                V_STATUS, V_TRANSTS, V_FLAG, V_TLTXCD, V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Chuy\1EC3n ph\00F4i cho chi nh\00E1nh'), V_STATES, P_ISSUEID, P_DELIVERY_AGENCY, SYSDATE
            );

        --cap nhat TC_ARCHIVE_DETAILS.NUM01 = TRAN ID
        IF LENGTH(TRIM(P_LISTSERI)) > 0 THEN
            SELECT COUNT(1) INTO V_COUNT FROM TC_ARCHIVE_DETAILS D WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|'))) AND NVL(D.NUM01, 0) <> 0 AND NVL(D.DELETED, 0) = 0;
            IF V_COUNT > 0 THEN
                P_RETURN := -180110;
                rollback;
                return;
            END IF;

            UPDATE TC_ARCHIVE_DETAILS D SET D.NUM01 = V_TRANID WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|')) );
            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|')) )
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(V_TRANID, MYCUR.SERINO, P_RETURN);
            END LOOP;
        END IF;

        P_RETURN := 0;
        commit;

        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TRANS_7761_ADD TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;


    --IMPORT
    PROCEDURE PROC_TRANS_7761_ADD_BATCH
    (
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_SUM_AMOUNT IN NUMBER, --so luong phoi cong don ( xem den dong hien tai, so luong trong kho con du k )
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,--id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    )
    IS
        V_BRANCHID NUMBER DEFAULT 0; -- TS.AGENCY_INFO.ID (P_BRANCHID = TS_AGENCY.CODE)
        V_BUSDATE DATE DEFAULT f_busdate;
        V_TRANID NUMBER DEFAULT 0;

        V_STATUS VARCHAR2(1 CHAR) DEFAULT 'N';
        V_TRANSTS VARCHAR2(1 CHAR) DEFAULT 'N';
        V_FLAG VARCHAR2(1 CHAR) DEFAULT 'N';
        V_TLTXCD VARCHAR2(4 CHAR) DEFAULT '7761';

        V_NAME VARCHAR2(100 CHAR) DEFAULT 'Import chuy\1EC3n ph\00F4i cho chi nh\00E1nh';
        V_STATES VARCHAR2(1 CHAR) DEFAULT 'S';

        V_AMOUNT NUMBER DEFAULT 0;
        V_LISTSERI VARCHAR2(4000 CHAR) DEFAULT '';--NAO THEM M?I ADD LIST SERI


    BEGIN
        P_RETURN:= 0;
        SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;

        --LAY ID TU MA CHI NHANH
        SELECT ID INTO V_BRANCHID FROM ts_agency_info B WHERE B.CODE = P_BRANCHID AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A' AND ROWNUM = 1;

        --so luong phoi trong kho khong du
        SELECT COUNT(1) INTO V_AMOUNT FROM TC_ARCHIVE_DETAILS D
            INNER JOIN TC_ARCHIVE AR ON AR.ID  = D.ARCHIVEID AND AR.STATUS = 'A' AND NVL(AR.DELETED, 0) = 0 AND AR.ISSUERID = P_ISSUEID
            WHERE NVL(D.DELETED, 0) = 0 AND D.ISSUE_STATUS = 'N' AND D.STATUS = 'S' AND NVL(D.BRANCHID, 0) = 0 AND NVL(D.NUM01, 0) = 0;

        IF V_AMOUNT < P_AMOUNT THEN
            P_RETURN := -180101;
            return;
        END IF;

       /* IF V_AMOUNT < P_SUM_AMOUNT THEN
            pkg_log.LOGMSG('180111: HI?N CO: ' || V_AMOUNT || ' T?NG: ' || P_SUM_AMOUNT );
            P_RETURN := -180111;
            return;
        END IF;*/


        --T?ng s? l??ng phoi chuy?n cho chi nhanh > s? l??ng phoi tr?ng trong kho. Vui long ki?m tra l?i d? li?u

        --du phoi thi auto lay danh sach phoi
        /*SELECT  LISTAGG(id, '|') WITHIN GROUP (ORDER BY id, SERINO) --AS description
            FROM (
                SELECT * FROM (
                            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID
                            FROM TC_ARCHIVE_DETAILS A
                                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0 AND B.ISSUERID = P_ISSUEID
                            WHERE NVL(A.DELETED, 0) = 0 AND A.STATUS = 'S' AND A.ISSUE_STATUS = 'N' AND NVL(A.BRANCHID, 0) = 0
                                AND NVL(A.NUM01, 0) = 0
                            ORDER BY A.ID, A.SERINO
                        )
                        WHERE rownum <= P_AMOUNT
            ) ;*/


        INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT, TRAN_DATE, RECV_DATE, TRANCODE, TXDESC,
                STATUS, TRANSTS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, STATES, ISSUERID, CHAR01, LASTTIME
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, P_AMOUNT, TO_DATE(P_TRAN_DATE, 'DD/MM/YYYY'), TO_DATE(P_RECV_DATE, 'DD/MM/YYYY'), P_TRANCODE, P_TXDESC,
                V_STATUS, V_TRANSTS, V_FLAG, V_TLTXCD, V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Import chuy\1EC3n ph\00F4i cho chi nh\00E1nh'), V_STATES, P_ISSUEID, P_DELIVERY_AGENCY, SYSDATE
            );

        --l?u v?t details
        FOR MYCUR IN (
            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.ID IN
                    (
                        SELECT ID FROM (
                            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID
                            FROM TC_ARCHIVE_DETAILS A
                                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0 AND B.ISSUERID = P_ISSUEID
                            WHERE NVL(A.DELETED, 0) = 0 AND A.STATUS = 'S' AND A.ISSUE_STATUS = 'N' AND NVL(A.BRANCHID, 0) = 0
                                AND NVL(A.NUM01, 0) = 0
                            ORDER BY A.ID, A.SERINO
                        )
                        WHERE rownum <= P_AMOUNT
                    )
        ) LOOP
            PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(V_TRANID, MYCUR.SERINO, P_RETURN);
        END LOOP;
        --cap nhat TC_ARCHIVE_DETAILS.NUM01 = TRAN ID
        UPDATE TC_ARCHIVE_DETAILS D SET D.NUM01 = V_TRANID WHERE D.ID IN
                    (
                        SELECT ID FROM (
                            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID
                            FROM TC_ARCHIVE_DETAILS A
                                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0 AND B.ISSUERID = P_ISSUEID
                            WHERE NVL(A.DELETED, 0) = 0 AND A.STATUS = 'S' AND A.ISSUE_STATUS = 'N' AND NVL(A.BRANCHID, 0) = 0
                                AND NVL(A.NUM01, 0) = 0
                                AND NVL(A.TRANID_REVOKE, 0) = 0
                            ORDER BY A.ID, A.SERINO
                        )
                        WHERE rownum <= P_AMOUNT
                    );


        P_RETURN := 0;

        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TRANS_7761_ADD_BATCH TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;


    PROCEDURE PROC_TRANS_7761_UPDATE
    (
        P_TRANID IN NUMBER,
        P_BRANCHID IN VARCHAR2, --ma chi nhanh/phong giao dich nhan phoi
        P_AMOUNT IN NUMBER, --so luong phoi
        P_TRAN_DATE IN VARCHAR2, --ngay chuyen
        P_RECV_DATE IN VARCHAR2, --ngay du kien nhan phoi
        P_TRANCODE IN VARCHAR2, --ma don vi chuyen phat
        P_DELIVERY_AGENCY IN VARCHAR2, --ten don vi chuyen phat
        P_TXDESC IN VARCHAR2,

        P_ISSUEID IN NUMBER,
        P_LISTSERI IN VARCHAR2, --danh sach so seri cap cho chi nhanh

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    )
    IS
        V_BRANCHID NUMBER DEFAULT 0; -- TS.AGENCY_INFO.ID (P_BRANCHID = TS_AGENCY.CODE)
        V_BUSDATE DATE DEFAULT f_busdate;
        V_FLAG VARCHAR2(1 CHAR) DEFAULT 'N';
        V_COUNT NUMBER DEFAULT 0;

    BEGIN
        P_RETURN:= 0;

        --kiem tra trang thai giao dich: chua duyet/ chua hoan thanh moi cho chinh sua
        SELECT COUNT(1) INTO V_COUNT FROM TC_ARCHIVE_TRANS T WHERE T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.STATUS = 'N' AND T.TRANSTS = 'N';
        IF V_COUNT = 0 THEN
            P_RETURN:= -12;
            return;
        END IF;

        --lay id tu ma chi nhanh
        SELECT ID INTO V_BRANCHID FROM ts_agency_info B WHERE B.CODE = P_BRANCHID AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A' AND ROWNUM = 1;

        UPDATE TC_ARCHIVE_TRANS T SET
            BRANCHID = V_BRANCHID,
            AMOUNT = P_AMOUNT,
            TRAN_DATE = TO_DATE(P_TRAN_DATE, 'DD/MM/YYYY'),
            RECV_DATE = TO_DATE(P_RECV_DATE, 'DD/MM/YYYY'),
            TRANCODE = P_TRANCODE,
            TXDESC = P_TXDESC,
            FLAG = V_FLAG,
            ISSUERID = P_ISSUEID,
            T.MODIFIED_BY = P_TLNAME,
            T.MODIFIED_DATE = V_BUSDATE,
            T.CHAR01 = P_DELIVERY_AGENCY,
            T.LASTTIME = SYSDATE
            WHERE T.TRANID = P_TRANID;

        --l?u v?t details
        FOR MYCUR IN (
            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NVL(D.NUM01, 0) = P_TRANID
        ) LOOP
            PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
        END LOOP;
        --xoa TC_ARCHIVE_DETAILS.NUM01 cu
        UPDATE tc_archive_details D SET D.NUM01 = 0 WHERE NVL(D.NUM01, 0) = P_TRANID;

        --cap nhat TC_ARCHIVE_DETAILS.NUM01 = TRAN ID
        IF LENGTH(TRIM(P_LISTSERI)) > 0 THEN
            SELECT COUNT(1) INTO V_COUNT FROM TC_ARCHIVE_DETAILS D WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|'))) AND NVL(D.NUM01, 0) <> 0 AND NVL(D.DELETED, 0) = 0;
            IF V_COUNT > 0 THEN
                P_RETURN := -180110;
                rollback;
                return;
            END IF;

            UPDATE TC_ARCHIVE_DETAILS D SET D.NUM01 = P_TRANID WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|')) );
            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.ID IN ( SELECT COLUMN_VALUE AS ID FROM TABLE(FN_PARSER(P_LISTSERI,'|')) )
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
            END LOOP;
        END IF;

        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TRANS_7761_UPDATE TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;


    PROCEDURE PROC_TC_ARCHIVE_TRANS_DELETE
    (
        P_TRANID IN NUMBER,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
        V_BUSDATE DATE DEFAULT f_busdate;
        V_COUNT NUMBER DEFAULT 0;

    BEGIN
        P_RETURN:= 0 ;

        --kiem tra trang thai giao dich: moi them moi cho xoa ( dang chuyen hoac dang d??c sd cho chi nhanh k xoa )
        SELECT COUNT(1) INTO V_COUNT FROM TC_ARCHIVE_TRANS T WHERE T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.STATUS = 'N' AND T.TRANSTS = 'N';
        IF V_COUNT = 0 THEN
            P_RETURN:= -12;
            return;
        END IF;

        UPDATE TC_ARCHIVE_TRANS T SET
            T.DELETED = 1,
            T.MODIFIED_BY = P_TLNAME,
            T.MODIFIED_DATE = V_BUSDATE,
            T.LASTTIME = SYSDATE
            WHERE T.TRANID = P_TRANID;


        --l?u v?t details
        FOR MYCUR IN (
            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NVL(D.NUM01, 0) = P_TRANID AND NVL(D.DELETED, 0) = 0
        ) LOOP
            PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
        END LOOP;
        --xoa luon phoi gan voi gd
        UPDATE TC_ARCHIVE_DETAILS D SET
            D.NUM01 = 0,
            D.MODIFIED_BY = P_TLNAME,
            D.MODIFIED_DATE = V_BUSDATE
            WHERE NVL(D.NUM01, 0) = P_TRANID AND NVL(D.DELETED, 0) = 0;

        COMMIT;
        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TC_ARCHIVE_TRANS_DELETE TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;


    --hien tai chi co duyet
    PROCEDURE PROC_TRANS_7761_APPR
    (
        P_TRANID IN NUMBER,
        P_STATUS IN VARCHAR2, --'A': SELECT * FROM ALLCODE A WHERE A.cdtype = 'TC_ARCHIVE_TRANS' AND A.CDNAME = 'STATUS'

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
        V_COUNT NUMBER DEFAULT 0;
        V_AMOUNT NUMBER DEFAULT 0; --SO LUONG PHOI KHA DUNG
        V_QUANTITY NUMBER DEFAULT 0; --SO PHOI GIAO DICH HIEN TAI
        V_BUSDATE DATE DEFAULT f_busdate;

        V_BRANCHID NUMBER DEFAULT 0;
        V_ISSUERID NUMBER DEFAULT 0; --id TCPH
        V_TRANID NUMBER DEFAULT 0;

        V_LSERI VARCHAR2(4000) DEFAULT '';--danh sach seri nhan THUA
        V_EPSERI VARCHAR2(4000) DEFAULT '';--danh sach seri nhan THIEU

        V_LCOUNT NUMBER DEFAULT 0; --SL phoi thua
        V_EPCOUNT NUMBER DEFAULT 0; --SL phoi thieu
        V_CURR_STATUS VARCHAR2(10) DEFAULT '';
        V_COUNT_NUMBER NUMBER DEFAULT 0; --

        V_IO_ID NUMBER DEFAULT 0;
    BEGIN
        P_RETURN:= 0 ;

        SELECT T.ISSUERID, T.BRANCHID, T.AMOUNT, T.L_SERI, T.EP_SERI, T.STATUS INTO V_ISSUERID, V_BRANCHID, V_QUANTITY, V_LSERI, V_EPSERI, V_CURR_STATUS FROM TC_ARCHIVE_TRANS T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND NVL(DELETED, 0) = 0 AND TLTXCD = '7761';

        --kiem tra truoc khi cap nhat
        IF P_STATUS = 'AE' THEN -- th?a
            --trang thai giao dich khong hop le
            SELECT COUNT(1) INTO V_COUNT FROM tc_archive_trans T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND T.STATUS = 'E' AND T.TRANSTS = 'C';
            IF V_COUNT = 0 THEN
                P_RETURN := -12;
                return;
            END IF;



        ELSIF P_STATUS = 'AP' THEN --thi?u
            --trang thai giao dich khong hop le
            SELECT COUNT(1) INTO V_COUNT FROM tc_archive_trans T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND T.STATUS = 'P' AND T.TRANSTS = 'C';
            IF V_COUNT = 0 THEN
                P_RETURN := -12;
                return;
            END IF;

        ELSIF P_STATUS = 'AD' THEN --l?ch
            --trang thai giao dich khong hop le
            SELECT COUNT(1) INTO V_COUNT FROM tc_archive_trans T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND T.STATUS = 'D' AND T.TRANSTS = 'C';
            IF V_COUNT = 0 THEN
                P_RETURN := -12;
                return;
            END IF;

        ELSIF P_STATUS = 'CANCEL' THEN
            --trang thai giao dich khong hop le
            SELECT COUNT(1) INTO V_COUNT FROM tc_archive_trans T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND T.STATUS = 'A' AND T.STATES = 'T' AND T.TRANSTS = 'S';
            IF V_COUNT = 0 THEN
                P_RETURN := -12;
                return;
            END IF;

        ELSE
            --trang thai giao dich khong hop le
            SELECT COUNT(1) INTO V_COUNT FROM tc_archive_trans T WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID AND T.STATUS IN( 'N', 'P', 'E', 'D' );
            IF V_COUNT = 0 THEN
                P_RETURN := -12;
                return;
            END IF;

            IF P_STATUS = 'A' THEN
                --chi nhanh khong hop le
                SELECT COUNT(1) INTO V_COUNT FROM TS_AGENCY_INFO B WHERE B.ID = V_BRANCHID AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A';
                IF V_COUNT = 0 THEN
                    P_RETURN := -180102;
                    return;
                END IF;
                --ktra ma TCPH co dung k
                SELECT COUNT(1) INTO V_COUNT FROM ISSUERS I WHERE I.ISSUERID = V_ISSUERID AND NVL(I.DELETED, 0) = 0;
                IF V_COUNT = 0 THEN
                    P_RETURN := -111120;
                    return;
                END IF;
                --so luong phoi trong kho khong du
                SELECT COUNT(1) INTO V_AMOUNT FROM TC_ARCHIVE_DETAILS D
                    INNER JOIN TC_ARCHIVE AR ON AR.ID  = D.ARCHIVEID AND AR.STATUS = 'A' AND NVL(AR.DELETED, 0) = 0 AND AR.ISSUERID = V_ISSUERID
                    WHERE NVL(D.DELETED, 0) = 0 AND D.ISSUE_STATUS = 'N' AND D.STATUS = 'S' AND NVL(D.BRANCHID, 0) = 0;
                IF V_AMOUNT < V_QUANTITY THEN
                    P_RETURN := -180101;
                    return;
                END IF;
            END IF;
        END IF;



        --cap nhat DL
        IF P_STATUS = 'A' THEN --DUYET
            UPDATE TC_ARCHIVE_TRANS T SET
                T.STATUS = P_STATUS,
                T.TRANSTS = 'S',
                T.STATES = 'T',
                T.APPROVED_BY = P_TLNAME,
                T.APPROVED_DATE = V_BUSDATE,
                T.LASTTIME = SYSDATE
                WHERE
                T.TRANID = P_TRANID AND
                T.TLTXCD = '7761' AND
                NVL(T.DELETED, 0) = 0;

            UPDATE TC_ARCHIVE_DETAILS D SET
                D.BRANCHID = V_BRANCHID,
                D.STATUS = 'T',
                D.TRANSTS = 'S'
                WHERE
                NVL(D.NUM01, 0) = P_TRANID
                AND NVL(D.DELETED, 0) = 0;
            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NVL(D.NUM01, 0) = P_TRANID AND NVL(D.DELETED, 0) = 0
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
            END LOOP;

            --GL
            INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID,  ACCOUNTNO, CORD )
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, '7761', 'T', V_QUANTITY, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '911', 'D');

            --BC
            BEGIN
                 SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'O', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'T', P_TRANID, V_QUANTITY, '7761', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NUM01 = P_TRANID
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;
            END;

        ELSIF P_STATUS = 'R' THEN --TU CHOI
            UPDATE TC_ARCHIVE_TRANS T SET
                T.STATUS = P_STATUS,
                T.APPROVED_BY = P_TLNAME,
                T.APPROVED_DATE = V_BUSDATE,
                T.LASTTIME = SYSDATE,
                T.CHAR03 = V_CURR_STATUS
                WHERE
                T.TRANID = P_TRANID AND
                T.TLTXCD = '7761' AND
                NVL(T.DELETED, 0) = 0;

            --ch? c?p nh?t DETAILS khi t? ch?i gd chuy?n phoi ( ch?a CPN di cho chi nhanh  => t? ch?i )
            IF (V_CURR_STATUS = 'N') THEN
                --l?u v?t details
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NVL(D.NUM01, 0) = P_TRANID AND NVL(D.DELETED, 0) = 0
                ) LOOP
                    PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
                END LOOP;

                --
                UPDATE TC_ARCHIVE_DETAILS D SET
                    D.NUM01 = 0, D.NUM04 = 0
                    WHERE
                    NVL(D.NUM01, 0) = P_TRANID
                    AND NVL(D.DELETED, 0) = 0;
            END IF;



            SELECT NVL(A.RECVNUM,0) -  NVL(AMOUNT,0) INTO V_COUNT_NUMBER FROM TC_ARCHIVE_TRANS A WHERE A.TRANID = P_TRANID;
            IF V_CURR_STATUS = 'E' AND  V_COUNT_NUMBER > 0 THEN
               --th?a
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID,  ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, '7766', 'T', V_COUNT_NUMBER, P_TLNAME, V_BUSDATE, V_BRANCHID, '911', 'D');
            END IF;

            IF V_CURR_STATUS = 'D' AND  V_COUNT_NUMBER > 0 THEN
              --L?CH
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID,  ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, '7766', 'T', V_COUNT_NUMBER, P_TLNAME, V_BUSDATE, V_BRANCHID, '911', 'D');
            END IF;



        ELSIF P_STATUS = 'CANCEL' THEN --RUT LENH CHUYEN PHOI (DVKD CHUA XAC NHAN)
            UPDATE TC_ARCHIVE_TRANS T SET
                T.STATUS = 'CA',
                T.APPROVED_BY = P_TLNAME,
                T.APPROVED_DATE = V_BUSDATE,
                T.LASTTIME = SYSDATE
                WHERE
                T.TRANID = P_TRANID AND
                T.TLTXCD = '7761' AND
                NVL(T.DELETED, 0) = 0;

            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE NVL(D.NUM01, 0) = P_TRANID AND NVL(D.BRANCHID, 0) = V_BRANCHID AND NVL(D.DELETED, 0) = 0
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
            END LOOP;
            UPDATE TC_ARCHIVE_DETAILS D SET
                D.NUM01 = 0,
                D.BRANCHID = 0,
                D.STATUS = 'S',
                D.TRANSTS = 'N'
                WHERE
                NVL(D.NUM01, 0) = P_TRANID AND NVL(D.BRANCHID, 0) = V_BRANCHID
                AND NVL(D.DELETED, 0) = 0;

                --Sinh GL d? back l?i GL d? sinh do c?p phoi cho chi nhanh tr??c do
                --7766: Rut l?nh: khong sinh trans / ch? sinh tltxcd ? b?ng GL
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID,  ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, '7766', 'T',0 - V_QUANTITY, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '911', 'D');

            --BC:
            PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DELETE(P_TRANID);

        ELSIF P_STATUS = 'AP' THEN  --duyet thieu
            SELECT COUNT(1) INTO V_EPCOUNT FROM ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) );
            SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;
            INSERT INTO TC_ARCHIVE_TRANS
            (
                 TRANID, BRANCHID, AMOUNT,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, LASTTIME, ISSUERID
            )
            VALUES
            (
                 V_TRANID, V_BRANCHID, V_EPCOUNT,
                'C', 'N', '7764', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Duy\1EC7t x\00E1c nh\1EADn chi nh\00E1nh nh\1EADn thi\1EBFu ph\00F4i'), SYSDATE, V_ISSUERID
            );

            UPDATE TC_ARCHIVE_TRANS T SET
                T.TRANID_EP = V_TRANID,
                T.STATUS = 'C'
                WHERE T.TRANID  = P_TRANID AND T.TLTXCD = '7761' AND NVL(T.DELETED, 0) = 0;

            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                    AND D.BRANCHID = V_BRANCHID
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
            END LOOP;
            --thi?u thi cho phoi ? EP_SERI v? kho
            UPDATE TC_ARCHIVE_DETAILS D SET
                D.STATUS = 'S',
                D.TRANSTS = 'N',

                D.CHAR02 = D.BRANCHID || '|' || D.NUM01,
                D.BRANCHID = 0,
                D.NUM01 = 0
                WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                    AND D.BRANCHID = V_BRANCHID;

            --GL
           INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID  , ACCOUNTNO, CORD)
            VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, V_TRANID, '7764', 'T', V_EPCOUNT, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '921', 'D' );

            --BC
            BEGIN
                 SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'I', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'T', P_TRANID, V_EPCOUNT, '7764', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;
            END;


        ELSIF P_STATUS  = 'AE' THEN --duyet thua
            SELECT COUNT(1) INTO V_LCOUNT FROM ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) );
            SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;
            INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, LASTTIME, ISSUERID
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, V_LCOUNT,
                'C', 'N', '7762', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Duy\1EC7t x\00E1c nh\1EADn chi nh\00E1nh nh\1EADn th\1EEBa ph\00F4i'), SYSDATE, V_ISSUERID
            );

            UPDATE TC_ARCHIVE_TRANS T SET
                T.NUM02 = V_TRANID,
                T.STATUS = 'C'
                WHERE T.TRANID  = P_TRANID AND T.TLTXCD = '7761' AND NVL(T.DELETED, 0) = 0;

            --l?u v?t details
            FOR MYCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(p_tranid, MYCUR.SERINO, P_RETURN);
            END LOOP;
            --th?a thi cho luon: L_SERI
            UPDATE TC_ARCHIVE_DETAILS D SET
                D.NUM01 = P_TRANID,
                D.STATUS = 'P',
                D.TRANSTS = 'C',
                D.CHAR03 = D.BRANCHID || '|' || D.NUM01,
                D.BRANCHID = V_BRANCHID
                WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) );

            --gl:
            INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID, ACCOUNTNO, CORD)
             VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, V_TRANID, '7762', 'T', V_LCOUNT, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '911', 'D');

             BEGIN
                --BC
                SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'O', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'T', P_TRANID, V_LCOUNT, '7762', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;

                SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'I', V_BRANCHID, 'I', 'T', P_TRANID, V_LCOUNT, '7762', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;
             END;

            --------------------------------------------------------------------approve deviation
        ELSIF P_STATUS  = 'AD' THEN --duyet lech

            --1.thi?u
            SELECT COUNT(1) INTO V_EPCOUNT FROM ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) );
            SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;
            INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, LASTTIME, ISSUERID
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, V_EPCOUNT,
                'C', 'N', '7764', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Duy\1EC7t x\00E1c nh\1EADn chi nh\00E1nh nh\1EADn l\1EC7ch ph\00F4i(thi\1EBFu)'), SYSDATE, V_ISSUERID
            );

            UPDATE TC_ARCHIVE_TRANS T SET
                T.TRANID_EP = V_TRANID,
                T.STATUS = 'C'
                WHERE T.TRANID  = P_TRANID AND T.TLTXCD = '7761' AND NVL(T.DELETED, 0) = 0;


            --l?u v?t details
            FOR MCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D
                    WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                        AND D.BRANCHID = V_BRANCHID
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(P_TRANID, MCUR.SERINO, P_RETURN);
            END LOOP;
            --l?ch thi?u thi cho phoi ? EP_SERI v? kho
            UPDATE TC_ARCHIVE_DETAILS D SET
                D.STATUS = 'S',
                D.TRANSTS = 'N',
                D.CHAR02 = D.BRANCHID || '|' || D.NUM01,
                D.BRANCHID = 0,
                D.NUM01 = 0
                WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                    AND D.BRANCHID = V_BRANCHID;

            --BC
            BEGIN
                SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID,V_BUSDATE, 'I', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'T', P_TRANID, V_EPCOUNT, '7764', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_EPSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;

            END;

            --2.th?a
            SELECT COUNT(1) INTO V_LCOUNT FROM ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) );
            SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;
            INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, LASTTIME, ISSUERID
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, V_LCOUNT,
                'C', 'N', '7762', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('Duy\1EC7t x\00E1c nh\1EADn chi nh\00E1nh nh\1EADn l\1EC7ch ph\00F4i(th\1EEBa)'), SYSDATE, V_ISSUERID
            );

            UPDATE TC_ARCHIVE_TRANS T SET
                T.NUM02 = V_TRANID,
                T.STATUS = 'C'
                WHERE T.TRANID  = P_TRANID AND T.TLTXCD = '7761' AND NVL(T.DELETED, 0) = 0;

            --l?u v?t details
            FOR MCUR IN (
                SELECT SERINO FROM TC_ARCHIVE_DETAILS D
                    WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
            ) LOOP
                PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(P_TRANID, MCUR.SERINO, P_RETURN);
            END LOOP;
            --l?ch th?a thi cho luon: L_SERI
            UPDATE TC_ARCHIVE_DETAILS D SET
                D.NUM01 = P_TRANID,
                D.STATUS = 'P',
                D.TRANSTS = 'C',
                D.CHAR03 = D.BRANCHID || '|' || D.NUM01,
                D.BRANCHID = V_BRANCHID
                WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) );


            --sinh GL l?ch:
                --V_LCOUNT:  TH?A
                --V_EPCOUNT: THI?U

                -- THI?U
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID  , ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, V_TRANID, '7764', 'T', V_EPCOUNT, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '921', 'D' );

                 -- TH?A
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID  , ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, V_TRANID, '7762', 'T', V_LCOUNT, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '911', 'D' );

            --BC
            BEGIN

                SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'O', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'T', P_TRANID, V_LCOUNT, '7762', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;

                SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'I', V_BRANCHID, 'I', 'T', P_TRANID, V_LCOUNT, '7762', V_ISSUERID);
                FOR MYCUR IN (
                    SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.SERINO  IN ( SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO FROM TABLE( FN_PARSER (V_LSERI,',') ) )
                ) LOOP
                    PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                END LOOP;
            END;
            --------------------------------------------------------------------
        END IF;

        COMMIT;
        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TRANS_7761_APPR TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;

    --AUTO FILL: lay danh sach phoi dua vao so luong
    PROCEDURE TC_ARCHIVE_DETAIL_BYQTTY
    (
        P_TRANID IN NUMBER, --TH them moi ( P_TRANID = -1 ) / TH sua gd P_TRANID = id gd
        P_ISSUEID IN NUMBER,
        P_QUANTITY IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

        V_NUM01 VARCHAR2(200) DEFAULT '0';

    BEGIN

        IF P_TRANID = -1 THEN --add
            V_NUM01 := '0';
        ELSE --edit
            V_NUM01 := '0,' || P_TRANID;
        END IF;



        OPEN P_CURSOR FOR
            SELECT * FROM (
                SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME, '' FO_CONFIRM
                FROM TC_ARCHIVE_DETAILS A
                    INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0 AND B.ISSUERID = P_ISSUEID
                    INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0

                WHERE NVL(A.DELETED, 0) = 0 AND A.STATUS = 'S' AND A.ISSUE_STATUS = 'N' AND NVL(A.BRANCHID, 0) = 0
                    AND NVL(A.NUM01, 0) IN (SELECT COLUMN_VALUE AS NUM01 FROM TABLE(FN_PARSER(V_NUM01,',')))
                    AND NVL(A.TRANID_REVOKE, 0) = 0
                    AND NVL(A.NUM04, 0) = 0  -- NUM04> 0 : branchid dang bao nhan thua phoi
                ORDER BY A.ID, A.SERINO
            )
            WHERE rownum <= P_QUANTITY;


        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_ARCHIVE_DETAIL_BYQTTY TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;


    PROCEDURE TC_ARCHIVE_DETAILS_GETBY_7761ID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN

        OPEN P_CURSOR FOR
            /*SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME
            FROM TC_ARCHIVE_DETAILS A
                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                INNER JOIN TC_ARCHIVE_TRANS T ON NVL(A.NUM01, 0) = T.TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'
                INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
            WHERE NVL(A.DELETED, 0) = 0 AND NVL(A.NUM01, 0) = P_TRANID ORDER BY A.SERINO;*/

            SELECT AL.* FROM
            (
                SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME,
                    NULL AS FO_CONFIRM
                FROM TC_ARCHIVE_DETAILS A
                    INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                    INNER JOIN TC_ARCHIVE_TRANS T ON NVL(A.NUM01, 0) = T.TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'
                    INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0

                WHERE NVL(A.DELETED, 0) = 0 AND NVL(A.NUM01, 0) = P_TRANID
                    AND A.SERINO NOT IN
                    (
                        SELECT SERINO
                        FROM  TC_ARCHIVE_TRANS T, TC_ARCHIVE_DETAILS A
                        WHERE NVL(A.DELETED, 0) = 0
                            AND A.SERINO IN
                            (
                                SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')
                                                    AS SERINO
                                                    FROM TABLE( FN_PARSER ( (SELECT NVL(EP_SERI, '') EP_SERI FROM TC_ARCHIVE_TRANS WHERE TRANID  = P_TRANID), ',') )
                            )
                            AND T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'
                    )
                    AND T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'


                --LEN DS NH?N TH?A
                UNION ALL
                SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME,
                    UNISTR('Nh\1EADn th\1EEBa') AS FO_CONFIRM
                FROM  TC_ARCHIVE_TRANS T, TC_ARCHIVE_DETAILS A
                    INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                    INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
                WHERE NVL(A.DELETED, 0) = 0
                    AND A.SERINO IN
                    (
                        SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')
                                            AS SERINO
                                            FROM TABLE( FN_PARSER ( (SELECT NVL(L_SERI, '') L_SERI FROM TC_ARCHIVE_TRANS WHERE TRANID  = P_TRANID), ',') )
                    )
                    AND T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'


                --LEN DS NH?N THI?U
                UNION ALL
                SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME,
                    UNISTR('Nh\1EADn thi\1EBFu') AS FO_CONFIRM
                FROM  TC_ARCHIVE_TRANS T, TC_ARCHIVE_DETAILS A
                    INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                    INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
                WHERE NVL(A.DELETED, 0) = 0
                    AND A.SERINO IN
                    (
                        SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')
                                            AS SERINO
                                            FROM TABLE( FN_PARSER ( (SELECT NVL(EP_SERI, '') EP_SERI FROM TC_ARCHIVE_TRANS WHERE TRANID  = P_TRANID), ',') )
                    )
                    AND T.TRANID = P_TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'


            )AL
            ORDER BY AL.SERINO;


        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_ARCHIVE_DETAILS_GETBY_7761ID TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;

    PROCEDURE TC_ARCHIVE_DETAILS_BALANCE
    (
        P_PENDING IN NUMBER, --1/0: 1:tra ve so du phoi trong kho da tru so luong cho chuyen cho chi nhanh
        P_RETURN OUT NUMBER
    )
    IS
        V_BALANCE NUMBER DEFAULT 0;
        V_AMT_PENDING NUMBER DEFAULT 0;

    BEGIN
        SELECT COUNT(1) INTO V_BALANCE FROM TC_ARCHIVE_DETAILS A
            WHERE NVL(A.DELETED, 0) = 0 AND A.STATUS = 'S' AND A.ISSUE_STATUS = 'N' AND NVL(A.branchid, 0) = 0;

        --check ca so luong cho duyet ( TH chuyen chi nhanh khac)
        IF P_PENDING = 1 THEN
            SELECT NVL(SUM(AMOUNT), 0) INTO V_AMT_PENDING FROM TC_ARCHIVE_TRANS T WHERE T.TLTXCD = '7761' AND NVL(T.DELETED, 0) = 0 AND T.transts = 'N' AND T.STATUS = 'N';
            IF (V_BALANCE - V_AMT_PENDING) < 0 THEN
                V_BALANCE := 0;
            ELSE
                V_BALANCE := V_BALANCE - V_AMT_PENDING;
            END IF;
        END IF;

        P_RETURN := V_BALANCE;

        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN := 0;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TRANS_7761_APPR TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));

    END;

    --END: GD CHUYEN PHOI CHO CHI NHANH 7761
    -- --------- ------ ------------------------------------------




    -- --------- ------ ------------------------------------------

    -- CHI TIET PHOI
    PROCEDURE TC_ARCHIVE_DETAIL_BYID
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN


            OPEN P_CURSOR FOR
            SELECT * FROM (
                SELECT
                    BR.CODE BRCODE, BR.NAME BRNAME,
                    I.SHORTNAME, I.ISSUERID, I.ISSUERNAME,
                    AL1.VN_CDCONTENT AS STATUS_TEXT,
                    AL2.VN_CDCONTENT AS TRANSTS_TEXT,
                    AL3.VN_CDCONTENT AS ISSUE_STATUS_TEXT,
                    A.*
                FROM TC_ARCHIVE_DETAILS A
                    INNER JOIN TC_ARCHIVE AR ON AR.ID = A.ARCHIVEID AND NVL(AR.DELETED, 0) = 0 AND AR.STATUS = 'A'
                    INNER JOIN ISSUERS I ON I.ISSUERID = AR.ISSUERID AND NVL(I.DELETED, 0) = 0
                    LEFT JOIN TS_AGENCY_INFO BR ON BR.ID = A.BRANCHID AND NVL(BR.DELETED, 0) = 0 AND BR.STATUS = 'A'

                    LEFT JOIN ALLCODE  AL1 ON  AL1.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL1.CDNAME = 'STATUS' AND A.STATUS = AL1.CDVAL
                    LEFT JOIN ALLCODE  AL2 ON  AL2.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL2.CDNAME = 'TRANSTS' AND A.TRANSTS = AL2.CDVAL
                    LEFT JOIN ALLCODE  AL3 ON  AL3.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL3.CDNAME = 'ISSUE_STATUS' AND A.ISSUE_STATUS = AL3.CDVAL
                WHERE
                    NVL(A.DELETED, 0) = 0
                ORDER BY I.SHORTNAME, BR.NAME, A.ID, A.SERINO
            )
            WHERE ID = P_ID;




        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_ARCHIVE_DETAIL_BYID TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;



    --tra cuu gd, cap nhat trang thai di chuyen cua phoi
    --doi thanh man hinh thay doi thong tin phoi: trang thai + chi nhanh
    PROCEDURE TC_ARCHIVE_DETAILS_UPDATE_STS
    (
        P_ID IN NUMBER,
        P_TRANID IN NUMBER,
        P_ISSUE_STATUS IN VARCHAR2, --tt phat hanh
        P_STATUS IN VARCHAR2, --trang thai luu kho
        P_TRANSTS IN VARCHAR2, -- trang thai giao dich
        P_BRANCHID IN VARCHAR2, --CODE chi nhanh moi ( cho phep doi CN )  -_-

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    )
    IS
        V_COUNT NUMBER DEFAULT 0;
        V_SERINO VARCHAR2(100 CHAR) DEFAULT '';

        V_CURR_BRID VARCHAR2(10 CHAR) DEFAULT '0';
        V_CURR_STATUS VARCHAR2(10) DEFAULT '';
        V_CURR_ISSUE_STATUS VARCHAR2(10) DEFAULT '';
        V_CURR_TRANSTS VARCHAR2(10) DEFAULT '';

        V_TRANID NUMBER;
        V_TRANSTS VARCHAR2(10) DEFAULT 'N';
        V_ISSUERID NUMBER DEFAULT 0; --id TCPH
        V_BUSDATE DATE := F_BUSDATE;

        V_BRANCHID NUMBER DEFAULT 0;
    BEGIN
        P_RETURN:= 0;


        IF LENGTH(P_BRANCHID) > 0 THEN
            SELECT NVL(ID, 0) INTO V_BRANCHID FROM ts_agency_info B WHERE B.CODE = to_char(P_BRANCHID) AND NVL(B.DELETED, 0) = 0 AND B.STATUS = 'A' AND ROWNUM = 1;
        END IF;


        IF P_TRANID <> 0 THEN
            SELECT NVL(T.ISSUERID, 0) INTO V_ISSUERID FROM TC_ARCHIVE_TRANS T
                WHERE NVL(T.DELETED, 0) = 0 AND T.TRANID = P_TRANID;
        END IF;

        V_TRANSTS := P_TRANSTS;
        IF P_STATUS = 'T' THEN
            V_TRANSTS := 'S';
        END IF;

        /*
        STATES = T -> TRANSTS = S, CON LAI = C

        TRANS TBL:
        TRANID_EP: ID CUA PHOI CHINH SUA THONG TIN
        CHAR01: OLD|NEW STATUS
        CHAR02: OLD|NEW ISSUE_STATUS
        CHAR03: OLD|NEW TRANSTS
        */
        SELECT D.BRANCHID, D.STATUS, D.ISSUE_STATUS, D.TRANSTS
            INTO V_CURR_BRID, V_CURR_STATUS, V_CURR_ISSUE_STATUS, V_CURR_TRANSTS
            FROM TC_ARCHIVE_DETAILS D WHERE ID = P_ID;

        SELECT SEQ_TC_ARCHIVE_TRANS.NEXTVAL INTO V_TRANID FROM DUAL;
        IF V_CURR_BRID <> V_BRANCHID THEN --co sua chi nhanh
            INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, BRANCHID_OLD, AMOUNT, TXDESC,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, ISSUERID, LASTTIME,
                TRANID_EP, CHAR01, CHAR02, CHAR03
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, V_CURR_BRID, 1, UNISTR('S\1EEDa th\00F4ng tin tr\1EA1ng th\00E1i v\00E0 chi nh\00E1nh c\1EE7a ph\00F4i'),
                'N', 'N', '7700', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('S\1EEDa th\00F4ng tin tr\1EA1ng th\00E1i v\00E0 chi nh\00E1nh c\1EE7a ph\00F4i'), V_ISSUERID, SYSDATE,
                P_ID, V_CURR_STATUS || '|' || P_STATUS, V_CURR_ISSUE_STATUS || '|' || P_ISSUE_STATUS, V_CURR_TRANSTS || '|' || V_TRANSTS
            );

        ELSIF V_CURR_STATUS <> P_STATUS OR V_CURR_ISSUE_STATUS <> P_ISSUE_STATUS OR P_TRANSTS <> V_TRANSTS THEN  --chi sua trang thai
            INSERT INTO TC_ARCHIVE_TRANS
            (
                TRANID, BRANCHID, AMOUNT, TXDESC,
                STATUS, FLAG, TLTXCD, BUSDATE,
                DELETED, CREATED_BY, CREATED_DATE,
                NAME, ISSUERID, LASTTIME,
                TRANID_EP,CHAR01, CHAR02, CHAR03
            )
            VALUES
            (
                V_TRANID, V_BRANCHID, 1, UNISTR('S\1EEDa th\00F4ng tin tr\1EA1ng th\00E1i c\1EE7a ph\00F4i'),
                'N', 'N', '7700', V_BUSDATE,
                0, P_TLNAME, V_BUSDATE,
                UNISTR('S\1EEDa th\00F4ng tin tr\1EA1ng th\00E1i c\1EE7a ph\00F4i'), V_ISSUERID, SYSDATE,
                P_ID, V_CURR_STATUS || '|' || P_STATUS, V_CURR_ISSUE_STATUS || '|' || P_ISSUE_STATUS, V_CURR_TRANSTS || '|' || V_TRANSTS
            );
        END IF;


        --c?p nh?t tr?ng thai phat hanh va l?u kho
        UPDATE TC_ARCHIVE_DETAILS D SET
            D.ISSUE_STATUS = P_ISSUE_STATUS,
            D.BRANCHID = V_BRANCHID,
            D.STATUS = P_STATUS,
            D.TRANSTS = V_TRANSTS
            WHERE D.ID = P_ID;
         --l?u v?t details
         SELECT D.SERINO INTO V_SERINO FROM TC_ARCHIVE_DETAILS D WHERE ID = P_ID;
            PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(P_TRANID, V_SERINO, P_RETURN);


        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_ARCHIVE_DETAIL_UPDATE_STS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;

    --END: CHI TIET PHOI
    -- --------- ------ ------------------------------------------






    -- --------- ------ ------------------------------------------
    -- QUAN LY PHOI HUY

     PROCEDURE TC_ARCHIVE_DETAILS_GETBY_7770ID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN

        OPEN P_CURSOR FOR
            /*SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME
            FROM TC_ARCHIVE_DETAILS A
                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                INNER JOIN TC_ARCHIVE_TRANS T ON NVL(A.TRANID_RETURN, 0) = T.TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7770'
                INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
            WHERE NVL(A.DELETED, 0) = 0 AND NVL(A.TRANID_RETURN, 0) = P_TRANID ORDER BY A.SERINO;*/

            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME,
                AL1.VN_CDCONTENT ISSUE_STATUS_TXT,
                AL2.VN_CDCONTENT STATUS_TXT,
                AL3.VN_CDCONTENT C_STATES_TXT
            FROM TC_ARCHIVE_DETAILS A
                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                INNER JOIN TC_ARCHIVE_TRANS T ON NVL(A.TRANID_RETURN, 0) = T.TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD IN( '7770', '7773' )
                INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
                LEFT JOIN ALLCODE AL1 ON AL1.CDVAL = A.ISSUE_STATUS AND AL1.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL1.CDNAME = 'ISSUE_STATUS'
                LEFT JOIN ALLCODE AL2 ON AL2.CDVAL = A.STATUS AND AL2.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL2.CDNAME = 'STATUS'
                LEFT JOIN ALLCODE AL3 ON AL3.CDVAL = A.C_STATES AND AL3.CDTYPE = 'TC_ARCHIVE_DETAIL' AND AL3.CDNAME = 'C_STATES'
                LEFT JOIN (
                                SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')
                                    AS SERINO
                                    FROM TABLE( FN_PARSER ( (SELECT NVL(L_SERI, '') L_SERI FROM TC_ARCHIVE_TRANS WHERE TRANID  = P_TRANID), ',') )
                          ) LSERI ON A.SERINO = LSERI.SERINO
                LEFT JOIN (
                                SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')
                                    AS SERINO
                                    FROM TABLE( FN_PARSER ( (SELECT NVL(EP_SERI, '') EP_SERI FROM TC_ARCHIVE_TRANS WHERE TRANID  = P_TRANID), ',') )
                          ) EPSERI ON A.SERINO = EPSERI.SERINO
            WHERE NVL(A.DELETED, 0) = 0 AND NVL(A.TRANID_RETURN, 0) = P_TRANID ORDER BY A.SERINO;


        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_ARCHIVE_DETAILS_GETBY_7770ID TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;


    --CAP NHAT TRANG THAI PHOI( TU GIAO DICH HUY PHOI )
    PROCEDURE TC_TRANS_7770_UPDATE_DETAILS_STS
    (
        P_TRANID IN NUMBER,
        P_STATUS IN VARCHAR2, --trang thai: Da nhap kho tai BO/ Da huy tai BO
        P_REJECTREASON IN VARCHAR2,

        P_TLNAME IN VARCHAR2,
        P_BRID IN VARCHAR2, --id chi nhanh tao giao dich
        P_RETURN OUT NUMBER
    )
    IS
        V_COUNT NUMBER DEFAULT 0;
        V_BUSDATE DATE DEFAULT F_BUSDATE;

        --gd
        V_T_TRANSTS VARCHAR2(2) DEFAULT 'C'; --TT gd:
        V_T_STATES VARCHAR2(2) DEFAULT ''; --TT l?u kho
        V_T_STATUS VARCHAR2(2) DEFAULT ''; --TT ti?n trinh gd:

        --phoi
        V_D_TRANSTS VARCHAR2(2) DEFAULT 'C'; --TT gd:
        V_D_ISSUE_STATUS VARCHAR2(2) DEFAULT 'CH'; --TT phat hanh(sd):
        V_D_STATUS VARCHAR2(2) DEFAULT ''; --TT luu kho

        --validate param
        V_TLTXCD VARCHAR2(10 CHAR) DEFAULT '';
        V_NUMBER_BROKEN NUMBER DEFAULT 0;
        V_CURR_STATES VARCHAR2(5) DEFAULT '';
        V_CURR_STATUS VARCHAR2(5) DEFAULT '';
        V_CURR_TRANSTS VARCHAR2(5) DEFAULT '';
        V_NUMBER_LOST NUMBER DEFAULT 0;
        V_CURBRANCHID NUMBER DEFAULT 0;
        V_NUMBER_01 NUMBER DEFAULT 0;
        V_TS_SEACCTID NUMBER;
        V_RETURN NUMBER;
        V_RETURN_ERROR VARCHAR2(1000);

        V_ISSUERID NUMBER DEFAULT 0;
        V_COUNT_EX NUMBER DEFAULT 0;
        V_IO_ID NUMBER DEFAULT 0;
    BEGIN
        P_RETURN:= 0;

        SELECT T.TLTXCD, T.STATES, T.STATUS, T.TRANSTS, T.BRANCHID, T.ISSUERID INTO V_TLTXCD, V_CURR_STATES, V_CURR_STATUS, V_CURR_TRANSTS, V_CURBRANCHID, V_ISSUERID
            FROM TC_ARCHIVE_TRANS T WHERE T.TRANID  = P_TRANID AND NVL(T.DELETED, 0) = 0;
        IF V_TLTXCD <> '7770' AND V_TLTXCD <> '7773' THEN
            P_RETURN:= -180104;
            return;
        END IF;

        --D?M S? PHOI H?NG DO GIA H?N SP
        SELECT COUNT(0) INTO V_COUNT_EX FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES = 'EX';

        IF (P_STATUS = 'S') THEN  --nh?n dc b?n phoi h?y/ BB - xac nh?n t?i BO
            V_T_STATES := 'S';--luu kho BO
            V_T_STATUS := 'A2';--duyet
            V_D_STATUS := 'S';--luu kho BO

            --h?y do chuy?n nh??ng OTC thi khong c?n BO xac nh?n - ch? c?n chuy?n tr? TCPH luon
            SELECT COUNT(1) INTO V_NUMBER_BROKEN FROM TC_ARCHIVE_DETAILS TC  WHERE  TC.C_STATES NOT IN ( 'CO' ) AND NVL(TC.DELETED, 0) = 0 AND TRANID_RETURN = P_TRANID;
            IF V_NUMBER_BROKEN = 0 THEN
                P_RETURN := -180103;
                return;
            END IF;

            --Giao d?ch d? d??c BO xac nh?n
            IF V_CURR_STATES = 'S' AND V_CURR_TRANSTS = 'C' THEN
                P_RETURN := -180105;
                return;
            END IF;

            --GD d? d??c xac nh?n chuy?n tr? TCPH
            IF V_CURR_STATES = 'PI' AND V_CURR_TRANSTS = 'C' THEN
                P_RETURN := -180106;
                return;
            END IF;

            --GD ch?a g?i chuy?n phat
            IF V_CURR_TRANSTS <> 'S' THEN
                P_RETURN := -180107;
                return;
            END IF;

            SELECT COUNT(1) INTO V_COUNT FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES = 'LB';
            SELECT T.AMOUNT INTO V_NUMBER_LOST FROM TC_ARCHIVE_TRANS T WHERE TRANID = P_TRANID;
            IF V_COUNT = V_NUMBER_LOST THEN
                --la giao dich chi chua nhung phoi mat trang tai DVKD thi chi chuyen trang thai gd (trans)
                V_T_STATES := 'LB';
                V_T_STATUS := 'C';
            ELSIF V_TLTXCD = '7773' AND V_COUNT_EX = 0 THEN   --tr?ng thai gd k h?p l?
                P_RETURN := -880201;
                return;
            ELSE

                --LY B?O S?A BUG 155829: 7773: EP, BS, CQ, "EX-ok"    C?: 'CO','EX','CQ','EP', 'BS'
                /*--c?p nh?t tr?ng thai phoi huy FO
                UPDATE TC_ARCHIVE_DETAILS D SET
                    D.ISSUE_STATUS = V_D_ISSUE_STATUS,
                    D.STATUS = V_D_STATUS,
                    D.TRANSTS = V_D_TRANSTS
                    WHERE D.TRANID_RETURN = P_TRANID AND NVL(D.DELETED, 0) = 0 AND D.C_STATES NOT IN  ('CO','EX','CQ','EP', 'BS');

                --c?p nh?t tr?ng thai phoi huy tu dong khi: chuyen nhuong, chuyen sp, thuc hien quyen, dao han sp
                UPDATE TC_ARCHIVE_DETAILS D SET
                    D.STATUS = V_D_STATUS,
                    D.TRANSTS = V_D_TRANSTS
                    WHERE D.TRANID_RETURN = P_TRANID AND NVL(D.DELETED, 0) = 0 AND D.C_STATES IN  ('CO','EX','CQ','EP');*/

                 UPDATE TC_ARCHIVE_DETAILS D SET
                    D.ISSUE_STATUS = V_D_ISSUE_STATUS,
                    D.STATUS = V_D_STATUS,
                    D.TRANSTS = V_D_TRANSTS
                    WHERE D.TRANID_RETURN = P_TRANID AND NVL(D.DELETED, 0) = 0 AND D.C_STATES NOT IN  ('EX');
                 --END LY B?O S?A
            END IF;


            --sinh GL
            -- D?M CAC S? PHOI H?Y KHONG PH?I DO M?T TR?NG TRONG DETAIL
              SELECT COUNT(0) INTO V_NUMBER_01 FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES <> 'LB';
              IF (V_NUMBER_01 > 0) THEN
                 INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID , ACCOUNTNO, CORD)
                 VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, V_TLTXCD, 'T', V_NUMBER_01, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '921', 'D' );
             END IF;


             --BC
              IF V_TLTXCD  = '7770' THEN
                 V_NUMBER_01 := 0;
                 SELECT COUNT(0) INTO V_NUMBER_01 FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES  <> 'LB';
                 IF V_NUMBER_01 > 0 THEN
                    BEGIN
                         SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                        PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'I', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'H', P_TRANID, V_NUMBER_01, '7770', V_ISSUERID);
                        FOR MYCUR IN (
                            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE TRANID_RETURN = P_TRANID
                        ) LOOP
                            PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                        END LOOP;
                    END;

                 END IF;
             END IF;

             --BC
             IF V_TLTXCD  = '7773' THEN
                --chi huy do gia han san pham: EX
                 IF V_COUNT_EX > 0 THEN
                    BEGIN
                         SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                        PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'I', PKG_TC_COMMOM.GET_HO_BRID(), 'I', 'H', P_TRANID, V_NUMBER_01, '7773', V_ISSUERID);
                        FOR MYCUR IN (
                            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE TRANID_RETURN = P_TRANID
                        ) LOOP
                            PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                        END LOOP;
                    END;

                 END IF;
             END IF;


         FOR VC IN (
               SELECT A.ID, A.ARCHIVEID, A.TRANID_ARCHIVE, A.TRANID_REVOKE,
                A.TRANID_RETURN, A.TRANID_BACK, A.SERINO, A.SERINO_OLD,
                A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.C_STATES, A.BRANCHID,
                A.BRANCHID_OLD, A.FILENAME, A.FILEPATH, A.NUM01, A.NUM02,
                A.NUM03, A.NUM04, A.NUM05, A.CHAR01, A.CHAR02, A.CHAR03,
                A.CHAR04, A.CHAR05, A.DELETED, A.TXDESC, A.CREATED_BY,
                A.CREATED_DATE, A.MODIFIED_BY, A.MODIFIED_DATE, A.APPROVED_BY,
                A.APPROVED_DATE, A.ALLOW_PRINT_DATE, A.CANCEL_BY, A.CANCEL_DATE,
                A.CONFIRM_BY, A.CONFIRM_DATE, A.LST_SEMAST_SERI_ID
             FROM TC_ARCHIVE_DETAILS A
             INNER JOIN TC_ARCHIVE_TRANS TRAN ON A.TRANID_RETURN = TRAN.TRANID
              WHERE   A.C_STATES = 'EX'
            )
            LOOP
               -- UPDATE DETAIL
                UPDATE  TC_ARCHIVE_DETAILS A
                  SET STATUS = 'S',
                   A.TRANSTS = 'C',
                  A.MODIFIED_BY = P_TLNAME,
                  A.MODIFIED_DATE = SYSDATE
                  WHERE A.SERINO = VC.SERINO;
                -- KIEM TRA XEM CO SINH PHOI HAY KHONG
                SELECT COUNT(0) INTO V_COUNT FROM  TC_SEMAST_SERI A WHERE A.SERINO = VC.SERINO;
                 IF V_COUNT > 0 THEN
                     SELECT MAX(A.TS_SEACCTID) INTO V_TS_SEACCTID  FROM TC_SEMAST_SERI A   WHERE   A.SERINO = VC.SERINO;
                        PKG_TC_SEMAST_SERI.PROC_TC_SERI_INSERT_WITH_OUT_VALIDATE(V_RETURN, V_RETURN_ERROR, V_TS_SEACCTID, P_TLNAME, '8100', 'GIA HAN SAN PHAN', 0,
                         V_BUSDATE,  PKG_TC_COMMOM.GET_HO_BRID(), VC.TRANID_RETURN,  VC.LST_SEMAST_SERI_ID );
                        IF V_RETURN < 0 THEN
                            P_RETURN := V_RETURN;
                            RETURN;
                         END IF;
                END IF;

            END LOOP;




        ELSIF (P_STATUS = 'D') THEN --sau khi l?p BBBG chuy?n tr? TCPH
            V_T_STATES := 'PI';--chuyen tra TCPH
            V_T_STATUS := 'C';--hoan thanh
            V_D_STATUS := 'PI';--chuyen tra TCPH


            --m?t sau khi in s? h?u va m?t phoi tr?ng thi k c?n xac nh?n chuy?n tr? TCPH
            SELECT COUNT(1) INTO V_NUMBER_BROKEN FROM TC_ARCHIVE_DETAILS TC  WHERE  TC.C_STATES NOT IN ( 'LB', 'CL' ) AND NVL(TC.DELETED, 0) = 0 AND TRANID_RETURN = P_TRANID;
            IF V_NUMBER_BROKEN = 0 THEN
                P_RETURN := -180112;
                return;
            END IF;

            --Giao d?ch d? d??c xac nh?n chuy?n tr? TCPH
            IF V_CURR_STATES = 'PI' AND V_CURR_TRANSTS = 'C' THEN
                P_RETURN := -180108;
                return;
            END IF;

            --C?n xac nh?n trang thai giao dich-> l?u kho BO tr??c khi chuy?n tr? TCPH
            IF V_CURR_STATES <> 'S' THEN
                P_RETURN := -180109;
                return;
            END IF;


            --RIENG 7773 CH? CHO XAC NH?N CHUY?N TR? TCPH KHI GD DO CO PHOI H?Y DO GIA H?N SP ( EX )
            IF V_TLTXCD = '7773' AND V_COUNT_EX = 0 THEN   --tr?ng thai gd k h?p l?
                P_RETURN := -880201;
                return;
            ELSE
                --c?p nh?t tr?ng thai phoi
                UPDATE TC_ARCHIVE_DETAILS D SET
                    D.ISSUE_STATUS = V_D_ISSUE_STATUS,
                    D.STATUS = V_D_STATUS,
                    D.TRANSTS = V_D_TRANSTS
                    WHERE D.TRANID_RETURN = P_TRANID AND NVL(D.DELETED, 0) = 0 AND D.C_STATES NOT IN  ('LB', 'CL',     'EP', 'BS', 'CQ');--LY B?O THEM
            END IF;

            --phoi hong do bao quan "B": BO chuyen tra TCPH: GL BO : Debit 911(normal)
            SELECT COUNT(1) INTO V_NUMBER_BROKEN FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES IN ( 'B', 'CP', 'CO', 'C', 'CB', 'BS' );
            IF V_NUMBER_BROKEN > 0 THEN
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID,  ACCOUNTNO, CORD)
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, V_TLTXCD, 'T', V_NUMBER_BROKEN, P_TLNAME, V_BUSDATE, PKG_TC_COMMOM.GET_HO_BRID(), '911', 'D' );
            END IF;


            -- D?M CAC S? PHOI H?Y KHONG PH?I DO M?T TR?NG TRONG DETAIL
              IF V_TLTXCD = 7770 THEN
                V_NUMBER_01 := 0;
                SELECT COUNT(0) INTO V_NUMBER_01 FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES <> 'LB';
                  IF (V_NUMBER_01 > 0) THEN
                        BEGIN
                             SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                            PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'O', PKG_TC_COMMOM.GET_HO_BRID(), 'E', 'H', P_TRANID, V_NUMBER_01, '7770', V_ISSUERID);
                            FOR MYCUR IN (
                                SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE TRANID_RETURN = P_TRANID
                            ) LOOP
                                PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                            END LOOP;
                        END;
                  END IF;
              END IF;

             --BC
             IF V_TLTXCD  = '7773' THEN
                --chi huy do gia han san pham: EX
                 IF V_COUNT_EX > 0 THEN
                    BEGIN
                         SELECT SEQ_TC_ARCHIVE_IO.NEXTVAL INTO V_IO_ID FROM DUAL;
                        PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_INSERT(V_IO_ID, V_BUSDATE, 'O', PKG_TC_COMMOM.GET_HO_BRID(), 'E', 'H', P_TRANID, V_NUMBER_01, '7773', V_ISSUERID);
                        FOR MYCUR IN (
                            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE TRANID_RETURN = P_TRANID
                        ) LOOP
                            PKG_TC_ARCHIVE_IO.PROC_TC_ARCHIVE_IO_DETAILS_INSERT(V_IO_ID, P_TRANID, MYCUR.SERINO);
                        END LOOP;
                    END;

                 END IF;
             END IF;



        ELSIF (P_STATUS = 'R2') THEN  --h?i s? t? ch?i duy?t gd h?y phoi
            V_T_STATES := 'LB';--mat tai FO
            V_T_STATUS := 'R2';--tu choi huy

            --Giao d?ch d? d??c BO xac nh?n
            IF V_CURR_STATES = 'S' AND V_CURR_TRANSTS = 'C' THEN
                P_RETURN := -180105;
                return;
            END IF;

            --GD d? d??c xac nh?n chuy?n tr? TCPH
            IF V_CURR_STATES = 'PI' AND V_CURR_TRANSTS = 'C' THEN
                P_RETURN := -180106;
                return;
            END IF;

            --GD ch?a g?i chuy?n phat
            IF V_CURR_TRANSTS <> 'S' THEN
                P_RETURN := -180107;
                return;
            END IF;

            --sinh GL cho chi nhanh / Ly bao xoa
            /*SELECT COUNT(1) INTO V_NUMBER_BROKEN FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND D.C_STATES in ( 'BS' );
            IF V_NUMBER_BROKEN > 0 THEN
                INSERT INTO TC_GL_TRANS(ID, DELETED, TRANID, TLTXCD, TYPE, AMOUNT, CREATED_BY, CREATED_DATE, BRID , ACCOUNTNO, CORD )
                VALUES(SEQ_TC_GL_TRAN.NEXTVAL,0, P_TRANID, V_TLTXCD, 'T', V_NUMBER_BROKEN, P_TLNAME, V_BUSDATE, V_CURBRANCHID, '921', 'D' );
            END IF;*/
        END IF;

        --c?p nh?t tr?ng thai giao d?ch
        UPDATE TC_ARCHIVE_TRANS T SET
            T.STATES = V_T_STATES,
            T.STATUS = V_T_STATUS,
            T.TRANSTS = V_T_TRANSTS,--truoc rem -> 31/10/2020: HA b?o b? ra
            T.DESC_CF = P_REJECTREASON,
            T.APPROVED_BY = P_TLNAME,
            T.APPROVED_DATE = V_BUSDATE,
            T.LASTTIME = SYSDATE
            WHERE T.TRANID = P_TRANID;



        --l?u v?t details
        FOR MYCUR IN (
            SELECT SERINO FROM TC_ARCHIVE_DETAILS D WHERE D.TRANID_RETURN = P_TRANID AND NVL(D.DELETED, 0) = 0 AND D.C_STATES NOT IN ('LB', 'CL', 'CO')
        ) LOOP
            PKG_TC_ARCHIVE.PROC_ARCHIVE_DETAILS_CHANGE_INSERT(P_TRANID, MYCUR.SERINO, P_RETURN);
        END LOOP;

        COMMIT;
        EXCEPTION
            WHEN OTHERS THEN
            P_RETURN:=-1;
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_TRANS_7770_UPDATE_DETAILS_STS TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE|| ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            ROLLBACK;
    END;

    --END: QUAN LY PHOI HUY
    -- --------- ------ ------------------------------------------

    PROCEDURE PROC_TS_AGENCY_INFO_GET
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN

        IF P_ID > 0 THEN
            OPEN P_CURSOR FOR
                SELECT BR.NAME, BR.CODE FROM TS_AGENCY_INFO BR WHERE NVL(BR.DELETED, 0) = 0 AND ID = P_ID ORDER BY BR.NAME;
        ELSE
            OPEN P_CURSOR FOR
                SELECT BR.NAME, BR.CODE FROM TS_AGENCY_INFO BR WHERE NVL(BR.DELETED, 0) = 0 ORDER BY BR.NAME;
        END IF;
        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TS_AGENCY_INFO_LIST TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;


    PROCEDURE PROC_TC_AR_DETAILS_INQ
    (
        P_ID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN

        IF P_ID > 0 THEN
            OPEN P_CURSOR FOR
                SELECT BR.CODE BRCODE, BR.NAME BRNAME, I.ISSUERNAME, I.SHORTNAME,AR.NAME AS ISSUE_BATCHNAME,
                    AL1.VN_CDCONTENT AS STATUS_TEXT,
                    AL2.VN_CDCONTENT AS TRANSTS_TEXT,
                    AL3.VN_CDCONTENT AS ISSUE_STATUS_TEXT,
                    AL4.VN_CDCONTENT AS C_STATES_TEXT,
                    DIS.MAKER_ID,
                    D.*
                FROM TC_ARCHIVE_DETAILS D
                    LEFT JOIN ALLCODE  AL1 ON  AL1.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL1.CDNAME = 'STATUS' AND D.STATUS = AL1.CDVAL
                    LEFT JOIN ALLCODE  AL2 ON  AL2.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL2.CDNAME = 'TRANSTS' AND D.TRANSTS = AL2.CDVAL
                    LEFT JOIN ALLCODE  AL3 ON  AL3.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL3.CDNAME = 'ISSUE_STATUS' AND D.ISSUE_STATUS = AL3.CDVAL
                    LEFT JOIN ALLCODE  AL4 ON  AL4.CDTYPE = 'TC_ARCHIVE_DETAIL' AND AL4.CDNAME = 'C_STATES' AND D.C_STATES = AL4.CDVAL
                    LEFT JOIN TS_AGENCY_INFO  BR ON  BR.ID = D.BRANCHID AND BR.STATUS = 'A' AND NVL(BR.DELETED, 0) = 0
                    INNER JOIN TC_ARCHIVE AR ON D.ARCHIVEID = AR.ID
                    INNER JOIN ISSUERS I ON I.ISSUERID = AR.ISSUERID AND  NVL(I.DELETED, 0) = 0
                    LEFT JOIN (SELECT SDD.SERINO, SD.BRANCHID, SD.CHECKER_NAME, SD.MAKER_ID FROM TC_SERI_DISTRIBUTE_DETAIL SDD INNER JOIN TC_SERI_DISTRIBUTE SD ON SDD.DISTRI_ID = SD.DISTRI_ID AND NVL(SDD.DELETED, 0) = 0 AND NVL(SD.DELETED, 0) = 0 ) DIS ON DIS.SERINO = D.SERINO AND DIS.BRANCHID = D.BRANCHID
                WHERE NVL(D.DELETED, 0) = 0
                    AND D.ID = P_ID;


        ELSE
            OPEN P_CURSOR FOR
                SELECT BR.CODE BRCODE, BR.NAME BRNAME, I.ISSUERNAME, I.SHORTNAME,AR.NAME AS ISSUE_BATCHNAME,
                    AL1.VN_CDCONTENT AS STATUS_TEXT,
                    AL2.VN_CDCONTENT AS TRANSTS_TEXT,
                    AL3.VN_CDCONTENT AS ISSUE_STATUS_TEXT,
                    AL4.VN_CDCONTENT AS C_STATES_TEXT,
                    DIS.MAKER_ID,
                    D.*
                FROM TC_ARCHIVE_DETAILS D
                    LEFT JOIN ALLCODE  AL1 ON  AL1.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL1.CDNAME = 'STATUS' AND D.STATUS = AL1.CDVAL
                    LEFT JOIN ALLCODE  AL2 ON  AL2.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL2.CDNAME = 'TRANSTS' AND D.TRANSTS = AL2.CDVAL
                    LEFT JOIN ALLCODE  AL3 ON  AL3.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL3.CDNAME = 'ISSUE_STATUS' AND D.ISSUE_STATUS = AL3.CDVAL
                    LEFT JOIN ALLCODE  AL4 ON  AL4.CDTYPE = 'TC_ARCHIVE_DETAIL' AND AL4.CDNAME = 'C_STATES' AND D.ISSUE_STATUS = AL4.CDVAL
                    LEFT JOIN TS_AGENCY_INFO  BR ON  BR.ID = D.BRANCHID AND BR.STATUS = 'A' AND NVL(BR.DELETED, 0) = 0
                    INNER JOIN TC_ARCHIVE AR ON D.ARCHIVEID = AR.ID
                    INNER JOIN ISSUERS I ON I.ISSUERID = AR.ISSUERID AND  NVL(I.DELETED, 0) = 0
                    LEFT JOIN (SELECT SDD.SERINO, SD.BRANCHID, SD.CHECKER_NAME, SD.MAKER_ID FROM TC_SERI_DISTRIBUTE_DETAIL SDD INNER JOIN TC_SERI_DISTRIBUTE SD ON SDD.DISTRI_ID = SD.DISTRI_ID AND NVL(SDD.DELETED, 0) = 0 AND NVL(SD.DELETED, 0) = 0 ) DIS ON DIS.SERINO = D.SERINO AND DIS.BRANCHID = D.BRANCHID
                WHERE NVL(D.DELETED, 0) = 0;
        END IF;
        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TC_AR_DETAILS_INQ TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;


    PROCEDURE PROC_TC_AR_DETAILS_BY_7762_7764
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS
        V_TRANID_7761 NUMBER DEFAULT 0;
        V_TLTXCD VARCHAR2(10 CHAR) DEFAULT '';
        V_LISTSERI VARCHAR2(4000 CHAR) DEFAULT '';
        V_FOCONFIRM VARCHAR2(50 CHAR) DEFAULT '';

    BEGIN
        --7761
        --thua: NUM02(ID 7762)
        --thieu: EP_TRANID(ID 7764)

        SELECT TLTXCD INTO V_TLTXCD FROM TC_ARCHIVE_TRANS T WHERE T.TRANID = P_TRANID;

        IF(V_TLTXCD = '7762') THEN
            SELECT TRANID INTO V_TRANID_7761 FROM TC_ARCHIVE_TRANS T WHERE NVL(T.DELETED, 0) = 0 AND NVL(T.NUM02, 0) = P_TRANID AND T.TLTXCD = '7761';
            SELECT NVL(T.L_SERI, ' ') INTO V_LISTSERI FROM TC_ARCHIVE_TRANS T WHERE T.TRANID  = V_TRANID_7761;
            V_FOCONFIRM := UNISTR('Nh\1EADn th\1EEBa');
        ELSIF (V_TLTXCD = '7764') THEN
            SELECT TRANID INTO V_TRANID_7761 FROM TC_ARCHIVE_TRANS T WHERE NVL(T.DELETED, 0) = 0 AND NVL(T.TRANID_EP, 0) = P_TRANID AND T.TLTXCD = '7761';
            SELECT NVL(T.EP_SERI, ' ') INTO V_LISTSERI FROM TC_ARCHIVE_TRANS T WHERE T.TRANID  = V_TRANID_7761;
            V_FOCONFIRM := UNISTR('Nh\1EADn thi\1EBFu');
        END IF;


        OPEN P_CURSOR FOR
            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME, V_FOCONFIRM AS FO_CONFIRM
            FROM TC_ARCHIVE_DETAILS A
                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                --INNER JOIN TC_ARCHIVE_TRANS T ON NVL(A.NUM01, 0) = T.TRANID AND NVL(T.DELETED, 0) = 0 AND T.TLTXCD = '7761'
                INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
            WHERE A.SERINO IN (
                                    SELECT REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '') AS SERINO
                                    FROM TABLE(FN_PARSER(V_LISTSERI,','))
                              )
            ;

        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.PROC_TC_AR_DETAILS_BY_7762_7764 TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;


PROCEDURE PROC_CONFIRM_EP_TRAN_DETAIL
(
    P_TRANID        IN NUMBER,
    P_CURSOR    OUT PKG_REPORT.REF_CURSOR,
    P_CURSOR_DETAIL    OUT PKG_REPORT.REF_CURSOR
)
IS

    V_TRANID_7761 NUMBER DEFAULT 0;
    V_TLTXCD VARCHAR2(10 CHAR) DEFAULT '';
    V_LISTSERI VARCHAR2(4000 CHAR) DEFAULT '';
    V_FOCONFIRM VARCHAR2(50 CHAR) DEFAULT '';
BEGIN
    OPEN P_CURSOR FOR
        SELECT A.*, A1.VN_CDCONTENT AS STATES_NAME, A2.VN_CDCONTENT AS STATUS_NAME, A3.VN_CDCONTENT AS ACTYPE_NAME,
        I.ISSUERNAME, T1.TRANID ETRANID, T2.TRANID PTRANID
        FROM TC_ARCHIVE_TRANS A
        LEFT JOIN ALLCODE A1 ON A1.CDNAME = 'STATES' AND A1.CDTYPE = 'TC_ARCHIVE' AND A1.CDVAL = A.STATES
        LEFT JOIN ALLCODE A2 ON A2.CDNAME = 'STATUS' AND A2.CDTYPE = 'TC_ARCHIVE_TRANS' AND A2.CDVAL = A.STATUS
        LEFT JOIN ALLCODE A3 ON A3.CDNAME = 'ACTYPE' AND A3.CDTYPE = 'TC_ARCHIVE' AND A3.CDVAL = A.ACTYPE
        LEFT JOIN ISSUERS I ON I.ISSUERID = A.ISSUERID AND I.DELETED = 0
        LEFT JOIN TC_ARCHIVE_TRANS T1 ON NVL(T1.NUM02, 0) = A.TRANID AND NVL(T1.DELETED, 0) = 0 AND T1.TLTXCD = '7761'
        LEFT JOIN TC_ARCHIVE_TRANS T2 ON NVL(T2.TRANID_EP, 0) = A.TRANID AND NVL(T2.DELETED, 0) = 0 AND T2.TLTXCD = '7761'
        WHERE A.TRANID = P_TRANID;


        SELECT TLTXCD INTO V_TLTXCD FROM TC_ARCHIVE_TRANS T WHERE T.TRANID = P_TRANID;
        IF(V_TLTXCD = '7762') THEN
            SELECT TRANID INTO V_TRANID_7761 FROM TC_ARCHIVE_TRANS T WHERE NVL(T.DELETED, 0) = 0 AND NVL(T.NUM02, 0) = P_TRANID AND T.TLTXCD = '7761';
            SELECT NVL(T.L_SERI, ' ') INTO V_LISTSERI FROM TC_ARCHIVE_TRANS T WHERE T.TRANID  = V_TRANID_7761;
            V_FOCONFIRM := UNISTR('Nh\1EADn th\1EEBa');
        ELSIF (V_TLTXCD = '7764') THEN
            SELECT TRANID INTO V_TRANID_7761 FROM TC_ARCHIVE_TRANS T WHERE NVL(T.DELETED, 0) = 0 AND NVL(T.TRANID_EP, 0) = P_TRANID AND T.TLTXCD = '7761';
            SELECT NVL(T.EP_SERI, ' ') INTO V_LISTSERI FROM TC_ARCHIVE_TRANS T WHERE T.TRANID  = V_TRANID_7761;
            V_FOCONFIRM := UNISTR('Nh\1EADn thi\1EBFu');
        END IF;
        OPEN P_CURSOR_DETAIL FOR
            SELECT A.ID, A.SERINO, A.ARCHIVEID, B.NAME AS ARCHIVE_NAME, A.TRANID_ARCHIVE, A.ISSUE_STATUS, A.STATUS, A.TRANSTS, A.BRANCHID, I.SHORTNAME, V_FOCONFIRM AS FO_CONFIRM
            FROM TC_ARCHIVE_DETAILS A
                INNER JOIN TC_ARCHIVE B ON A.ARCHIVEID = B.ID AND NVL(B.DELETED, 0) = 0
                INNER JOIN ISSUERS I ON B.ISSUERID = I.ISSUERID AND NVL(I.DELETED, 0) = 0
            WHERE UPPER(A.SERINO) IN (
                                    SELECT UPPER(REGEXP_REPLACE(COLUMN_VALUE, '([[:space:]]+)', '')) AS SERINO
                                    FROM TABLE(FN_PARSER(V_LISTSERI,','))
                              )
            ;


EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;



--giao dich sua thong tin phoi
PROCEDURE TC_7700_BYID
    (
        P_TRANID IN NUMBER,
        P_CURSOR OUT TCURSOR
    )
    IS

    BEGIN


            OPEN P_CURSOR FOR
                SELECT
                        AL1.VN_CDCONTENT STATUS,
                        AL2.VN_CDCONTENT ISSUE_STATUS,
                        AL3.VN_CDCONTENT TRANSTS,
                        AL4.VN_CDCONTENT STATUS_OLD,
                        AL5.VN_CDCONTENT ISSUE_STATUS_OLD,
                        AL6.VN_CDCONTENT TRANSTS_OLD,

                        A.*
                FROM
                (
                    SELECT T.TRANID, D.ID, D.SERINO, AR.ISSUERID, I.SHORTNAME, I.ISSUERNAME,
                        T.BRANCHID, NVL(BR.CODE, '') BRCODE, BR.NAME AS BRNAME,
                        T.BRANCHID_OLD, NVL(BRO.CODE, '') BRCODE_OLD, BRO.NAME AS BRNAME_OLD,

                        NVL(SUBSTR(T.CHAR01, 1, 1), '') STATUS,
                        NVL(SUBSTR(T.CHAR02, 1, 1), '') ISSUE_STATUS,
                        NVL(SUBSTR(T.CHAR03, 1, 1), '') TRANSTS,

                        NVL(SUBSTR(T.CHAR01, 3, 1), '') STATUS_OLD,
                        NVL(SUBSTR(T.CHAR02, 3, 1), '') ISSUE_STATUS_OLD,
                        NVL(SUBSTR(T.CHAR03, 3, 1), '') TRANSTS_OLD

                    FROM TC_ARCHIVE_TRANS T
                                LEFT JOIN TC_ARCHIVE_DETAILS D ON T.TRANID_EP = D.ID AND NVL(D.DELETED, 0) = 0
                                LEFT JOIN TC_ARCHIVE AR ON D.ARCHIVEID  = AR.ID AND NVL(AR.DELETED, 0)  = 0 AND AR.STATUS = 'A'
                                LEFT JOIN ISSUERS I ON I.ISSUERID = AR.ISSUERID AND NVL(I.DELETED, 0) = 0
                                LEFT JOIN TS_AGENCY_INFO BR ON BR.ID  = T.BRANCHID AND NVL(BR.DELETED, 0)  = 0 AND BR.STATUS = 'A'
                                LEFT JOIN TS_AGENCY_INFO BRO ON BRO.ID  = T.BRANCHID_OLD AND NVL(BRO.DELETED, 0) = 0 AND BRO.STATUS = 'A'
                                WHERE T.TLTXCD = '7700'

                ) A

                LEFT JOIN ALLCODE AL1 ON AL1.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL1.CDNAME = 'STATUS' AND AL1.CDVAL = A.STATUS
                LEFT JOIN ALLCODE AL2 ON AL2.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL2.CDNAME = 'ISSUE_STATUS' AND AL2.CDVAL = A.ISSUE_STATUS
                LEFT JOIN ALLCODE AL3 ON AL3.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL3.CDNAME = 'TRANSTS' AND AL3.CDVAL = A.TRANSTS

                LEFT JOIN ALLCODE AL4 ON AL4.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL4.CDNAME = 'STATUS' AND AL4.CDVAL = A.STATUS_OLD
                LEFT JOIN ALLCODE AL5 ON AL5.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL5.CDNAME = 'ISSUE_STATUS' AND AL5.CDVAL = A.ISSUE_STATUS_OLD
                LEFT JOIN ALLCODE AL6 ON AL6.CDTYPE = 'TC_ARCHIVE_DETAILS' AND AL6.CDNAME = 'TRANSTS' AND AL6.CDVAL = A.TRANSTS_OLD
                ;




        EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG('PKG_TC_ARCHIVE_TRANS.TC_7700_BYID TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE) ;

    END;

-- Enter further code below as specified in the Package spec.
END;
/
