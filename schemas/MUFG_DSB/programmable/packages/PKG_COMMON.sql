CREATE OR REPLACE PACKAGE PKG_COMMON
  IS
  -- Hungnd 18.06.2025
  -- Thêm constant superuser
TYPE TCURSOR IS REF CURSOR ;
   C_BANK_CODE VARCHAR2(3) := 'MUF'; -- DAU TAI KHOAN ;
   C_COSTCENTER VARCHAR2(50) DEFAULT  '301008';--COSTCENTER INSERT OGL
   C_PRODUCT_ID VARCHAR2(50) DEFAULT  '0000000';--PRODUCT_ID INSERT OGL

   C_AF_FIX_TN VARCHAR2(10) DEFAULT 'MUFB';-- MOI GI?I TRONG N??C
   C_AF_FIX_NN VARCHAR2(10) DEFAULT 'MUFF';-- MOI GI?I  N??C NGOAI
   C_AF_FIX_TD VARCHAR2(10) DEFAULT 'MUFE';-- T? DOANH
   C_MEMBERCODE VARCHAR2(10) DEFAULT '212';-- M? THANH VIEN LUU KY
   C_MEMBERNAME VARCHAR2(500) DEFAULT 'MUFG_VSD_KRX';-- M? THANH VIEN LUU KY
   C_BRID_DEFAULT VARCHAR2(20) DEFAULT '001';

   C_DSB_SCHEMAS_NAME_KRX VARCHAR2(50) DEFAULT 'MUFG_DSB';-- tên user dsb KRX
   C_DSB_SCHEMAS_NAME VARCHAR2(50) DEFAULT 'MUFG_DSB';-- tên user dsb

   ----------API NAME
   C_API_C_CHARGECOLLECTION VARCHAR2(50) DEFAULT 'C_CHARGECOLLECTION';
   C_API_C_CASATOCASA VARCHAR2(50) DEFAULT 'C_CASATOCASA';

   C_TAIKHOAN_LUUKY_TU_DOANH_PRE VARCHAR2(20) := 'MUFE';-- 4 SO DAU TAI KHOAN LUU KY TƯ DOANH

   C_FEE_CHARGECODE_TRADING_FEE VARCHAR2(10) := 'DS03'; -- CHARGE CUA PHI GIAO DICH

   ---------- ERR_MESSAGE
   C_SAME_CHECKER_MAKER VARCHAR2(200) := 'User tạo và user duyệt phải khác nhau!';

   C_SUPERUSER_ID VARCHAR2(10) := '-123456789';

    PROCEDURE proc_get_searchfld(p_searchcode in varchar2,
                             P_CURSOR OUT TCURSOR);

     PROCEDURE PROC_GET_WLOGE
    (
        P_KEY_SEARCH IN VARCHAR2,
        P_FROM IN NUMBER,
        P_TO IN NUMBER,
        P_ORDERBY IN VARCHAR2,
        P_CURSOR OUT PKG_REPORT.REF_CURSOR,
        P_RETURN_VALUE OUT VARCHAR2
    );
    PROCEDURE PROC_GET_WLOGE_byID
    (
        P_id IN VARCHAR2,
        P_CURSOR OUT PKG_REPORT.REF_CURSOR
    );

    PROCEDURE proc_get_searchfld_new
    (
        p_searchcode in varchar2,
        P_CURSOR OUT TCURSOR,
        p_cursor_fld OUT TCURSOR
    );

    PROCEDURE PROC_AF_GET_INFO
   (
    P_AFACCTNO IN VARCHAR2,
    P_AFACCTID IN OUT NUMBER,
    P_AFLEVEL IN OUT NUMBER,
    P_PAR_AFACCTNO IN OUT VARCHAR2,
    P_PAR_AFACCTID IN OUT NUMBER,
    P_CHIL_NUM IN OUT NUMBER,
    P_BANKACCOUNT IN OUT VARCHAR2
   ) ;

   FUNCTION convert_guid_to_raw(P_GUID IN VARCHAR2)
    RETURN RAW;
END;
/

CREATE OR REPLACE PACKAGE BODY                                               pkg_common
IS
    PROCEDURE proc_get_searchfld
    (
        p_searchcode in varchar2,
        P_CURSOR OUT TCURSOR
    )
    IS


    BEGIN
      open P_CURSOR for   select * from searchfld a where  searchcode=p_searchcode and a.srch ='Y' order by position;
    COMMIT ;
    EXCEPTION WHEN OTHERS THEN

        RAISE;
    END;

    PROCEDURE proc_get_searchfld_new
    (
        p_searchcode in varchar2,
        P_CURSOR OUT TCURSOR,
        p_cursor_fld OUT TCURSOR
    )
    IS
    BEGIN
        IF LENGTH(p_searchcode) > 0 THEN
            open P_CURSOR for SELECT a.searchcode search_code, a.searchcmdsql search_cmd_sql, orderbycmdsql order_by
            FROM search a WHERE a.searchcode = p_searchcode;

            open p_cursor_fld for
            select fieldcode Field_Code,fieldtype Field_Type,OPERATOR Field_Operator, searchcode Search_Code
            from searchfld a where  searchcode=p_searchcode and a.srch ='Y' order by position;
        ELSE
            open P_CURSOR for SELECT a.searchcode search_code, a.searchcmdsql search_cmd_sql, orderbycmdsql order_by
            FROM search a;

            open p_cursor_fld for
            select fieldcode Field_Code,fieldtype Field_Type,OPERATOR Field_Operator, searchcode Search_Code
            from searchfld a where a.srch ='Y' order by searchcode, position;
        END IF;
    COMMIT ;
    EXCEPTION WHEN OTHERS THEN

        RAISE;
    END;


  PROCEDURE PROC_GET_WLOGE
    (
        P_KEY_SEARCH IN VARCHAR2,
        P_FROM IN NUMBER,
        P_TO IN NUMBER,
        P_ORDERBY IN VARCHAR2,
        P_CURSOR OUT PKG_REPORT.REF_CURSOR,
        P_RETURN_VALUE OUT VARCHAR2
    )
    IS
    V_CONDITION VARCHAR2(32000) DEFAULT '';
    V_SQL VARCHAR2(32000);
    V_TOTAL_COUNT VARCHAR2(32000);
    V_ORDERBY VARCHAR2(1000) DEFAULT '';
    V_INDEX NUMBER DEFAULT 0;
    CURSOR V_CUR_CONDITION IS SELECT COLUMN_VALUE AS CONDITION FROM TABLE(FN_PARSER(P_KEY_SEARCH,'|'));
    V_FROMDATE VARCHAR2(10);
    V_TODATE VARCHAR2(10);
    V_MSG VARCHAR2(500);
    V_TOTAL_RECORD NUMBER DEFAULT 0;
   BEGIN

    FOR ITEM IN V_CUR_CONDITION LOOP
        IF V_INDEX = 0 THEN
            V_MSG := ITEM.CONDITION;
        ELSIF V_INDEX = 1 THEN
            V_FROMDATE := ITEM.CONDITION;
        ELSIF V_INDEX = 2 THEN
            V_TODATE := ITEM.CONDITION;
        END IF;
        V_INDEX := V_INDEX + 1;
    END LOOP;

    IF V_FROMDATE <> 'ALL' THEN
        V_CONDITION := V_CONDITION || ' AND TRUNC(A.DATES) >= TO_DATE( CD.V_FROMDATE, ''DD/MM/YYYY'')';
    END IF;
    IF V_TODATE <> 'ALL' THEN
        V_CONDITION := V_CONDITION || ' AND TRUNC (A.DATES) <= TO_DATE( CD.V_TODATE, ''DD/MM/YYYY'')';
    END IF;


    IF V_MSG <> 'ALL' THEN
        V_CONDITION := V_CONDITION || ' AND UPPER(A.MSG) LIKE ''%'' || UPPER(CD.V_MSG) || ''%''  ';
    END IF;

    V_SQL := '
        WITH TB_COND AS (
            SELECT :V_MSG AS V_MSG, :V_FROMDATE AS V_FROMDATE , :V_TODATE AS V_TODATE  FROM DUAL
        )
        SELECT T.* FROM (
            SELECT  ID ,NVL(MSG ,''__'')MSG,TO_CHAR (DATES , ''DD/MM/RRRR HH24:MI:SS'')DATES FROM WLOGE A
            CROSS JOIN TB_COND CD
            WHERE 1=1 ' || V_CONDITION || '
        ) T ORDER BY ID DESC'  ;
    V_TOTAL_COUNT := 'SELECT COUNT(*) FROM (' || V_SQL || ')';

    EXECUTE IMMEDIATE V_TOTAL_COUNT INTO V_TOTAL_RECORD
    USING V_MSG, V_FROMDATE ,V_TODATE;

    P_RETURN_VALUE := TO_CHAR(V_TOTAL_RECORD);

    V_SQL := 'SELECT ROWNUM STT, V.* FROM( ' || V_SQL || ') V ';

    IF P_FROM > 0 AND P_TO > 0 THEN
        V_SQL := 'SELECT * FROM (' || V_SQL  || ') WHERE STT BETWEEN :P_FROM AND :P_TO';
    ELSE
        V_SQL := 'SELECT * FROM (' || V_SQL  || ') WHERE :P_FROM = :P_TO';
    END IF;

    OPEN P_CURSOR FOR V_SQL
    USING V_MSG, V_FROMDATE, V_TODATE,P_FROM, P_TO;

    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;

     PROCEDURE PROC_GET_WLOGE_byID
    (
        P_id IN VARCHAR2,
        P_CURSOR OUT PKG_REPORT.REF_CURSOR
    )
    IS

   BEGIN

    OPEN P_CURSOR FOR    SELECT  ID ,NVL(MSG ,'__')MSG ,TO_CHAR (DATES , 'DD/MM/RRRR HH24:MI:SS')DATES   FROM WLOGE WHERE ID = P_ID;

    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;

   PROCEDURE PROC_AF_GET_INFO
   (
    P_AFACCTNO IN VARCHAR2,
    P_AFACCTID IN OUT NUMBER,
    P_AFLEVEL IN OUT NUMBER,
    P_PAR_AFACCTNO IN OUT VARCHAR2,
    P_PAR_AFACCTID IN OUT NUMBER,
    P_CHIL_NUM IN OUT NUMBER,
    P_BANKACCOUNT IN OUT VARCHAR2
   )
   IS

   BEGIN
     SELECT AFACCTID, A.AFLEVEL, A.REFAFACCTID, A.CASHACCOUNT   INTO P_AFACCTID, P_AFLEVEL, P_PAR_AFACCTID, P_BANKACCOUNT
      FROM AFMAST A WHERE A.AFACCTNO = P_AFACCTNO AND A.DELETED = 0 AND A.STATUS = 2;

      IF P_AFLEVEL > 1 THEN
        SELECT  AFACCTNO INTO P_PAR_AFACCTNO
           FROM AFMAST A WHERE A.AFACCTID = P_PAR_AFACCTID;
      END IF;

      SELECT COUNT(0) INTO P_CHIL_NUM FROM AFMAST A WHERE A.REFAFACCTID = P_AFACCTID;



    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
   END ;

  FUNCTION convert_guid_to_raw(P_GUID IN VARCHAR2)
    RETURN RAW
    IS

    BEGIN
        RETURN hextoraw(substr(P_GUID,7,2)||
             substr(P_GUID,5,2)||
             substr(P_GUID,3,2)||
             substr(P_GUID,1,2)||
             substr(P_GUID,12,2)||
             substr(P_GUID,10,2)||
             substr(P_GUID,17,2)||
             substr(P_GUID,15,2)||
             substr(P_GUID,20,4)||
             substr(P_GUID,25,12)
        );
    END;




END;
/
