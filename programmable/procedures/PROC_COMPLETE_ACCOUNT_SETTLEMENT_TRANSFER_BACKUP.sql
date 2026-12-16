CREATE OR REPLACE PROCEDURE proc_complete_account_settlement_transfer_backup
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

    v_decQuantity NUMBER;
    V_RIGHTQTTY NUMBER;
    V_CATYPE VARCHAR2(50);
    V_RTOSRATE VARCHAR2(50);
    V_RTOCRATE VARCHAR2(50);
    v_decTaxRate NUMBER;
    v_strTaxCollectPlace VARCHAR2(50);
    v_decRightQtty NUMBER;
    v_decExerightQtty NUMBER;
    v_decAmount NUMBER;
    v_decAmt NUMBER;
    v_decTaxAmt NUMBER;
    v_decParValue NUMBER;
    v_decBuyBackPrice NUMBER;
    v_decPaymentPrice NUMBER;
    v_decExercisePrice NUMBER;
    v_decRtoCrate NUMBER;
    v_decIntRate NUMBER;
    v_decRightRate_1 NUMBER;
    v_decRightRate_2 NUMBER;
    v_decRightRate NUMBER;
    v_strFct VARCHAR2(50);
    v_strIorp VARCHAR2(50);
    v_strRightRate VARCHAR2(50);
    v_strCifType VARCHAR2(50);
    v_strDorf VARCHAR2(50);
    v_dtActionDate DATE;
    v_strSymbol VARCHAR2(50);
    v_strBuyRight VARCHAR2(50);
    v_strCaType VARCHAR2(50);
    v_strRtoSrate VARCHAR2(50);
    v_decRtoSrate_1 NUMBER;
    v_decRtoSrate_2 NUMBER;
    v_decRoParValue NUMBER;

    CURSOR CUR_RIGHT_LV1_DIRECT(D_AFACCTNO VARCHAR2) IS
    (
        SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
        FROM CARIGHT S, SECURITIES SE,AFMAST AF
        WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0   AND SE.DELETED = 0
            AND S.AFACCTNO = D_AFACCTNO

    );

    CURSOR CUR_RIGHT_LV1_NOTDIRECT(D_AFACCTNO VARCHAR2) IS
    (
        SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
        FROM CARIGHT S, SECURITIES SE,AFMAST AF
        WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND SE.DELETED = 0
            AND AF.DELETED = 0
            AND S.AFACCTNO = D_AFACCTNO
    );
    ROW_RIGHT_LV1_NOTDIRECT CUR_RIGHT_LV1_NOTDIRECT%ROWTYPE;

    CURSOR CUR_RIGHT_LV2(D_AFACCTNO VARCHAR2) IS
    (
        SELECT S.CAID,S.AFACCTNO, SE.SYMBOL, S.RIGHTQTTY,AF.AFACCTID
        FROM CARIGHT S, SECURITIES SE,AFMAST AF
        WHERE SE.SECID = S.SECID AND S.AFACCTNO = AF.AFACCTNO AND S.DELETED = 0  AND AF.DELETED = 0  AND SE.DELETED = 0
            AND S.AFACCTNO LIKE '%'||D_AFACCTNO||'%'
            AND AF.AFLEVEL = 2

    );
    ROW_RIGHT_LV2 CUR_RIGHT_LV2%ROWTYPE;

    CURSOR CUR_CASCHD_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
    (
        SELECT * FROM caschd ca WHERE ca.afacctno = D_AFACCTNO AND ca.symbol = D_SYMBOL AND ca.deleted = 0
    );
    ROW_CASCHD_DIRECT CUR_CASCHD_DIRECT%ROWTYPE;

    CURSOR CUR_CASCHD_NOT_DIRECT(D_AFACCTNO VARCHAR2, D_SYMBOL VARCHAR2) IS
    (
        SELECT * FROM caschd ca WHERE ca.afacctno LIKE '%'||D_AFACCTNO||'%' AND ca.symbol = D_SYMBOL AND ca.deleted = 0
    );
    ROW_CASCHD_NOT_DIRECT CUR_CASCHD_NOT_DIRECT%ROWTYPE;

    -- Lấy các giao dịch 3382 catran để sinh 3384 tương ứng
    CURSOR CUR_CATRAN_SEND_ACCOUNT(D_AFACCTNO varchar2, D_SYMBOL varchar2) IS
    (
        SELECT * FROM catran ca WHERE ca.afacctno = D_AFACCTNO AND ca.symbol = D_SYMBOL AND ca.status = 2 AND ca.deleted = 0 AND ca.tltxcd = 3382
    );
    ROW_CATRAN_SEND_ACCOUNT CUR_CATRAN_SEND_ACCOUNT%ROWTYPE;

BEGIN
    PKG_LOG.LOGMSG('P_TRANID: '||P_TRANID||'TELLERID:'||TELLERID) ;

    SELECT se.AFACCTID, se.AFACCTNO,se.CO_AFACCTNO,se.CO_AFACCTNAME,se.DETAIL,se.OVRRQS,se.FIRMID, se.symbol
        INTO V_AFACCTID, V_AFACCTNO, V_COAFACCTNO, V_COAFACCTNAME, V_DETAIL,V_CLOSEACCT,V_FIRMID, V_SYMBOL
    FROM SETRAN se
    LEFT JOIN securities s ON se.secid = s.secid
    WHERE TRANID = P_TRANID;

    --NEU LA TAI KHOAN CAP 1 TRUC TIEP
    IF (V_DETAIL ='N') THEN
        --SINH GIAO DICH CHUYEN KHOAN KEM QUYEN
        FOR ROW_RIGHT_LV1_DIRECT IN CUR_RIGHT_LV1_DIRECT(V_AFACCTNO) LOOP
            IF V_SYMBOL <> ROW_RIGHT_LV1_DIRECT.symbol THEN
                CONTINUE;
            END IF;

            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3384';

            --lay tranid bang CATRAN
            SELECT C.BRID INTO V_BRID FROM CFMAST C,AFMAST A WHERE  A.CIFNO = C.CIFNO AND A.AFACCTNO = V_AFACCTNO AND c.deleted = 0 AND a.deleted = 0;
            SELECT catran_seq.nextval into V_CATRANID from dual;

            PROC_INSERT_CATRAN(V_CATRANID,F_BUSDATE,ROW_RIGHT_LV1_DIRECT.AFACCTNO,ROW_RIGHT_LV1_DIRECT.SYMBOL,ROW_RIGHT_LV1_DIRECT.AFACCTID,
                                V_COAFACCTNO,V_COAFACCTNAME,0,V_DETAIL, ROW_RIGHT_LV1_DIRECT.RIGHTQTTY,ROW_RIGHT_LV1_DIRECT.CAID,V_FIRMID,TELLERID,'3384',
                                V_TXDESC,2,V_BRID,P_TRANID,0,0,NULL);
            --UPDATE SO DU QUYEN
            UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_RIGHT_LV1_DIRECT.AFACCTNO AND CAID = ROW_RIGHT_LV1_DIRECT.CAID;
        END LOOP;

        -- Delete caschd
        FOR ROW_CASCHD_DIRECT IN CUR_CASCHD_DIRECT(V_AFACCTNO, V_SYMBOL) LOOP
            UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_DIRECT.autoid AND a.deleted = 0;
        END LOOP;

        FOR ROW_CATRAN_SEND_ACCOUNT IN CUR_CATRAN_SEND_ACCOUNT(V_AFACCTNO, V_SYMBOL) LOOP
            -- Update trừ OUTTRFQTTY của TK gửi
            UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_CATRAN_SEND_ACCOUNT.AFACCTNO AND CAID = ROW_CATRAN_SEND_ACCOUNT.CAID;

            -- insert gd 3384 cho TK nhận
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3384';
            SELECT C.BRID INTO V_BRID FROM CFMAST C,AFMAST A WHERE  A.CIFNO = C.CIFNO AND A.AFACCTNO = V_AFACCTNO AND c.deleted = 0 AND a.deleted = 0;
            SELECT catran_seq.nextval into V_CATRANID from dual;

            PROC_INSERT_CATRAN(V_CATRANID,F_BUSDATE,ROW_CATRAN_SEND_ACCOUNT.AFACCTNO,ROW_CATRAN_SEND_ACCOUNT.SYMBOL,ROW_CATRAN_SEND_ACCOUNT.AFACCTID,
                                V_COAFACCTNO,V_COAFACCTNAME,0,V_DETAIL, ROW_CATRAN_SEND_ACCOUNT.RIGHTQTTY,ROW_CATRAN_SEND_ACCOUNT.CAID,V_FIRMID,TELLERID,'3384',
                                V_TXDESC,2,V_BRID,P_TRANID,0,0,NULL);

            SELECT NVL(T.QUANTITY,0) QUANTITY,
                NVL(T.RIGHTQTTY,0) RIGHTQTTY, CA.CATYPE, NVL(CA.RTOSRATE, 0) RTOSRATE, CA.ROPARVALUE,
                CA.TAXCOLLECTPLACE, NVL(CA.TAXRATE, 0) TAXRATE, CA.IORP, NVL(CA.INTRATE, 0) INTRATE,
                SEC.PARVALUE, CA.BUYBACK_PRICE, NVL(CA.RTOCRATE, 0) RTOCRATE, CA.PAYMENT_PRICE, CA.EXERCISE_PRICE,
                NVL(CA.RIGHTRATE, '1:1') RIGHTRATE, CF.CIFTYPE, AF.DORF, TO_CHAR(CA.ACTIONDATE, 'dd/MM/yyyy') ACTIONDATE, CA.BUYRIGHT
            INTO
                v_decQuantity,
                v_decRightQtty, v_strCaType, v_strRtoSrate, v_decRoParValue,
                v_strTaxCollectPlace, v_decTaxRate, v_strIorp, v_decIntRate,
                v_decParValue, v_decBuyBackPrice, v_decRtoCrate, v_decPaymentPrice, v_decExercisePrice,
                v_strRightRate, v_strCifType, v_strDorf, v_dtActionDate, v_strBuyRight
            FROM CATRAN T, CAMAST CA, AFMAST AF, CFMAST CF, SECURITIES SEC
            WHERE T.TRANID = ROW_CATRAN_SEND_ACCOUNT.tranid AND T.DELETED = 0 AND T.STATUS = 2
                AND CA.DELETED = 0 AND T.CAID = CA.CAID
                AND T.AFACCTNO = AF.AFACCTNO AND AF.CIFNO = CF.CIFNO
                AND CA.SECID = SEC.SECID;

            v_decRtoSrate_1 := TO_NUMBER(SUBSTR(v_strRtoSrate, 1, INSTR(v_strRtoSrate, ':') - 1));
            v_decRtoSrate_2 := TO_NUMBER(SUBSTR(v_strRtoSrate, INSTR(v_strRtoSrate, ':') + 1));


            IF INSTR(v_strRightRate, ':') > 0 THEN
                v_decRightRate_1 := TO_NUMBER(SUBSTR(v_strRightRate, 1, INSTR(v_strRightRate, ':') - 1));
                v_decRightRate_2 := TO_NUMBER(SUBSTR(v_strRightRate, INSTR(v_strRightRate, ':') + 1));
                v_decRightRate := v_decRightRate_1 / v_decRightRate_2;
            ELSIF INSTR(v_strRightRate, '/') > 0 THEN
                v_decRightRate_1 := TO_NUMBER(SUBSTR(v_strRightRate, 1, INSTR(v_strRightRate, '/') - 1));
                v_decRightRate_2 := TO_NUMBER(SUBSTR(v_strRightRate, INSTR(v_strRightRate, '/') + 1));
                v_decRightRate := v_decRightRate_1 / v_decRightRate_2;
            END IF;

            v_decExerightQtty := v_decRightQtty * v_decRtoSrate_1 / v_decRtoSrate_2;
            v_decAmount := v_decRightQtty * v_decRoParValue;

            IF v_strCaType IN ('06','07') THEN -- Tính toán số lượng quyền và giá trị được nhận dựa trên số chứng khoán được nhận
                UPDATE caright ca SET
                    ca.rightqtty = ca.rightqtty + v_decQuantity,
                    ca.intrfqtty = ca.intrfqtty - v_decQuantity,
                    ca.intrfexeqtty = ca.intrfexeqtty - v_decRightQtty,
                    ca.exeqtty = ca.exeqtty + v_decRightQtty,
                    ca.exerightqtty = ca.exerightqtty + v_decExerightQtty,
                    ca.exerightamt = ca.exerightamt + v_decAmount,
                    ca.crqtty = ca.crqtty + v_decQuantity
                WHERE ca.afacctno = V_COAFACCTNO AND ca.caid = ROW_CATRAN_SEND_ACCOUNT.caid AND ca.deleted = 0;
            ELSE
                UPDATE caright ca SET
                    ca.rightqtty = ca.rightqtty + v_decQuantity,
                    ca.intrfqtty = ca.intrfqtty - v_decQuantity,
                    ca.crqtty = ca.crqtty + v_decQuantity
                WHERE ca.afacctno = V_COAFACCTNO AND ca.caid = ROW_CATRAN_SEND_ACCOUNT.caid AND ca.deleted = 0;
            END IF;
        END LOOP;

    ELSE
        --NEU LA TK UY THAC CUA CTQLQ
        --SINH GIAO DICH CHUYEN KHOAN QUYEN TAT TOAN TAI KHOAN
        FOR ROW_RIGHT_LV1_NOTDIRECT IN CUR_RIGHT_LV1_NOTDIRECT(V_AFACCTNO) LOOP
            IF V_SYMBOL <> ROW_RIGHT_LV1_NOTDIRECT.symbol THEN
                CONTINUE;
            END IF;

            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3384';

            --lay tranid bang CATRAN
            SELECT catran_seq.nextval into V_CATRANID from dual;

            PROC_INSERT_CATRAN(
                V_CATRANID,F_BUSDATE,ROW_RIGHT_LV1_NOTDIRECT.AFACCTNO,ROW_RIGHT_LV1_NOTDIRECT.SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,
                NULL,V_DETAIL,ROW_RIGHT_LV1_NOTDIRECT.RIGHTQTTY,ROW_RIGHT_LV1_NOTDIRECT.CAID,V_FIRMID,TELLERID,'3384',V_TXDESC,2,V_BRID,P_TRANID,0,0,NULL
              );
            --UPDATE SO DU QUYEN
            UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_RIGHT_LV1_NOTDIRECT.AFACCTNO AND CAID = ROW_RIGHT_LV1_NOTDIRECT.CAID;

            FOR ROW_RIGHT_LV2 IN CUR_RIGHT_LV2(V_AFACCTNO) LOOP
                SELECT catran_seq.nextval into V_CATRANDTLID from dual;
                PROC_INSERT_CATRAN(V_CATRANDTLID,F_BUSDATE,ROW_RIGHT_LV2.AFACCTNO,ROW_RIGHT_LV2.SYMBOL,ROW_RIGHT_LV2.AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,
                NULL,V_DETAIL,ROW_RIGHT_LV2.RIGHTQTTY,ROW_RIGHT_LV2.CAID,V_FIRMID,TELLERID,'3384',V_TXDESC,2,V_BRID,V_CATRANID,0,0,NULL);
                --UPDATE SO DU QUYEN
                UPDATE CARIGHT SET OUTTRFQTTY = 0 WHERE AFACCTNO = ROW_RIGHT_LV2.AFACCTNO AND CAID = ROW_RIGHT_LV2.CAID;
            END LOOP;
        END LOOP;

        -- Delete caschd direct
        FOR ROW_CASCHD_DIRECT IN CUR_CASCHD_DIRECT(V_AFACCTNO, V_SYMBOL) LOOP
            UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_DIRECT.autoid AND a.deleted = 0;
        END LOOP;

        -- Delete caschd not direct
        FOR ROW_CASCHD_NOT_DIRECT IN CUR_CASCHD_NOT_DIRECT(V_AFACCTNO, V_SYMBOL) LOOP
            UPDATE caschd a SET a.deleted = 1 WHERE a.autoid = ROW_CASCHD_DIRECT.autoid AND a.deleted = 0;
        END LOOP;
    END IF;

    COMMIT;

    EXCEPTION WHEN OTHERS THEN
        BEGIN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            RAISE;
            ROLLBACK;
            RETURN;
        END;
END;
/
