CREATE OR REPLACE PACKAGE pkg_transfer_secs
IS
    -- Duyệt GD CK kèm quyền trong/ngoài
    PROCEDURE PROC_TRANS_TO_TRANSFER_WITH_RIGHT
    (
        P_TRANID IN NUMBER,
        P_DATE IN VARCHAR2,
        TELLERID IN NUMBER
    );

    -- Duyệt hoàn tất CK kèm quyền trong
    PROCEDURE PROC_COMPLETE_ACCOUNT_SETTLEMENT_TRANSFER
    (
        P_TRANID IN NUMBER,
        TELLERID IN NUMBER
    );

    -- Duyệt hoàn tất CK kèm quyền ra ngoài
    PROCEDURE PROC_COMPLETE_TRANSFER_OUTWARD
    (
        P_TRANID IN NUMBER,
        TELLERID IN NUMBER
    );

    PROCEDURE PROC_REVERT_2224
    (
        P_TRANID IN NUMBER,
        P_DATE IN VARCHAR2
    );

END; -- Package spec
/

CREATE OR REPLACE PACKAGE BODY pkg_transfer_secs
IS

    PROCEDURE PROC_TRANS_TO_TRANSFER_WITH_RIGHT
    (
        P_TRANID IN NUMBER,
        P_DATE IN VARCHAR2,
        TELLERID IN NUMBER
    )
    IS
        V_AFACCTNO  VARCHAR2(20);
        V_COAFACCTNO  VARCHAR2(20);
        V_COAFACCTNAME  VARCHAR2(150);
        V_DETAIL  VARCHAR2(1);
        V_CLOSEACCT  VARCHAR2(1);
        V_COSPRICE  NUMBER;
        V_FIRMID  NUMBER;
        V_SETRANID NUMBER;
        V_CATRANID NUMBER;
        V_CATRANDTLID NUMBER;
        V_AFACCTID  NUMBER;
        V_TXDESC VARCHAR2(400);
        V_BRID VARCHAR2(20);
        V_SYMBOL VARCHAR2(20);

        CURSOR CUR_RIGHT_LV1(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
        (
            SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
            FROM CARIGHT S, SECURITIES SE,AFMAST AF
            WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0   AND SE.DELETED = 0
                AND S.RIGHTQTTY <>0 AND S.AFACCTNO = D_AFACCTNO AND se.symbol = D_SYMBOL AND s.status = 'N'
        );
        ROW_RIGHT_LV1 CUR_RIGHT_LV1%ROWTYPE;

        CURSOR CUR_RIGHT_LV2(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
        (
            SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
            FROM CARIGHT S, SECURITIES SE,AFMAST AF
            WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0  AND SE.DELETED = 0
                AND S.RIGHTQTTY <>0 AND S.AFACCTNO LIKE '%'||D_AFACCTNO||'%' AND se.symbol = D_SYMBOL AND s.status = 'N'
                AND AF.AFLEVEL = 2
        );
        ROW_RIGHT_LV2 CUR_RIGHT_LV2%ROWTYPE;

    BEGIN
        PKG_LOG.LOGMSG('P_TRANID: '||P_TRANID||'P_DATE:'||P_DATE||'TELLERID:'||TELLERID) ;

        SELECT se.AFACCTID, se.AFACCTNO,se.CO_AFACCTNO,se.CO_AFACCTNAME,se.DETAIL,se.OVRRQS,se.FIRMID,s.symbol
            INTO V_AFACCTID, V_AFACCTNO, V_COAFACCTNO, V_COAFACCTNAME, V_DETAIL,V_CLOSEACCT,V_FIRMID, V_SYMBOL
        FROM SETRAN SE
        LEFT JOIN securities s ON se.secid = s.secid
        WHERE SE.TRANID = P_TRANID AND BUSDATE = TO_DATE(P_DATE,'DD/MM/RRRR');

        -- Sinh GD 3382 Cho TK cấp 1
        FOR ROW_RIGHT_LV1 IN CUR_RIGHT_LV1(V_AFACCTNO, V_SYMBOL) LOOP
            SELECT C.BRID INTO V_BRID FROM CFMAST C,AFMAST A WHERE  A.CIFNO = C.CIFNO AND A.AFACCTNO = V_AFACCTNO AND c.deleted = 0 AND a.deleted = 0;
            SELECT catran_seq.nextval into V_CATRANID from dual;

            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3382';
            PROC_INSERT_CATRAN(V_CATRANID,P_DATE,ROW_RIGHT_LV1.AFACCTNO,ROW_RIGHT_LV1.SYMBOL,ROW_RIGHT_LV1.AFACCTID,
                                V_COAFACCTNO,V_COAFACCTNAME,0,V_DETAIL, ROW_RIGHT_LV1.RIGHTQTTY,ROW_RIGHT_LV1.CAID,V_FIRMID,TELLERID,'3382',
                                V_TXDESC,2,V_BRID,P_TRANID,0,0,NULL);
            --UPDATE SO DU QUYEN
            UPDATE CARIGHT SET RIGHTQTTY = RIGHTQTTY - RIGHTQTTY, OUTTRFQTTY = OUTTRFQTTY + RIGHTQTTY WHERE AFACCTNO = ROW_RIGHT_LV1.AFACCTNO AND CAID = ROW_RIGHT_LV1.CAID;
        END LOOP;

        -- Nếu là TK cấp 2 có phân bổ
        IF (V_DETAIL ='Y') THEN
            FOR ROW_RIGHT_LV2 IN CUR_RIGHT_LV2(V_AFACCTNO, V_SYMBOL) LOOP
                SELECT catran_seq.nextval into V_CATRANDTLID from dual;
                PROC_INSERT_CATRAN(V_CATRANDTLID,P_DATE,ROW_RIGHT_LV2.AFACCTNO,ROW_RIGHT_LV2.SYMBOL,ROW_RIGHT_LV2.AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,
                NULL,V_DETAIL,ROW_RIGHT_LV2.RIGHTQTTY,ROW_RIGHT_LV2.CAID,V_FIRMID,TELLERID,'3382',V_TXDESC,2,V_BRID,P_TRANID,0,0,NULL);
                --UPDATE SO DU QUYEN
                UPDATE CARIGHT SET RIGHTQTTY = RIGHTQTTY - RIGHTQTTY, OUTTRFQTTY = OUTTRFQTTY + RIGHTQTTY WHERE AFACCTNO = ROW_RIGHT_LV2.AFACCTNO AND CAID = ROW_RIGHT_LV2.CAID;
            END LOOP;
        END IF;

        COMMIT;

        EXCEPTION WHEN OTHERS THEN
            BEGIN
                PKG_LOG.LOGMSG('PROC_TRANS_TO_TRANSFER_WITH_RIGHT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                RAISE;
                ROLLBACK;
                RETURN;
            END;
    END;

    PROCEDURE PROC_COMPLETE_ACCOUNT_SETTLEMENT_TRANSFER
    (
        P_TRANID IN NUMBER,
        TELLERID IN NUMBER
    )
    IS
        V_AFACCTNO  VARCHAR2(20);
        V_COAFACCTNO  VARCHAR2(20);
        V_COAFACCTNAME  VARCHAR2(150);
        V_DETAIL  VARCHAR2(1);
        V_CLOSEACCT  VARCHAR2(1);
        V_COSPRICE  NUMBER;
        V_FIRMID  NUMBER;
        V_SETRANID NUMBER;
        V_CATRANID NUMBER;
        V_CATRANDTLID NUMBER;
        V_AFACCTID  NUMBER;
        V_TXDESC VARCHAR2(400);
        V_BRID VARCHAR2(20);
        V_SYMBOL VARCHAR2(20);

        CURSOR CUR_CASCHD_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2, D_CAID VARCHAR) IS
        (
            SELECT * FROM caschd ca WHERE ca.afacctno = D_AFACCTNO AND ca.symbol = D_SYMBOL AND ca.deleted = 0 AND ca.caid = D_CAID
        );
        ROW_CASCHD_DIRECT CUR_CASCHD_DIRECT%ROWTYPE;

        CURSOR CUR_CASCHD_NOT_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2, D_CAID VARCHAR) IS
        (
            SELECT * FROM caschd ca WHERE ca.afacctno LIKE '%'||D_AFACCTNO||'%' AND ca.symbol = D_SYMBOL AND ca.deleted = 0 AND ca.caid = D_CAID
        );
        ROW_CASCHD_NOT_DIRECT CUR_CASCHD_NOT_DIRECT%ROWTYPE;

        -- Lấy các giao dịch 3382 catran để sinh 3384 tương ứng
        CURSOR CUR_CATRAN_SEND_ACCOUNT(D_AFACCTNO varchar2, D_REFTRANID NUMBER) IS
        (
            SELECT af.afacctno, af.afacctid, af.afname, af1.afacctno co_afacctno, af1.afacctid AS co_afacctid, af1.afname AS co_afname, ca.symbol, ca.quantity, ca.caid FROM catran ca
            LEFT JOIN afmast af ON ca.afacctno = af.afacctno
            LEFT JOIN afmast af1 ON ca.co_afacctno = af1.afacctno
            WHERE af.aflevel = 1 AND ca.afacctno = D_AFACCTNO AND ca.status = 2 AND ca.deleted = 0 AND ca.tltxcd = 3382 AND ca.reftranid = D_REFTRANID
        );
        ROW_CATRAN_SEND_ACCOUNT CUR_CATRAN_SEND_ACCOUNT%ROWTYPE;

        -- Lấy các giao dịch 3382 catran để sinh 3384 tương ứng
        /*CURSOR CUR_CATRAN_SEND_ACCOUNT_LV2(D_AFACCTNO varchar2, D_REFTRANID NUMBER) IS
        (
            SELECT af.afacctno, af.afacctid, af.afname, af1.afacctno AS co_afacctno, af1.afacctid AS co_afacctid, af1.afname AS co_afname, ca.symbol, ca.quantity, ca.caid FROM catran ca
            LEFT JOIN afmast af ON ca.afacctno = af.afacctno
            LEFT JOIN afmast af1 ON ca.co_afacctno = af1.afacctno
            WHERE af.aflevel = 2 AND ca.afacctno LIKE '%'||D_AFACCTNO||'%' AND ca.status = 2 AND ca.deleted = 0 AND ca.tltxcd = 3382 AND ca.reftranid = D_REFTRANID
        );
        ROW_CATRAN_SEND_ACCOUNT_LV2 CUR_CATRAN_SEND_ACCOUNT_LV2%ROWTYPE;*/

    BEGIN
        PKG_LOG.LOGMSG('P_TRANID: '||P_TRANID||'TELLERID:'||TELLERID) ;

        SELECT se.AFACCTID, se.AFACCTNO, se.CO_AFACCTNO, se.CO_AFACCTNAME, se.DETAIL, se.OVRRQS, se.FIRMID, se.symbol
            INTO V_AFACCTID, V_AFACCTNO, V_COAFACCTNO, V_COAFACCTNAME, V_DETAIL,V_CLOSEACCT,V_FIRMID, V_SYMBOL
        FROM SETRAN se
        LEFT JOIN securities s ON se.secid = s.secid
        WHERE TRANID = P_TRANID;

        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3384';
        --lay tranid bang CATRAN
        SELECT C.BRID INTO V_BRID FROM CFMAST C,AFMAST A WHERE  A.CIFNO = C.CIFNO AND A.AFACCTNO = V_AFACCTNO AND c.deleted = 0 AND a.deleted = 0;

        -- Sinh GD 3384 cho TK cấp1
        FOR ROW_CATRAN_SEND_ACCOUNT IN CUR_CATRAN_SEND_ACCOUNT(V_AFACCTNO, P_TRANID) LOOP
            SELECT catran_seq.nextval into V_CATRANID from dual;

            PROC_INSERT_CATRAN(V_CATRANID,F_BUSDATE,ROW_CATRAN_SEND_ACCOUNT.co_afacctno,ROW_CATRAN_SEND_ACCOUNT.SYMBOL,ROW_CATRAN_SEND_ACCOUNT.co_afacctid,
                                ROW_CATRAN_SEND_ACCOUNT.afacctno,ROW_CATRAN_SEND_ACCOUNT.afname,0,V_DETAIL, ROW_CATRAN_SEND_ACCOUNT.quantity,ROW_CATRAN_SEND_ACCOUNT.CAID,V_FIRMID,TELLERID,'3384',
                                V_TXDESC,1,V_BRID,P_TRANID,0,0,NULL);
            --UPDATE SO DU QUYEN
            UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_CATRAN_SEND_ACCOUNT.AFACCTNO AND CAID = ROW_CATRAN_SEND_ACCOUNT.CAID;

            -- Delete caschd
            FOR ROW_CASCHD_DIRECT IN CUR_CASCHD_DIRECT(V_AFACCTNO, V_SYMBOL, ROW_CATRAN_SEND_ACCOUNT.caid) LOOP
                UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_DIRECT.autoid AND a.deleted = 0;
            END LOOP;
        END LOOP;

        -- Nếu là TK cấp 2 có phân bổ
        /*IF (V_DETAIL ='Y') THEN
            FOR ROW_CATRAN_SEND_ACCOUNT_LV2 IN CUR_CATRAN_SEND_ACCOUNT_LV2(V_AFACCTNO, P_TRANID) LOOP
                SELECT catran_seq.nextval into V_CATRANDTLID from dual;

                PROC_INSERT_CATRAN(V_CATRANDTLID,F_BUSDATE,ROW_CATRAN_SEND_ACCOUNT_LV2.co_afacctno,ROW_CATRAN_SEND_ACCOUNT_LV2.SYMBOL,ROW_CATRAN_SEND_ACCOUNT_LV2.co_afacctid,ROW_CATRAN_SEND_ACCOUNT_LV2.afacctno,ROW_CATRAN_SEND_ACCOUNT_LV2.afname,
                NULL,V_DETAIL,ROW_CATRAN_SEND_ACCOUNT_LV2.quantity,ROW_CATRAN_SEND_ACCOUNT_LV2.CAID,V_FIRMID,TELLERID,'3384',V_TXDESC,1,V_BRID,P_TRANID,0,0,NULL);
                --UPDATE SO DU QUYEN
                UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_CATRAN_SEND_ACCOUNT_LV2.AFACCTNO AND CAID = ROW_CATRAN_SEND_ACCOUNT_LV2.CAID;

                -- Delete caschd not direct
                FOR ROW_CASCHD_NOT_DIRECT IN CUR_CASCHD_NOT_DIRECT(V_AFACCTNO, V_SYMBOL, ROW_CATRAN_SEND_ACCOUNT_LV2.caid) LOOP
                    UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_NOT_DIRECT.autoid AND a.deleted = 0;
                END LOOP;
            END LOOP;
        END IF;*/

        COMMIT;

        EXCEPTION WHEN OTHERS THEN
            BEGIN
                PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                RAISE;
                ROLLBACK;
                RETURN;
            END;
    END;

    PROCEDURE PROC_COMPLETE_TRANSFER_OUTWARD
    (
        P_TRANID IN NUMBER,
        TELLERID IN NUMBER
    )
    IS
        V_AFACCTNO  VARCHAR2(20);
        V_COAFACCTNO  VARCHAR2(20);
        V_COAFACCTNAME  VARCHAR2(150);
        V_DETAIL  VARCHAR2(1);
        V_CLOSEACCT  VARCHAR2(1);
        V_COSPRICE  NUMBER;
        V_FIRMID  NUMBER;
        V_SETRANID NUMBER;
        V_CATRANID NUMBER;
        V_CATRANDTLID NUMBER;
        V_AFACCTID  NUMBER;
        V_TXDESC VARCHAR2(400);
        V_BRID VARCHAR2(20);
        V_SYMBOL VARCHAR2(20);

        CURSOR CUR_CASCHD_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2, D_CAID VARCHAR) IS
        (
            SELECT * FROM caschd ca WHERE ca.afacctno = D_AFACCTNO AND ca.symbol = D_SYMBOL AND ca.deleted = 0 AND ca.caid = D_CAID
        );
        ROW_CASCHD_DIRECT CUR_CASCHD_DIRECT%ROWTYPE;

        CURSOR CUR_CASCHD_NOT_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2, D_CAID VARCHAR) IS
        (
            SELECT * FROM caschd ca WHERE ca.afacctno LIKE '%'||D_AFACCTNO||'%' AND ca.symbol = D_SYMBOL AND ca.deleted = 0 AND ca.caid = D_CAID
        );
        ROW_CASCHD_NOT_DIRECT CUR_CASCHD_NOT_DIRECT%ROWTYPE;

        CURSOR CUR_RIGHT_LV1(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
        (
            SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
            FROM CARIGHT S, SECURITIES SE,AFMAST AF
            WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0   AND SE.DELETED = 0
                AND S.AFACCTNO = D_AFACCTNO AND se.symbol = D_SYMBOL AND s.status = 'N'
        );
        ROW_RIGHT_LV1 CUR_RIGHT_LV1%ROWTYPE;

        CURSOR CUR_RIGHT_LV2(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
        (
            SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
            FROM CARIGHT S, SECURITIES SE,AFMAST AF
            WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0  AND SE.DELETED = 0
                AND S.AFACCTNO LIKE '%'||D_AFACCTNO||'%' AND se.symbol = D_SYMBOL AND s.status = 'N'
                AND AF.AFLEVEL = 2
        );
        ROW_RIGHT_LV2 CUR_RIGHT_LV2%ROWTYPE;

    BEGIN
        PKG_LOG.LOGMSG('P_TRANID: '||P_TRANID||'TELLERID:'||TELLERID) ;

        SELECT se.AFACCTID, se.AFACCTNO,se.CO_AFACCTNO,se.CO_AFACCTNAME,se.DETAIL,se.OVRRQS,se.FIRMID, se.symbol
            INTO V_AFACCTID, V_AFACCTNO, V_COAFACCTNO, V_COAFACCTNAME, V_DETAIL,V_CLOSEACCT,V_FIRMID, V_SYMBOL
        FROM SETRAN se
        LEFT JOIN securities s ON se.secid = s.secid
        WHERE TRANID = P_TRANID;

        -- Update caright TK cấp 1
        FOR ROW_RIGHT_LV1 IN CUR_RIGHT_LV1(V_AFACCTNO, V_SYMBOL) LOOP
            UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_RIGHT_LV1.AFACCTNO AND CAID = ROW_RIGHT_LV1.CAID;

            FOR ROW_CASCHD_DIRECT IN CUR_CASCHD_DIRECT(V_AFACCTNO, V_SYMBOL, ROW_RIGHT_LV1.caid) LOOP
                UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_DIRECT.autoid AND a.deleted = 0;
            END LOOP;
        END LOOP;

        -- Nếu có phân bổ TK cấp 2
        IF (V_DETAIL ='Y') THEN
            FOR ROW_RIGHT_LV2 IN CUR_RIGHT_LV2(V_AFACCTNO, V_SYMBOL) LOOP
                UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_RIGHT_LV2.AFACCTNO AND CAID = ROW_RIGHT_LV2.CAID;

                FOR ROW_CASCHD_NOT_DIRECT IN CUR_CASCHD_NOT_DIRECT(V_AFACCTNO, V_SYMBOL, ROW_RIGHT_LV2.caid) LOOP
                    UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_NOT_DIRECT.autoid AND a.deleted = 0;
                END LOOP;
            END LOOP;
        END IF;

        COMMIT;

    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        ROLLBACK;
        RETURN;
    END;

    PROCEDURE PROC_REVERT_2224
    (
        P_TRANID IN NUMBER,
        P_DATE IN VARCHAR2
    )
    IS
    BEGIN
        PKG_LOG.LOGMSG('P_TRANID: '||P_TRANID||'P_DATE:'||P_DATE) ;

        -- Revert giao dichj 3382
        FOR v_r IN (
            SELECT * FROM catran ca WHERE ca.tltxcd = '3382' AND ca.reftranid = P_TRANID AND ca.deleted = 0
        )
        LOOP
            UPDATE catran ca SET ca.deleted = 1 WHERE ca.tranid = v_r.tranid;

            UPDATE caright ca SET ca.rightqtty = ca.rightqtty + ca.outtrfqtty, ca.outtrfqtty = ca.outtrfqtty - ca.outtrfqtty
            WHERE ca.caid = v_r.caid AND ca.afacctno = v_r.afacctno AND ca.symbol = v_r.symbol;
        END LOOP;

        COMMIT;
        EXCEPTION WHEN OTHERS THEN
            BEGIN
                PKG_LOG.LOGMSG('PROC_TRANS_TO_TRANSFER_WITH_RIGHT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                RAISE;
                ROLLBACK;
                RETURN;
            END;
    END;
   -- Enter further code below as specified in the Package spec.
END;
/
