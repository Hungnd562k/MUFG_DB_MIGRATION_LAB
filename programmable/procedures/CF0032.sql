CREATE OR REPLACE PROCEDURE               cf0032
 ( PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    -- NGAY KY NAY
    --CIFNO IN VARCHAR2,
    P_AFACCTNO IN VARCHAR2,
    P_SYMBOL IN VARCHAR2,
    P_DATE IN VARCHAR2
    )
   IS
    V_AFACCTID NUMBER;
    V_CF pkg_report.REF_CURSOR;
    V_SQL VARCHAR2(32000);
    V_DATE DATE;
    V_DAY_OF_WEEK NUMBER;
    V_DAY VARCHAR2(100);
    V_MONTH VARCHAR2(100);
    V_YEAR VARCHAR2(100);
    V_AMCID NUMBER;
    V_COUNT NUMBER;
    V_COUNTRY_NAME_MAIN VARCHAR2(3200);
    V_FULL_NAME_MAIN VARCHAR2(3200);
    V_IDCARDNO_MAIN VARCHAR2(3200);
    V_ADDRESS_MAIN VARCHAR2(3200);
    V_PHONE_MAIN VARCHAR2(3200);
    V_FAX_MAIN VARCHAR2(3200);
    V_EMAIL_MAIN VARCHAR2(3200);
    V_AFACCTNO_MAIN VARCHAR2(3200);
    V_QUANTITY_PREV_MAIN NUMBER;
    V_percentvalue_PREV_MAIN NUMBER;
    V_OTS_MAIN NUMBER;
    V_QUANTITY_NOW_MAIN NUMBER;
    V_CUR_DATE_MAIN DATE;
    V_percentvalue_NOW_MAIN NUMBER;
    V_SYMBOL_MAIN VARCHAR2(3200);
    V_AMC_NAME_MAIN VARCHAR2(3200);

    V_SUM_QUANTITY_OTHER NUMBER;
    V_SUM_PERCENT_OTHER NUMBER;
    V_SUM_QUANTITY_ALL NUMBER;
    V_SUM_PERCENT_ALL NUMBER;


BEGIN

    PKG_LOG.LOGMSG('CF0032 PHỤ LỤC VII PARAM: P_AFACCTNO ' || P_AFACCTNO || ' P_DATE ' || P_DATE || ' P_SYMBOL ' || P_SYMBOL);
    V_DATE := TO_DATE(P_DATE, 'DD/MM/YYYY');
    /*OPEN V_CF FOR V_SQL;
    LOOP
        FETCH V_CF INTO V_AFACCTID;
        EXIT WHEN V_CF %NOTFOUND;

    END LOOP;*/
        --KIỂM TRA XEM VỚI CÁC ĐIỀU KIỆN ĐẦU VÀO CÓ DỮ LIỆU K
        SELECT COUNT(*) INTO V_COUNT FROM (

    SELECT a.cur_date, a.afacctid, a.afacctno, a.afname, a.symbol,
                                  a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
                                  a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
                                  a.deltachange, a.percent_deltachange, a.fullname, a.country_name,
                                  a.idcardno, a.phone, a.address, a.fax, a.email
                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID IN (SELECT A.AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO)))
                             AND A.CUR_DATE = V_DATE AND A.SYMBOL = P_SYMBOL AND (A.percentvalue >= 5 OR A.percentvalue_1 >= 5)
                             );

    IF V_COUNT > 0 THEN --NẾU CÓ DỮ LIỆU
        SELECT TO_NUMBER(TO_CHAR(CURRENT_DATE, 'D')) INTO V_DAY_OF_WEEK FROM dual;
        SELECT TO_CHAR(EXTRACT(DAY FROM CURRENT_DATE)) INTO V_DAY FROM dual;
        SELECT TO_CHAR(EXTRACT(MONTH  FROM CURRENT_DATE)) INTO V_MONTH FROM dual;
        SELECT TO_CHAR(EXTRACT(YEAR FROM CURRENT_DATE)) INTO V_YEAR FROM dual;
        SELECT A.AFACCTID INTO V_AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO));
        pkg_log.logmsg('CF0032_1 SELECT A.AFACCTID INTO V_AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(''' || P_AFACCTNO || '''))');
        pkg_log.logmsg('SELECT A.amcid INTO V_AMCID FROM V_DATA_FOR_APPENDIX A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM('''||P_AFACCTNO||''')) AND A.CUR_DATE = V_DATE AND A.SYMBOL = '''||P_SYMBOL||'''
            AND (A.percentvalue >= 5 AND A.percentvalue_1 >= 5);');
        SELECT DISTINCT A.amcid INTO V_AMCID FROM V_DATA_FOR_APPENDIX A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO)) AND A.CUR_DATE = V_DATE AND A.SYMBOL = P_SYMBOL
            AND (A.percentvalue >= 5 OR A.percentvalue_1 >= 5);
        SELECT DISTINCT A.AMC_NAME INTO V_AMC_NAME_MAIN FROM v_data_for_appendix A WHERE A.amcid = V_AMCID;


        --LẤY DỮ LIỆU CHO MAIN
        SELECT a.country_name, a.fullname, a.idcardno, a.address, a.phone, a.fax, a.email, a.afacctno,
        a.quantity_1, a.percentvalue_1, a.ots, a.quantity,a.cur_date, a.percentvalue, A.symbol
                                      INTO
            V_COUNTRY_NAME_MAIN, V_FULL_NAME_MAIN, V_IDCARDNO_MAIN, V_ADDRESS_MAIN,
                                  V_PHONE_MAIN,
                                  V_FAX_MAIN,
                                  V_EMAIL_MAIN,
                                  V_AFACCTNO_MAIN,
                                  V_QUANTITY_PREV_MAIN,
                                  V_percentvalue_PREV_MAIN,
                                  V_OTS_MAIN,
                                  V_QUANTITY_NOW_MAIN,
                                  V_CUR_DATE_MAIN ,
                                  V_percentvalue_NOW_MAIN, V_SYMBOL_MAIN
                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID IN (SELECT A.AFACCTID FROM AFMAST A WHERE UPPER(A.AFACCTNO) = UPPER(TRIM(P_AFACCTNO)))
                             AND A.CUR_DATE = V_DATE AND A.SYMBOL = P_SYMBOL AND (A.percentvalue >= 5 OR A.percentvalue_1 >= 5)
                             ;

        PKG_LOG.LOGMSG('V_AFACCTID: ' || V_AFACCTID || ' V_AMCID ' || V_AMCID || ' P_SYMBOL: ' || P_SYMBOL);


        --KIỂM TRA XEM CÓ DỮ LIỆU CỦA NHỮNG TRƯỜNG HỢP CÙNG AMCID VÀ CÙNG NẮM MÃ SYMBOL VÀO NGÀY P_DATE K
        SELECT COUNT(0) INTO V_COUNT FROM (

           SELECT 1 FROM v_data_for_appendix a
                             WHERE A.AFACCTID <> V_AFACCTID AND A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL

        );

        IF V_COUNT > 0 THEN

            --TÍNH TỔNG SỐ LƯỢNG CỔ PHIẾU CỦA NHỮNG NGƯỜI <> AFACCTNO TRUYỀN VÀO
            SELECT SUM(A.quantity), SUM(A.percentvalue) INTO V_SUM_QUANTITY_OTHER, V_SUM_PERCENT_OTHER FROM v_data_for_appendix a
                             WHERE A.AFACCTID <> V_AFACCTID AND A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL;

            --TÍNH TỔNG SỐ LƯỢNG CỔ PHIẾU CỦA NGÀY V_DATE
            SELECT SUM(A.quantity), SUM(A.percentvalue) INTO V_SUM_QUANTITY_ALL, V_SUM_PERCENT_ALL FROM v_data_for_appendix a
                             WHERE A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL;

            OPEN PV_REFCURSOR FOR

            SELECT * FROM (     SELECT

                                    CASE V_DAY_OF_WEEK
                            WHEN 2 THEN 'Thứ Hai'
                            WHEN 3 THEN 'Thứ Ba'
                            WHEN 4 THEN 'Thứ Tư'
                            WHEN 5 THEN 'Thứ Năm'
                            WHEN 6 THEN 'Thứ Sáu'
                            WHEN 7 THEN 'Thứ Bảy'
                            ELSE 'Chủ Nhật'
                        END AS day_of_week,
                        CASE V_DAY_OF_WEEK
                            WHEN 2 THEN 'Monday'
                            WHEN 3 THEN 'Tuesday'
                            WHEN 4 THEN 'Wednesday'
                            WHEN 5 THEN 'Thursday'
                            WHEN 6 THEN 'Friday'
                            WHEN 7 THEN 'Saturday'
                            ELSE 'Sunday'
                        END AS day_of_week_english

                        , V_DAY, V_MONTH, V_YEAR, V_COUNTRY_NAME_MAIN, V_FULL_NAME_MAIN,
                        V_IDCARDNO_MAIN, V_ADDRESS_MAIN, V_PHONE_MAIN,
                        V_FAX_MAIN, V_EMAIL_MAIN, V_AFACCTNO_MAIN, V_QUANTITY_PREV_MAIN,
                        V_percentvalue_PREV_MAIN ,V_OTS_MAIN, V_QUANTITY_NOW_MAIN, ABS(V_QUANTITY_NOW_MAIN - V_QUANTITY_PREV_MAIN) AS MUC_6,
                         V_CUR_DATE_MAIN, V_percentvalue_NOW_MAIN,
                         V_SUM_QUANTITY_OTHER, V_SUM_PERCENT_OTHER, V_SUM_QUANTITY_ALL, V_SUM_PERCENT_ALL, V_SYMBOL_MAIN, V_AMC_NAME_MAIN,

                                  a.cur_date, a.prev_date, a.amcid, a.amc_name, a.amc_engname,
                                  a.afacctid, a.afacctno, a.afname, a.stc, a.isin, a.symbol,
                                  a.secname, a.quantity, a.ots, a.value_date, a.percentvalue,
                                  a.quantity_1, a.ots_1, a.value_date_1, a.percentvalue_1,
                                  a.deltachange, a.percent_deltachange, a.fullname, a.country_name,
                                  a.idcardno, a.phone, a.address, a.fax, a.email

                             FROM v_data_for_appendix a
                             WHERE A.AFACCTID <> V_AFACCTID AND A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL);
                         pkg_log.logmsg('v_symbol_main ' || v_symbol_main);
        ELSE

            SELECT SUM(A.quantity), SUM(A.percentvalue) INTO V_SUM_QUANTITY_ALL, V_SUM_PERCENT_ALL FROM v_data_for_appendix a
                             WHERE A.amcid = V_AMCID AND A.CUR_DATE = V_DATE AND A.symbol = P_SYMBOL;
            OPEN PV_REFCURSOR FOR
            SELECT * FROM (     SELECT

                                    CASE V_DAY_OF_WEEK
                            WHEN 2 THEN 'Thứ Hai'
                            WHEN 3 THEN 'Thứ Ba'
                            WHEN 4 THEN 'Thứ Tư'
                            WHEN 5 THEN 'Thứ Năm'
                            WHEN 6 THEN 'Thứ Sáu'
                            WHEN 7 THEN 'Thứ Bảy'
                            ELSE 'Chủ Nhật'
                        END AS day_of_week,
                        CASE V_DAY_OF_WEEK
                            WHEN 2 THEN 'Monday'
                            WHEN 3 THEN 'Tuesday'
                            WHEN 4 THEN 'Wednesday'
                            WHEN 5 THEN 'Thursday'
                            WHEN 6 THEN 'Friday'
                            WHEN 7 THEN 'Saturday'
                            ELSE 'Sunday'
                        END AS day_of_week_english

                        , V_DAY, V_MONTH, V_YEAR, V_COUNTRY_NAME_MAIN, V_FULL_NAME_MAIN,
                        V_IDCARDNO_MAIN, V_ADDRESS_MAIN, V_PHONE_MAIN,
                        V_FAX_MAIN, V_EMAIL_MAIN, V_AFACCTNO_MAIN, V_QUANTITY_PREV_MAIN,
                        V_percentvalue_PREV_MAIN ,V_OTS_MAIN, ABS(V_QUANTITY_NOW_MAIN - V_QUANTITY_PREV_MAIN) AS MUC_6, V_QUANTITY_NOW_MAIN, V_CUR_DATE_MAIN, V_percentvalue_NOW_MAIN,
                        0 AS V_SUM_QUANTITY_OTHER, 0 AS V_SUM_PERCENT_OTHER, V_SUM_QUANTITY_ALL, V_SUM_PERCENT_ALL, V_SYMBOL_MAIN, V_AMC_NAME_MAIN,

                                  '' cur_date, '' prev_date, '' amcid, '' amc_name, '' amc_engname,
                                  '' afacctid, '' afacctno, '' afname, '' stc, '' isin, '' symbol,
                                  '' secname, '' quantity, '' ots, '' value_date, '' percentvalue,
                                  '' quantity_1, '' ots_1, '' value_date_1, '' percentvalue_1,
                                  '' deltachange, '' percent_deltachange, '' fullname, '' country_name,
                                  '' idcardno, '' phone, '' address, '' fax, '' email

                             FROM DUAL);
        END IF;


    ELSE
        pkg_log.LOGMSG('CF0032 V_COUNT = 0 K CÓ DATA!');
    END IF;

EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END; -- Procedure
/
