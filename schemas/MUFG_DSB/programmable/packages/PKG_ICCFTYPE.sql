CREATE OR REPLACE PACKAGE pkg_iccftype
  IS TYPE TCURSOR IS REF CURSOR;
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
    FUNCTION F_ICCFTYPE_CHECK_BEFORE_ADD (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_ICCFTYPE_CHECK_BEFORE_DELETE (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    PROCEDURE PROC_ICCFTYPE_BY_ICCFID(IN_ICCFID IN VARCHAR2, OUT_CURSOR OUT TCURSOR);
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_iccftype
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
    FUNCTION F_ICCFTYPE_CHECK_BEFORE_ADD (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_ICRULECD VARCHAR2(100) DEFAULT '';
        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM ICCFTYPE I
        WHERE I.ICCFID = V_ID AND I.APPRO_ICCFTYPE_STATUS = 'N';
        --Check xem co ton tai chi tiet duyet them moi khong
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t th\00EAm m\1EDBi kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        --Check ICCFID co bi trung khong
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM ICCFTYPE
        WHERE DELETED = 0 AND ICCFID = V_ID AND (APPRO_ICCFTYPE_STATUS IS NULL OR APPRO_ICCFTYPE_STATUS = 'A');
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

    FUNCTION F_ICCFTYPE_CHECK_BEFORE_DELETE (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        --Check xem co ton tai chi tiet xoa khong
        SELECT COUNT (0) INTO V_COUNT_EXIST FROM ICCFTYPE WHERE ICCFID = V_ID AND DELETED = 0;
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t xo\00E1 kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        --Ki?m tra d?m b?o trong Lo?i hình phí này không du?c áp d?ng thì m?i cho phép xóa
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM AFMAST
        WHERE DELETED = 0 AND ICCFID = V_ID;
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 \0111\00E3 \0111\01B0\1EE3c khai b\00E1o trong t\00E0i kho\1EA3n l\01B0u k\00FD. B\1EA1n kh\00F4ng \0111\01B0\1EE3c ph\00E9p xo\00E1');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

    PROCEDURE PROC_ICCFTYPE_BY_ICCFID(IN_ICCFID IN VARCHAR2, OUT_CURSOR OUT TCURSOR)
    IS
    BEGIN
        IF IN_ICCFID IS NULL THEN
            OPEN OUT_CURSOR FOR SELECT * FROM ICCFTYPE;
        ELSE 
            OPEN OUT_CURSOR FOR SELECT * FROM ICCFTYPE WHERE ICCFID  = IN_ICCFID;
        END IF;
    END;
   -- Enter further code below as specified in the Package spec.
END;
/
