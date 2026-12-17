CREATE OR REPLACE PACKAGE                             pkg_iccftiers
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
   FUNCTION F_ICCFTIERS_CHECK_BEFORE_ADD (P_ID IN VARCHAR2, P_ISAPPROVE IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
   FUNCTION F_ICCFTIERS_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_iccftiers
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

----Function
   --P_ISAPPROVE = 0 la dung cho khi duyet, = 1 la cho them moi
   FUNCTION F_ICCFTIERS_CHECK_BEFORE_ADD (P_ID IN VARCHAR2, P_ISAPPROVE IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
   IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_ICRULECD VARCHAR2(100) DEFAULT '';
        V_STOCKTYPE VARCHAR2(100) DEFAULT '';
   BEGIN
        IF P_ISAPPROVE = 0 THEN
            SELECT COUNT(0) INTO V_COUNT_EXIST
            FROM ICCFTIERS I
            WHERE I.AUTOID = P_ID AND I.STATUS = 'N';
            --Check xem co ton tai chi tiet duyet them moi khong
            IF V_COUNT_EXIST = 0 THEN
                P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t th\00EAm m\1EDBi kh\00F4ng t\1ED3n t\1EA1i');
                RETURN -1;
            END IF;
        END IF;

        SELECT I.ICRULECD, I.STOCK_TYPE INTO V_ICRULECD, V_STOCKTYPE
        FROM ICCFTIERS I
        WHERE I.AUTOID = P_ID AND I.STATUS = 'N';

        IF P_ISAPPROVE = 0 THEN
            SELECT COUNT(1) INTO V_COUNT_EXIST
            FROM ICCFTIERS A
            INNER JOIN ICCFRULES B ON UPPER(A.ICRULECD) = UPPER(B.ICRULECD) AND A.DELETED = 0 AND B.DELETED = 0
            WHERE B.ICCFTYPE IN ('001', '002', '004')
                  AND UPPER(A.ICRULECD) = UPPER(V_ICRULECD)
                  AND A.STOCK_TYPE = V_STOCKTYPE
                  AND A.AUTOID <> P_ID
                  AND (A.STATUS IS NULL OR A.STATUS = 'A')
                  AND A.DELETED = 0;
        ELSE
            SELECT COUNT(1) INTO V_COUNT_EXIST
            FROM ICCFTIERS A
            INNER JOIN ICCFRULES B ON A.ICRULECD = B.ICRULECD AND A.DELETED = 0 AND B.DELETED = 0
            WHERE B.ICCFTYPE IN ('001', '002', '004')
                  AND UPPER(A.ICRULECD) = UPPER(V_ICRULECD)
                  AND A.STOCK_TYPE = V_STOCKTYPE
                  AND A.AUTOID <> P_ID
                  AND A.STATUS <> 'R'
                  AND A.DELETED = 0;
        END IF;

        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('Lo\1EA1i CK \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        RETURN 0;
   END;

   FUNCTION F_ICCFTIERS_CHECK_BEFORE_EDIT (P_ID IN NUMBER, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
   IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
        V_ICRULECD VARCHAR2(100) DEFAULT '';
        V_STOCK_TYPE VARCHAR2(100) DEFAULT '';
   BEGIN
        FOR VC IN (SELECT DISTINCT A.KEYID_VALUE FROM APPRO_DETAIL A WHERE MASTERID = P_ID AND TABLE_NAME = 'ICCFTIERS' AND ACTION = 'EDIT')
        LOOP
            FOR V_ITEM IN (SELECT * FROM APPRO_DETAIL WHERE MASTERID = P_ID AND TABLE_NAME = 'ICCFTIERS' AND KEYID_VALUE = VC.KEYID_VALUE AND ACTION = 'EDIT')
            LOOP
                IF V_ITEM.COL_NAME = 'ICRULECD' THEN
                    V_ICRULECD := V_ITEM.NEW_VAL;
                ELSIF V_ITEM.COL_NAME = 'STOCK_TYPE' THEN
                    V_STOCK_TYPE := V_ITEM.NEW_VAL;
                END IF;
            END LOOP;

            IF V_ICRULECD IS NULL THEN
                SELECT I.ICRULECD INTO V_ICRULECD FROM ICCFTIERS I WHERE I.AUTOID = VC.KEYID_VALUE;
            END IF;

            IF V_STOCK_TYPE IS NULL THEN
                SELECT I.STOCK_TYPE INTO V_STOCK_TYPE FROM ICCFTIERS I WHERE I.AUTOID = VC.KEYID_VALUE;
            END IF;

            SELECT COUNT(1) INTO V_COUNT_EXIST
            FROM ICCFTIERS
            WHERE DELETED = 0 AND UPPER(ICRULECD) = UPPER(V_ICRULECD) AND STOCK_TYPE = V_STOCK_TYPE AND AUTOID <> VC.KEYID_VALUE;

            IF V_COUNT_EXIST > 0 THEN
                P_RETURN_ERROR := UNISTR('Lo\1EA1i CK \0111\00E3 t\1ED3n t\1EA1i');
                RETURN -1;
            END IF;
        END LOOP;

        RETURN 0;
   END ;

   -- Enter further code below as specified in the Package spec.
END;
/
