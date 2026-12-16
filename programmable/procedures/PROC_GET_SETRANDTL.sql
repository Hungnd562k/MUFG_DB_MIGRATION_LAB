CREATE OR REPLACE PROCEDURE proc_get_setrandtl(
    p_searchCode IN varchar2,
    p_keyFieldValue IN NUMBER,
    p_vnCdContent IN VARCHAR2,
    p_brid IN VARCHAR2,
    p_cursor OUT pkg_common.TCURSOR
)
IS
    v_count NUMBER DEFAULT 0;
    v_sqlCon VARCHAR2(4000);
    v_sqlCha VARCHAR2(4000);
    v_cdContent VARCHAR2(30);
BEGIN
    SELECT COUNT(1) INTO v_count FROM search s WHERE s.searchcode = p_searchCode;
    IF v_count = 0 THEN
        RETURN;
    END IF;

    IF p_vnCdContent = 'VN' OR p_vnCdContent = 'EN' THEN
        v_cdContent := p_vnCdContent || '_CDCONTENT';
    END IF;

    SELECT s.searchcmdsql INTO v_sqlCon FROM search s WHERE s.searchcode = p_searchCode;
    v_sqlCha := 'SELECT * FROM (' || v_sqlCon || ') T WHERE T.TRANID = :tranid';
    pkg_log.logmsg('v_sqlCha: ' || v_sqlCha);
    OPEN p_cursor FOR v_sqlCha USING p_keyFieldValue;
END PROC_GET_SETRANDTL;
/
