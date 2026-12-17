CREATE OR REPLACE PACKAGE pkg_ca_search
  IS
    V_TLTXCD_CA_CASH_DEPOSIT_RIGHTOFF VARCHAR2(10) := '3331';

    PROCEDURE Proc_Get_Account_In4_By_Afacctno(
        p_afacctno IN VARCHAR2,
        p_tltxcd IN VARCHAR2,
        p_checkAfacctno IN VARCHAR2,
        p_caid IN VARCHAR2,
        p_ref_cursor OUT PKG_REPORT.REF_CURSOR
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_ca_search
IS
    PROCEDURE Proc_Get_Account_In4_By_Afacctno(
        p_afacctno IN VARCHAR2,
        p_tltxcd IN VARCHAR2,
        p_checkAfacctno IN VARCHAR2,
        p_caid IN VARCHAR2,
        p_ref_cursor OUT PKG_REPORT.REF_CURSOR
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_sql VARCHAR2(2000);
    BEGIN
        IF p_tltxcd = V_TLTXCD_CA_CASH_DEPOSIT_RIGHTOFF THEN
            v_sql := 'SELECT NVL(CA.RIGHTQTTY,0) REPRIGHTQTTY, NVL(CI.CIACCTID,0) CIACCTID, AF.AFACCTID,'
                || ' (AF.AFNAME || '' - ['' || CI.BANKACCOUNT || '']'') AFNAME, AF.AFACCTNO, 0 EXERIGHTQTTY,'
                || ' NVL(CA.EXEQTTY,0) EXEQTTY, NVL(CA.EXERIGHTAMT,0), NVL(CI.BUYSEC_BLOCKAMT,0) TRADEAMT '
                || ' FROM AFMAST AF, CIMAST CI, CARIGHT CA'
                || ' WHERE AF.DELETED = 0 AND AF.AFACCTID = CI.AFACCTID(+)'
                || ' AND CI.CCYCD IN (SELECT CCYCD FROM CURRENCIES WHERE TYPE = ''B'' AND DELETED = 0)'
                || ' AND CA.AFACCTNO = AF.AFACCTNO AND CA.AFACCTNO = :afacctno AND CI.DELETED = 0 AND CA.DELETED = 0';
        ELSE
             v_sql := 'SELECT NVL(CA.RIGHTQTTY,0) REPRIGHTQTTY, NVL(CI.CIACCTID,0) CIACCTID, AF.AFACCTID,'
                || ' (AF.AFNAME || '' - ['' || CI.BANKACCOUNT || '']'') AFNAME, AF.AFACCTNO, 0 EXERIGHTQTTY,'
                || ' NVL(CA.EXEQTTY,0) EXEQTTY, NVL(CA.EXERIGHTAMT,0), NVL(CI.TRADEAMT,0) TRADEAMT'
                || ' FROM AFMAST AF, CIMAST CI, CARIGHT CA'
                || ' WHERE AF.DELETED = 0 AND AF.AFACCTID = CI.AFACCTID(+) AND'
                || ' CI.CCYCD IN (SELECT CCYCD FROM CURRENCIES WHERE TYPE = ''B'' AND DELETED = 0)'
                || ' AND CA.AFACCTNO = AF.AFACCTNO AND CA.AFACCTNO = :param1'
                || ' AND CI.DELETED = 0 AND CA.DELETED = 0';
        END IF;

        IF p_checkAfacctno = 'Y' THEN
            v_sql := v_sql || ' and ca.caid = ' || p_caid || '';
            OPEN p_ref_cursor FOR v_sql USING p_afacctno, p_caid;
        ELSE
            OPEN p_ref_cursor FOR v_sql USING p_afacctno;
        END IF;

    END Proc_Get_Account_In4_By_Afacctno;

    -- Enter further code below as specified in the Package spec.
END;
/
