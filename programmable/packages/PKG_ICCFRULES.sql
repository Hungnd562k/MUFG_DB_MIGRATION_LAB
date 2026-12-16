CREATE OR REPLACE PACKAGE pkg_iccfrules
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- Hungnd   23.10.2025  Validate chỉ cho phép 1 loại phí lưu ký VSD tại 1 thời điểm
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below

   --Function
    FUNCTION F_ICCFRULES_CHECK_BEFORE_ADD (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;
    FUNCTION F_ICCFRULES_CHECK_BEFORE_DELETE (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER;

END;
/

CREATE OR REPLACE PACKAGE BODY                   pkg_iccfrules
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
    FUNCTION F_ICCFRULES_CHECK_BEFORE_ADD (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_ICRULECD VARCHAR2(100) DEFAULT '';
        V_COUNT_EXIST NUMBER DEFAULT 0;
        v_feetype VARCHAR(20);
    BEGIN
        SELECT COUNT(0) INTO V_COUNT_EXIST
        FROM ICCFRULES I
        WHERE I.ICRULECD = V_ID AND I.APPRO_ICCFRULES_STATUS = 'N';
        --Check xem co ton tai chi tiet duyet them moi khong
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t th\00EAm m\1EDBi kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        --Check ICRULECD co bi trung khong
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM ICCFRULES
        WHERE DELETED = 0 AND UPPER(ICRULECD) = UPPER(V_ID) AND (APPRO_ICCFRULES_STATUS IS NULL OR APPRO_ICCFRULES_STATUS = 'A');
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 TVGD \0111\00E3 t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        SELECT a.feetype INTO v_feetype FROM iccfrules a WHERE a.icrulecd = V_ID;
        -- Nếu là phí lưu ký VSD thì check chỉ cho phép tồn tại 1 cái tại 1 thời điểm
        IF v_feetype = '001' THEN
            SELECT count(1) INTO V_COUNT_EXIST FROM iccfrules i where i.iccftype = '001' and i.appro_iccfrules_status = 'A' and i.status_iccfrules = 'A' and i.deleted = 0;
            IF V_COUNT_EXIST <> 1 THEN
                P_RETURN_ERROR := 'Đã tồn tại phí lưu ký VSD có hiệu lực trên hệ thống, không thể thêm mới để đảm bảo tính phí lưu ký đúng theo công thức của VSD!';
                RETURN -1;
            END IF;
        END IF;

        RETURN 0;
    END;

    FUNCTION F_ICCFRULES_CHECK_BEFORE_DELETE (V_ID IN VARCHAR2, P_RETURN_ERROR OUT VARCHAR2) RETURN NUMBER
    IS
        V_COUNT_EXIST NUMBER DEFAULT 0;
    BEGIN
        --Check xem co ton tai chi tiet xoa khong
        SELECT COUNT (0) INTO V_COUNT_EXIST FROM ICCFRULES WHERE ICRULECD = V_ID AND DELETED = 0;
        IF V_COUNT_EXIST = 0 THEN
            P_RETURN_ERROR := UNISTR('Chi ti\1EBFt duy\1EC7t xo\00E1 kh\00F4ng t\1ED3n t\1EA1i');
            RETURN -1;
        END IF;

        --Ki?m tra d?m b?o trong Lo?i hình phí này không du?c áp d?ng thì m?i cho phép xóa
        SELECT COUNT(1) INTO V_COUNT_EXIST FROM ICCFMAP
        WHERE DELETED = 0 AND UPPER(ICRULECD) = UPPER(V_ID);
        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('M\00E3 s\1EF1 ki\1EC7n \0111\00E3 \0111\01B0\1EE3c khai b\00E1o trong Bi\1EC3u ph\00ED kh\00E1ch h\00E0ng. B\1EA1n kh\00F4ng \0111\01B0\1EE3c ph\00E9p xo\00E1');
            RETURN -1;
        END IF;

        --Ki?m tra lo?i phí chua du?c áp d?ng cho Trái phi?u thì m?i cho phép xóa
        SELECT COUNT(1) INTO V_COUNT_EXIST
        FROM
            (
                SELECT ICRULECD, DELETED
                FROM TS_FEE_SECURITIES A
                WHERE A.STATUS = 'A'
                UNION ALL
                SELECT ICRULECD, DELETED
                FROM TS_FEE_SECURITIES_TRAN A
                WHERE A.TXSTATUS = 'N'
            )
        WHERE NVL(DELETED, 0) = 0
              AND UPPER(ICRULECD) = UPPER(V_ID);

        IF V_COUNT_EXIST > 0 THEN
            P_RETURN_ERROR := UNISTR('Lo\1EA1i ph\00ED \0111\00E3 \0111\01B0\1EE3c \00E1p d\1EE5ng cho Tr\00E1i phi\1EBFu. B\1EA1n kh\00F4ng \0111\01B0\1EE3c ph\00E9p xo\00E1');
            RETURN -1;
        END IF;

        RETURN 0;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
