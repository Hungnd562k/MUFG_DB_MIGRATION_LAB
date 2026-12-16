CREATE OR REPLACE PROCEDURE                             interest_catran_emailwarning

IS

 V_EMAIL VARCHAR(200):='';
 V_MSGCONTENT VARCHAR2(32000) := '';
 V_TITLE VARCHAR2(200):='';
 V_BUSDATE VARCHAR(10);
 V_COUNT NUMBER:=0;
 V_INFO VARCHAR2(32000) := '';
 V_MSG_ROW VARCHAR2(32000) := '';
BEGIN

--- L?Y DS T?T C? CAC EMAIL S? NH?N C?NH BAO
V_BUSDATE:= TO_CHAR(func_get_busdate(),'DD/MM/YYYY');
V_TITLE:= UNISTR('H\1EC7 th\1ED1ng DSB th\00F4ng b\00E1o: C\00E1c \0111\1EE3t thanh to\00E1n l\00E3i/g\1ED1c tr\00E1i phi\1EBFu v\00E0 th\1EF1c hi\1EC7n quy\1EC1n d\01B0\1EDBi \0111\00E2y ch\01B0a \0111\01B0\1EE3c ph\00E2n b\1ED5 thanh to\00E1n') || V_BUSDATE;

FOR ITEM IN (
    SELECT DISTINCT EMAIL_CREATEBY FROM (
        SELECT C.CANAME, C.SYMBOL, C.REPORTDATE, C.REALSETTLEDATE, T.ACTIVE_DIRECTORY_NAME EMAIL_CREATEBY, T1.ACTIVE_DIRECTORY_NAME EMAIL_MODIFIEDBY
        FROM TS_INTEREST_CATRAN A
        JOIN TS_INTEREST_CAMAST C ON C.CAID = A.CAID
        LEFT JOIN TLPROFILES T ON TO_CHAR(T.TLID) = TO_CHAR(A.CREATED_BY)
        LEFT JOIN TLPROFILES T1 ON TO_CHAR(T1.TLID) = TO_CHAR(A.MODIFIED_BY)
        LEFT JOIN TS_INTEREST_CATRAN B ON B.CAID = A.CAID AND B.DELETED <> 1 AND B.TLTXCD = '3362' AND B.STATUS <> 4
        WHERE A.TLTXCD IN ('3311') AND A.STATUS = 2 AND A.DELETED = 0
        AND B.TRANID IS NULL AND A.REFTRANID IS NULL AND C.REALSETTLEDATE <= F_BUSDATE
        UNION
        SELECT C.NAME CANAME, C.SYMBOL, C.REPORTDATE, C.ACTIONDATE REALSETTLEDATE, T.ACTIVE_DIRECTORY_NAME EMAIL_CREATEBY, T1.ACTIVE_DIRECTORY_NAME EMAIL_MODIFIEDBY
        FROM TS_CAMAST_TRANS A
        JOIN TS_CAMAST C ON C.TSCAID = A.TSCAID
        LEFT JOIN TLPROFILES T ON T.TLNAME = A.CREATEBY
        LEFT JOIN TLPROFILES T1 ON T1.TLNAME = A.MODIFIEDBY
        LEFT JOIN TS_CAMAST_TRANS B ON B.TSCAID = A.TSCAID AND B.DELETED = 0 AND B.TLTXCD = '3302'
        WHERE A.TLTXCD IN ('3311') AND A.TXSTATUS = 2 AND A.DELETED = 0 AND B.TRANID IS NULL
        AND A.REFTRANID IS NULL AND C.ACTIONDATE <= F_BUSDATE
    )
) LOOP
    V_MSG_ROW := '';
    FOR INFO IN (
        SELECT ROWNUM STT, A.* FROM (
            SELECT C.CANAME, C.SYMBOL, C.REPORTDATE, C.REALSETTLEDATE, T.ACTIVE_DIRECTORY_NAME EMAIL_CREATEBY, T1.ACTIVE_DIRECTORY_NAME EMAIL_MODIFIEDBY
            FROM TS_INTEREST_CATRAN A
            JOIN TS_INTEREST_CAMAST C ON C.CAID = A.CAID
            LEFT JOIN TLPROFILES T ON TO_CHAR(T.TLID) = TO_CHAR(A.CREATED_BY)
            LEFT JOIN TLPROFILES T1 ON TO_CHAR(T1.TLID) = TO_CHAR(A.MODIFIED_BY)
            LEFT JOIN TS_INTEREST_CATRAN B ON B.CAID = A.CAID AND B.DELETED <> 1 AND B.TLTXCD = '3362' AND B.STATUS <> 4
            WHERE A.TLTXCD IN ('3311') AND A.STATUS = 2 AND A.DELETED = 0
            AND B.TRANID IS NULL AND A.REFTRANID IS NULL AND C.REALSETTLEDATE <= F_BUSDATE
            UNION
            SELECT C.NAME CANAME, C.SYMBOL, C.REPORTDATE, C.ACTIONDATE REALSETTLEDATE, T.ACTIVE_DIRECTORY_NAME EMAIL_CREATEBY, T1.ACTIVE_DIRECTORY_NAME EMAIL_MODIFIEDBY
            FROM TS_CAMAST_TRANS A
            JOIN TS_CAMAST C ON C.TSCAID = A.TSCAID
            LEFT JOIN TLPROFILES T ON T.TLNAME = A.CREATEBY
            LEFT JOIN TLPROFILES T1 ON T1.TLNAME = A.MODIFIEDBY
            LEFT JOIN TS_CAMAST_TRANS B ON B.TSCAID = A.TSCAID AND B.DELETED = 0 AND B.TLTXCD = '3302'
            WHERE A.TLTXCD IN ('3311') AND A.TXSTATUS = 2 AND A.DELETED = 0 AND B.TRANID IS NULL
            AND A.REFTRANID IS NULL AND C.ACTIONDATE <= F_BUSDATE
        ) A
        WHERE A.EMAIL_CREATEBY = ITEM.EMAIL_CREATEBY
    )LOOP
        V_MSG_ROW := V_MSG_ROW || '<tr><td>'|| INFO.STT ||'</td><td>'|| INFO.CANAME ||'</td><td>'|| INFO.SYMBOL || '</td> <td>'|| INFO.REPORTDATE ||
                        '</td><td>'|| INFO.REALSETTLEDATE ||'</td><td>D? ch?t danh sach, ch?a phan b?</td></tr>';
    END LOOP;

    V_MSGCONTENT := '<html><body style="font-family:arial; font-size:16px">'
                            || 'H? th?ng DSB thong bao: Cac d?t thanh toan l?i/g?c trai phi?u va th?c hi?n quy?n d??i day ch?a d??c phan b? thanh toan:<br>'
                            || '<table style="border: 1px solid" border=1 cellspacing=0 cellpadding=2 width=0>'
                                            || '<thead>'
                                                || '<tr style="font-family:arial; font-size:16px">'
                                                    || '<th style="border:1px solid "></th>'
                                                    || '<th style="border:1px solid ">Lo?i s? ki?n</th>'
                                                    || '<th style="border:1px solid">M? ch?ng khoan</th>'
                                                    || '<th style="border:1px solid">Ngay thanh toan</th>'
                                                    || '<th style="border:1px solid">Ngay ch?t</th>'
                                                    || '<th style="border:1px solid">Tr?ng thai</th>'
                                                || '</tr>'
                                            || '</thead>'
                                            || '<tbody>';
    V_MSGCONTENT := V_MSGCONTENT || V_MSG_ROW;
    V_MSGCONTENT := V_MSGCONTENT||'</tbody>';
    V_MSGCONTENT := V_MSGCONTENT||'</table>';
    V_MSGCONTENT := V_MSGCONTENT || '______________________________________________________________________________';
    V_MSGCONTENT := V_MSGCONTENT || ' <div style="font-size:13px">
                                        <p>D? ngh? b? ph?n l?u ky ti?n hanh th?c hi?n phan b? thanh toan cho cac s? ki?n tren.</p>
                                     </div>';
    V_MSGCONTENT := V_MSGCONTENT||'</body>';
    V_MSGCONTENT := V_MSGCONTENT||'</html>';

    INSERT INTO TS_EMAIL_CUSTOMER (ID,EMAIL, DATECREATE, MSGCONTENT, STATUS, TRADE_TYPE, title)
    VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,ITEM.EMAIL_CREATEBY,F_BUSDATE,V_MSGCONTENT, 'N','EVENT',V_TITLE);
END LOOP;
COMMIT;
EXCEPTION
    WHEN OTHERS THEN
           PKG_LOG.LOGMSG('SEND_NOTIFY TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    rollback;
    RAISE;
END;
/
