CREATE OR REPLACE PROCEDURE cf0032_1
 ( PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    P_AFACCTNO IN VARCHAR2,
    P_SYMBOL IN VARCHAR2,
    P_DATE IN VARCHAR2
    )
   IS
    V_AFACCTID NUMBER;
    V_CF pkg_report.REF_CURSOR;
    V_SQL VARCHAR2(32000);
    V_DATE DATE;
    V_AMCID NUMBER;
    V_COUNT NUMBER;
BEGIN
    PKG_LOG.LOGMSG('CF0032_1 PHỤ LỤC VII PARAM:' || P_AFACCTNO || ' ' || P_DATE || ' ' || P_SYMBOL);
    V_SQL := 'SELECT A.AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM('||P_AFACCTNO||'))';
    V_DATE := TO_DATE(P_DATE, 'DD/MM/YYYY');
    PKG_LOG.LOGMSG('V_DATE: ' || V_DATE);
    /*OPEN V_CF FOR V_SQL;
    LOOP
        FETCH V_CF INTO V_AFACCTID;
        EXIT WHEN V_CF %NOTFOUND;

    END LOOP;*/

    SELECT COUNT(*) INTO V_COUNT FROM (

    SELECT a.cur_date, a.prev_date, a.amcid, a.amc_name, a.amc_engname,
                                  a.afacctid, a.afacctno, a.afname, a.stc, a.isin, a.symbol,
                                  a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
                                  a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
                                  a.deltachange, a.percent_deltachange, a.fullname, a.country_name,
                                  a.idcardno, a.phone, a.fax, a.email
                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID IN (SELECT A.AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO)))
                             AND A.CUR_DATE = V_DATE AND A.SYMBOL = P_SYMBOL AND (A.percentvalue >= 5 OR A.percentvalue_1 >= 5)
                             );


    IF V_COUNT > 0 THEN
        pkg_log.logmsg('CF0032_1 V_COUNT > 0');
        SELECT A.AFACCTID INTO V_AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO));
        pkg_log.logmsg('CF0032_1 SELECT A.AFACCTID INTO V_AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(''' || P_AFACCTNO || '''))');
        pkg_log.logmsg('SELECT A.amcid INTO V_AMCID FROM V_DATA_FOR_APPENDIX A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM('''||P_AFACCTNO||''')) AND A.CUR_DATE = V_DATE AND A.SYMBOL = '''||P_SYMBOL||'''
            AND (A.percentvalue >= 5 AND A.percentvalue_1 >= 5);');
        SELECT DISTINCT A.amcid INTO V_AMCID FROM V_DATA_FOR_APPENDIX A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO)) AND A.CUR_DATE = V_DATE AND A.SYMBOL = P_SYMBOL
            AND (A.percentvalue >= 5 OR A.percentvalue_1 >= 5);

            SELECT COUNT(0) INTO V_COUNT FROM (

            SELECT a.cur_date, a.prev_date, a.amcid, a.amc_name, a.amc_engname,
                                  a.afacctid, a.afacctno, a.afname, a.stc, a.isin, a.symbol,
                                  a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
                                  a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
                                  a.deltachange, a.percent_deltachange, a.fullname, a.country_name,
                                  a.idcardno, a.phone, a.fax, a.email
                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID <> V_AFACCTID AND A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL

            );

            IF V_COUNT > 0 then

            OPEN PV_REFCURSOR FOR SELECT ROWNUM+1 AS row_num,  a.cur_date, a.prev_date, a.amcid, a.amc_name, a.amc_engname,
                                  a.afacctid, a.afacctno, a.afname, a.stc, a.isin, a.symbol,
                                  a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
                                  a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
                                  a.deltachange, a.percent_deltachange, a.fullname, a.country_name,
                                  a.idcardno, a.phone, a.address, a.fax, a.email
                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID <> V_AFACCTID AND A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL;

            ELSE

            OPEN PV_REFCURSOR FOR SELECT 2 AS row_num, '' amcid, '' amc_name, '' amc_engname,
                                  '' afacctid, '' afacctno, '' afname, '' stc, '' isin, '' symbol,
                                  '' secname, '' quantity, '' ots, '' value_date, '' percentvalue,
                                  '' quantity_1, '' ots_1, '' value_date_1, '' percentvalue_1,
                                  '' deltachange, '' percent_deltachange, '' fullname, '' country_name,
                                  '' idcardno, '' phone, '' fax, '' email FROM dual;

            END IF;


    ELSE
        PKG_LOG.LOGMSG('CF0032_1: V_COUNT < 0');
    END IF;


EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END; -- Procedure
/
