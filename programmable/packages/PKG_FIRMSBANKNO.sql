CREATE OR REPLACE PACKAGE pkg_firmsbankno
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
    FUNCTION F_FIRMSBANKNO_CHECK_BEFORE_ADD (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMSBANKNO_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_FIRMSBANKNO_REJECT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_firmsbankno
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

   --Function
    FUNCTION F_FIRMSBANKNO_CHECK_BEFORE_ADD (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_MAPID NUMBER DEFAULT 0;
        V_FIRMID NUMBER DEFAULT 0;
        V_BRID VARCHAR2(50) DEFAULT '';
        V_BANKACCTNO VARCHAR2(50) DEFAULT '';

        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM FIRMSBANKNO F
        WHERE F.MAPID = V_ID AND F.STATUS = 'N';
        --Check xem co ton tai chi tiet duyet them moi khong
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t th\00EAm m\1EDBi kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        SELECT F.MAPID, F.FIRMID, F.BRID, F.BANKACCTNO INTO V_MAPID, V_FIRMID, V_BRID, V_BANKACCTNO
        FROM FIRMSBANKNO F
        WHERE F.MAPID = V_ID AND F.STATUS = 'N';

        --Check BANKACCTNO|BRID co bi trung khong
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM FIRMSBANKNO
        WHERE DELETED = 0 AND MAPID <> V_ID AND (STATUS IS NULL OR STATUS = 'A')
              AND BANKACCTNO = V_BANKACCTNO AND BRID = V_BRID;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('S\1ED1 t\00E0i kho\1EA3n \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        --Check trung BRID|FIRMID
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM FIRMSBANKNO
        WHERE DELETED = 0 AND MAPID <> V_ID AND (STATUS IS NULL OR STATUS = 'A')
              AND BRID = V_BRID AND FIRMID = V_FIRMID;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('BRID_FIRMID \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

    FUNCTION F_FIRMSBANKNO_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;

        V_MAPID NUMBER DEFAULT 0;
        V_BANKACCTNO VARCHAR2(50) DEFAULT '';
        V_BRID VARCHAR2(50) DEFAULT '';
    BEGIN
        FOR VC IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = P_ID AND TABLE_NAME = 'FIRMSBANKNO')
        LOOP
            V_MAPID := VC.KEYID_VALUE;
            IF VC.COL_NAME = 'BANKACCTNO' THEN
                V_BANKACCTNO := VC.NEW_VAL;
            ELSIF VC.COL_NAME = 'BRID' THEN
                V_BRID := VC.NEW_VAL;
            END IF;
        END LOOP;

        IF V_BANKACCTNO <> '' THEN
            IF V_BRID = '' THEN
                SELECT NVL(F.BRID, '') INTO V_BRID FROM FIRMSBANKNO F
                WHERE F.MAPID = V_MAPID;
            END IF;
            --Check BANKACCTNO co bi trung khong
            SELECT COUNT(1) INTO V_COUNT_EXIST
            FROM FIRMSBANKNO
            WHERE DELETED = 0 AND MAPID <> V_MAPID AND (STATUS IS NULL OR STATUS = 'A')
                  AND BANKACCTNO = V_BANKACCTNO AND NVL(BRID, '') = V_BRID;
            IF V_COUNT_EXIST > 0 THEN
                P_RETURN_ERROR := UNISTR('S\1ED1 t\00E0i kho\1EA3n \0111\00E3 t\1ED3n t\1EA1i');
                RETURN -1;
            END IF;
        END IF;

        RETURN 0;
    END ;

    FUNCTION F_FIRMSBANKNO_REJECT (V_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_SQL VARCHAR2(2000) DEFAULT '';
    BEGIN
        --Update common
            V_SQL := ' UPDATE FIRMSBANKNO SET DELETED = ''1''
                       WHERE MAPID = '''|| V_ID ||''' ';
            EXECUTE IMMEDIATE V_SQL;

        RETURN 0;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
