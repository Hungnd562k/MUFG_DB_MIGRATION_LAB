CREATE OR REPLACE PACKAGE pkg_cmp IS
  TYPE TCURSOR IS REF CURSOR;

  PROCEDURE PUSH_USER_INFO_TO_DSB(
    P_Token_ID IN VARCHAR2,
    P_Session_ID IN VARCHAR2,
    P_User_ID IN VARCHAR2,
    P_Source_System_ID IN VARCHAR2,
    P_Dest_System_ID IN VARCHAR2,
    P_Corp_ID IN VARCHAR2,
    P_Ext_Sys_Session_ID IN VARCHAR2,
    P_Token_Serial_No IN VARCHAR2,
    P_CIF IN VARCHAR2,
    P_Payment_Type IN VARCHAR2,
    P_Token_Check IN varchar2,
    P_CMP_Message_Ref IN VARCHAR2,
    P_Mode IN VARCHAR2,
    P_ROLE IN VARCHAR2,
    P_EMAIL IN VARCHAR2,
    P_USERNAME IN VARCHAR2,
    P_RETURN OUT NUMBER
  );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_cmp IS

  PROCEDURE PUSH_USER_INFO_TO_DSB(
    P_Token_ID IN VARCHAR2,
    P_Session_ID IN VARCHAR2,
    P_User_ID IN VARCHAR2,
    P_Source_System_ID IN VARCHAR2,
    P_Dest_System_ID IN VARCHAR2,
    P_Corp_ID IN VARCHAR2,
    P_Ext_Sys_Session_ID IN VARCHAR2,
    P_Token_Serial_No IN VARCHAR2,
    P_CIF IN VARCHAR2,
    P_Payment_Type IN VARCHAR2,
    P_Token_Check IN varchar2,
    P_CMP_Message_Ref IN VARCHAR2,
    P_Mode IN VARCHAR2,
    P_ROLE IN VARCHAR2,
    P_EMAIL IN VARCHAR2,
    P_USERNAME IN VARCHAR2,
    P_RETURN OUT NUMBER
  )
  IS
    V_CF TCURSOR;
    V_SQL VARCHAR2(32000) := '';
    V_TS_GROUP_USER_ID NUMBER(9,0) DEFAULT 0 ;
    V_GROUP_ID NUMBER(9,0) DEFAULT 0 ;
    V_TRANID NUMBER(9,0) DEFAULT 0;
    V_AFACCTNO VARCHAR(32000);

    V_CIF_NUMBER NUMBER DEFAULT 0;
    V_USERID_NUMBER NUMBER DEFAULT 0;

    V_USERNAME VARCHAR2(32000);
    V_USERONLINE_ID NUMBER;

    V_EXISTS NUMBER DEFAULT 0 ;

  BEGIN
    PKG_LOG.LOGMSG('PKG_CMP.PUSH_USER_INFO_TO_DSB: P_USERNAME='||P_USERNAME);
    PKG_LOG.LOGMSG('PKG_CMP.PUSH_USER_INFO_TO_DSB: P_Token_ID = '|| P_Token_ID ||
                    ', P_Session_ID: ' || P_Session_ID ||

                    ', P_User_ID: ' || P_User_ID ||
                    ', P_Source_System_ID: ' || P_Source_System_ID ||
                    ', P_Dest_System_ID: ' || P_Dest_System_ID ||
                    ', P_Corp_ID: ' || P_Corp_ID ||
                    ', P_Ext_Sys_Session_ID: ' || P_Ext_Sys_Session_ID ||
                    ', P_Token_Serial_No: ' || P_Token_Serial_No ||
                    ', P_CIF: ' || P_CIF ||
                    ', P_Payment_Type: ' || P_Payment_Type ||

                    ', P_Token_Check: ' || P_Token_Check ||
                    ', P_CMP_Message_Ref: ' || P_CMP_Message_Ref ||
                    ', P_Mode: ' || P_Mode ||
                    ', P_ROLE: ' || P_ROLE ||
                    ', P_EMAIL: ' || P_EMAIL ||
                    ', P_USERNAME: ' || P_USERNAME);
    --KIEM TRA SO CIF CO TON TAI HAY KHONG
    SELECT TO_NUMBER(P_CIF) INTO V_CIF_NUMBER FROM DUAL;
    SELECT COUNT(0) INTO V_EXISTS FROM AFMAST A WHERE A.CIFNO = V_CIF_NUMBER AND A.deleted = 0 and a.status = 2;
    IF V_EXISTS = 0 THEN
      P_RETURN := -200001; --KHONG TON TAI SO CIF / CHUA CO TK LUU KI TREN HE THONG CUSTODY
      RETURN;
    END IF;


    --THEM BAN GHI VAO BANG CMP_DATA
    INSERT INTO CMP_DATA (Token_ID, Session_ID, User_ID, Source_System_ID, Dest_System_ID, Corp_ID, Ext_Sys_Session_ID, Token_Serial_No, CIF, Payment_Type, Token_Check, CMP_Message_Ref, CMP_Mode, ROLE, email)
    VALUES (P_Token_ID, P_Session_ID, P_User_ID, P_Source_System_ID, P_Dest_System_ID, P_Corp_ID, P_Ext_Sys_Session_ID, P_Token_Serial_No, V_CIF_NUMBER, P_Payment_Type, P_Token_Check, P_CMP_Message_Ref, P_Mode, P_ROLE, P_EMAIL);

    SELECT fullname into V_USERNAME FROM CFMAST WHERE CIFNO = V_CIF_NUMBER;

    /*SELECT TRANSLATE(V_USERNAME,
    'aáàảãạăắằẳẵặâấầẩẫậeéèẻẽẹêếềểễệiíìỉĩịoóòỏõọôốồổỗộơớờởỡợuúùủũụưứừửữựyýỳỷỹỵAÁÀẢÃẠĂẮẰẲẴẶÂẤẦẨẪẬEÉÈẺẼẸÊẾỀỂỄỆIÍÌỈĨỊOÓÒỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢUÚÙỦŨỤƯỨỪỬỮỰYÝỲỶỸỴbcdđfghjklmnopqrstvwx',
    'AAAAAAAAAAAAAAAAAAEEEEEEEEEEEEIIIIIIOOOOOOOOOOOOOOOOOOUUUUUUUUUUUUYYYYYYAAAAAAAAAAAAAAAAAAEEEEEEEEEEEEIIIIIIOOOOOOOOOOOOOOOOOOUUUUUUUUUUUUYYYYYYBCDDFGHJKLMNOPQRSTVWX')
    INTO V_USERNAME
    FROM DUAL;*/

    --XU LI BANG USERONLINE: NEU CO DU LIEU TRONG BANG USERONLINE R THI UPDATE LAI THEO BANG AFMAST, CHUA CO THI TAO MOI
    SELECT COUNT(0) INTO V_EXISTS FROM USERONLINE U WHERE U.CIFNO = V_CIF_NUMBER
    AND u.username = P_USERNAME AND u.deleted = 0;
    IF V_EXISTS > 0 THEN
        --CO R THI update bang useronline theo afmast
        select U.ID INTO V_USERONLINE_ID FROM USERONLINE U WHERE U.cifno = V_CIF_NUMBER;
        PKG_LOG.LOGMSG('PKG_CMP.PUSH_USER_INFO_TO_DSB: V_EXISTS > 0 USERONLINE');
        UPDATE USERONLINE
        SET PHONE = (SELECT PHONE FROM CFMAST WHERE CIFNO = V_CIF_NUMBER),
            EMAIL = P_EMAIL,
            USERNAME = P_USERNAME/*(SELECT fullname FROM CFMAST WHERE CIFNO = V_CIF_NUMBER)*/,
            IDTYPE = (SELECT IDTYPE FROM CFMAST WHERE CIFNO = V_CIF_NUMBER),
            IDCODE = (SELECT IDCARDNO FROM CFMAST WHERE CIFNO = V_CIF_NUMBER),
            STAFF_NAME = V_USERNAME,
            FIRST_TIME = 0
        WHERE CIFNO = V_CIF_NUMBER;

    ELSIF V_EXISTS = 0 then
        --CHUA CO THI TAO MOI
        SELECT seq_useronline.NEXTVAL INTO V_USERONLINE_ID FROM DUAL;
        INSERT INTO USERONLINE (ID, USERNAME, DELETED, PHONE, IDTYPE, STATUS, CIFNO, STAFF_NAME, FIRST_TIME)
        select V_USERONLINE_ID, P_USERNAME/*C.FULLNAME*/, 0, C.PHONE, C.IDTYPE, 'A', C.CIFNO, V_USERNAME, 0 from CFMAST C WHERE C.CIFNO = V_CIF_NUMBER;

        update useronline
        set email = p_email
        where cifno = V_CIF_NUMBER;
    END IF;

    --XOA DU LIEU BANG TS_GROUP_USER THEO USERID
    DELETE FROM ts_group_user A WHERE A.id_user = V_USERONLINE_ID;

    --PHAN QUYEN CHO NGUOI DUNG BANG CACH THEM MOI BAN GHI VAO BANG TS_GROUP_USER
    SELECT seq_ts_group_user.NEXTVAL INTO V_TS_GROUP_USER_ID FROM DUAL;

    SELECT COUNT(0) INTO V_EXISTS FROM ts_groupinfo a WHERE UPPER(a.name) = UPPER(P_ROLE);
    IF V_EXISTS > 0 THEN
      SELECT a.id INTO V_GROUP_ID FROM ts_groupinfo a WHERE UPPER(a.name) = UPPER(P_ROLE);
      INSERT INTO TS_GROUP_USER (ID, ID_USER, ID_GROUP, CREATEBY, CREATEDATE)
      VALUES (V_TS_GROUP_USER_ID, V_USERONLINE_ID, V_GROUP_ID, 'AUTO', F_BUSDATE);
    ELSE
      P_RETURN := -200003; --KHONG TON TAI ROLE
      RETURN;
    END IF;

    SELECT A.username INTO V_USERNAME FROM USERONLINE A WHERE A.CIFNO = V_CIF_NUMBER;
    PKG_LOG.LOGMSG('USERNAME = ' || V_USERNAME);

    --CẬP NHẬT LẠI BẢNG PHÂN QUYỀN DỮ LIỆU
    DELETE FROM USER_AFMAST A WHERE A.username = V_USERNAME;

    FOR V IN (SELECT afacctno FROM AFMAST WHERE CIFNO = V_CIF_NUMBER)
        LOOP
            INSERT INTO USER_AFMAST (USERNAME, AFACCTNO, STATUS, DELETED)
            SELECT A.USERNAME, V.afacctno, 'A', 0
            FROM USERONLINE A
            WHERE A.CIFNO = V_CIF_NUMBER;
        End LOOP;


    P_RETURN := V_TS_GROUP_USER_ID;

    COMMIT;
  EXCEPTION
    WHEN OTHERS THEN
      P_RETURN := -1; --RETURN NULL NEU CO LOI XAY RA
      PKG_LOG.LOGMSG(' TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500) || ' CODE:' || SQLCODE || ' SQLERRM:' || SUBSTR(SQLERRM, 1, 500));
      ROLLBACK;
      RAISE;
  END;

END;
/
