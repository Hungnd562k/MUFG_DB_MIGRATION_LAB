CREATE OR REPLACE PACKAGE                             pkg_sibs_sys_data_from_bank
IS
    --CHUYEN DOI TU SERVICES SIBS -> PACKAGE CHAY JOB  THEO YC CHUYEN DOI BIDV
    --DATE :16-DEC-2016
    PROCEDURE proc_execute_data_from_bank;


    --PROC TAO SEQ DONG SEQ DUOC SINH THEO NGAY GIAO DICH
    PROCEDURE proc_create_seq (p_seqfilename   IN     VARCHAR2,
                               p_seq_return       OUT VARCHAR2);
END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_sibs_sys_data_from_bank
IS
    PROCEDURE PROC_EXECUTE_DATA_FROM_BANK
    IS
        --TRANG THAI 5 CHUA XU LY DU LIEU
        C_SATUS_SIBS      VARCHAR2 (1) DEFAULT '5';
        --TRANG THAI DA XU LY
        C_SATUS_SIBS_EX   VARCHAR2 (1) DEFAULT '9';
        -- DEBIT
        C_DEBIT           VARCHAR2 (1) DEFAULT 'D';
        --CREDIT
        C_CREDIT          VARCHAR2 (1) DEFAULT 'C';
        C_YES             VARCHAR2 (1) DEFAULT 'Y';
        C_STATUS          NUMBER (1) DEFAULT 0;
        C_SUCCESS         NUMBER (1) DEFAULT 0;
        C_ERROR           NUMBER (1) DEFAULT -1;
        --GIAO DICH THAU CHI
        C_ORVERDRAF       VARCHAR2 (2) DEFAULT 'OD';
        V_COUNTLOGBAK     NUMBER (20) DEFAULT 0;
        -- CHUA CO SEQ THI CREATE CO ROI THI LAY SEQ
        --SEQ DUOC TAO THEO NGAY

        V_TRANID          VARCHAR2 (20) DEFAULT '0';

        V_TXTNUM          VARCHAR2 (20) DEFAULT '0';

        V_STRTLTXCD       VARCHAR2 (20) DEFAULT '';

        V_COUNT_LOG       NUMBER (2) DEFAULT 0;

        V_LOG             VARCHAR2 (990) DEFAULT '';

        --BIEN DANH DAU CHECK XEM CO GIAO DICH NAO CHUA HOAN TAT TRONG TLLOGBANKOUT HAY KHONG ?
        V_COUNT_NUMBER_RECORD NUMBER := 0;
        V_TIME_OUT NUMBER:=0 ;
        V_TIME_NOW NUMBER :=0 ;
    BEGIN
        IF (V_COUNT_LOG = 5)
        THEN
            V_COUNT_LOG := V_COUNT_LOG + 1;

            INSERT INTO WLOGBANKSIBS (TRADINGDATE, CONTENT)
              VALUES   (SYSDATE,
                        'CHAY DONG BO DU LIEU TAN SUAT DAT TRONG JOB (1S 1 LAN)  NHUNG 30S MOI GHI DB 1 LAN THEO DOI');
            COMMIT;

            IF (V_COUNT_LOG > 5)
            THEN
                V_COUNT_LOG := 0;
            END IF;
        END IF;


        --CREATE HUNGTD 14-JUN-2017
        --CHECK XEM GIAO DICH TRONG TLLOGBANKOUT CO GIAO DICH VS TRANSTATUS  =1 THI DOI HET CHU KY TIME OUT THI CHECK TIEP
        BEGIN


        SELECT COUNT(TRANSCODE) INTO V_COUNT_NUMBER_RECORD   FROM TLLOGBANKOUT WHERE TRANSCODE IN ('03000008','03000009','03000010')  AND NVL(TRANSSTATUS,'0')  = '1'  ;

        IF( V_COUNT_NUMBER_RECORD > 0) THEN
                SELECT TIMEINSERT      INTO V_TIME_OUT    FROM (
                   SELECT TO_NUMBER(NVL(CHAR24,0)) TIMEINSERT , TRANSSTATUS  FROM TLLOGBANKOUT WHERE TRANSCODE IN ('03000008','03000009','03000010')
                   AND NVL(TRANSSTATUS,'0')  = '1'  ORDER BY TO_NUMBER( NVL(CHAR24,0)) DESC  ) WHERE   ROWNUM =1  ;

                 SELECT    ( TO_NUMBER(TO_CHAR(SYSDATE ,'HH24'))* 60  + TO_NUMBER(TO_CHAR(SYSDATE ,'MI'))) INTO V_TIME_NOW FROM DUAL  ;

                -- NEU MA CO GIAO DICH  VOI TRANSCODE IN ('03000008','03000009','03000010') MA TRANSTATUS =1 VA CHUA QUA TIMEOUT THI KO LAM GI NGUOC LAI NEU QUA TIMEOUT THI SE
                -- XU LY BINH THUONG
                 IF(  V_TIME_NOW  - V_TIME_OUT < 3)  THEN

                             INSERT INTO WLOGBANKSIBS (TRADINGDATE, CONTENT)
                              VALUES   (SYSDATE, 'CO GIAO DICH VOI  TRANSCODE IN (03000008 , 03000009 , 03000010 VA TRANSTATUS =1 ' );

                              COMMIT  ;
                   RETURN ;
                 END IF ;

        END IF ;

        EXCEPTION WHEN OTHERS THEN
            V_COUNT_NUMBER_RECORD:= 0;
        END ;

        --END  HUNGTD 14-JUN-2017



        --LAY DANH SACH CAC BAN GHI THOA MAN DIEU KIEN XU LY
        FOR P_CUSOR IN (SELECT   TRIM (CHAR28) AS CHAR28,
                                 TRIM (CHAR29) AS CHAR29,
                                 TRIM (CHAR13) AS CHAR13,
                                 TRIM (BANKSRCACCOUNT) AS BANKSRCACCOUNT,
                                 TRIM (AMOUNT) AS AMOUNT,
                                 TRIM (CHAR27) AS CHAR27,
                                 TRIM (TRANSNUM) AS TRANSNUM,
                                 TRIM (TRANSDESC) AS TRANSDESC,
                                 TRIM (TRANSTIME) AS TRANSTIME,
                                 TRIM (TRANSCODE) AS TRANSCODE,
                                 TRIM (BRID) AS BRID,
                                 TRIM (AFACCTID) AS AFACCTID,
                                 TRIM (CIACCTID) AS CIACCTID,
                                 TRIM (CCYCD_TL) AS CCYCD_TL,
                                 TRIM (AFACCTNO) AS AFACCTNO,
                                 TRIM (CHAR25) AS CHAR25,
                                 TRIM (CHAR24) AS CHAR24
                          FROM   VIEW_SYNC_SIBS
                         WHERE   TRANSSTATUS = C_SATUS_SIBS)
        LOOP
            BEGIN
                -- STEP 1
                IF (P_CUSOR.CHAR28 = C_YES)
                THEN
                    --GET ORGTRANSNUM
                    BEGIN
                        SELECT   COUNT ( * )
                          INTO   V_COUNTLOGBAK
                          FROM   TLLOGBANK
                         WHERE   CHAR29 = P_CUSOR.CHAR29
                                 AND TRANSSTATUS = C_SATUS_SIBS_EX;
                    EXCEPTION
                        WHEN OTHERS
                        THEN
                            --KHONG XAY RA DK NAY
                            V_COUNTLOGBAK := 0;

                            V_LOG :=
                                   'PROC_SYN_FROM_BANK : '
                                || SUBSTR (SQLCODE, 1, 400)
                                || ' -ERROR- '
                                || SUBSTR (SQLERRM, 1, 200)
                                || ' TRACE'
                                || SUBSTR (
                                       DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                       1,
                                       200);

                            INSERT INTO WLOGBANKSIBS (TRADINGDATE, CONTENT)
                              VALUES   (SYSDATE, V_LOG);

                            COMMIT;
                    END;

                    -- STEP 1.0
                    --HUNGTD SUA  IF(V_COUNTLOGBAK > 0) THEN
                    IF (V_COUNTLOGBAK = 0)
                    THEN
                        --STEP 1.0.1
                        IF (P_CUSOR.CHAR13 = C_YES)
                        THEN
                            BEGIN
                                --STEP 1.1
                                IF (P_CUSOR.CHAR27 IS NOT NULL)
                                THEN
                                    --STEP 1.2 STRDORC == "C"
                                    IF (P_CUSOR.CHAR27 <> C_CREDIT)
                                    THEN
                                        -- STRDORC == "D"
                                        IF (P_CUSOR.CHAR27 = C_DEBIT)
                                        THEN
                                            --UPDATE SUB ACCOUNT
                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL);

                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT
                                                     AND DELETED = 0;
                                        END IF; --END  (P_CUSOR.CHAR27 =C_DEBIT)
                                    ELSE --CREDIT  START UPDATE CIMAST: CREDIT -
                                        --1.2.1 XU LY GIAO DICH THAU CHI
                                        IF (P_CUSOR.TRANSCODE = C_ORVERDRAF)
                                        THEN
                                            --CAP NHAT TIEU KHOAN
                                            UPDATE   CIMAST
                                               SET   OVERDRAFT =
                                                         NVL (P_CUSOR.AMOUNT,
                                                              0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL);

                                            --CAP NHAT TAI KHOAN CHINH
                                            UPDATE   CIMAST
                                               SET   OVERDRAFT =
                                                         NVL (P_CUSOR.AMOUNT,
                                                              0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT
                                                     AND DELETED = 0;
                                        ELSE
                                            -- CAP TIEU KHOAN
                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL);

                                            -- CAP NHAT MAIN ACC
                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT
                                                     AND DELETED = 0;
                                        END IF;                    --END 1.2.1
                                    END IF;                     --END STEP 1.2
                                END IF;                         --END STEP 1.1

                                --CAP NHAT LAI TLLOGBANK =  9 DA XU LY XONG
                                UPDATE   TLLOGBANK
                                   SET   TRANSSTATUS = C_SATUS_SIBS_EX
                                 WHERE   TRANSNUM = P_CUSOR.TRANSNUM;
                            --LOI CAP NHAT VE 4
                            EXCEPTION
                                WHEN OTHERS
                                THEN
                                    ROLLBACK;

                                    UPDATE   TLLOGBANK
                                       SET   TRANSSTATUS = '3'
                                     WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                    V_LOG :=
                                        'LOI UPDATE TRANSTATUS=3 P_CUSOR.TRANSNUM : '
                                        || P_CUSOR.TRANSNUM
                                        || '  - ERROR '
                                        || SUBSTR (SQLCODE, 1, 400)
                                        || ' -ERROR- '
                                        || SUBSTR (SQLERRM, 1, 200)
                                        || ' TRACE'
                                        || SUBSTR (
                                               DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                               1,
                                               200);

                                    INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                              CONTENT)
                                      VALUES   (SYSDATE, V_LOG);

                                    COMMIT;
                            END;
                        ELSE         -- ELSE  IF (P_CUSOR.CHAR13 = C_YES) THEN
                            --CHUA CO SEQ THI TAO MOI CO ROI THI LAY SEQ DC TAO THEO NGAY
                            --LAY TRANSID TU SEQ CHUA CO THI TU TAO CON CO ROI THI LAY SEQ NEXT


                            --TAM THOI REM VAO VI CHECK TREN CODE, CHUA LAM GI
                            PROC_CREATE_SEQ ('CITRAN', V_TRANID);

                            --LAY TRANSID TU SEQ CHUA CO THI TU TAO CON CO ROI THI LAY SEQ NEXT

                            --TAM THOI REM VAO VI CHECK TREN CODE, CHUA LAM GI
                            PROC_CREATE_SEQ ('CITRAN', V_TXTNUM);

                            --XOA DL TRONG BANG CITRAN
                            BEGIN
                                DELETE   CITRAN
                                 WHERE   TRANID =
                                             (SELECT   TO_NUMBER(NVL (
                                                                     ORGTRANSNUM,
                                                                     '0'))
                                                FROM   TLLOGBANK
                                               WHERE   CHAR29 =
                                                           P_CUSOR.CHAR29
                                                       AND TRANSSTATUS =
                                                              C_SATUS_SIBS_EX);

                                BEGIN
                                    -- GAN TLTXCD
                                    IF (P_CUSOR.CHAR27 IS NOT NULL)
                                    THEN
                                        IF (P_CUSOR.CHAR27 <> C_CREDIT)
                                        THEN
                                            IF (P_CUSOR.CHAR27 = C_DEBIT)
                                            THEN
                                                V_STRTLTXCD := '4410';

                                                UPDATE   CIMAST
                                                   SET   BANKBAL =
                                                             BANKBAL
                                                             + NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         TRADEAMT =
                                                             TRADEAMT
                                                             + NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0)
                                                 WHERE   AFACCTID IN
                                                                 (SELECT   AF.REFAFACCTID
                                                                    FROM   AFMAST AF,
                                                                           CIMAST CI
                                                                   WHERE   AF.AFACCTID =
                                                                               CI.AFACCTID
                                                                           AND CI.BANKACCOUNT =
                                                                                  P_CUSOR.BANKSRCACCOUNT
                                                                           AND AF.REFAFACCTID IS NOT NULL);

                                                UPDATE   CIMAST
                                                   SET   BANKBAL =
                                                             BANKBAL
                                                             + NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         TRADEAMT =
                                                             TRADEAMT
                                                             + NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0)
                                                 WHERE   BANKACCOUNT =
                                                             P_CUSOR.BANKSRCACCOUNT;
                                            END IF;
                                        ELSE
                                            V_STRTLTXCD := '4400';

                                            --NEU GIAO DICH THAU CHI
                                            IF (P_CUSOR.TRANSCODE =
                                                    C_ORVERDRAF)
                                            THEN
                                                UPDATE   CIMAST
                                                   SET   TRADEAMT =
                                                             TRADEAMT
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         OVERDRAFT =
                                                             NVL (
                                                                 P_CUSOR.AMOUNT,
                                                                 0)
                                                 WHERE   AFACCTID IN
                                                                 (SELECT   AF.REFAFACCTID
                                                                    FROM   AFMAST AF,
                                                                           CIMAST CI
                                                                   WHERE   AF.AFACCTID =
                                                                               CI.AFACCTID
                                                                           AND CI.BANKACCOUNT =
                                                                                  P_CUSOR.BANKSRCACCOUNT
                                                                           AND AF.REFAFACCTID IS NOT NULL);

                                                UPDATE   CIMAST
                                                   SET   TRADEAMT =
                                                             TRADEAMT
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         OVERDRAFT =
                                                             NVL (
                                                                 P_CUSOR.AMOUNT,
                                                                 0)
                                                 WHERE   BANKACCOUNT =
                                                             P_CUSOR.BANKSRCACCOUNT;
                                            ELSE
                                                UPDATE   CIMAST
                                                   SET   BANKBAL =
                                                             BANKBAL
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         TRADEAMT =
                                                             TRADEAMT
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0)
                                                 WHERE   AFACCTID IN
                                                                 (SELECT   AF.REFAFACCTID
                                                                    FROM   AFMAST AF,
                                                                           CIMAST CI
                                                                   WHERE   AF.AFACCTID =
                                                                               CI.AFACCTID
                                                                           AND CI.BANKACCOUNT =
                                                                                  P_CUSOR.BANKSRCACCOUNT
                                                                           AND AF.REFAFACCTID IS NOT NULL);

                                                UPDATE   CIMAST
                                                   SET   BANKBAL =
                                                             BANKBAL
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0),
                                                         TRADEAMT =
                                                             TRADEAMT
                                                             - NVL (
                                                                   P_CUSOR.AMOUNT,
                                                                   0)
                                                 WHERE   BANKACCOUNT =
                                                             P_CUSOR.BANKSRCACCOUNT;
                                            --269
                                            END IF;
                                        END IF;
                                    END IF;

                                    --XU LY THANH CONG
                                    UPDATE   TLLOGBANK
                                       SET   TRANSSTATUS = '9'
                                     WHERE   TRANSNUM = P_CUSOR.TRANSNUM;
                                EXCEPTION
                                    WHEN OTHERS
                                    THEN
                                        ROLLBACK;

                                        --LOI CAP NHAT VE = 3
                                        UPDATE   TLLOGBANK
                                           SET   TRANSSTATUS = '3'
                                         WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                        COMMIT;
                                        V_LOG :=
                                               'LOI UPDATE CIAMST : '
                                            || SUBSTR (SQLCODE, 1, 400)
                                            || ' -ERROR- '
                                            || SUBSTR (SQLERRM, 1, 200)
                                            || ' TRACE'
                                            || SUBSTR (
                                                   DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                                   1,
                                                   200);

                                        INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                                  CONTENT)
                                          VALUES   (SYSDATE, V_LOG);

                                        COMMIT;
                                END;
                            EXCEPTION
                                WHEN OTHERS
                                THEN
                                    ROLLBACK;

                                    --XOA CITRAN LOI UPDATE VE = 3
                                    UPDATE   TLLOGBANK
                                       SET   TRANSSTATUS = '3'
                                     WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                    COMMIT;
                                    V_LOG :=
                                           'LOI XOA CITRANS : '
                                        || SUBSTR (SQLCODE, 1, 400)
                                        || ' -ERROR- '
                                        || SUBSTR (SQLERRM, 1, 200)
                                        || ' TRACE'
                                        || SUBSTR (
                                               DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                               1,
                                               200);

                                    INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                              CONTENT)
                                      VALUES   (SYSDATE, V_LOG);

                                    COMMIT;
                            END;
                        END IF;                               --END STEP 1.0.1
                    END IF;                                     --END STEP 1.0
                ELSE               --DO SOMETHING  IF(P_CUSOR.CHAR28 = N) THEN
                    --STEP 2.1
                    IF (P_CUSOR.CHAR13 = C_YES)
                    THEN
                        BEGIN
                            -- STEP 2.2
                            IF (P_CUSOR.CHAR27 IS NOT NULL)
                            THEN
                                -- STEP 2.2.1
                                IF (P_CUSOR.CHAR27 <> C_CREDIT)
                                THEN
                                    --STEP 2.2.2
                                    IF (P_CUSOR.CHAR27 = C_DEBIT)
                                    THEN
                                        UPDATE   CIMAST
                                           SET   BANKBAL =
                                                     BANKBAL
                                                     - NVL (P_CUSOR.AMOUNT,
                                                            0)
                                         WHERE   AFACCTID IN
                                                         (SELECT   AF.REFAFACCTID
                                                            FROM   AFMAST AF,
                                                                   CIMAST CI
                                                           WHERE   AF.AFACCTID =
                                                                       CI.AFACCTID
                                                                   AND CI.BANKACCOUNT =
                                                                          P_CUSOR.BANKSRCACCOUNT
                                                                   AND AF.REFAFACCTID IS NOT NULL);

                                        UPDATE   CIMAST
                                           SET   BANKBAL =
                                                     BANKBAL
                                                     - NVL (P_CUSOR.AMOUNT,
                                                            0)
                                         WHERE   BANKACCOUNT =
                                                     P_CUSOR.BANKSRCACCOUNT;
                                    END IF;
                                --END STEP 2.2.2
                                ELSE                             -- STEP 2.2.1
                                    IF (P_CUSOR.TRANSCODE = C_ORVERDRAF)
                                    THEN
                                        UPDATE   CIMAST
                                           SET   OVERDRAFT =
                                                     NVL (P_CUSOR.AMOUNT, 0)
                                         WHERE   AFACCTID IN
                                                         (SELECT   AF.REFAFACCTID
                                                            FROM   AFMAST AF,
                                                                   CIMAST CI
                                                           WHERE   AF.AFACCTID =
                                                                       CI.AFACCTID
                                                                   AND CI.BANKACCOUNT =
                                                                          P_CUSOR.BANKSRCACCOUNT
                                                                   AND AF.REFAFACCTID IS NOT NULL);

                                        UPDATE   CIMAST
                                           SET   OVERDRAFT =
                                                     NVL (P_CUSOR.AMOUNT, 0)
                                         WHERE   BANKACCOUNT =
                                                     P_CUSOR.BANKSRCACCOUNT;
                                    ELSE
                                        UPDATE   CIMAST
                                           SET   BANKBAL =
                                                     BANKBAL
                                                     + NVL (P_CUSOR.AMOUNT,
                                                            0)
                                         WHERE   AFACCTID IN
                                                         (SELECT   AF.REFAFACCTID
                                                            FROM   AFMAST AF,
                                                                   CIMAST CI
                                                           WHERE   AF.AFACCTID =
                                                                       CI.AFACCTID
                                                                   AND CI.BANKACCOUNT =
                                                                          P_CUSOR.BANKSRCACCOUNT
                                                                   AND AF.REFAFACCTID IS NOT NULL);

                                        UPDATE   CIMAST
                                           SET   BANKBAL =
                                                     BANKBAL
                                                     + NVL (P_CUSOR.AMOUNT,
                                                            0)
                                         WHERE   BANKACCOUNT =
                                                     P_CUSOR.BANKSRCACCOUNT;
                                    END IF;
                                END IF;
                            --END STEP 2.2.1
                            END IF;                            -- END STEP 2.2

                            --THANK CONG UPDATE =  9 THAT BAI THI UPDATE =3
                            UPDATE   TLLOGBANK
                               SET   TRANSSTATUS = '9'
                             WHERE   TRANSNUM = P_CUSOR.TRANSNUM;
                        EXCEPTION
                            WHEN OTHERS
                            THEN
                                ROLLBACK;

                                --XOA CITRAN LOI UPDATE VE = 3
                                UPDATE   TLLOGBANK
                                   SET   TRANSSTATUS = '3'
                                 WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                COMMIT;
                                V_LOG :=
                                       'LOI STEP2.1 : '
                                    || SUBSTR (SQLCODE, 1, 400)
                                    || ' -ERROR- '
                                    || SUBSTR (SQLERRM, 1, 200)
                                    || ' TRACE'
                                    || SUBSTR (
                                           DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                           1,
                                           200);

                                INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                          CONTENT)
                                  VALUES   (SYSDATE, V_LOG);

                                COMMIT;
                        END;
                    ELSE                 --  IF( P_CUSOR.CHAR13 <> C_YES) THEN
                        --CHUA CO SEQ THI TAO MOI CO ROI THI LAY SEQ DC TAO THEO NGAY
                        --LAY TRANSID TU SEQ CHUA CO THI TU TAO CON CO ROI THI LAY SEQ NEXT
                        PROC_CREATE_SEQ ('CITRAN', V_TRANID);
                        --LAY TRANSID TU SEQ CHUA CO THI TU TAO CON CO ROI THI LAY SEQ NEXT
                        --TAM THOI REM VAO VI CHUA THAY LAM GI
                        PROC_CREATE_SEQ ('CITRAN', V_TXTNUM);

                        IF (P_CUSOR.CHAR27 IS NOT NULL)
                        THEN
                            IF (P_CUSOR.CHAR27 <> C_CREDIT)
                            THEN
                                IF (P_CUSOR.CHAR27 = C_DEBIT)
                                THEN
                                    V_STRTLTXCD := '4410';
                                END IF;
                            ELSE
                                V_STRTLTXCD := '4400';

                                IF (P_CUSOR.TRANSTIME = '23:59:59' AND P_CUSOR.TRANSCODE = '160')
                                THEN
                                    V_STRTLTXCD := '4441';
                                END IF;
                            END IF;
                        END IF;

                        --START INSERT CITRANS
                        BEGIN
                            -- STEP 3.0
                            INSERT INTO CITRAN (TRANID,
                                                TXDATE,
                                                TXNUM,
                                                TLTXCD,
                                                BUSDATE,
                                                STATUS,
                                                OVRSTS,
                                                BRID,
                                                TLID,
                                                AFACCTID,
                                                CIACCTID,
                                                CCYCD,
                                                CCYNAME,
                                                AMOUNT,
                                                AFACCTNO,
                                                DETAIL,
                                                TXDESC,
                                                DELETED,
                                                BANKSEQNUM,
                                                BANKTELLERID,
                                                CREATED_BY,
                                                CREATED_DATE)
                              VALUES   (V_TRANID,
                                        TRUNC (SYSDATE),
                                        V_TXTNUM,
                                        V_STRTLTXCD,
                                        TRUNC (SYSDATE),
                                        2,
                                        0,
                                        P_CUSOR.BRID,
                                        '1',
                                        P_CUSOR.AFACCTID,
                                        P_CUSOR.CIACCTID,
                                        '00',
                                        P_CUSOR.CCYCD_TL,
                                        P_CUSOR.AMOUNT,
                                        P_CUSOR.AFACCTNO,
                                        'N',
                                        P_CUSOR.TRANSDESC,
                                        0,
                                        P_CUSOR.CHAR25,
                                        P_CUSOR.CHAR24,
                                        'SIBS_SYNC',
                                        TRUNC (SYSDATE));

                            --STEP 3.1

                            BEGIN
                                IF (P_CUSOR.CHAR27 IS NOT NULL)
                                THEN
                                    IF (P_CUSOR.CHAR27 <> C_CREDIT)
                                    THEN
                                        IF (P_CUSOR.CHAR27 = C_DEBIT)
                                        THEN
                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     TRADEAMT =
                                                         TRADEAMT
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL)
                                                     AND CCYCD IN
                                                                (SELECT   CCYCD
                                                                   FROM   CIMAST
                                                                  WHERE   BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT);


                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     TRADEAMT =
                                                         TRADEAMT
                                                         - NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT;
                                        END IF;
                                    ELSE
                                        INSERT INTO WLOG
                                          VALUES   ('HUNGTD: 1');

                                        COMMIT;

                                        IF (P_CUSOR.TRANSCODE = C_ORVERDRAF)
                                        THEN
                                            INSERT INTO WLOG
                                              VALUES   ('HUNGTD: 2: OD');

                                            COMMIT;

                                            UPDATE   CIMAST
                                               SET   TRADEAMT =
                                                         (TRADEAMT
                                                          - OVERDRAFT)
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     OVERDRAFT =
                                                         NVL (P_CUSOR.AMOUNT,
                                                              0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL)
                                                     AND CCYCD IN
                                                                (SELECT   CCYCD
                                                                   FROM   CIMAST
                                                                  WHERE   BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT);

                                            UPDATE   CIMAST
                                               SET   TRADEAMT =
                                                         (TRADEAMT
                                                          - OVERDRAFT)
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     OVERDRAFT =
                                                         NVL (P_CUSOR.AMOUNT,
                                                              0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT;
                                        ELSE
                                            INSERT INTO WLOG
                                              VALUES   ('HUNGTD: 2: ELSE OD');
                                            COMMIT;

                                            INSERT INTO WLOG
                                              VALUES   ('HUNGTD: 3 P_CUSOR.AMOUNT: '
                                                        || P_CUSOR.AMOUNT);

                                            COMMIT;

                                            INSERT INTO WLOG
                                              VALUES   ('HUNGTD: 3  P_CUSOR.BANKSRCACCOUNT: '
                                                        || P_CUSOR.BANKSRCACCOUNT);
                                            COMMIT;

                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         NVL (BANKBAL, 0)
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     TRADEAMT =
                                                         NVL (TRADEAMT, 0)
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   AFACCTID IN
                                                             (SELECT   AF.REFAFACCTID
                                                                FROM   AFMAST AF,
                                                                       CIMAST CI
                                                               WHERE   AF.AFACCTID =
                                                                           CI.AFACCTID
                                                                       AND CI.BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT
                                                                       AND AF.REFAFACCTID IS NOT NULL)
                                                     AND CCYCD IN
                                                                (SELECT   CCYCD
                                                                   FROM   CIMAST
                                                                  WHERE   BANKACCOUNT =
                                                                              P_CUSOR.BANKSRCACCOUNT);

                                            UPDATE   CIMAST
                                               SET   BANKBAL =
                                                         BANKBAL
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0),
                                                     TRADEAMT =
                                                         TRADEAMT
                                                         + NVL (
                                                               P_CUSOR.AMOUNT,
                                                               0)
                                             WHERE   BANKACCOUNT =
                                                         P_CUSOR.BANKSRCACCOUNT;
                                        END IF;
                                    END IF;
                                END IF;

                                -- END -STEP 3.1
                                UPDATE   TLLOGBANK
                                   SET   TRANSSTATUS = '9',
                                         ORGTRANSNUM = TO_NUMBER (V_TRANID)
                                 WHERE   TRANSNUM = P_CUSOR.TRANSNUM;
                            EXCEPTION
                                WHEN OTHERS
                                THEN
                                    -- ROLLBACK HE THONG
                                    ROLLBACK;

                                    --CAP NHAT TRANG THAI VE 4 LOI GIAO DICH
                                    UPDATE   TLLOGBANK
                                       SET   TRANSSTATUS = '3'
                                     WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                    COMMIT;
                                    V_LOG :=
                                           'LOI CITRAN STEP 3.1 : '
                                        || SUBSTR (SQLCODE, 1, 400)
                                        || ' -ERROR- '
                                        || SUBSTR (SQLERRM, 1, 200)
                                        || ' TRACE'
                                        || SUBSTR (
                                               DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                               1,
                                               200);

                                    INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                              CONTENT)
                                      VALUES   (SYSDATE, V_LOG);

                                    COMMIT;
                            --COMMIT
                            END;
                        EXCEPTION
                            WHEN OTHERS
                            THEN
                                ROLLBACK;

                                --XOA CITRAN LOI UPDATE VE = 3
                                UPDATE   TLLOGBANK
                                   SET   TRANSSTATUS = '3'
                                 WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                                COMMIT;
                                V_LOG :=
                                       'LOI CITRAN STEP 3.0 : '
                                    || SUBSTR (SQLCODE, 1, 400)
                                    || ' -ERROR- '
                                    || SUBSTR (SQLERRM, 1, 200)
                                    || ' TRACE'
                                    || SUBSTR (
                                           DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                           1,
                                           200);

                                INSERT INTO WLOGBANKSIBS (TRADINGDATE,
                                                          CONTENT)
                                  VALUES   (SYSDATE, V_LOG);

                                COMMIT;
                        END;
                    END IF;                                     --END STEP 2.1
                END IF;                                          -- END STEP 1
            EXCEPTION
                WHEN OTHERS
                THEN
                    ROLLBACK;

                    UPDATE   TLLOGBANK
                       SET   TRANSSTATUS = '3'
                     WHERE   TRANSNUM = P_CUSOR.TRANSNUM;

                    COMMIT;

                    V_LOG :=
                           'LOI KHI DUYET CUSOR : '
                        || SUBSTR (SQLCODE, 1, 400)
                        || ' -ERROR- '
                        || SUBSTR (SQLERRM, 1, 200)
                        || ' TRACE'
                        || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,
                                   1,
                                   200);

                    INSERT INTO WLOGBANKSIBS (TRADINGDATE, CONTENT)
                      VALUES   (SYSDATE, V_LOG);

                    COMMIT;
            END;
        END LOOP;

        COMMIT;
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;

            V_LOG :=
                   'LOI PROC_SYN_FROM_BANK: '
                || SUBSTR (SQLCODE, 1, 400)
                || ' -ERROR- '
                || SUBSTR (SQLERRM, 1, 200)
                || ' TRACE'
                || SUBSTR (DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 1, 200);

            INSERT INTO WLOGBANKSIBS (TRADINGDATE, CONTENT)
              VALUES   (SYSDATE, V_LOG);

            COMMIT;
    END;



    PROCEDURE PROC_CREATE_SEQ (P_SEQFILENAME   IN     VARCHAR2,
                               P_SEQ_RETURN       OUT VARCHAR2)
    IS
        --CREATE SEQ
        V_CREATE_SEQ           VARCHAR2 (2000);
        --THUC THI SEQ
        V_CREATE_EXECUTE_SEQ   VARCHAR2 (2000);
        --SELECT SEQ
        V_SELECT_SEQ           VARCHAR2 (200);

        --SEQL

        V_CHECK                NUMBER (20) DEFAULT 0;

        V_SEQ_GET              NUMBER (20) DEFAULT 0;


        V_LOG                  VARCHAR2 (1000) DEFAULT 0;
    BEGIN
        P_SEQ_RETURN := 0;

        V_CREATE_SEQ :=
               ' CREATE SEQUENCE SEQ_'
            || UPPER (P_SEQFILENAME)
            || ' MINVALUE 1  MAXVALUE 9999999999999999 ';

        V_CREATE_EXECUTE_SEQ :=
               ' SELECT SEQ_'
            || UPPER (P_SEQFILENAME)
            || +'.NEXTVAL  FROM DUAL ';

        V_SELECT_SEQ :=
            ' SELECT COUNT(*) FROM USER_OBJECTS WHERE OBJECT_NAME = ''SEQ_'
            || UPPER (P_SEQFILENAME)
            || '''';

        -- DBMS_OUTPUT.PUT_LINE('V_SELECT_SEQ:' || V_SELECT_SEQ);
        --CHECK  XEM CO SEQ CHUA NEU CHUA
        EXECUTE IMMEDIATE V_SELECT_SEQ INTO   V_CHECK;

        --DBMS_OUTPUT.PUT_LINE('V_CHECK:' || V_CHECK);
        IF (NVL (V_CHECK, 0) <> 0)
        THEN
            EXECUTE IMMEDIATE V_CREATE_EXECUTE_SEQ INTO   V_SEQ_GET;
        ELSE
            --CHUA CO THI TAO MOI
            EXECUTE IMMEDIATE V_CREATE_SEQ;

            EXECUTE IMMEDIATE V_CREATE_EXECUTE_SEQ INTO   V_SEQ_GET;
        END IF;

        P_SEQ_RETURN := LPAD (TO_CHAR (V_SEQ_GET), 5, '0');
    EXCEPTION
        WHEN OTHERS
        THEN
            ROLLBACK;
            P_SEQ_RETURN := -1;                         --LOI KHONG TAO DC SEQ
            V_LOG :=
                   'PKG_LOG_BANK_NEW.PROC_CREATE_SEQ - '
                || SUBSTR (SQLCODE, 1, 500)
                || ' -ERROR- '
                || SUBSTR (SQLERRM, 1, 400);

            INSERT INTO WLOG (CONTENT)
              VALUES   (V_LOG);

            COMMIT;
    END;
END;
/
