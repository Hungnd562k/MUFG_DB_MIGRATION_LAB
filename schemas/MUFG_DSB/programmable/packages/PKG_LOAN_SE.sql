CREATE OR REPLACE PACKAGE                             pkg_loan_se
IS

 PROCEDURE  F_QTTYSE
    (
     P_REF_CURSOR  OUT PKG_REPORT.REF_CURSOR,
     P_AFACCTNO IN VARCHAR2,
     P_SYMBOL IN VARCHAR2,
     P_AFACCID IN VARCHAR2,
     P_SECID IN VARCHAR2

    );
                     -- HAM TINH TONG SUC BAN CUA KHACH HANG

-- HUNGTD: CHECK SUC BAN, SUC MUA IMPORT LENH QUA KHU
 PROCEDURE PROC_CHECK_QTT_HIST_ORDER
 (
     P_REF_CURSOR IN OUT PKG_REPORT.REF_CURSOR,
     P_AFACCTNO IN VARCHAR2,
     P_SYMBOL IN VARCHAR2,
     P_AFACCID IN VARCHAR2,
     P_SECID IN VARCHAR2,
     P_SETTLE_DATE IN VARCHAR2
 );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_loan_se

IS
    PROCEDURE  F_QTTYSE
    (
     P_REF_CURSOR  OUT PKG_REPORT.REF_CURSOR,
     P_AFACCTNO IN VARCHAR2,
     P_SYMBOL IN VARCHAR2,
     P_AFACCID IN VARCHAR2,
     P_SECID IN VARCHAR2
    )
    -- HUNGTD TRUYEN THEM AFACCID VA SECID VI CHECK TAI KHOAN CAP 2 CO LUON 2 TRUONG NAY ROI
    IS
        V_TOTALQTTY     NUMBER:=0;
        V_PEDINGQTTY_ST NUMBER:=0;
        STR_TRADINGT0   VARCHAR2 (20);
        STR_ALLOWT0     VARCHAR2 (5);
        STR_ALLOWT1     VARCHAR2 (5);
        V_STRAFACCTID    VARCHAR2(20);
        V_SECID         VARCHAR2 (20);
        VCURRDATE       DATE;
        SUM_TRADE_T     NUMBER:=0;
        SUM_KT          NUMBER:=0;
        SUM_ST          NUMBER:=0;
        V_SUM_QTT_ODMAST_PEDING NUMBER := 0;-- LAY SO CHUNG KHOAN CHO VE O BANG ODMAST  CHO DUYET
        V_SUM_QTT_SEMAST_PEDING NUMBER := 0;-- LAY SO CHUNG KHOAN CHO VE O BANG SEMAST  CHO DUYET
        V_CA_FROMDATE DATE;
        V_CA_TODATE DATE;
        V_COUNT NUMBER;
    BEGIN

        PKG_LOG.logmsg ('check log f_qqtyse');

       IF LENGTH (P_SYMBOL) > 0 THEN
           SELECT COUNT(0) INTO V_COUNT FROM SECURITIES_INFO A WHERE A.SYMBOL = P_SYMBOL;
           IF V_COUNT = 0 THEN
                  INSERT INTO SECURITIES_INFO (SECID, SYMBOL, TXDATE, TRADEUNIT, TRADEBUYSELL,
                     LISTINGQTTY, LISTINGSTATUS, ADJUSTQTTY, LISTINGDATE, STATUS, BASICPRICE, CEILINGPRICE,
                     FLOORPRICE, OPENPRICE, CLOSEPRICE, CURRPRICE, AVGPRICE,ALLOWT0,VOTE,ALLOWT1T2)
                     SELECT S.SECID, S.SYMBOL, S.CREATED_DATE, 1, 'N', 0, 'N', 0,
                        S.CREATED_DATE, 'N', 0, 0, 0, 0, 0, 0, 0, S.ALLOWT0,S.VOTE,S.ALLOWT1T2
                     FROM SECURITIES S WHERE S.DELETED = 0 AND S.SYMBOL = P_SYMBOL;
           END IF;
       END IF;

       IF NVL(P_SECID,0) > 0 THEN
           SELECT COUNT(0) INTO V_COUNT FROM SECURITIES_INFO A WHERE A.SECID = P_SECID;
           IF V_COUNT = 0 THEN
                  INSERT INTO SECURITIES_INFO (SECID, SYMBOL, TXDATE, TRADEUNIT, TRADEBUYSELL,
                     LISTINGQTTY, LISTINGSTATUS, ADJUSTQTTY, LISTINGDATE, STATUS, BASICPRICE, CEILINGPRICE,
                     FLOORPRICE, OPENPRICE, CLOSEPRICE, CURRPRICE, AVGPRICE,ALLOWT0,VOTE,ALLOWT1T2)
                     SELECT S.SECID, S.SYMBOL, S.CREATED_DATE, 1, 'N', 0, 'N', 0,
                        S.CREATED_DATE, 'N', 0, 0, 0, 0, 0, 0, 0, S.ALLOWT0,S.VOTE,S.ALLOWT1T2
                     FROM SECURITIES S WHERE S.DELETED = 0 AND S.SECID = P_SECID;
           END IF;
       END IF;
      -- 20-mar-2023 hungtd: bo check t0
      -- return luon proc


      -- end  20-mar-2023 hungtd: bo check t0

        V_STRAFACCTID := P_AFACCID;
        V_SECID := P_SECID;
        BEGIN

        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO VCURRDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';

        EXCEPTION
            WHEN OTHERS
            THEN
                 VCURRDATE :=TRUNC(SYSDATE);
        END;
-- LAY RA AFACCTID
        BEGIN
            PKG_LOG.logmsg ('check log f_qqtyse1');
            IF LENGTH(TRIM(V_STRAFACCTID)) = 0 OR P_AFACCID IS NULL  THEN
            -- NEU CHUA CO THI MOI LAY
              SELECT AFACCTID INTO V_STRAFACCTID FROM AFMAST WHERE AFACCTNO = P_AFACCTNO AND STATUS = 2 AND DELETED = 0;
            END IF;
        EXCEPTION
            WHEN OTHERS
            THEN
                PKG_LOG.logmsg ('check log f_qqtyse2');
                  OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY,
                   NVL(STR_TRADINGT0, 'N') AS TRADINGT0,   NVL(STR_ALLOWT0, 'N') AS ALLOWT0,
                   NVL(V_SUM_QTT_ODMAST_PEDING,0) AS  SUM_QTT_ODMAST_PEDING FROM DUAL;
                  RETURN;
        END;

-- LAY RA MA ID MA CK
        BEGIN
        PKG_LOG.logmsg ('check log f_qqtyse3');
        IF LENGTH(TRIM(V_SECID)) = 0 OR P_SECID IS NULL  THEN
            -- NEU CHUA CO THI MOI LAY
             SELECT SECID INTO V_SECID FROM SECURITIES_INFO WHERE SYMBOL = P_SYMBOL --AND STATUS = 'N'
             ;
        END IF;
        EXCEPTION
            WHEN OTHERS
            THEN
            PKG_LOG.logmsg ('check log f_qqtyse4');
               OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY , NVL(STR_TRADINGT0, 'N') AS TRADINGT0,
                 NVL(STR_ALLOWT0, 'N') AS ALLOWT0,
                 NVL(V_SUM_QTT_ODMAST_PEDING,0) AS  SUM_QTT_ODMAST_PEDING  FROM DUAL;
                  RETURN;
        END;
PKG_LOG.logmsg ('check log f_qqtyse5' || V_STRAFACCTID || '_ ' || V_SECID );
        SELECT   TRADINGT0
          INTO   STR_TRADINGT0
          FROM   AFMAST
         WHERE  AFACCTID = V_STRAFACCTID   AND DELETED = 0;


        PKG_LOG.logmsg ('check log f_qqtyse18' || STR_TRADINGT0);
        IF STR_TRADINGT0 = 'Y' THEN
PKG_LOG.logmsg ('check log f_qqtyse6');
            SELECT   ALLOWT0, ALLOWT1T2
              INTO   STR_ALLOWT0, STR_ALLOWT1
              FROM   SECURITIES_INFO
             WHERE   SECID = V_SECID;
            -- HUNGTD: LAY LUON ra CA_TDATE va CA_FDATE o securities info
            BEGIN
                SELECT NVL(CA_FDATE, '01-JAN-0001'),   NVL(CA_TDATE, '01-JAN-0001')
                    INTO V_CA_FROMDATE, V_CA_TODATE FROM   SECURITIES_INFO
                     WHERE SECID = V_SECID;
                IF  VCURRDATE >= V_CA_FROMDATE  AND VCURRDATE <= V_CA_TODATE    THEN
                  -- NEU TRONG KHOANG THUC HIEN QUYEN THI KO LAY T0
                   STR_ALLOWT0 := 'N';
                END IF;
             EXCEPTION
             WHEN OTHERS THEN
              V_CA_FROMDATE := '01-JAN-0001';
              V_CA_TODATE := '01-JAN-0001';
            END;

PKG_LOG.logmsg ('check log f_qqtyse7');
            IF STR_ALLOWT0 = 'Y'    THEN -- T0 DUOC PHEP THI CHO HET LUON

                BEGIN
                PKG_LOG.logmsg ('check log f_qqtyse8');
                -- LAY TONG SO CK GIAO DICH VA CHO VE
                     SELECT NVL(SUM(S.TRADEQTTY+ (
                                                    CASE WHEN I.CA_FDATE IS NULL OR I.CA_TDATE IS NULL THEN  NVL(S.T0,0)
                                                         WHEN VCURRDATE >= I.CA_FDATE AND VCURRDATE <= I.CA_TDATE THEN 0
                                                         ELSE NVL(S.T0,0)
                                                    END
                                                )+NVL(S.T1,0)+NVL(S.T2,0)),0)
                            INTO SUM_TRADE_T
                        FROM   SEMAST S, SECURITIES_INFO I
                     WHERE   S.AFACCTID = V_STRAFACCTID AND S.SECID = V_SECID AND S.SECID = I.SECID
                     AND  S.DELETED = 0;
                -- LAY SO CHUNG KHOAN PHAI THANH TOAN NGAY T2
                     SELECT NVL(SUM((
                            CASE
                            WHEN I.CA_FDATE IS NULL OR I.CA_TDATE IS NULL THEN  NVL(S.ST0,0)
                            WHEN VCURRDATE >= I.CA_FDATE AND VCURRDATE <= I.CA_TDATE
                            THEN 0 ELSE S.ST0 END)+NVL(S.ST1,0)+NVL(S.ST2,0)),0)
                            INTO SUM_ST
                        FROM   SEMAST S, SECURITIES_INFO I
                     WHERE   S.AFACCTID = V_STRAFACCTID AND S.SECID = V_SECID AND S.SECID = I.SECID;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                        SUM_TRADE_T := 0;
                        SUM_ST := 0;
                END;
                dbms_output.put_line('SUM_ST' || SUM_ST);
                -- TRA RA SUC BAN
                V_TOTALQTTY := SUM_TRADE_T - SUM_ST;

                -- LAY RA CHUNG KHOAN CHO VE CHO DUYET O BANG ODMAST

                BEGIN
                PKG_LOG.logmsg ('check log f_qqtyse8');
                -- HUNGTD
                    SELECT SUM(ORDERQTTY) INTO V_SUM_QTT_ODMAST_PEDING FROM ODMAST WHERE
                    AFACCTID = TO_NUMBER(V_STRAFACCTID) AND SECID = TO_NUMBER(V_SECID)
                    AND ODTYPE = 'B' AND  TLTXCD = '5503' AND STATUS = 1 AND  DELETED = 0;

                EXCEPTION
                    WHEN OTHERS
                    THEN
                    V_SUM_QTT_ODMAST_PEDING := 0;
                END;


    PKG_LOG.logmsg ('check log f_qqtyse9');

                -- lay suc ban + them ca thang nay nua

                 V_TOTALQTTY := V_TOTALQTTY  + NVL(V_SUM_QTT_ODMAST_PEDING,0);


            ELSIF STR_ALLOWT0 = 'N' AND STR_ALLOWT1 = 'Y' THEN

                BEGIN
                PKG_LOG.logmsg ('check log f_qqtyse11');
                -- LAY SO CHUNG KHOAN CHO VE VA LOAI T0 RA
                     SELECT SUM(TRADEQTTY+T1+T2) INTO SUM_TRADE_T
                        FROM   SEMAST
                     WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                -- LAY SO CHUNG KHOAN PHAI THANH TOAN NGAY T2 VA LOAI T0 RA
                     SELECT SUM(ST1+ST2) INTO SUM_ST
                        FROM   SEMAST
                     WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                        SUM_TRADE_T := 0;
                        SUM_ST := 0;
                END;
                -- TRA RA SUC BAN
                V_TOTALQTTY := SUM_TRADE_T - SUM_ST;

            ELSE

                BEGIN
                PKG_LOG.logmsg ('check log f_qqtyse12');
                    SELECT   NVL (TRADEQTTY, 0)
                      INTO   V_TOTALQTTY
                      FROM   SEMAST
                     WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                        V_TOTALQTTY := 0;
                END;
            END IF;
        ELSE

-- lay ra allowt1t2 cua chung khoan
        BEGIN
        PKG_LOG.logmsg ('check log f_qqtyse13');
              SELECT     ALLOWT1T2
              INTO    STR_ALLOWT1
              FROM   SECURITIES_INFO
             WHERE   SECID = V_SECID;
             EXCEPTION
             WHEN OTHERS THEN
             STR_ALLOWT1 := 'N';
        END;


            BEGIN
            PKG_LOG.logmsg ('check log f_qqtyse114');
                    SELECT  CASE WHEN  STR_ALLOWT1 = 'Y' THEN
                       NVL (TRADEQTTY, 0) + NVL (T1, 0) + NVL (T2, 0)
                    ELSE  NVL (TRADEQTTY, 0) END
                      INTO   V_TOTALQTTY
                      FROM   SEMAST
                     WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                        V_TOTALQTTY := 0;
                END;
        END IF;
    PKG_LOG.logmsg ('check log f_qqtyse15');
       OPEN P_REF_CURSOR FOR SELECT NVL(V_TOTALQTTY,0) AS V_TOTALQTTY, NVL(STR_TRADINGT0, 'N') AS TRADINGT0,
        NVL(STR_ALLOWT0, 'N') AS ALLOWT0,
        NVL(V_SUM_QTT_ODMAST_PEDING,0) AS  SUM_QTT_ODMAST_PEDING  FROM DUAL;
    EXCEPTION
        WHEN OTHERS
        THEN
        PKG_LOG.logmsg ('check log f_qqtyse16');
            OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY , NVL(STR_TRADINGT0, 'N') AS TRADINGT0,
        NVL(STR_ALLOWT0, 'N') AS ALLOWT0,
        NVL(V_SUM_QTT_ODMAST_PEDING,0) AS  SUM_QTT_ODMAST_PEDING  FROM DUAL;
    END;



 PROCEDURE PROC_CHECK_QTT_HIST_ORDER
 (
     P_REF_CURSOR IN OUT PKG_REPORT.REF_CURSOR,
     P_AFACCTNO IN VARCHAR2,
     P_SYMBOL IN VARCHAR2,
     P_AFACCID IN VARCHAR2,
     P_SECID IN VARCHAR2,
     P_SETTLE_DATE IN VARCHAR2 -- NGAY THANH TOAN
 )
  IS
        V_TOTALQTTY     NUMBER:=0;
        V_PEDINGQTTY_ST NUMBER:=0;
        STR_ALLOWT12     VARCHAR2 (5);
        V_STRAFACCTID    VARCHAR2(20);
        V_SECID         VARCHAR2 (20);
        VCURRDATE       DATE;
        SUM_TRADE_T     NUMBER:=0;
        SUM_KT          NUMBER:=0;
        SUM_ST          NUMBER:=0;
        V_SETTLE_DATE DATE;
        V_SUM_QTT_ODMAST_PEDING  NUMBER:=0;
        V_PREDATE DATE;
        V_NEXTDATE DATE;
        V_COUNT NUMBER;
    BEGIN
        V_SETTLE_DATE := TRUNC(TO_DATE(P_SETTLE_DATE ,'dd/MM/yyyy'));
        -- LAY LAI NGAY THANH TOAN THUC TE
        V_SETTLE_DATE:= FUNC_GET_TRADING_DATE(V_SETTLE_DATE -2, 2);
        V_STRAFACCTID := P_AFACCID;
        V_SECID := P_SECID;





        BEGIN


         IF LENGTH (P_SYMBOL) > 0 THEN
           SELECT COUNT(0) INTO V_COUNT FROM SECURITIES_INFO A WHERE A.SYMBOL = P_SYMBOL;
           IF V_COUNT = 0 THEN
                  INSERT INTO SECURITIES_INFO (SECID, SYMBOL, TXDATE, TRADEUNIT, TRADEBUYSELL,
                     LISTINGQTTY, LISTINGSTATUS, ADJUSTQTTY, LISTINGDATE, STATUS, BASICPRICE, CEILINGPRICE,
                     FLOORPRICE, OPENPRICE, CLOSEPRICE, CURRPRICE, AVGPRICE,ALLOWT0,VOTE,ALLOWT1T2)
                     SELECT S.SECID, S.SYMBOL, S.CREATED_DATE, 1, 'N', 0, 'N', 0,
                        S.CREATED_DATE, 'N', 0, 0, 0, 0, 0, 0, 0, S.ALLOWT0,S.VOTE,S.ALLOWT1T2
                     FROM SECURITIES S WHERE S.DELETED = 0 AND S.SYMBOL = P_SYMBOL;
           END IF;
       END IF;

       IF NVL(P_SECID,0) > 0 THEN
           SELECT COUNT(0) INTO V_COUNT FROM SECURITIES_INFO A WHERE A.SECID = P_SECID;
           IF V_COUNT = 0 THEN
                  INSERT INTO SECURITIES_INFO (SECID, SYMBOL, TXDATE, TRADEUNIT, TRADEBUYSELL,
                     LISTINGQTTY, LISTINGSTATUS, ADJUSTQTTY, LISTINGDATE, STATUS, BASICPRICE, CEILINGPRICE,
                     FLOORPRICE, OPENPRICE, CLOSEPRICE, CURRPRICE, AVGPRICE,ALLOWT0,VOTE,ALLOWT1T2)
                     SELECT S.SECID, S.SYMBOL, S.CREATED_DATE, 1, 'N', 0, 'N', 0,
                        S.CREATED_DATE, 'N', 0, 0, 0, 0, 0, 0, 0, S.ALLOWT0,S.VOTE,S.ALLOWT1T2
                     FROM SECURITIES S WHERE S.DELETED = 0 AND S.SECID = P_SECID;
           END IF;
       END IF;



        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO VCURRDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';
        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_PREDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'PREDATE';
        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO V_NEXTDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'NEXTDATE';
        EXCEPTION
            WHEN OTHERS
            THEN
                 VCURRDATE :=TRUNC(SYSDATE);
        END;
-- LAY RA AFACCTID
        BEGIN

            IF LENGTH(TRIM(V_STRAFACCTID)) = 0 OR P_AFACCID IS NULL  THEN
            -- NEU CHUA CO THI MOI LAY
              SELECT AFACCTID INTO V_STRAFACCTID FROM AFMAST WHERE AFACCTNO = P_AFACCTNO AND STATUS = 2 AND DELETED = 0;
            END IF;
        EXCEPTION
            WHEN OTHERS
            THEN

                  OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY,
                     NVL(STR_ALLOWT12, 'N') AS ALLOWT1T2    FROM DUAL;
                  RETURN;
        END;

-- LAY RA MA ID MA CK
        BEGIN

        IF LENGTH(TRIM(V_SECID)) = 0 OR P_SECID IS NULL  THEN
            -- NEU CHUA CO THI MOI LAY
             SELECT SECID INTO V_SECID FROM SECURITIES_INFO WHERE SYMBOL = P_SYMBOL ;--AND STATUS = 'N';
        END IF;
        EXCEPTION
            WHEN OTHERS
            THEN
               OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY ,
                 NVL(STR_ALLOWT12, 'N') AS ALLOWT1T2  FROM DUAL;
                  RETURN;
        END;

            SELECT     ALLOWT1T2
              INTO     STR_ALLOWT12
              FROM   SECURITIES_INFO
             WHERE   SECID = V_SECID;

           IF  STR_ALLOWT12 = 'Y' THEN
                IF TRUNC(V_SETTLE_DATE) = TRUNC(VCURRDATE) THEN
                 -- NEU NGAY THANH TOAN = NGAY HIEN TAI THI SUC BAN = TRADE + T2
                      BEGIN
                         SELECT SUM(TRADEQTTY+NVL(T2,0)) INTO SUM_TRADE_T   FROM   SEMAST
                         WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                         -- LAY SO CHUNG KHOAN PHAI THANH TOAN NGAY T2 VA LOAI T0 RA
                         SELECT SUM(NVL(ST2,0)) INTO SUM_ST  FROM   SEMAST
                         WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                     EXCEPTION
                        WHEN OTHERS
                        THEN
                            SUM_TRADE_T := 0;
                            SUM_ST := 0;
                     END;
                   ELSIF TRUNC(V_SETTLE_DATE) =  TRUNC(V_NEXTDATE) THEN
                    -- NEU NGAY THANH TOAN = NGAY HIEN TAI + 1 THI SUC BAN = TRADE + T1 + T2
                      BEGIN
                         SELECT SUM(TRADEQTTY+NVL(T2,0)+ NVL(T1,0)) INTO SUM_TRADE_T   FROM   SEMAST
                         WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                         -- LAY SO CHUNG KHOAN PHAI THANH TOAN NGAY T2 VA LOAI T0 RA
                         SELECT SUM(NVL(ST2,0)+NVL(ST1,0)) INTO SUM_ST  FROM   SEMAST
                         WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                     EXCEPTION
                        WHEN OTHERS
                        THEN
                            SUM_TRADE_T := 0;
                            SUM_ST := 0;
                     END;
                    ELSE
                     -- NEU LA 1 NGAY KHAC THI LAY MOI TRADE THOI
                     BEGIN
                         SELECT SUM(TRADEQTTY) INTO SUM_TRADE_T   FROM   SEMAST
                         WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                     EXCEPTION
                        WHEN OTHERS
                        THEN
                            SUM_TRADE_T := 0;
                            SUM_ST := 0;
                     END;
                END IF;

                -- TRA RA SUC BAN
                V_TOTALQTTY := SUM_TRADE_T - SUM_ST;


               BEGIN
                -- LAY RA CCHUNG KHOAN MUA CHO DUYET O BANG ODMAST
                 IF TRUNC(V_SETTLE_DATE) = TRUNC(VCURRDATE) THEN
                    -- CHI LAY NHUNG GIAO DICH CO NGAY THANH LY  = CURR_DATE
                        SELECT SUM(ORDERQTTY) INTO V_SUM_QTT_ODMAST_PEDING FROM ODMAST WHERE
                        AFACCTID = TO_NUMBER(V_STRAFACCTID) AND SECID = TO_NUMBER(V_SECID)
                        AND ODTYPE = 'B' AND  TLTXCD = '5503' AND STATUS = 1 AND  DELETED = 0
                        AND TRUNC(TXDATE + CLEARDAY)  <= TRUNC(VCURRDATE);
                    ELSIF TRUNC(V_SETTLE_DATE) = TRUNC(V_NEXTDATE) THEN
                    -- NEU NGAY THANH TOAN = NGAY HIEN TAI + 1 THI SUC BAN = TRADE + T1 + T2
                        SELECT SUM(ORDERQTTY) INTO V_SUM_QTT_ODMAST_PEDING FROM ODMAST WHERE
                        AFACCTID = TO_NUMBER(V_STRAFACCTID) AND SECID = TO_NUMBER(V_SECID)
                        AND ODTYPE = 'B' AND  TLTXCD = '5503' AND STATUS = 1 AND  DELETED = 0
                        AND TRUNC(TXDATE + CLEARDAY)  <= TRUNC(VCURRDATE) + 1;
                    END IF;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                    V_SUM_QTT_ODMAST_PEDING := 0;
                END;

                V_TOTALQTTY := V_TOTALQTTY + NVL(V_SUM_QTT_ODMAST_PEDING,0);

            ELSE

                BEGIN
                    SELECT   NVL (TRADEQTTY, 0)
                      INTO   V_TOTALQTTY
                      FROM   SEMAST
                     WHERE   AFACCTID = V_STRAFACCTID AND SECID = V_SECID;
                EXCEPTION
                    WHEN OTHERS
                    THEN
                        V_TOTALQTTY := 0;
                END;
            END IF;

       OPEN P_REF_CURSOR FOR SELECT NVL(V_TOTALQTTY,0) AS V_TOTALQTTY,
        NVL(STR_ALLOWT12, 'N') AS ALLOWT1T2   FROM DUAL;

    EXCEPTION
        WHEN OTHERS
        THEN
            OPEN P_REF_CURSOR FOR SELECT 0 AS V_TOTALQTTY ,
             NVL(STR_ALLOWT12, 'N') AS ALLOWT1T2  FROM DUAL;
    END;



END;
/
