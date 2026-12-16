CREATE OR REPLACE PACKAGE pkg_change_info_approval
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

   TYPE TCURSOR IS REF CURSOR;

   PROCEDURE PROC_OLD_DATA_SEARCH
   (
        P_ID IN VARCHAR2,
        P_TABLE_NAME IN VARCHAR2,
        P_KEY_NAME IN VARCHAR2,
        P_CURSOR_OLD_DATA OUT PKG_REPORT.REF_CURSOR
   );

   ----Dung cho bang don, khong co bang chi tiet
   PROCEDURE PROC_CHANGE_INFO_APPROVAL_APPROVE
   (
        P_ID IN NUMBER,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_REJECT
   (
        P_ID IN NUMBER,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_CREATE
   (
        P_TABLE_NAME IN VARCHAR2,
        P_ID IN VARCHAR2,
        P_KEYNAME IN VARCHAR2,
        P_ACTION IN VARCHAR2,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_APPRO_DETAIL_INSERT
   (
        P_TABLE_NAME IN VARCHAR2,
        P_KEYID_VALUE IN VARCHAR2,
        P_COL_NAME IN VARCHAR2,
        P_DATA_TYPE IN VARCHAR2,
        P_OLD_VAL IN VARCHAR2,
        P_NEW_VAL IN VARCHAR2,
        P_KEYID IN VARCHAR2,
        P_OLD_VAL_DATE IN DATE,
        P_NEW_VAL_DATE IN DATE,
        P_RETURN OUT NUMBER
   );

   ----Dung cho ca bang chi tiet
   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_APPROVE
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_REJECT
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_CREATE
   (
        P_TABLE_NAME IN VARCHAR2,
        P_ID IN VARCHAR2,
        P_KEYNAME IN VARCHAR2,
        P_ACTION IN VARCHAR2,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_APPRO_DETAIL_MULTI_TABLE_INSERT
   (
        P_TABLE_NAME IN VARCHAR2,
        P_KEYID_VALUE IN VARCHAR2,
        P_COL_NAME IN VARCHAR2,
        P_DATA_TYPE IN VARCHAR2,
        P_OLD_VAL IN VARCHAR2,
        P_NEW_VAL IN VARCHAR2,
        P_KEYID IN VARCHAR2,
        P_OLD_VAL_DATE IN DATE,
        P_NEW_VAL_DATE IN DATE,
        P_ACTION IN VARCHAR2,
        P_RETURN OUT NUMBER
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW
    ( P_ID IN APPRO_MASTER.ID % TYPE,
       P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
      P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
    );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW_HIST
    ( P_ID IN APPRO_MASTER.ID % TYPE,
       P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
      P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
    );

    PROCEDURE PROC_CHANGE_INFO_TRANS_VIEW
   (
        P_ID IN SECURiTIES_INFO_TRANS.IMPORTID % TYPE,
        P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
        P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
   );

   PROCEDURE PROC_CHANGE_INFO_TRANS_APPROVE
   (
        P_ID IN NUMBER,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_TRANS_REJECT
   (
        P_ID IN NUMBER,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   );

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW_EDIT_3333
    (
        P_ID NUMBER,
        P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
        P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_change_info_approval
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
   -- Enter procedure, function bodies as shown below
   -- Duongvv  2022/11/21 b? sung duy?t c?p nh?p thong tin ch?ng khoan
   -- Hungnd   2025/10/23 Xoá log thừa, bổ sung validate thêm mới loại phí
   -- LinhPH   2025/12/05 Sửa PROC_CHANGE_INFO_APPROVAL_VIEW_EDIT_3333 lấy dữ liệu Ngày thực hiện và lãi trái phiếu

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW
    ( P_ID IN APPRO_MASTER.ID % TYPE,
       P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
      P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR)
    IS
    V_CLDRDATE DATE;
    V_TABLENAME VARCHAR2(100);
    V_KEYID_VALUE VARCHAR2(100);
    BEGIN
       OPEN P_CURSOR_COMMON FOR
            SELECT
                A.ID, A.TXDATE, A.TABLE_NAME, A.KEYID_VALUE, A.KEYNAME, A.ACTION, A.CREATED_BY,
                A.CREATED_DATE, A.STATUS, A.APPROVED_BY, A.APPROVED_DATE, A.TXDESC,
                B.VN_CDCONTENT STATUS_NAME, C.VN_CDCONTENT ACTION_NAME, D.VN_CDCONTENT KEYNAME_DISPLAY, NVL(TL.TLFULLNAME, '') CREATED_BY_DISPLAY
            FROM APPRO_MASTER A
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'STATUS')B ON A.STATUS = B.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'ACTION')C ON A.ACTION = C.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER_KEYNAME')D ON A.TABLE_NAME = D.CDNAME AND A.KEYNAME = D.CDVAL
                LEFT JOIN TLPROFILES TL ON A.CREATED_BY = TL.TLID
            WHERE
                A.ID = P_ID;
            SELECT TABLE_NAME,KEYID_VALUE INTO V_TABLENAME,V_KEYID_VALUE FROM APPRO_MASTER S WHERE S.id = P_ID;

        IF V_TABLENAME = 'CALENDARS' then

             SELECT CLDRDATE INTO V_CLDRDATE FROM CALENDARS S WHERE S.cldrid = V_KEYID_VALUE;
            OPEN P_CURSOR_DETAIL FOR
                 SELECT
                    A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE WHEN A.OLD_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY') end) OLD_VAL,(CASE WHEN A.NEW_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY')  end) NEW_VAL,
                    B.VN_CDCONTENT COL_NAME_DISPLAY
                FROM APPRO_DETAIL A
                    LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                    LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                    LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                WHERE A.MASTERID = P_ID;
        ELSIF V_TABLENAME = 'CAMAST' then
            OPEN P_CURSOR_DETAIL FOR
                SELECT
                    A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE,
                    (CASE COL_NAME WHEN 'REFSECID' THEN C.SYMBOL WHEN 'SECID' THEN C.SYMBOL ELSE A.OLD_VAL END) AS OLD_VAL,
                    (CASE COL_NAME WHEN 'REFSECID' THEN C1.SYMBOL WHEN 'SECID' THEN C1.SYMBOL ELSE  A.NEW_VAL END) AS NEW_VAL,
                    B.VN_CDCONTENT COL_NAME_DISPLAY
                FROM APPRO_DETAIL A
                LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                LEFT JOIN securities C ON TO_CHAR(C.SECID) =  A.OLD_VAL
                LEFT JOIN securities C1 ON TO_CHAR(C1.SECID) = A.NEW_VAL
                WHERE A.MASTERID = P_ID;
        ELSE
            OPEN P_CURSOR_DETAIL FOR
                     SELECT
                        A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE COL_NAME WHEN 'CCYCD' THEN  C.SHORTNAME  ELSE A.OLD_VAL END) AS OLD_VAL,(CASE COL_NAME WHEN 'CCYCD' THEN  C1.SHORTNAME   ELSE  A.NEW_VAL END) AS NEW_VAL,
                        B.VN_CDCONTENT COL_NAME_DISPLAY
                    FROM APPRO_DETAIL A
                        LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                        LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                        LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                    WHERE A.MASTERID = P_ID;

        END IF;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

    PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW_HIST
    ( P_ID IN APPRO_MASTER.ID % TYPE,
       P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
      P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR)
    IS
    V_CLDRDATE DATE;
    V_TABLENAME VARCHAR2(100);
    V_KEYID_VALUE VARCHAR2(100);
    BEGIN
       OPEN P_CURSOR_COMMON FOR
            SELECT
                A.ID, A.TXDATE, A.TABLE_NAME, A.KEYID_VALUE, A.KEYNAME, A.ACTION, A.CREATED_BY,
                A.CREATED_DATE, A.STATUS, A.APPROVED_BY, A.APPROVED_DATE, A.TXDESC,
                B.VN_CDCONTENT STATUS_NAME, C.VN_CDCONTENT ACTION_NAME, D.VN_CDCONTENT KEYNAME_DISPLAY, NVL(TL.TLFULLNAME, '') CREATED_BY_DISPLAY
            FROM APPRO_MASTER A
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'STATUS')B ON A.STATUS = B.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'ACTION')C ON A.ACTION = C.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER_KEYNAME')D ON A.TABLE_NAME = D.CDNAME AND A.KEYNAME = D.CDVAL
                LEFT JOIN TLPROFILES TL ON A.CREATED_BY = TL.TLID
            WHERE
                A.ID = P_ID
            UNION ALL
            SELECT
                A.ID, A.TXDATE, A.TABLE_NAME, A.KEYID_VALUE, A.KEYNAME, A.ACTION, A.CREATED_BY,
                A.CREATED_DATE, A.STATUS, A.APPROVED_BY, A.APPROVED_DATE, A.TXDESC,
                B.VN_CDCONTENT STATUS_NAME, C.VN_CDCONTENT ACTION_NAME, D.VN_CDCONTENT KEYNAME_DISPLAY, NVL(TL.TLFULLNAME, '') CREATED_BY_DISPLAY
            FROM appro_master_hist A
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'STATUS')B ON A.STATUS = B.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER' AND CDNAME = 'ACTION')C ON A.ACTION = C.CDVAL
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_MASTER_KEYNAME')D ON A.TABLE_NAME = D.CDNAME AND A.KEYNAME = D.CDVAL
                LEFT JOIN TLPROFILES TL ON A.CREATED_BY = TL.TLID
            WHERE
                A.ID = P_ID ;

            SELECT TABLE_NAME, KEYID_VALUE
            INTO V_TABLENAME, V_KEYID_VALUE
            FROM (
                SELECT TABLE_NAME, KEYID_VALUE
                FROM APPRO_MASTER S
                WHERE S.id = P_ID
                UNION
                SELECT TABLE_NAME, KEYID_VALUE
                FROM APPRO_MASTER_HIST S1
                WHERE S1.id = P_ID);


        IF V_TABLENAME = 'CALENDARS' then

             SELECT CLDRDATE INTO V_CLDRDATE FROM CALENDARS S WHERE S.cldrid = V_KEYID_VALUE;
            OPEN P_CURSOR_DETAIL FOR
                 SELECT
                    A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE WHEN A.OLD_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY') end) OLD_VAL,(CASE WHEN A.NEW_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY')  end) NEW_VAL,
                    B.VN_CDCONTENT COL_NAME_DISPLAY
                FROM APPRO_DETAIL A
                    LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                    LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                    LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                WHERE A.MASTERID = P_ID
                UNION ALL
                 SELECT
                    A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE WHEN A.OLD_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY') end) OLD_VAL,(CASE WHEN A.NEW_VAL = 'Y' then TO_CHAR(V_CLDRDATE,'DD-MM-YYYY')  end) NEW_VAL,
                    B.VN_CDCONTENT COL_NAME_DISPLAY
                FROM appro_detail_hist A
                    LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                    LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                    LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                WHERE A.MASTERID = P_ID  ;

        ELSE
            OPEN P_CURSOR_DETAIL FOR
                     SELECT
                        A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE COL_NAME WHEN 'CCYCD' THEN  C.SHORTNAME  ELSE A.OLD_VAL END) AS OLD_VAL,(CASE COL_NAME WHEN 'CCYCD' THEN  C1.SHORTNAME   ELSE  A.NEW_VAL END) AS NEW_VAL,
                        B.VN_CDCONTENT COL_NAME_DISPLAY
                    FROM APPRO_DETAIL A
                        LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                        LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                        LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                    WHERE A.MASTERID = P_ID
                    UNION ALL
                     SELECT
                        A.ID, A.TABLE_NAME, A.KEYID, A.KEYID_VALUE, A.COL_NAME, A.DATA_TYPE, (CASE COL_NAME WHEN 'CCYCD' THEN  C.SHORTNAME  ELSE A.OLD_VAL END) AS OLD_VAL,(CASE COL_NAME WHEN 'CCYCD' THEN  C1.SHORTNAME   ELSE  A.NEW_VAL END) AS NEW_VAL,
                        B.VN_CDCONTENT COL_NAME_DISPLAY
                    FROM appro_detail_hist A
                        LEFT JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'APPRO_DETAIL_COL_NAME')B ON A.TABLE_NAME = B.CDNAME AND A.COL_NAME = B.CDVAL
                        LEFT JOIN currencies C ON C.CCYCD =  A.OLD_VAL
                        LEFT JOIN currencies C1 ON C1.CCYCD =  A.NEW_VAL
                    WHERE A.MASTERID = P_ID ;

        END IF;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   PROCEDURE PROC_OLD_DATA_SEARCH
   (
        P_ID IN VARCHAR2,
        P_TABLE_NAME IN VARCHAR2,
        P_KEY_NAME IN VARCHAR2,
        P_CURSOR_OLD_DATA OUT PKG_REPORT.REF_CURSOR
   )
   IS
        V_SQL VARCHAR2(2000) DEFAULT '';
   BEGIN
        V_SQL := ' SELECT *
                   FROM ' || P_TABLE_NAME ||
                 ' WHERE DELETED = 0 AND ' || P_KEY_NAME  || ' = '''|| P_ID ||'''';
        OPEN P_CURSOR_OLD_DATA FOR
             V_SQL;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   ----Dung cho bang don, khong co bang chi tiet
   PROCEDURE PROC_CHANGE_INFO_APPROVAL_APPROVE
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
    IS
    V_ID VARCHAR2(100) DEFAULT '';
    V_TABLE_NAME VARCHAR2(50) DEFAULT '';
    V_ACTION VARCHAR2(50) DEFAULT '';
    V_KEYNAME VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    v_update_fail_count NUMBER DEFAULT 0;
    v_appro_master_id NUMBER;
    v_cld DATE;
    v_count NUMBER DEFAULT 0;
    v_cld_type VARCHAR(5);
    v_check_cm VARCHAR2(10);
   BEGIN
        pkg_log.logmsg('PROC_CHANGE_INFO_APPROVAL_APPROVE: P_ID: ' || P_ID || ', P_USERID: ' || P_USERID);
       P_RETURN := 0;
       SELECT COUNT(0) INTO V_COUNT_EXIST
       FROM APPRO_MASTER A
       WHERE A.ID = P_ID AND A.STATUS = 'N';
       --CHECK EXIST
       IF V_COUNT_EXIST = 0 THEN
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            pkg_log.LOGMSG('oke eee' );
            RETURN;
       END IF;

       -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'APPRO_MASTER', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -1; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

       SELECT A.KEYID_VALUE, A.TABLE_NAME, A.ACTION, A.KEYNAME, a.id INTO V_ID, V_TABLE_NAME, V_ACTION, V_KEYNAME, v_appro_master_id
       FROM APPRO_MASTER A
       WHERE A.ID = P_ID AND A.STATUS = 'N';

       IF V_ACTION = 'ADD_NEW' THEN
            IF V_TABLE_NAME = 'ISSUERS' THEN
                P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
                dbms_output.put_line('1');
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
                dbms_output.put_line('2');
            ELSIF V_TABLE_NAME = 'FIRMSBANKNO' THEN
                P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
                dbms_output.put_line('3');
            ELSIF V_TABLE_NAME = 'TLPROFILES' THEN
                P_RETURN := PKG_TLPROFILES.F_TLPROFILES_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
                dbms_output.put_line('4: ' || V_ID);
            ELSIF V_TABLE_NAME = 'OTHERISSUERS' THEN
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
                dbms_output.put_line('5');
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;
            /*pkg_log.LOGMSG('PROC_CHANGE_INFO_APPROVAL_APPROVE_' || V_TABLE_NAME );*/
            --Update common

            IF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_BROKER_INSERT(V_ID, P_RETURN_ERROR);
            END IF;

            IF V_TABLE_NAME = 'OTHERISSUERS' THEN
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_FILE_BC_INSERT_APPROVE(V_ID, P_RETURN_ERROR);
            END IF;


            IF V_TABLE_NAME = 'TLPROFILES' THEN
                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET TLSTATUS = ''A''
                       WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND TLSTATUS = ''N''';
            ELSIF (V_TABLE_NAME = 'ICCFRULES') THEN
                 UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = 'A' , STATUS_ICCFRULES = 'A' WHERE ICRULECD = V_ID  AND APPRO_ICCFRULES_STATUS = 'N';
            ELSE
                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                         ' SET STATUS = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND STATUS = ''N''';

            END IF;

           /*V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET TLSTATUS = ''A''
                       WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND TLSTATUS = ''N''';*/
            EXECUTE IMMEDIATE V_SQL;
       ELSIF V_ACTION = 'DELETE' THEN
            IF V_TABLE_NAME = 'ISSUERS' THEN
                P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_DELETE(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_DELETE(v_appro_master_id, P_RETURN_ERROR);
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;

            --Update common
            V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET DELETED = 1
                       WHERE ' || V_KEYNAME || ' = ' || V_ID || ' AND DELETED = 0';
            EXECUTE IMMEDIATE V_SQL;


       ELSE
            /*pkg_log.LOGMSG('PROC_CHANGE_INFO_APPROVAL_DUUONG1' || V_TABLE_NAME );*/
            --Check xem co ton tai chi tiet duyet sua khong
            SELECT COUNT (0) INTO V_COUNT_EXIST
            FROM APPRO_DETAIL
            WHERE MASTERID = P_ID;

            IF V_COUNT_EXIST = 0 AND V_TABLE_NAME NOT IN ('FIRMS','OTHERISSUERS') THEN
                P_RETURN := -1;
                P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t s\1EEDa kh\00F4ng t\1ED3n t\1EA1i');
                RETURN;
            END IF;

            IF V_TABLE_NAME = 'ISSUERS' THEN
                PKG_ISSUERS.PROC_ISSUERS_EDIT_APPROVE_REQUEST(P_ID, P_RETURN, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_EDIT(P_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMSBANKNO' THEN
                P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_EDIT(P_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'OTHERISSUERS' THEN
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FEETRAN_EXT' THEN
                P_RETURN := pkg_feetran_ext.F_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;
            --Update common
            FOR VC IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = P_ID)
            LOOP
                IF VC.DATA_TYPE = 'D' THEN
                    IF VC.NEW_VAL_DATE = '01-Jan-1900' THEN
                        /*IF VC.COL_NAME NOT IS NULL  THEN */
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = NULL
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                        /*ELSE
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || '''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';*/
                        /*END IF;*/
                    ELSE
                        /*IF VC.COL_NAME != NULL THEN*/
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL_DATE || '''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                        /*ELSE
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.NEW_VAL_DATE || '''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                        END IF;*/
                    END IF;
                ELSIF VC.DATA_TYPE = 'N' THEN
                      V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                             ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||'''
                               WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || '''';

                ELSE
                    V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                             ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||'''
                               WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || '''';
                END IF;

                BEGIN
                    EXECUTE IMMEDIATE V_SQL;
                EXCEPTION WHEN OTHERS THEN
                    pkg_log.logmsg('Không update được nhé, VC.KEYID: ' || VC.KEYID || ', VC.KEYID_VALUE: ' || VC.KEYID_VALUE);
                    PKG_LOG.LOGMSG('PROC_CHANGE_INFO_APPROVAL_APPROVE TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                    v_update_fail_count := v_update_fail_count + 1;
                    CONTINUE;
                END;

                -- Case update CALENDARS, update ngày làm việc thành ngày nghỉ thì update cả ngày thanh toán thành ngày nghỉ luôn
                IF V_TABLE_NAME = 'CALENDARS' THEN
                    pkg_log.logmsg('Chay vao day ko 1');
                    IF vc.col_name = 'HOLIDAY' AND vc.old_val = 'N' AND vc.new_val = 'Y' THEN
                        pkg_log.logmsg('Chay vao day ko 2');
                        SELECT a.cldrdate, a.cldrtype INTO v_cld, v_cld_type FROM calendars a WHERE a.cldrid = vc.keyid_value AND a.deleted = 0;
                        IF v_cld_type = '01' THEN
                            pkg_log.logmsg('Chay vao day ko 3');
                            SELECT COUNT(1) INTO v_count FROM calendars a WHERE a.cldrdate = v_cld AND a.deleted = 0 AND a.cldrtype = '02';
                            IF v_count = 1 THEN
                                pkg_log.logmsg('Chay vao day ko 4');
                                UPDATE calendars a SET a.busday = 'N', a.holiday = 'Y' WHERE a.cldrtype = '02' AND a.cldrdate = v_cld;
                            ELSE
                                pkg_log.logmsg('CALENDARS TRACE: COUNT: ' || v_count || ', v_cld: ' || v_cld);
                            END IF;
                        END IF;
                    END IF;

                    -- TH nếu nếu ngày sửa vô tình là ngày làm việc tiếp theo thì update thêm cả sysparams mới đủ
                    -- bo login nay vi sai
                /*    BEGIN
                        proc_update_nextdate();
                    EXCEPTION WHEN OTHERS THEN
                        pkg_log.logmsg('proc_update_nextdate trace: update nextdate failed!');
                    END;*/
                END IF;

            END LOOP;

            IF v_update_fail_count <> 0 THEN
                P_RETURN := -1;
                P_RETURN_ERROR := 'Có lỗi trong quá trình update dữ liệu';
                RETURN;
            END IF;

            IF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_BROKER_INSERT(V_ID, P_RETURN_ERROR);
                P_RETURN := PKG_FIRMS.F_FIRMS_BROKER_UPDATE_APPROVE(V_ID, P_RETURN_ERROR);
                P_RETURN := PKG_FIRMS.F_FIRMS_BROKER_DELETE_APPROVE(V_ID, P_RETURN_ERROR);
            END IF;

            IF V_TABLE_NAME = 'OTHERISSUERS' THEN
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_FILE_BC_INSERT_APPROVE(V_ID, P_RETURN_ERROR);
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_FILE_BC_UPDATE_APPROVE(V_ID, P_RETURN_ERROR);
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_FILE_BC_DELETE_APPROVE(V_ID, P_RETURN_ERROR);
            END IF;
            -- Hungnd Update thêm luồng sửa duyệt cho feetran_ext
            IF v_table_name = 'FEETRAN_EXT' THEN
                UPDATE feetran_ext a SET a.status = 'A' WHERE a.tranid = V_ID AND a.status = 'N' AND a.deleted = 0;
            END IF;
       END IF;
       --Update bang chinh
       UPDATE APPRO_MASTER
       SET STATUS = 'A',
           APPROVED_BY = P_USERID,
           APPROVED_DATE = SYSDATE
       WHERE ID = P_ID AND STATUS = 'N';

       P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;



   PROCEDURE PROC_CHANGE_INFO_APPROVAL_REJECT
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
   IS
    V_ID VARCHAR2(100) DEFAULT '';
    V_TABLE_NAME VARCHAR2(50) DEFAULT '';
    V_ACTION VARCHAR2(50) DEFAULT '';
    V_KEYNAME VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    v_check_cm VARCHAR2(10) DEFAULT 'TRUE';
   BEGIN

        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM APPRO_MASTER A
        WHERE A.ID = P_ID AND A.STATUS = 'N';
        --CHECK EXIST
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            RETURN;
        END IF;

        -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'APPRO_MASTER', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -500003; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

        SELECT A.KEYID_VALUE, A.TABLE_NAME, A.ACTION, A.KEYNAME INTO V_ID, V_TABLE_NAME, V_ACTION, V_KEYNAME
        FROM APPRO_MASTER A
        WHERE A.ID = P_ID AND A.STATUS = 'N';

        IF V_ACTION = 'ADD_NEW' THEN
            --Update common
            IF V_TABLE_NAME = 'TLPROFILES' THEN
                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET TLSTATUS = ''R''
                       WHERE ' || V_KEYNAME || ' = ' || V_ID || ' AND TLSTATUS = ''N'' AND DELETED = 0';
            ELSIF V_TABLE_NAME = 'TPCP_ACCOUNT_MEMBER' THEN
                    V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET DELETED = ''1''
                       WHERE ' || V_KEYNAME || ' = ' || V_ID || ' ';
            ELSE
               V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET STATUS = ''R''
                       WHERE ' || V_KEYNAME || ' = ' || V_ID || ' AND STATUS = ''N'' AND DELETED = 0';

            END IF;
            /*V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET TLSTATUS = ''R''
                       WHERE ' || V_KEYNAME || ' = ' || V_ID || ' AND TLSTATUS = ''N'' AND DELETED = 0';*/
            EXECUTE IMMEDIATE V_SQL;

            --20241105_LinhPH_update status = 1 khi từ chối thêm mới tài khoản phí thanh toán môi giới
            IF V_TABLE_NAME = 'FIRMSBANKNO' THEN
                P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_REJECT(V_ID, P_RETURN_ERROR);
            END IF;
        END IF;

        IF V_ACTION = 'EDIT' THEN
            IF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_BROKER_REJECT(V_ID, P_RETURN_ERROR);
            END IF;
            IF V_TABLE_NAME = 'OTHERISSUERS' THEN
                P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_FILE_BC_REJECT(V_ID, P_RETURN_ERROR);
            END IF;
            IF V_TABLE_NAME = 'FEETRAN_EXT' THEN
                UPDATE feetran_ext a SET a.status = 'A' WHERE a.tranid = v_id AND a.deleted = 0 AND a.status = 'N';
            END IF;
        END IF;

        --Update bang chinh
        UPDATE APPRO_MASTER
        SET STATUS = 'R',
            APPROVED_BY = P_USERID,
            APPROVED_DATE = SYSDATE
        WHERE ID = P_ID;

        P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;



   PROCEDURE PROC_CHANGE_INFO_APPROVAL_CREATE
   (
        P_TABLE_NAME IN VARCHAR2,
        P_ID IN VARCHAR2,
        P_KEYNAME IN VARCHAR2,
        P_ACTION IN VARCHAR2,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   )
   IS
        V_REQ_TYPE VARCHAR2 (255) DEFAULT '';
        V_REQ_TYPE_UNISTR VARCHAR2(20) DEFAULT '';
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(10000) DEFAULT '';
        V_ACTION VARCHAR2(255) DEFAULT '';
        V_ID NUMBER DEFAULT 0;
         V_ID1 NUMBER DEFAULT 0;
         V_COUNT NUMBER DEFAULT 0;
        V_TXDATE DATE;
        V_STATUS_ACTION  VARCHAR2(255) DEFAULT '';
   BEGIN
        V_ACTION := P_ACTION;
        SELECT APPRO_MASTER_SEQ.NEXTVAL INTO V_ID FROM DUAL;
        SELECT APPRO_DETAIL_SEQ.NEXTVAL INTO V_ID1 FROM DUAL;
        SELECT F_BUSDATE INTO V_TXDATE FROM DUAL;

        PKG_LOG.LOGMSG(' CALENDARS:' ||  P_TABLE_NAME || P_ID || P_KEYNAME || P_ACTION || P_USERID);

        ----Check xem chi tiet can duyet sua, xoa dang co yeu cau cho duyet nao khong
        IF P_ACTION <> 'ADD_NEW' THEN
            SELECT COUNT(0) INTO V_COUNT_EXIST
            FROM APPRO_MASTER app INNER JOIN allcode A ON A.CDVAL = app.ACTION AND A.CDTYPE = 'APPRO_MASTER' AND A.CDNAME = 'ACTION'
            WHERE app.TABLE_NAME = P_TABLE_NAME AND app.STATUS = 'N' AND app.KEYID_VALUE = P_ID;
            IF V_COUNT_EXIST > 0 THEN
                P_RETURN := -1;

                SELECT A.VN_CDCONTENT INTO V_REQ_TYPE
                FROM APPRO_MASTER app INNER JOIN allcode A ON A.CDVAL = app.ACTION AND A.CDTYPE = 'APPRO_MASTER' AND A.CDNAME = 'ACTION'
                WHERE app.TABLE_NAME = P_TABLE_NAME AND app.STATUS = 'N' AND app.KEYID_VALUE = P_ID;

                IF V_REQ_TYPE = 'Sua' THEN
                    V_REQ_TYPE_UNISTR := 'S\1EEDa';
                ELSIF V_REQ_TYPE = 'Xoa' THEN
                    V_REQ_TYPE_UNISTR := 'Xo\00E1';
                END IF;

                P_RETURN_ERROR := UNISTR('Chi tiết bạn muốn sửa đang có yêu cầu chờ duyệt' || V_REQ_TYPE_UNISTR);
                RETURN;
            END IF;

            IF P_ACTION = 'DELETE' THEN

                IF P_TABLE_NAME = 'ISSUERS' THEN
                    P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMS' THEN
                    P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'ICCFRULES' THEN
                    P_RETURN := PKG_ICCFRULES.F_ICCFRULES_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'ICCFTYPE' THEN
                    P_RETURN := PKG_ICCFTYPE.F_ICCFTYPE_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'OTHERISSUERS' THEN
                    P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'TLPROFILES' THEN
                    P_RETURN := pkg_tlprofiles.F_TLPROFILES_CHECK_BEFORE_delete(P_ID, P_RETURN_ERROR);
                END IF;

                IF P_RETURN < 0 THEN
                    RETURN;
                END IF;


            ELSE

                --Insert common
                INSERT INTO APPRO_MASTER
                (
                    ID, TXDATE, TABLE_NAME, KEYID_VALUE, KEYNAME, ACTION,
                    CREATED_BY, CREATED_DATE, STATUS
                )
                VALUES
                (
                    V_ID, V_TXDATE, P_TABLE_NAME, P_ID, P_KEYNAME, V_ACTION,
                    P_USERID, SYSDATE, 'N'
                );
                -- check log_20221118_Them iccfmap khi sua iccftype vao bang detail de hien thi chi tiet khi duyet

                FOR V IN (SELECT * FROM ICCFMAP C WHERE C.iccfid = P_ID AND (STATUS_ACTION = 'D' OR  NVL(STATUS_ACTION,'N') = 'N') )
                LOOP

                    IF V.STATUS_ACTION = 'D' THEN
                        V_STATUS_ACTION := 'DELETE';
                    ELSIF V.STATUS_ACTION = 'N' THEN
                        V_STATUS_ACTION := 'ADD_NEW';
                    END IF;
                    INSERT INTO APPRO_DETAIL
                    (
                        ID, TABLE_NAME,MASTERID,ACTION,KEYID_VALUE,KEYID
                    )
                    VALUES
                    (
                        V_ID1, P_TABLE_NAME,V_ID,V_STATUS_ACTION,P_ID,V.icrulecd
                    );

                END LOOP;

                --Update MASTERID cho bang Detail
                UPDATE APPRO_DETAIL
                SET MASTERID = V_ID
                WHERE MASTERID IS NULL;

                --Check chi tiet goc con ton tai khong
               /* FOR VC IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = V_ID)
                LOOP


                        SELECT COUNT(0) INTO V_COUNT FROM ICCFTYPE WHERE  =  AND DELETED = 0;
                        PKG_LOG.LOGMSG('HIEU_' || V_SQL);
                        EXECUTE IMMEDIATE V_SQL INTO V_COUNT_EXIST;

                        IF V_COUNT = 0 THEN
                            P_RETURN := -1;
                            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt g\1ED1c kh\00F4ng t\1ED3n t\1EA1i');
                            RETURN;
                        END IF;

                END LOOP;*/

                IF P_TABLE_NAME = 'ISSUERS' THEN
                    P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMS' THEN
                    P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMSBANKNO' THEN
                    P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'OTHERISSUERS' THEN
                    P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                END IF;

                IF P_RETURN < 0 THEN
                    RETURN;
                END IF;

                IF P_TABLE_NAME = 'ICCFRULES' OR P_TABLE_NAME = 'ICCFTYPE' THEN
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET APPRO_' || P_TABLE_NAME || '_STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||''' AND APPRO_' || P_TABLE_NAME || '_STATUS = ''A''';

                EXECUTE IMMEDIATE V_SQL;
                END IF;


            END IF;




        ELSE

            --Update common
            IF P_TABLE_NAME = 'ICCFRULES' OR P_TABLE_NAME = 'ICCFTYPE' THEN
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET APPRO_' || P_TABLE_NAME || '_STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||''' AND APPRO_' || P_TABLE_NAME || '_STATUS = ''N''';

            ELSIF (P_TABLE_NAME = 'TLPROFILES') then
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET TLSTATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
            ELSE
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
            END IF;
            EXECUTE IMMEDIATE V_SQL;
        END IF;

        IF P_ACTION <> 'EDIT' THEN
            --Insert common
            INSERT INTO APPRO_MASTER
            (
                ID, TXDATE, TABLE_NAME, KEYID_VALUE, KEYNAME, ACTION,
                CREATED_BY, CREATED_DATE, STATUS
            )
            VALUES
            (
                V_ID, V_TXDATE, P_TABLE_NAME, P_ID, P_KEYNAME, V_ACTION,
                P_USERID, SYSDATE, 'N'
            );
        END IF;

        P_RETURN := 0;

   EXCEPTION

      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        P_RETURN := -1 ;
 END;

   PROCEDURE PROC_APPRO_DETAIL_INSERT
   (
        P_TABLE_NAME IN VARCHAR2,
        P_KEYID_VALUE IN VARCHAR2,
        P_COL_NAME IN VARCHAR2,
        P_DATA_TYPE IN VARCHAR2,
        P_OLD_VAL IN VARCHAR2,
        P_NEW_VAL IN VARCHAR2,
        P_KEYID IN VARCHAR2,
        P_OLD_VAL_DATE IN DATE,
        P_NEW_VAL_DATE IN DATE,
        P_RETURN OUT NUMBER
   )
   IS
        V_ID NUMBER DEFAULT 0;
   BEGIN
        SELECT APPRO_DETAIL_SEQ.NEXTVAL INTO V_ID FROM DUAL;
        INSERT INTO APPRO_DETAIL
        (
            ID, TABLE_NAME, KEYID_VALUE, COL_NAME,
            DATA_TYPE, OLD_VAL, NEW_VAL, KEYID, OLD_VAL_DATE, NEW_VAL_DATE
        )
        VALUES
        (
            V_ID, P_TABLE_NAME, P_KEYID_VALUE, P_COL_NAME,
            P_DATA_TYPE, P_OLD_VAL, P_NEW_VAL, P_KEYID, P_OLD_VAL_DATE, P_NEW_VAL_DATE
        );
        P_RETURN := 0;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
          P_RETURN := -1;
   END;

   ----Dung cho ca bang chi tiet
   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_APPROVE
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
    IS
    V_ID VARCHAR2(100) DEFAULT '';
    V_TABLE_NAME VARCHAR2(50) DEFAULT '';
    V_ACTION VARCHAR2(50) DEFAULT '';
    V_KEYNAME VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    V_SQL1 VARCHAR2(2000) DEFAULT '';
    V_SQL_ICCFTIERS VARCHAR2(2000) DEFAULT '';
    V_status_action VARCHAR2(2000) DEFAULT '';
    v_check_cm VARCHAR2(10) DEFAULT 'TRUE';
   BEGIN
       P_RETURN := 0;

       SELECT COUNT(0) INTO V_COUNT_EXIST
       FROM APPRO_MASTER A
       WHERE A.ID = P_ID AND A.STATUS = 'N';
       --CHECK EXIST
       IF V_COUNT_EXIST = 0 THEN
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            RETURN;
       END IF;

       -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'APPRO_MASTER', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -500003; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

       SELECT A.KEYID_VALUE, A.TABLE_NAME, A.ACTION, A.KEYNAME INTO V_ID, V_TABLE_NAME, V_ACTION, V_KEYNAME
       FROM APPRO_MASTER A
       WHERE A.ID = P_ID AND A.STATUS = 'N';

       IF V_ACTION = 'ADD_NEW' THEN
            IF V_TABLE_NAME = 'ISSUERS' THEN
                P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMSBANKNO' THEN
                P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'ICCFRULES' THEN
                P_RETURN := PKG_ICCFRULES.F_ICCFRULES_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'ICCFTYPE' THEN
                P_RETURN := PKG_ICCFTYPE.F_ICCFTYPE_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'OTHERISSUERS' THEN
                    P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_ADD(V_ID, P_RETURN_ERROR);
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;

            --Update common
            IF  V_TABLE_NAME = 'ICCFTYPE' /*OR V_TABLE_NAME = 'ICCFMAP'*/ THEN
                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                         ' SET STATUS = ''A'',APPRO_ICCFTYPE_STATUS = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND  APPRO_' || V_TABLE_NAME || '_STATUS = ''N'' AND STATUS != ''R''' ;

                V_SQL1 := ' UPDATE ICCFMAP SET STATUS_ACTION = ''A'' , DELETED = 0   ,APPRO_ICCFMAP_STATUS = ''A''  WHERE ICCFID ='''|| V_ID ||''' AND NVL(APPRO_ICCFMAP_STATUS,''N'') = ''N'' AND NVL(DELETED,0) = 0' ;

                EXECUTE IMMEDIATE V_SQL;
                 EXECUTE IMMEDIATE V_SQL1;
            ELSIF (V_TABLE_NAME = 'ICCFRULES') THEN
                 UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = 'A' ,STATUS_ICCFRULES = 'A' WHERE ICRULECD = V_ID  AND APPRO_ICCFRULES_STATUS = 'N';
                 /* UPDATE ' || V_TABLE_NAME ||
                         ' SET APPRO_ICCFRULES_STATUS = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND APPRO_' || V_TABLE_NAME || '_STATUS = ''N''*/
            ELSE
                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                         ' SET STATUS = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||''' AND STATUS = ''N''';
                           EXECUTE IMMEDIATE V_SQL;
            END IF;


       ELSIF V_ACTION = 'DELETE' THEN
            IF V_TABLE_NAME = 'ISSUERS' THEN
                P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_DELETE(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_DELETE(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'ICCFRULES' THEN
                P_RETURN := PKG_ICCFRULES.F_ICCFRULES_CHECK_BEFORE_DELETE(V_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'ICCFTYPE' THEN
                P_RETURN := PKG_ICCFTYPE.F_ICCFTYPE_CHECK_BEFORE_DELETE(V_ID, P_RETURN_ERROR);
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;

            --Update common
            V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET DELETED = 1
                       WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND DELETED = 0';
            EXECUTE IMMEDIATE V_SQL;

       ELSE
            PKG_LOG.LOGMSG('check log_ICCFTYPE');
            --Check xem co ton tai chi tiet duyet sua khong
            SELECT COUNT (0) INTO V_COUNT_EXIST
            FROM APPRO_DETAIL
            WHERE MASTERID = P_ID;

            IF V_COUNT_EXIST = 0 THEN
                P_RETURN := -1;
                P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t s\1EEDa kh\00F4ng t\1ED3n t\1EA1i');
                RETURN;
            END IF;

            IF V_TABLE_NAME = 'ISSUERS' THEN
                PKG_ISSUERS.PROC_ISSUERS_EDIT_APPROVE_REQUEST(P_ID, P_RETURN, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMS' THEN
                P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_EDIT(P_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'FIRMSBANKNO' THEN
                P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_EDIT(P_ID, P_RETURN_ERROR);
            ELSIF V_TABLE_NAME = 'OTHERISSUERS' THEN
                    P_RETURN := PKG_OTHERISSUERS.F_OTHERISSUERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
            END IF;

            IF P_RETURN < 0 THEN
                RETURN;
            END IF;
            PKG_LOG.LOGMSG('check log_ICCFTYPE_2');
            IF V_TABLE_NAME = 'ICCFTYPE' then
                FOR V IN (SELECT * FROM ICCFMAP C WHERE  C.iccfid = V_ID AND APPRO_ICCFMAP_STATUS = 'N')
                LOOP
                    IF (V.status_action = 'N') then
                        PKG_LOG.LOGMSG('check log_ICCFTYPE_3');
                        V_SQL := ' UPDATE  ICCFMAP SET  APPRO_ICCFMAP_STATUS = ''A'',STATUS_ACTION = ''A''
                                       WHERE iccfid  = ''' || V_ID || ''' AND NVL(APPRO_ICCFMAP_STATUS,''N'') = ''N''';
                        EXECUTE IMMEDIATE V_SQL;
                    elsif (V.status_action = 'D') then
                        V_SQL := ' DELETE ICCFMAP WHERE ICCFID = '''|| V_ID ||''' AND  NVL(STATUS_ACTION,''N'') = ''D'' AND  NVL(APPRO_ICCFMAP_STATUS,''N'') = ''N''';
                        EXECUTE IMMEDIATE V_SQL;
                    end if;
                END LOOP;
            END IF;

            IF V_TABLE_NAME = 'ICCFRULES' then
                dbms_output.put_line('co vao day khong?');
               UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = 'A',STATUS_ICCFRULES = 'A' WHERE ICRULECD = V_ID AND NVL(APPRO_ICCFRULES_STATUS,'N') = 'N' ;
               /*V_SQL := ' UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = ''A'' WHERE ICRULECD = ''' || V_ID ||''' AND NVL(APPRO_ICCFRULES_STATUS,''N'') = ''N'' ';
                        EXECUTE IMMEDIATE V_SQL;*/

            END IF;


            FOR VC IN (SELECT DISTINCT A.KEYID_VALUE, A.TABLE_NAME, A.ACTION FROM APPRO_DETAIL A WHERE MASTERID = P_ID)
            LOOP
                IF VC.ACTION = 'ADD_NEW' THEN
                    IF VC.TABLE_NAME = 'ICCFTIERS' THEN
                        P_RETURN := PKG_ICCFTIERS.F_ICCFTIERS_CHECK_BEFORE_ADD(VC.KEYID_VALUE, 0, P_RETURN_ERROR);
                    END IF;

                ELSIF VC.ACTION = 'EDIT' THEN
                    IF VC.TABLE_NAME = 'ICCFTIERS' THEN
                        P_RETURN := PKG_ICCFTIERS.F_ICCFTIERS_CHECK_BEFORE_EDIT(VC.KEYID_VALUE, P_RETURN_ERROR);
                    END IF;
                END IF;

                IF P_RETURN < 0 THEN
                    RETURN;
                END IF;
            END LOOP;
            PKG_LOG.LOGMSG('check log_ICCFTYPE_8_');
            --Update common
            FOR VC IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = P_ID AND (NVL(ACTION, ' ') = ' ' OR ACTION = 'EDIT'))
            LOOP
                IF VC.ACTION = '' OR vc.action IS NULL THEN
                PKG_LOG.LOGMSG('check log_ICCFTYPE_6_');
                    IF VC.DATA_TYPE = 'D' THEN
                        IF VC.NEW_VAL_DATE = '01-Jan-1900' THEN
                            V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = NULL
                                       WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                             EXECUTE IMMEDIATE V_SQL;
                        ELSE
                            if (VC.TABLE_NAME = 'ICCFTYPE') THEN

                                V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL_DATE || ''', APPRO_ICCFTYPE_STATUS = ''A''
                                       WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';

                                EXECUTE IMMEDIATE V_SQL;
                            else
                                V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL_DATE || '''
                                       WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                                 EXECUTE IMMEDIATE V_SQL;
                            END IF;

                        END IF;
                    ELSIF VC.DATA_TYPE = 'N' THEN
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ' || VC.NEW_VAL ||'
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', 0) = NVL(''' || VC.OLD_VAL || ''', 0)';
                         EXECUTE IMMEDIATE V_SQL;
                    ELSE
                        dbms_output.put_line('Co chay vao day khong 1.5?');
                        if (VC.TABLE_NAME = 'ICCFTYPE') THEN

                         V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||''', APPRO_ICCFTYPE_STATUS = ''A''
                                   WHERE DELETED = 0 AND ' || 'ICCFID' || ' = ''' || VC.KEYID_VALUE || '''';
                                EXECUTE IMMEDIATE V_SQL;
                                PKG_LOG.LOGMSG('check log_ICCFTYPE_4_' || V_SQL);
                        ELSE
                        dbms_output.put_line('Co chay vao day ko 2?');
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ''' || P_USERID || ''', MODIFIED_DATE = SYSDATE' || ', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||'''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', '' '') = NVL(''' || VC.OLD_VAL ||''', '' '')';
                        /*V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MODIFIED_BY = ''' || P_USERID || ''', MODIFIED_DATE = ''' || SYSDATE || ''', ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||'''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', '' '') = NVL(''' || VC.OLD_VAL ||''', '' '')';*/
                         EXECUTE IMMEDIATE V_SQL;
                         end if ;
                    END IF;
                ELSE
                    --PKG_LOG.LOGMSG('check log_ICCFTYPE_9_VC.DATA_TYPE = '||VC.DATA_TYPE||',VC.TABLE_NAME = '||VC.TABLE_NAME||', VC.COL_NAME = '||VC.COL_NAME);
                    IF VC.DATA_TYPE = 'D' THEN
                        IF VC.NEW_VAL_DATE = '01-Jan-1900' THEN
                            V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET ' || VC.COL_NAME  || ' = NULL
                                       WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                             EXECUTE IMMEDIATE V_SQL;
                        ELSE
                            V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL_DATE || '''
                                       WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', ''01-Jan-00'') = ''' || VC.OLD_VAL_DATE || '''';
                             EXECUTE IMMEDIATE V_SQL;
                        END IF;
                    ELSIF VC.DATA_TYPE = 'N' THEN
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET ' || VC.COL_NAME  || ' = ' || VC.NEW_VAL ||'
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', 0) = NVL(''' || VC.OLD_VAL || ''', 0)';
                         EXECUTE IMMEDIATE V_SQL;

                        --LinhPH_Thêm update tất cả MINAMT và MAXAMT theo tên bậc ICCFTIERS.TIERNAME
                         IF VC.TABLE_NAME = 'ICCFTIERS' AND VC.COL_NAME = 'MINAMT' THEN
                            V_SQL_ICCFTIERS := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MINAMT = ' || VC.NEW_VAL ||'
                                   WHERE DELETED = 0 AND TIERNAME IN (SELECT TIERNAME FROM ICCFTIERS WHERE AUTOID =''' || VC.KEYID_VALUE ||''' )';
                            pkg_log.LOGMSG('ICCFRULES_update MINAMT :'|| V_SQL_ICCFTIERS);
                            EXECUTE IMMEDIATE V_SQL_ICCFTIERS;
                         ELSIF VC.TABLE_NAME = 'ICCFTIERS' AND VC.COL_NAME = 'MAXAMT' THEN
                            V_SQL_ICCFTIERS := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET MAXAMT = ' || VC.NEW_VAL ||'
                                   WHERE DELETED = 0 AND TIERNAME IN (SELECT TIERNAME FROM ICCFTIERS WHERE AUTOID =''' || VC.KEYID_VALUE ||''' )';
                            pkg_log.LOGMSG('ICCFRULES_update MAXAMT :'|| V_SQL_ICCFTIERS);
                            EXECUTE IMMEDIATE V_SQL_ICCFTIERS;
                         END IF;
                    ELSE
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET ' || VC.COL_NAME  || ' = ''' || VC.NEW_VAL ||'''
                                   WHERE DELETED = 0 AND ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(' || VC.COL_NAME || ', '' '') = NVL(''' || VC.OLD_VAL ||''', '' '')';
                         EXECUTE IMMEDIATE V_SQL;
                    END IF;
                END IF;

            END LOOP;

            --Truong hop action la ADD_NEW hoac DELETE
            FOR VC IN (SELECT DISTINCT A.KEYID_VALUE, A.TABLE_NAME, A.KEYID, A.ACTION FROM APPRO_DETAIL A WHERE A.MASTERID = P_ID AND A.ACTION IN ('ADD_NEW', 'DELETE'))
            LOOP
                IF VC.ACTION = 'ADD_NEW' THEN
                    IF VC.TABLE_NAME = 'ICCFMAP' THEN
                        V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET APPRO_' || VC.TABLE_NAME || '_STATUS = ''A''
                                   WHERE ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' NVL(AND APPRO_' || VC.TABLE_NAME || '_STATUS,''N'') = ''N''';
                                   EXECUTE IMMEDIATE V_SQL;
                    ELSE
                        if(VC.TABLE_NAME = 'ICCFTYPE') then
                             V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET STATUS = ''A''
                                   WHERE ICCFID = ''' || VC.KEYID_VALUE || ''' AND NVL(STATUS,''N'') = ''N''';
                                   EXECUTE IMMEDIATE V_SQL;
                        else
                             V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                 ' SET STATUS = ''A''
                                   WHERE ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND NVL(STATUS,''N'') = ''N''';
                                   EXECUTE IMMEDIATE V_SQL;
                        end if;



                    END IF;
                ELSE
                    if (VC.TABLE_NAME = 'ICCFTYPE') then
                        continue;
                    else
                     V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                             ' SET DELETED = 1, MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || '''
                               WHERE ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || '''';

                    EXECUTE IMMEDIATE V_SQL;
                    end if;


                END IF;

            END LOOP;
       END IF;

       --Update bang chinh
       UPDATE APPRO_MASTER
       SET STATUS = 'A',
           APPROVED_BY = P_USERID,
           APPROVED_DATE = SYSDATE
       WHERE ID = P_ID;
        pkg_log.logmsg('@@@: V_TABLE_NAME: ' || V_TABLE_NAME);
       IF  V_TABLE_NAME = 'ICCFTYPE' OR V_TABLE_NAME = 'ICCFMAP' THEN

                V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                         ' SET APPRO_' || V_TABLE_NAME || '_STATUS = ''A'',STATUS = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||'''';
        elsif (V_TABLE_NAME = 'ICCFRULES') then
                 V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                         ' SET APPRO_' || V_TABLE_NAME || '_STATUS = ''A'',STATUS_ICCFRULES = ''A''
                           WHERE ' || V_KEYNAME || ' = '''|| V_ID ||'''';
        ELSE
         V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                ' SET MODIFIED_BY = ' || P_USERID || ', MODIFIED_DATE = ''' || SYSDATE || '''
                  WHERE ' || V_KEYNAME || ' = ''' || V_ID || '''';
        END IF;
        pkg_log.LOGMSG('HI_'|| V_SQL);
        EXECUTE IMMEDIATE V_SQL;


       P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
          P_RETURN := -1;
          P_RETURN_ERROR := 'Lỗi không xác định';
   END;

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_REJECT
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
   IS
    V_ID VARCHAR2(100) DEFAULT '';
    V_TABLE_NAME VARCHAR2(50) DEFAULT '';
    V_ACTION VARCHAR2(50) DEFAULT '';
    V_KEYNAME VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    V_SQL1 VARCHAR2(2000) DEFAULT '';
    V_status_action  VARCHAR2(2000) DEFAULT '';
    V_status  VARCHAR2(2000) DEFAULT '';
    v_check_cm VARCHAR2(10) DEFAULT 'TRUE';
   BEGIN
        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM APPRO_MASTER A
        WHERE A.ID = P_ID AND A.STATUS = 'N';
        --CHECK EXIST
        IF V_COUNT_EXIST = 0 THEN
            PKG_LOG.LOGMSG('check log_1');
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            RETURN;
        END IF;

        -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'APPRO_MASTER', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -1; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

        PKG_LOG.LOGMSG('check log_2');
        SELECT A.KEYID_VALUE, A.TABLE_NAME, A.ACTION, A.KEYNAME INTO V_ID, V_TABLE_NAME, V_ACTION, V_KEYNAME
        FROM APPRO_MASTER A
        WHERE A.ID = P_ID AND A.STATUS = 'N';

        IF V_ACTION = 'ADD_NEW' THEN

            PKG_LOG.LOGMSG('check log_3' || V_TABLE_NAME);

            if (V_TABLE_NAME = 'ICCFRULES') then
                PKG_LOG.LOGMSG('check log_3.0_'|| V_ID);
                SELECT STATUS_ICCFRULES INTO V_STATUS FROM ICCFRULES WHERE ICRULECD  =  V_ID AND  APPRO_ICCFRULES_STATUS = 'N' AND DELETED = 0;
                 PKG_LOG.LOGMSG('check log_3.1_'|| V_STATUS);
                if (V_STATUS = 'A') then
                    PKG_LOG.LOGMSG('check log_4 '||V_STATUS );
                 V_SQL := ' UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = ''A''  WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND APPRO_ICCFRULES_STATUS = ''N'' AND DELETED = 0';
                    EXECUTE IMMEDIATE V_SQL;
                else
                    PKG_LOG.LOGMSG('check log_5 '||V_STATUS );
                 V_SQL := ' DELETE FROM ICCFRULES WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND APPRO_ICCFRULES_STATUS = ''N'' AND DELETED = 0';
                    EXECUTE IMMEDIATE V_SQL;
                end if;

            elsif (V_TABLE_NAME = 'ICCFTYPE') then
                PKG_LOG.LOGMSG('check log_3.1_'|| V_SQL);
                V_SQL := ' DELETE FROM ICCFTYPE
                       WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND STATUS = ''N'' AND DELETED = 0';
                PKG_LOG.LOGMSG('check log_3.0_'|| V_SQL);
                    EXECUTE IMMEDIATE V_SQL;

                    PKG_LOG.LOGMSG('check log_3.0_'|| V_SQL);
                -- check log_20221118 THEM HUY DUYET KHI GAN SU KIEN TINH PHI VAO BIEU PHI
                    DELETE ICCFMAP WHERE iccfid  =  TO_CHAR(V_ID);



            else
                 V_SQL := ' UPDATE ' || V_TABLE_NAME ||
                     ' SET STATUS = ''R''
                       WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND STATUS = ''N'' AND DELETED = 0';
            EXECUTE IMMEDIATE V_SQL;
            end if;
            --Update common

        ELSIF V_ACTION = 'EDIT' THEN
            PKG_LOG.LOGMSG('check log_6 ' );
            --Tu choi ca bang con chi tiet neu co action la ADD_NEW trong bang appro_detail
            SELECT COUNT(0) INTO V_COUNT_EXIST
            FROM APPRO_DETAIL A
            WHERE A.MASTERID = P_ID AND A.ACTION = 'ADD_NEW';
            IF V_COUNT_EXIST > 0 THEN
             PKG_LOG.LOGMSG('check log_6.1' );
                FOR VC IN (SELECT DISTINCT A.KEYID_VALUE, A.TABLE_NAME, A.KEYID FROM APPRO_DETAIL A WHERE A.MASTERID = P_ID AND A.ACTION = 'ADD_NEW')
                LOOP
                    PKG_LOG.LOGMSG('check log_6.2_' || VC.KEYID_VALUE  );
                    if (V_TABLE_NAME = 'ICCFRULES') then
                        IF (VC.KEYID = 'AUTOID') then
                            /*DELETE FROM ICCFRULES WHERE ICRULECD In (SELECT ICRULECD  FROM ICCFTIERS where AUTOID = VC.KEYID_VALUE);*/
                            DELETE FROM ICCFTIERS WHERE ICRULECD In (SELECT ICRULECD  FROM ICCFTIERS where AUTOID = VC.KEYID_VALUE);

                        else
                            /*DELETE FROM ICCFTIERS WHERE ICRULECD = VC.KEYID_VALUE ;*/
                            V_SQL := ' DELETE FROM ICCFRULES
                                       WHERE ''ICRULECD''  = ''' || VC.KEYID_VALUE || ''' AND STATUS = ''N'' ';
                            EXECUTE IMMEDIATE V_SQL;
                        end if ;


                    elsif (V_TABLE_NAME = 'ICCFTYPE') then
                        V_SQL := ' DELETE FROM ICCFTYPE
                               WHERE ''ICRULECD'' = ''' || V_ID || ''' AND STATUS = ''N'' AND DELETED = 0';

                        DELETE FROM ICCFMAP WHERE ICCFID = VC.KEYID_VALUE  AND (STATUS_ACTION = 'D' OR STATUS_ACTION = 'N');


                    else
                         V_SQL := ' UPDATE ' || VC.TABLE_NAME ||
                                     ' SET STATUS = ''R''
                                       WHERE ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND STATUS = ''N''';
                            EXECUTE IMMEDIATE V_SQL;
                    end if;

                END LOOP;


            END IF;


        END IF;
        if (V_TABLE_NAME = 'ICCFRULES') then
            V_SQL := ' UPDATE ICCFRULES SET APPRO_ICCFRULES_STATUS = ''A''  WHERE ' || V_KEYNAME || ' = ''' || V_ID || ''' AND APPRO_ICCFRULES_STATUS = ''N'' AND DELETED = 0';
                        EXECUTE IMMEDIATE V_SQL;
        end if ;

        --Update bang chinh
        UPDATE APPRO_MASTER SET STATUS = 'R',APPROVED_BY = P_USERID,APPROVED_DATE = SYSDATE WHERE ID = P_ID;


        P_RETURN := 0;
        commit;
        return;

   EXCEPTION WHEN OTHERS THEN
      P_RETURN := -1;
        return;
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_MULTI_TABLE_CREATE
   (
        P_TABLE_NAME IN VARCHAR2,
        P_ID IN VARCHAR2,
        P_KEYNAME IN VARCHAR2,
        P_ACTION IN VARCHAR2,
        P_USERID IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
   )
   IS
        V_REQ_TYPE VARCHAR2 (255) DEFAULT '';
        V_REQ_TYPE_UNISTR VARCHAR2(20) DEFAULT '';
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(10000) DEFAULT '';
        V_ACTION VARCHAR2(255) DEFAULT '';
        V_ID NUMBER DEFAULT 0;
        V_TXDATE DATE;

        V_LIST_FIELDS VARCHAR2(10000) DEFAULT '';
        V_LIST_VALUES VARCHAR2(10000) DEFAULT '';
        V_STATUS VARCHAR2(10000) DEFAULT '';
   BEGIN
        P_RETURN := 0;
        V_ACTION := P_ACTION;
        SELECT APPRO_MASTER_SEQ.NEXTVAL INTO V_ID FROM DUAL;
        SELECT F_BUSDATE INTO V_TXDATE FROM DUAL;

        ----Check xem chi tiet can duyet sua, xoa dang co yeu cau cho duyet nao khong
        IF P_ACTION <> 'ADD_NEW' THEN

            SELECT COUNT(0) INTO V_COUNT_EXIST
            FROM APPRO_MASTER app INNER JOIN allcode A ON A.CDVAL = app.ACTION AND A.CDTYPE = 'APPRO_MASTER' AND A.CDNAME = 'ACTION'
            WHERE app.TABLE_NAME = P_TABLE_NAME AND app.STATUS = 'N' AND app.KEYID_VALUE = P_ID;
            IF V_COUNT_EXIST > 0 THEN


                P_RETURN := -1;

                SELECT A.VN_CDCONTENT INTO V_REQ_TYPE
                FROM APPRO_MASTER app INNER JOIN allcode A ON A.CDVAL = app.ACTION AND A.CDTYPE = 'APPRO_MASTER' AND A.CDNAME = 'ACTION'
                WHERE app.TABLE_NAME = P_TABLE_NAME AND app.STATUS = 'N' AND app.KEYID_VALUE = P_ID;

                IF V_REQ_TYPE = 'S?a' THEN
                    V_REQ_TYPE_UNISTR := 'S\1EEDa';
                ELSIF V_REQ_TYPE = 'Xoa' THEN
                    V_REQ_TYPE_UNISTR := 'Xo\00E1';
                END IF;

                P_RETURN_ERROR := 'Chi tiết bạn muốn sửa đang có yêu cầu chờ duyệt';
                RETURN;
            END IF;

            IF P_ACTION = 'DELETE' THEN
                IF P_TABLE_NAME = 'ISSUERS' THEN
                    P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMS' THEN
                    P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'ICCFRULES' THEN
                    P_RETURN := PKG_ICCFRULES.F_ICCFRULES_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'ICCFTYPE' THEN
                    P_RETURN := PKG_ICCFTYPE.F_ICCFTYPE_CHECK_BEFORE_DELETE(P_ID, P_RETURN_ERROR);
                END IF;

                IF P_RETURN < 0 THEN
                    RETURN;
                END IF;


            ELSE
                PKG_LOG.LOGMSG('check log_1.1_'  );
                --Insert common
                INSERT INTO APPRO_MASTER
                (
                    ID, TXDATE, TABLE_NAME, KEYID_VALUE, KEYNAME, ACTION,
                    CREATED_BY, CREATED_DATE, STATUS
                )
                VALUES
                (
                    V_ID, V_TXDATE, P_TABLE_NAME, P_ID, P_KEYNAME, V_ACTION,
                    P_USERID, SYSDATE, 'N'
                );

                --Update MASTERID cho bang Detail
                UPDATE APPRO_DETAIL
                SET MASTERID = V_ID
                WHERE MASTERID IS NULL;

                --Neu bang detail co ADD_NEW thi phai insert vao cac bang chi tiet cua no truoc
                SELECT COUNT(0) INTO V_COUNT_EXIST
                FROM APPRO_DETAIL A
                WHERE A.MASTERID = V_ID AND A.ACTION = 'ADD_NEW';
                IF V_COUNT_EXIST > 0 THEN

                    FOR VC IN (SELECT DISTINCT A.KEYID_VALUE, A.TABLE_NAME FROM APPRO_DETAIL A WHERE A.MASTERID = V_ID AND A.ACTION = 'ADD_NEW')
                    LOOP
                        V_LIST_FIELDS := '';
                        V_LIST_VALUES := '';
                        FOR V_ITEM IN (SELECT * FROM APPRO_DETAIL A WHERE A.MASTERID = V_ID AND A.ACTION = 'ADD_NEW' AND A.KEYID_VALUE = VC.KEYID_VALUE)
                        LOOP
                            IF V_LIST_FIELDS IS NULL THEN
                                V_LIST_FIELDS := V_ITEM.COL_NAME;
                                IF V_ITEM.DATA_TYPE = 'D' THEN
                                    V_LIST_VALUES := '' || V_ITEM.NEW_VAL_DATE || '''';
                                ELSIF V_ITEM.DATA_TYPE = 'C' THEN
                                    V_LIST_VALUES := '' || V_ITEM.NEW_VAL || '''';
                                ELSIF V_ITEM.DATA_TYPE = 'N' THEN
                                    V_LIST_VALUES := REPLACE(V_ITEM.NEW_VAL, ',', '');
                                ELSE
                                    V_LIST_VALUES := V_ITEM.NEW_VAL;
                                END IF;
                            ELSE
                              IF V_ITEM.TABLE_NAME = 'BROKER_INFO' THEN
                              -- XU LY RIENG CHO BANG BROKER_INFO
                                     V_LIST_FIELDS := V_LIST_FIELDS || ',' || V_ITEM.COL_NAME;
                                    IF V_ITEM.DATA_TYPE = 'D' THEN
                                        V_LIST_VALUES := V_LIST_VALUES || ',''' || V_ITEM.NEW_VAL_DATE || '''';
                                    ELSIF V_ITEM.DATA_TYPE = 'C' THEN
                                        V_LIST_VALUES := V_LIST_VALUES || ',''' || V_ITEM.NEW_VAL || '''';
                                    ELSIF V_ITEM.DATA_TYPE = 'N' THEN
                                        IF V_ITEM.COL_NAME = 'FIRMID' THEN
                                           -- NEU LA TRUONG FIRMID THI LAY P_ID TRUYEN VAO
                                             V_LIST_VALUES := V_LIST_VALUES || ',' || P_ID;
                                        ELSE
                                            V_LIST_VALUES := V_LIST_VALUES || ',' || REPLACE(V_ITEM.NEW_VAL, ',', '');
                                        END IF;

                                    ELSE
                                        V_LIST_VALUES := V_LIST_VALUES || ',' || V_ITEM.NEW_VAL;
                                    END IF;
                              ELSE
                                 V_LIST_FIELDS := V_LIST_FIELDS || ',' || V_ITEM.COL_NAME;
                                IF V_ITEM.DATA_TYPE = 'D' THEN
                                    V_LIST_VALUES := V_LIST_VALUES || ',''' || V_ITEM.NEW_VAL_DATE || '''';
                                ELSIF V_ITEM.DATA_TYPE = 'C' THEN
                                    V_LIST_VALUES := V_LIST_VALUES || ',''' || V_ITEM.NEW_VAL || '''';
                                ELSIF V_ITEM.DATA_TYPE = 'N' THEN
                                    V_LIST_VALUES := V_LIST_VALUES || ',' || REPLACE(V_ITEM.NEW_VAL, ',', '');
                                ELSE
                                    V_LIST_VALUES := V_LIST_VALUES || ',' || V_ITEM.NEW_VAL;
                                END IF;
                              END IF;


                            END IF;
                        END LOOP;
                        --Insert common
                        V_SQL := 'INSERT INTO ' || VC.TABLE_NAME || ' (' || V_LIST_FIELDS || ') VALUES (' || V_LIST_VALUES || ')';
                        PKG_LOG.LOGMSG(' TABLE CREATE MULTI :' || V_SQL );
                        EXECUTE IMMEDIATE V_SQL;

                        IF VC.TABLE_NAME = 'ICCFTIERS' THEN
                            P_RETURN := PKG_ICCFTIERS.F_ICCFTIERS_CHECK_BEFORE_ADD(VC.KEYID_VALUE, 1, P_RETURN_ERROR);
                        END IF;

                        IF P_RETURN < 0 THEN
                            RETURN;
                        END IF;
                    END LOOP;
                END IF;

                FOR VC IN (SELECT DISTINCT A.KEYID_VALUE, A.TABLE_NAME, A.KEYID, A.ACTION FROM APPRO_DETAIL A WHERE A.MASTERID = V_ID AND (NVL(A.ACTION, ' ') = ' ' OR A.ACTION = 'EDIT'))
                LOOP
                    --Check chi tiet goc con ton tai khong
                    V_SQL := ' SELECT COUNT(0)
                               FROM ' || VC.TABLE_NAME ||
                             ' WHERE ' || VC.KEYID || ' = ''' || VC.KEYID_VALUE || ''' AND DELETED = 0';
                    EXECUTE IMMEDIATE V_SQL INTO V_COUNT_EXIST;

                    IF V_COUNT_EXIST = 0 THEN
                        P_RETURN := -1;
                        P_RETURN_ERROR := UNISTR('Chi ti\1EBFt g\1ED1c kh\00F4ng t\1ED3n t\1EA1i');
                        RETURN;
                    END IF;

                    ------
                    IF VC.ACTION = 'EDIT' THEN
                        IF VC.TABLE_NAME = 'ICCFTIERS' THEN
                            P_RETURN := PKG_ICCFTIERS.F_ICCFTIERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                        END IF;

                        IF P_RETURN < 0 THEN
                            RETURN;
                        END IF;
                    END IF;
                END LOOP;

                IF P_TABLE_NAME = 'ISSUERS' THEN
                    P_RETURN := PKG_ISSUERS.F_ISSUERS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMS' THEN
                    P_RETURN := PKG_FIRMS.F_FIRMS_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FIRMSBANKNO' THEN
                    P_RETURN := PKG_FIRMSBANKNO.F_FIRMSBANKNO_CHECK_BEFORE_EDIT(V_ID, P_RETURN_ERROR);
                ELSIF P_TABLE_NAME = 'FEETRAN_EXT' THEN
                    P_RETURN := pkg_feetran_ext.F_CHECK_BEFORE_EDIT(P_ID, P_RETURN_ERROR);
                END IF;

                IF P_RETURN < 0 THEN
                    RETURN;
                END IF;

                IF P_TABLE_NAME = 'ICCFRULES' OR P_TABLE_NAME = 'ICCFTYPE' OR P_TABLE_NAME = 'ICCFMAP' THEN

                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET APPRO_' || P_TABLE_NAME || '_STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
                ELSIF P_TABLE_NAME = 'FEETRAN_EXT' THEN
                    V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
                END IF;
                EXECUTE IMMEDIATE V_SQL;
            END IF;


        ELSE
            PKG_LOG.LOGMSG('check log_0_'  );
            --Update common
            IF P_TABLE_NAME = 'ICCFRULES' OR P_TABLE_NAME = 'ICCFTYPE' OR P_TABLE_NAME = 'ICCFMAP' THEN

            PKG_LOG.LOGMSG('check log_1_'  );
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET APPRO_' || P_TABLE_NAME || '_STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
            ELSE
                V_SQL := ' UPDATE ' || P_TABLE_NAME ||
                         ' SET STATUS = ''N''
                           WHERE ' || P_KEYNAME || ' = '''|| P_ID ||'''';
            END IF;
            EXECUTE IMMEDIATE V_SQL;
        END IF;

        IF P_ACTION <> 'EDIT' THEN
            --Insert common
            INSERT INTO APPRO_MASTER
            (
                ID, TXDATE, TABLE_NAME, KEYID_VALUE, KEYNAME, ACTION,
                CREATED_BY, CREATED_DATE, STATUS
            )
            VALUES
            (
                V_ID, V_TXDATE, P_TABLE_NAME, P_ID, P_KEYNAME, V_ACTION,
                P_USERID, SYSDATE, 'N'
            );
        END IF;

        P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   PROCEDURE PROC_APPRO_DETAIL_MULTI_TABLE_INSERT
   (
        P_TABLE_NAME IN VARCHAR2,
        P_KEYID_VALUE IN VARCHAR2,
        P_COL_NAME IN VARCHAR2,
        P_DATA_TYPE IN VARCHAR2,
        P_OLD_VAL IN VARCHAR2,
        P_NEW_VAL IN VARCHAR2,
        P_KEYID IN VARCHAR2,
        P_OLD_VAL_DATE IN DATE,
        P_NEW_VAL_DATE IN DATE,
        P_ACTION IN VARCHAR2,
        P_RETURN OUT NUMBER
   )
   IS
        V_ID NUMBER DEFAULT 0;
   BEGIN
        SELECT APPRO_DETAIL_SEQ.NEXTVAL INTO V_ID FROM DUAL;
        INSERT INTO APPRO_DETAIL
        (
            ID, TABLE_NAME, KEYID_VALUE, COL_NAME, DATA_TYPE,
            OLD_VAL, NEW_VAL, KEYID, OLD_VAL_DATE, NEW_VAL_DATE,
            ACTION
        )
        VALUES
        (
            V_ID, P_TABLE_NAME, P_KEYID_VALUE, P_COL_NAME, P_DATA_TYPE,
            P_OLD_VAL, P_NEW_VAL, P_KEYID, P_OLD_VAL_DATE, P_NEW_VAL_DATE,
            P_ACTION
        );
        P_RETURN := 0;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
          P_RETURN := -1;
   END;


   PROCEDURE PROC_CHANGE_INFO_TRANS_VIEW
   (
        P_ID IN SECURITIES_INFO_TRANS.IMPORTID % TYPE,
        P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
        P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
   )
   IS
   BEGIN
       OPEN P_CURSOR_COMMON FOR
            SELECT
                A.IMPORTID,A.CREATED_BY,A.CREATED_DATE,A.STATUS,A.APPROVED_BY,A.APPROVED_DATE,
                COUNT(A.IMPORTID) AS "TOTAL",A1.VN_CDCONTENT STATUS_NAME,NVL(TL.TLFULLNAME, '') CREATED_BY_DISPLAY
            FROM SECURITIES_INFO_TRANS A
                INNER JOIN (SELECT * FROM ALLCODE WHERE CDTYPE = 'SECURITIES_INFO_TRANS' AND CDNAME = 'STATUS')A1 ON A.STATUS = A1.CDVAL
                LEFT JOIN TLPROFILES TL ON A.CREATED_BY = TL.TLID
            WHERE A.IMPORTID = P_ID
            GROUP BY A.IMPORTID,A.CREATED_BY,A.CREATED_DATE,A.STATUS,A.APPROVED_BY,A.APPROVED_DATE,A1.VN_CDCONTENT,NVL(TL.TLFULLNAME, '');

       OPEN P_CURSOR_DETAIL FOR
            SELECT
                A.SYMBOL,A.TXDATE,A.BASICPRICE,A.CEILINGPRICE,A.FLOORPRICE,A.QUANTITY, NVL(A.CLOSEPRICE, 0) CLOSEPRICE
            FROM SECURITIES_INFO_TRANS A
                LEFT JOIN SECURITIES S ON S.SECID = A.CREATED_BY
            WHERE A.IMPORTID = P_ID;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;



   PROCEDURE PROC_CHANGE_INFO_TRANS_APPROVE
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
    IS
    V_ID VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    v_check_cm VARCHAR2(10) DEFAULT 'TRUE';
   BEGIN
        pkg_log.logmsg('TRACE PROC_CHANGE_INFO_TRANS_APPROVE: P_ID: ' || P_ID || ', P_USERID: ' || P_USERID);
       P_RETURN := 0;
       SELECT COUNT(0) INTO V_COUNT_EXIST
       FROM securities_info_trans A
       WHERE A.importid = P_ID AND A.STATUS = 'N';

       -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'SECURITIES_INFO_TRANS', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -1; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

       --CHECK EXIST
       IF V_COUNT_EXIST = 0 THEN
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            RETURN;
       END IF;
            SELECT COUNT (0) INTO V_COUNT_EXIST
            FROM securities_info_trans
            WHERE IMPORTID = P_ID;
            --Update common
            FOR VC IN (SELECT * FROM securities_info_trans WHERE IMPORTID = P_ID)
            LOOP
                IF TRUNC(vc.txdate) = TRUNC(f_busdate) THEN
                    SELECT COUNT(1) INTO V_COUNT_EXIST FROM securities_info a WHERE a.symbol = vc.symbol AND a.secid = vc.secid;
                    -- Nếu không có sẵn mã thì insert vào
                    IF v_count_exist = 0 THEN
                        V_SQL := 'INSERT INTO SECURITIES_INFO (SECID, SYMBOL, TXDATE, LISTINGDATE, BASICPRICE, CEILINGPRICE, FLOORPRICE, LASTDATE, QUANTITY, CLOSEPRICE) VALUES('
                             || '''' || VC.secid || '''' || ', '
                             || '''' || VC.symbol || '''' || ', '
                             || 'TO_DATE(''' || VC.txdate || ''', ''DD-MON-YY'')' || ', '
                             || 'TO_DATE(''' || VC.listingdate || ''', ''DD-MON-YY'')' || ', '
                             || VC.basicprice || ', '
                             || VC.ceilingprice || ', '
                             || VC.floorprice || ', '
                             || 'TO_DATE(''' || VC.lastdate || ''', ''DD-MON-YY'')' || ', '
                             || VC.quantity || ', '
                             || vc.closeprice || ')';
                    ELSE
                        V_SQL := ' UPDATE SECURITIES_INFO SET BASICPRICE = ''' || VC.basicprice  || ''', CEILINGPRICE = ''' || VC.CEILINGPRICE || ''', TXDATE = ''' || VC.TXDATE || '''
                                    ,FLOORPRICE = ''' || VC.FLOORPRICE || ''', QUANTITY = ''' || VC.QUANTITY || ''', CLOSEPRICE = ' || vc.closeprice
                                    || ' WHERE SECID = ''' || VC.SECID || '''';
                    END IF;

                    PKG_LOG.LOGMSG('PROC_CHANGE_INFO_TRANS_APPROVE TRACE V_SQL: ' || V_SQL);
                    EXECUTE IMMEDIATE V_SQL;
                ELSIF TRUNC(vc.txdate) < TRUNC(f_busdate) THEN
                    SELECT COUNT(1) INTO V_COUNT_EXIST FROM securities_info_hist a WHERE a.symbol = vc.symbol AND a.secid = vc.secid AND a.histdate = vc.txdate;
                    -- Nếu không có sẵn mã thì insert vào
                    IF v_count_exist = 0 THEN
                        V_SQL := 'INSERT INTO SECURITIES_INFO_HIST (HISTDATE, SECID, SYMBOL, TXDATE, LISTINGDATE, BASICPRICE, CEILINGPRICE, FLOORPRICE, LASTDATE, QUANTITY, CLOSEPRICE) VALUES('
                             || 'TO_DATE(''' || VC.txdate || ''', ''DD-MON-YY'')' || ', '
                             || '''' || VC.secid || '''' || ', '
                             || '''' || VC.symbol || '''' || ', '
                             || 'TO_DATE(''' || VC.txdate || ''', ''DD-MON-YY'')' || ', '
                             || 'TO_DATE(''' || VC.listingdate || ''', ''DD-MON-YY'')' || ', '
                             || VC.basicprice || ', '
                             || VC.ceilingprice || ', '
                             || VC.floorprice || ', '
                             || 'TO_DATE(''' || VC.lastdate || ''', ''DD-MON-YY'')' || ', '
                             || VC.quantity || ', '
                             || vc.closeprice || ')';
                    ELSE
                        V_SQL := ' UPDATE SECURITIES_INFO_HIST SET BASICPRICE =''' || VC.basicprice  || ''', CEILINGPRICE =''' || VC.CEILINGPRICE || ''', TXDATE =''' || VC.TXDATE || '''
                                    ,FLOORPRICE =''' || VC.FLOORPRICE || ''',QUANTITY =''' || VC.QUANTITY||''', CLOSEPRICE = ' || vc.closeprice
                                   || ' WHERE SECID = ''' || VC.SECID || ''' AND HISTDATE = TO_DATE(''' || VC.txdate || ''', ''DD-MON-YY'')';
                    END IF;

                    PKG_LOG.LOGMSG('PROC_CHANGE_INFO_TRANS_APPROVE TRACE V_SQL: ' || V_SQL);
                    EXECUTE IMMEDIATE V_SQL;
                END IF;
            END LOOP;

       --Update bang chinh
       UPDATE securities_info_trans s
       SET STATUS = 'A',
           APPROVED_BY = P_USERID,
           APPROVED_DATE = SYSDATE
       WHERE s.importid = P_ID;
       P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;


   PROCEDURE PROC_CHANGE_INFO_TRANS_REJECT
   (
     P_ID IN NUMBER,
     P_USERID IN VARCHAR2,
     P_RETURN OUT NUMBER,
     P_RETURN_ERROR OUT VARCHAR2
   )
   IS
    V_ID VARCHAR2(100) DEFAULT '';
    V_TABLE_NAME VARCHAR2(50) DEFAULT '';
    V_ACTION VARCHAR2(50) DEFAULT '';
    V_KEYNAME VARCHAR2(100) DEFAULT '';

    V_COUNT_EXIST NUMBER DEFAULT 0;
    V_SQL VARCHAR2(2000) DEFAULT '';
    v_check_cm VARCHAR2(10) DEFAULT 'TRUE';
   BEGIN

        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM securities_info_trans A
        WHERE A.importid = P_ID AND A.STATUS = 'N';
        --CHECK EXIST
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN := -1; --NOT EXIST
            P_RETURN_ERROR := UNISTR('Y\00EAu c\1EA7u duy\1EC7t kh\00F4ng t\1ED3n t\1EA1i');
            RETURN;
        END IF;

        -- Check trùng maker/checker
       proc_check_before_arpv(P_ID, P_USERID, 'SECURITIES_INFO_TRANS', v_check_cm);
       IF v_check_cm = 'FALSE' THEN
            P_RETURN := -1; -- Trùng
            P_RETURN_ERROR := pkg_common.C_SAME_CHECKER_MAKER;
            RETURN;
       END IF;

        FOR VC IN (SELECT * FROM securities_info_trans WHERE IMPORTID = P_ID AND STATUS = 'N')
        LOOP
            --Update common
                V_SQL := ' UPDATE SECURITIES' ||
                     ' SET STATUS = ''R''
                       WHERE SECID = ' || VC.secid || ' AND STATUS = ''N'' AND DELETED = 0';
            EXECUTE IMMEDIATE V_SQL;
            --Update bang chinh
            UPDATE securities_info_trans
                SET STATUS = 'R',
                APPROVED_BY = P_USERID,
                APPROVED_DATE = SYSDATE
            WHERE IMPORTID = P_ID;
        END LOOP;
        P_RETURN := 0;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   PROCEDURE PROC_CHANGE_INFO_APPROVAL_VIEW_EDIT_3333
    (
        P_ID NUMBER,
        P_CURSOR_COMMON OUT PKG_REPORT.REF_CURSOR,
        P_CURSOR_DETAIL OUT PKG_REPORT.REF_CURSOR
    )
    IS
    V_CLDRDATE DATE;
    V_TABLENAME VARCHAR2(100);
    V_KEYID_VALUE VARCHAR2(100);
    BEGIN
        /*pkg_log.LOGMSG('PROC_CHANGE_INFO_APPROVAL_DUUONG44' );*/
       OPEN P_CURSOR_COMMON FOR
            SELECT A.TRANID, A.TXDATE, 'CAMAST' TABLE_NAME, A.CAID KEYID_VALUE, 'CAID' KEYNAME, 'EDIT' ACTION, NULL CREATED_BY,
            A.CREATED_DATE, 'N' STATUS, NULL APPROVED_BY, NULL APPROVED_DATE, A.TXDESC,
            'Chờ duyệt' STATUS_NAME, 'Sửa' ACTION_NAME, 'Mã đợt thực hiện quyền' KEYNAME_DISPLAY, 'VSD' CREATED_BY_DISPLAY
            FROM CATRAN A
            INNER JOIN CAMAST CAM ON A.CAID = CAM.CAID
            WHERE A.TRANID = P_ID AND A.TLTXCD = '3333';

       OPEN P_CURSOR_DETAIL FOR
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'REPORTDATE' COL_NAME, 'Ngày ĐKCC' COL_NAME_DISPLAY, 'D' DATA_TYPE,
            TO_CHAR(CAM.REPORTDATE, 'dd/MM/yyyy') OLD_VAL, CAN.CHAR01 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR01 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR01 IS NOT NULL AND TO_CHAR(CAM.REPORTDATE, 'dd/MM/yyyy') <> CAN.CHAR01
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'ROFROMDATE' COL_NAME, 'Ngày GD KHQ từ ngày' COL_NAME_DISPLAY, 'D' DATA_TYPE,
            TO_CHAR(CAM.ROFROMDATE, 'dd/MM/yyyy') OLD_VAL, CAN.CHAR02 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR02 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR02 IS NOT NULL AND TO_CHAR(CAM.ROFROMDATE, 'dd/MM/yyyy') <> CAN.CHAR02
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'ROTODATE' COL_NAME, 'Ngày GD KHQ đến ngày' COL_NAME_DISPLAY, 'D' DATA_TYPE,
            TO_CHAR(CAM.ROTODATE, 'dd/MM/yyyy') OLD_VAL, CAN.CHAR03 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR03 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR03 IS NOT NULL AND TO_CHAR(CAM.ROTODATE, 'dd/MM/yyyy') <> CAN.CHAR03
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'RTOCRATE' COL_NAME, 'Tỉ lệ trả cổ tức' COL_NAME_DISPLAY, 'C' DATA_TYPE,
            CAM.RTOCRATE OLD_VAL, CAN.CHAR05 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR05 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR05 IS NOT NULL AND CAM.RTOCRATE <> CAN.CHAR05
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'RTOSRATE' COL_NAME, 'Tỉ lệ Quyền:CP' COL_NAME_DISPLAY, 'C' DATA_TYPE,
            CAM.RTOSRATE OLD_VAL, CAN.CHAR06 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR06 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR06 IS NOT NULL AND CAM.RTOSRATE <> CAN.CHAR06
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'ROUNDUORD' COL_NAME, 'Loại làm tròn' COL_NAME_DISPLAY, 'C' DATA_TYPE,
            CAM.ROUNDUORD OLD_VAL, CAN.CHAR07 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR07 IS NOT NULL
            --WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR07 IS NOT NULL AND CAM.ROUNDUORD <> CAN.CHAR07;
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'ACTIONDATE' COL_NAME, 'Ngày thực hiện' COL_NAME_DISPLAY, 'D' DATA_TYPE,
            TO_CHAR(CAM.ACTIONDATE, 'dd/MM/yyyy') OLD_VAL, CAN.CHAR08 NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.CHAR08 IS NOT NULL
            UNION ALL
            SELECT 0 ID, 'CAMAST' TABLE_NAME, 'CAID' KEYID, CAN.CAID KEYID_VALUE, 'ROUNDUORD' COL_NAME, 'Lãi trái phiếu(%)' COL_NAME_DISPLAY, 'N' DATA_TYPE,
            TO_CHAR(CAM.INTRATE) OLD_VAL, TO_CHAR(CAN.NUM01) NEW_VAL, 0 MASTERID, TO_DATE('01/01/1900','dd/MM/yyyy') NEW_VAL_DATE,  TO_DATE('01/01/1900','dd/MM/yyyy') OLD_VAL_DATE FROM CATRAN CAN
            INNER JOIN CAMAST CAM ON CAN.CAID = CAM.CAID
            WHERE CAN.TLTXCD = '3333' AND CAN.TRANID = P_ID AND CAN.NUM01 IS NOT NULL;
   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
   END;

   -- Enter further code below as specified in the Package spec.
END;
/
