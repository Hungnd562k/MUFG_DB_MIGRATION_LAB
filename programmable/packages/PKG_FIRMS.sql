CREATE OR REPLACE PACKAGE pkg_firms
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

   --Function
    FUNCTION F_FIRMS_CHECK_BEFORE_ADD (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMS_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMS_CHECK_BEFORE_DELETE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMS_BROKER_INSERT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;

    FUNCTION F_FIRMS_BROKER_UPDATE_APPROVE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMS_BROKER_DELETE_APPROVE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMS_BROKER_REJECT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;

    PROCEDURE PROC_AFFIRMS_GET
    (
        P_AFACCTNO IN VARCHAR,
        P_RETURN OUT PKG_REPORT.REF_CURSOR
    );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_firms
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
-- LinhPH      26/08/2025   Sửa PROC_AFFIRMS_GET thêm đk AFF_FIRMS.ISSHOW = 0 để không lấy thừa bản ghi

   --Function
    FUNCTION F_FIRMS_CHECK_BEFORE_ADD (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_FIRMID VARCHAR2(50) DEFAULT '';
        V_TRADECODE VARCHAR2(100) DEFAULT '';
        V_DEPOCODE VARCHAR2(50) DEFAULT '';

        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM FIRMS F
        WHERE F.FIRMID = V_ID AND F.STATUS = 'N';
        --Check xem co ton tai chi tiet duyet them moi khong
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t th\00EAm m\1EDBi kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        SELECT F.FIRMID, F.TRADECODE, F.DEPOCODE INTO V_FIRMID, V_TRADECODE, V_DEPOCODE
        FROM FIRMS F
        WHERE F.FIRMID = V_ID AND F.STATUS = 'N';

        --Check TRADECODE co bi trung khong
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM FIRMS
        WHERE DELETED = 0 AND FIRMID <> V_ID AND (STATUS IS NULL OR STATUS = 'A')
              AND TRADECODE = V_TRADECODE;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 TVGD \0111\00E3 t\1ED3n t\1EA1i 2222');
            RETURN -1;
        END IF;

        --Check trung DEPOCODE
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM FIRMS WHERE DELETED = 0 AND FIRMID <> V_ID AND DEPOCODE = V_DEPOCODE;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 TVLK \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

    FUNCTION F_FIRMS_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        pkg_log.logmsg('P_ID: ' || P_ID);
        FOR VC IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = P_ID AND TABLE_NAME = 'FIRMS')
        LOOP
            --Check TRADECODE co bi trung khong
            IF VC.COL_NAME = 'TRADECODE' THEN
                SELECT COUNT(1) INTO V_COUNT_EXIST
                FROM FIRMS
                WHERE DELETED = 0 AND FIRMID <> VC.KEYID_VALUE AND (STATUS IS NULL OR STATUS = 'A')
                      AND TRADECODE = VC.NEW_VAL;

                IF V_COUNT_EXIST > 0 THEN
                    pkg_log.logmsg('KEYID_VALUE: ' || vc.KEYID_VALUE || ', NEW_VAL: ' || vc.NEW_VAL);
                    P_RETURN_ERROR := UNISTR('M\00E3 TVGD \0111\00E3 t\1ED3n t\1EA1i');
                    RETURN -1;
                END IF;

            --Check trung DEPOCODE
            ELSIF VC.COL_NAME = 'DEPOCODE' THEN
                SELECT COUNT(1) INTO V_COUNT_EXIST
                FROM FIRMS
                WHERE DELETED = 0 AND FIRMID <> VC.KEYID_VALUE AND (STATUS IS NULL OR STATUS = 'A')
                      AND DEPOCODE = VC.NEW_VAL;

                IF V_COUNT_EXIST > 0 THEN
                    P_RETURN_ERROR := UNISTR('T\00EAn vi\1EBFt t\1EAFt \0111\00E3 t\1ED3n t\1EA1i');
                    RETURN -1;
                END IF;
            END IF;
        END LOOP;

        RETURN 0;
    END ;

    FUNCTION F_FIRMS_CHECK_BEFORE_DELETE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        --Check xem co ton tai chi tiet xoa khong
        pkg_log.logmsg('F_FIRMS_CHECK_BEFORE_DELETE TRACE: V_ID: ' || V_ID);
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM appro_master a WHERE a.table_name = 'FIRMS' AND a.keyid_value = V_ID AND a.status = 'N';
        IF V_COUNT_EXIST = 1 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t xo\00E1 kh\00F4ng t\1ED3n t\1EA1i 1111');
            RETURN -1;
        END IF;

        --Check TVLK da duoc su dung o dau chua
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM AFMAST A, AF_FIRMS F
        WHERE A.DELETED = 0 AND F.DELETED = 0
              AND A.STATUS = 2 AND A.AFACCTID = F.AFACCTID AND F.FIRMID = V_ID;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 TVLK \0111\00E3 \0111\01B0\1EE3c khai b\00E1o trong Th\00E0nh vi\00EAn l\01B0u k\00FD \0111\1EB7t l\1EC7nh. B\1EA1n kh\00F4ng \0111\01B0\1EE3c ph\00E9p xo\00E1');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

    FUNCTION F_FIRMS_BROKER_INSERT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(2000) DEFAULT '';
    BEGIN
        V_SQL := 'UPDATE FIRMS SET STATUS = ''A''
                   WHERE FIRMID = '''|| V_ID ||''' AND STATUS = ''N''';
        EXECUTE IMMEDIATE V_SQL;
        --Update broker_info
        V_SQL := 'UPDATE BROKER_INFO SET STATUS = ''A''
                   WHERE FIRMID = '''|| V_ID ||''' AND STATUS = ''N''';
        EXECUTE IMMEDIATE V_SQL;

        RETURN 0;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('F_FIRMS_BROKER_INSERT TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500) || ' CODE:' || SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM, 1, 500));
        RETURN -1;
    END;

    FUNCTION F_FIRMS_BROKER_REJECT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(2000) DEFAULT '';
    BEGIN
        --Update common
            V_SQL := ' UPDATE BROKER_INFO_TRAN SET STATUS = ''R''
                       WHERE FIRMID = '''|| V_ID ||''' AND STATUS IN (''N'',''A'')';
            EXECUTE IMMEDIATE V_SQL;

        RETURN 0;
    END;

    FUNCTION F_FIRMS_BROKER_UPDATE_APPROVE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(2000) DEFAULT '';
    BEGIN
        pkg_log.logmsg('@@@ HUNGND TRACE');
        -- Update duyệt sửa
        FOR VC0 IN (
            SELECT ID, FIRMID, NAME, EMAIL, PHONENO, CREATED_DATE,CREATED_BY, DELETED, MODIFIED_BY, MODIFIED_DATE, STATUS, FLAG FROM broker_info_tran WHERE FIRMID = V_ID AND DELETED =0 AND STATUS = 'N'
        )
        LOOP
            UPDATE BROKER_INFO  SET NAME = VC0.NAME, EMAIL = VC0.EMAIL,  PHONENO = VC0.PHONENO WHERE  ID = VC0.ID  AND  FIRMID = VC0.FIRMID;
            UPDATE BROKER_INFO_TRAN  SET STATUS = 'A' WHERE  ID = VC0.ID  AND  FIRMID = VC0.FIRMID;
        END LOOP;

        -- Add broker mới vào af_broker nếu phát hiện có broker mới được add vào firms
        FOR VC IN (
            SELECT ID, FIRMID, NAME, EMAIL, PHONENO, CREATED_DATE,CREATED_BY, DELETED, MODIFIED_BY, MODIFIED_DATE, STATUS, FLAG FROM broker_info WHERE FIRMID =V_ID AND DELETED =0 AND STATUS = 'A'
            AND id NOT IN (SELECT a.id FROM broker_info_tran a WHERE a.firmid = V_ID AND a.deleted = 1 AND a.status = 'D')
        )
        LOOP

            UPDATE BROKER_INFO  SET NAME = VC.NAME, EMAIL = VC.EMAIL,  PHONENO = VC.PHONENO WHERE  ID = VC.ID  AND  FIRMID = VC.FIRMID;
            UPDATE BROKER_INFO_TRAN  SET STATUS = 'A' WHERE  ID = VC.ID  AND  FIRMID = VC.FIRMID;

            -- done: thêm luồng tự động add broker cho tklk luôn nếu broker thuộc ctck được gán với tklk
            FOR vc1 IN (SELECT af.afacctid FROM af_firms af WHERE af.firmid = vc.firmid)
            LOOP
                SELECT COUNT(1) INTO V_COUNT_EXIST FROM af_broker a WHERE a.afacctid = vc1.afacctid AND a.firmid = vc.firmid AND a.status = 'A' AND a.id = vc.id AND a.deleted = 0;
                IF V_COUNT_EXIST <> 0 THEN
                    CONTINUE;
                ELSE
                    INSERT INTO af_broker (AFACCTID,ID,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE,ISSHOW,FIRMID,STATUS)
                    SELECT vc1.afacctid, vc.id, 0, NULL, f_busdate, NULL, NULL, 1, vc.firmid, 'A' FROM dual;
                END IF;
            END LOOP;
        END LOOP;

        RETURN 0;
    END;

     FUNCTION F_FIRMS_BROKER_DELETE_APPROVE (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(2000) DEFAULT '';
        v_status VARCHAR2(10);
        v_deleted NUMBER;
    BEGIN
        pkg_log.logmsg('F_FIRMS_BROKER_DELETE_APPROVE 456 TRACE V_ID: ' || V_ID);

       FOR VC IN (  SELECT ID, FIRMID, DELETED, STATUS FROM broker_info_tran WHERE FIRMID = V_ID AND DELETED = 1 AND STATUS = 'D')
        LOOP
            pkg_log.logmsg('F_FIRMS_BROKER_DELETE_APPROVE TRACE VC.ID: ' || VC.ID || ', VC.FIRMID: ' || VC.FIRMID);
            UPDATE BROKER_INFO SET DELETED = 1 WHERE  ID = VC.ID  AND  FIRMID = VC.FIRMID;
            UPDATE BROKER_INFO_TRAN  SET STATUS = 'A' WHERE  ID = VC.ID  AND  FIRMID = VC.FIRMID;

            -- done: thêm luồng tự động delete broker cho tklk luôn nếu broker thuộc ctck được gán với tklk
            FOR vc1 IN (SELECT af.afacctid FROM af_firms af WHERE af.firmid = vc.firmid)
            LOOP
                UPDATE af_broker ab SET ab.deleted = 1 WHERE ab.firmid = vc.firmid AND ab.id = vc.id AND ab.afacctid = vc1.afacctid;
            END LOOP;
        END LOOP;
        COMMIT;
        RETURN 0;
    END;

    PROCEDURE PROC_AFFIRMS_GET
    (
        P_AFACCTNO IN VARCHAR,
        P_RETURN OUT PKG_REPORT.REF_CURSOR
    )

    IS
    BEGIN
        OPEN P_RETURN FOR
            SELECT A.AFACCTID, A.FIRMID, F.FIRMNAME, F.SHORTNAME, A.NPFID, A.NPFID NPFID_OLD FROM AF_FIRMS A
            JOIN FIRMS F ON A.FIRMID = F.FIRMID AND F.DELETED = 0
            LEFT JOIN AFMAST AF ON A.AFACCTID = AF.AFACCTID AND AF.DELETED = 0
            WHERE AF.AFACCTNO = P_AFACCTNO AND A.DELETED = 0 AND A.ISSHOW = 0;

    EXCEPTION WHEN OTHERS THEN
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     RETURN;
    END;
   -- Enter further code below as specified in the Package spec.
END;
/
