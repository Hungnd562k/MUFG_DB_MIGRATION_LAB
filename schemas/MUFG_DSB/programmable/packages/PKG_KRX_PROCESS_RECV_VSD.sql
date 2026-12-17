CREATE OR REPLACE PACKAGE pkg_krx_process_recv_vsd
  IS
  --
-- Version 4.1311.1
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- LinhPH   26/06/2025, Thêm hàm xử lý điện PRC_MT996
-- Duongvv   12/08/2025, Sửa hàm xử lý điện PRC_MSG_NHANCKTUNGOAI
-- Duongvv   21/08/2025, Sửa hàm xử lý điện PRC_MT506_GTTBTAMGIU_1P
-- Hungnd   05/09/2025, Sửa hàm PRC_MT542_GTTBTAMGIU insert secid vaof setran
-- LinhPH   24/10/2025, Sửa hàm PRC_MT996 thêm đoạn check V_COUNT_CA xem đã xử lý gd quyền chưa nếu có rồi sẽ bỏ qua đoạn xử lý Lưu ký
-- Hungnd   28/05/2025, Sửa hàm PRC_MT542MOST_TBCHAGESTATUS đánh đấu mô tả gd chuyển ttck là tạo từ phía vsd
--Dong m? tai kho?n (MT598O)
-- Hieudt 28/10/2025 HDB.DSB.2024HDBDSB-2768
-- Hieudt 11/11/2025 HDB.DSB.2024HDBDSB-2907,HDB.DSB.2024HDBDSB-2909
-- Hieudt 13/11/2025 HDB.DSB.2024HDBDSB-2820 SINH 2226


--Xac nh?n m? tai kho?n
PROCEDURE PRC_OPEND_ACCOUNT (
        P_CIFNO in VARCHAR2 ,
        P_TXNUM in VARCHAR2 ,
        P_AFACCTID in VARCHAR2 ,
        P_TYPE in VARCHAR2 ,
        P_SIDC in varchar2,
        P_PCOD in varchar2,
        P_RETURN OUT NUMBER
        );
--Dong m? tai kho?n
PROCEDURE PRC_CLOSE_ACCOUNT (
        P_TXNUM in VARCHAR2 ,
        P_AFACCTID in VARCHAR2 ,
        P_TYPE in VARCHAR2 ,
        P_RETURN OUT NUMBER
        );

PROCEDURE PRC_CLOSE_ACCOUNT_ALL (
    P_TXNUM in VARCHAR2 ,
    P_AFACCTID in VARCHAR2 ,
    P_TYPE in VARCHAR2 ,
    P_RETURN OUT NUMBER
);
PROCEDURE PRC_ALLOCATION_LIST_SEND(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);
PROCEDURE PRC_ACCOUNT_CHANGE (
            P_CIFNO in VARCHAR2 ,
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);

PROCEDURE PRC_LINK_ACCOUNT (
            P_TXNUM in VARCHAR2 ,
            P_AFACCTNO in VARCHAR2 ,
            P_MARKET in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);

PROCEDURE PRC_UNLINK_ACCOUNT (
            P_TXNUM in VARCHAR2 ,
            P_AFACCTNO in VARCHAR2 ,
            P_MARKET in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);

PROCEDURE PRC_OBLIGATION_CONFIRM (
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);

-- Luu ky chung khoan(MT548, MT540NE, MT544) (TLLOG- 2203)
PROCEDURE PRC_LUU_KY_CK (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );
  -- MGD NDTNN MT598/707 - tltxcd: 1111
  PROCEDURE PRC_MSG_NDTNN_CANHAN_CK (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  -- MGD NDTNN MT598/707 - tltxcd: 1112
  PROCEDURE PRC_MSG_NDTNN_TOCHUC_CK (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );
  -- Cam Co Chung Khoan
   PROCEDURE PRC_CAMCOCK_MT540MORNE (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );
  -- Cam Co Chung Khoan
  PROCEDURE PRC_CAMCOCK_MT504MORNE (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

      -- Cam Co Chung Khoan
  PROCEDURE PRC_CAMCOCK_MT540MORNE_2331 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

PROCEDURE PRC_CQSH_NDTNN (
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);
  -- GI?I TO? C?M C? CK
  PROCEDURE PRC_GIAITOACAMCOCK_MT542ACQNE (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    V_MT506_542 IN VARCHAR2 DEFAULT '',
    V_MT506_505 IN VARCHAR2 DEFAULT '',
    P_RETURN OUT NUMBER
    );

    PROCEDURE PRC_GIAITOACAMCOCK_MT505ACQNE (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    );
-- Rut ch?ng khoan (MT548, MT542WSNE) (TLLOG- 2200)
  PROCEDURE PRC_RUTCK(
    P_TXNUM IN VARCHAR2,
    P_RESULT IN VARCHAR2,
    P_DETAIL OUT VARCHAR2,
    P_RETURN  OUT NUMBER
);
--MT542STNE CHUY?N KHO?N CH?NG KHOAN
PROCEDURE PRC_CHUYENKHOAN_CK(
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    V_FLD37 IN VARCHAR2,
    P_RETURN OUT NUMBER
);
--MT542RTNE CHUY?N NH??NG QUY?N RA NGOAI
PROCEDURE PRC_REVC_MT565NE(
    P_TXNUM IN VARCHAR2,
    P_RESULT IN VARCHAR2,
    P_DETAIL OUT VARCHAR2,
    P_RETURN  OUT NUMBER
);
--MT524NE, MT542WSNE- C?m c?/ gi?i to?
 PROCEDURE PRC_TLLOG_CAMCO (
            P_TXNUM IN VARCHAR2 ,
            P_TXLXCD IN VARCHAR2,
            P_STRRESUlT IN VARCHAR2,
            P_DETAIL OUT VARCHAR2,
            P_RETURN OUT NUMBER
        );
 --Mt564 Thong bao THQ
 PROCEDURE PRC_TLLOGMT564(
 P_AUTOID IN VARCHAR2 ,
 P_RETURN OUT NUMBER
  );

 --MT565 Đặt mua quyền mua
 PROCEDURE PRC_TLTXCD_3331(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
);

--MT565NE Đăng ký chuyển đổi trái phiếu thành tiền / Giảm vốn theo nhu cầu NĐT
   PROCEDURE PRC_TLTXCD_3394(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
);

--MT565NE Đặt mua quyền mua
   PROCEDURE PRC_TLTXCD_3343(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
);

PROCEDURE PRC_MT544_XNHANVSD (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
);
 --MT508(c?) MT542(M?i) Thong bao thay d?i lo?i ck
 PROCEDURE PRC_TLLOG_MT508 (
            P_AUTOID IN VARCHAR2 ,
            P_RETURN OUT NUMBER
);

PROCEDURE PRC_MSG_KIQUY_5511 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );


PROCEDURE PRC_MSG_KIQUY_5512 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

PROCEDURE PRC_MSG_KIQUY_5513 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_RUTCK_2211 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_XNGD_5515 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_TCXNGD_5516 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_HUYMSGD_1129 (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_PHONGTOACK_YCAUTAMGIU (
        V_TRANID IN NUMBER,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_GIAITOACK_GTOATAMGIU (
        V_TRANID IN NUMBER,
        P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MSG_GIAITOACK_GTOATAMGIU_1PHAN (
        V_TRANID IN NUMBER,
        P_RETURN OUT NUMBER
  );
   PROCEDURE PRC_MSG_NHANCKTUNGOAI (
        V_TRANID IN NUMBER,
        V_RESULT IN VARCHAR2,
        V_TLTXCD IN VARCHAR2,
        P_RETURN OUT NUMBER
  );
  PROCEDURE PRC_MSG_548_PHANHOI505_GIAITOA_1P (
        V_AUTOID IN NUMBER,
        V_RESULT IN VARCHAR2,
        P_RETURN OUT NUMBER
  );
  PROCEDURE PRC_MT542_GTTBTAMGIU (
        V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
  );
  PROCEDURE PRC_MT506_GTTBTAMGIU_1P (
        V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_MT505_GTTBTAMGIU_1P (
        V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
  );

  PROCEDURE PRC_TRANSRIGHTOFFOUTWARD(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);

PROCEDURE PRC_TRANSRIGHTOFFINWARD(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
);
PROCEDURE PRC_504_PHONGTOA (
        V_VSDREFNUM IN VARCHAR2,
            P_RETURN OUT NUMBER
  );
  PROCEDURE PRC_MT548_GIAITOATUDONG (
        V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
  );
   PROCEDURE PRC_MT546_GIAITOATUDONG (
        V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
  );
  PROCEDURE PRC_MT542MOST_TBCHAGESTATUS (
        V_AUTOID IN NUMBER,
        P_RETURN OUT NUMBER
  );
  /*PROCEDURE PRC_MT501REGI (
        V_AUTOID IN NUMBER,
        P_RETURN OUT NUMBER
  );*/

  PROCEDURE PRC_MT996 (
    V_AUTOID  IN NUMBER,
    P_RETURN OUT NUMBER
  );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_process_recv_vsd
IS
--
-- Version 4.1311.1
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- LinhPH   26/06/2025, Thêm hàm xử lý điện PRC_MT996
-- Duongvv   12/08/2025, Sửa hàm xử lý điện PRC_MSG_NHANCKTUNGOAI
-- Duongvv   21/08/2025, Sửa hàm xử lý điện PRC_MT506_GTTBTAMGIU_1P
-- Hungnd   05/09/2025, Sửa hàm PRC_MT542_GTTBTAMGIU insert secid vaof setran
-- LinhPH   24/10/2025, Sửa hàm PRC_MT996 thêm đoạn check V_COUNT_CA xem đã xử lý gd quyền chưa nếu có rồi sẽ bỏ qua đoạn xử lý Lưu ký
-- Hungnd   28/05/2025, Sửa hàm PRC_MT542MOST_TBCHAGESTATUS đánh đấu mô tả gd chuyển ttck là tạo từ phía vsd
--Dong m? tai kho?n (MT598O)
-- Hieudt 28/10/2025 HDB.DSB.2024HDBDSB-2768
-- Hieudt 11/11/2025 HDB.DSB.2024HDBDSB-2907
-- Hieudt 13/11/2025 HDB.DSB.2024HDBDSB-2820 SINH 2226
-- LinhPH 20/11/2025 Sửa hàm PRC_MT996 sinh gd CATRAN 3373

PROCEDURE PRC_OPEND_ACCOUNT (
            P_CIFNO in VARCHAR2 ,
            P_TXNUM in VARCHAR2 ,
            P_AFACCTID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_SIDC in varchar2,
            P_PCOD in varchar2,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;
        V_IS_SEND_OPEN_TPRL VARCHAR(2 CHAR);
         V_END_DATE_TPRL VARCHAR(20);
         V_COUNT_LOOP NUMBER;
         V_CFTRAN_SEQ NUMBER;
         V_TRAGCODE VARCHAR2(50);
         V_TRAGDATE DATE;

         V_NUM_RETURN_TPRL NUMBER;
         V_CHARO3 VARCHAR(20);
         V_MARKET VARCHAR(10);
         V_AFACCTNO  VARCHAR(20);
         V_INVESTORID  VARCHAR(20);
         V_TLID VARCHAR(30);
         V_CREATED_BY VARCHAR(30);
         V_BUSDATE DATE;
         V_BRID VARCHAR(30);

        BEGIN
        P_RETURN := 0;
        --PKG_LOG.LOGMSG('PRC_OPEND_ACCOUNT_ P_CIFNO = '||P_CIFNO||', P_TXNUM = '||P_TXNUM||', P_AFACCTID = '||P_AFACCTID || ', P_TYPE= '||P_TYPE||', P_SIDC = '||P_SIDC||', P_PCOD = '||P_PCOD);
        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            SELECT f_busdate into V_BUSDATE from dual;
            select COUNT(1) into V_COUNT from KRX_VSD_AFCONFIRM A WHERE A.CIFNO = P_CIFNO;
            if V_COUNT = 0 then
                INSERT INTO KRX_VSD_AFCONFIRM ( CIFNO,  SIDN, PCOD )
                VALUES   ( P_CIFNO, P_SIDC, P_PCOD);
            end if;


            SELECT COUNT(*) INTO V_COUNT FROM AFMAST A WHERE  A.STATUS in (1,2,6) AND A.afacctid =  P_AFACCTID;
            if V_COUNT > 0 then
                SELECT NVL(A.IS_SEND_OPEN_TPRL,'N') INTO V_IS_SEND_OPEN_TPRL  FROM AFMAST A WHERE  A.STATUS in (1,2,6) AND A.afacctid =  P_AFACCTID;
                 if (V_IS_SEND_OPEN_TPRL = 'Y') THEN

                 --20250403 hungtd sua luong mo tai khoan


                /*    SELECT CFTRAN_SEQ.NEXTVAL INTO V_CFTRAN_SEQ FROM DUAL;

                   INSERT INTO CFTRAN (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE,STATUS, OVRSTS, BRID, TLID, AFACCTID,TXDESC, DELETED, CREATED_BY, CREATED_DATE)
                    SELECT V_CFTRAN_SEQ, f_busdate, CFTRAN_TXNUM_SEQ.NEXTVAL, '1114', f_busdate, 1, A.OVRSTS, A.BRID , A.TLID, A.AFACCTID, 'Dang ky giao d?ch TPRL', 0, A.CREATED_BY, f_busdate FROM cftran A
                                                    WHERE A.TRANID = P_TXNUM;

                    SELECT to_char(A.END_DATE_TPRL, 'DD/MM/YYYY') INTO V_END_DATE_TPRL FROM AFMAST A WHERE A.AFACCTID = P_AFACCTID;

                    INSERT INTO CFCHANGE(CFCHID, TRANID, ROWCHG, OLDVAL, NEWVAL, DELETED, CREATED_BY, CREATED_DATE, ROWNAME)
                    SELECT CFCHANGE_SEQ.NEXTVAL, V_CFTRAN_SEQ, 'END_DATE_TPRL', NULL, V_END_DATE_TPRL, 0, A.TLID, f_busdate, 'END_DATE_TPRL' FROM cftran A
                    WHERE A.TRANID = P_TXNUM;*/

                    PKG_KRX_TPRL_VSDC.PROC_OPEN_TPRL_ACCOUNT(P_RETURN=> V_NUM_RETURN_TPRL, P_TRANID=> P_TXNUM);

                END if;
            end if;

            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE AFMAST SET STATUS = '2' WHERE AFACCTID = P_AFACCTID AND STATUS = '6';

            -- 20250226 duongvv xly update thêm trandingcode,trandingdate vào cfmast
           SELECT COUNT(0) INTO V_COUNT FROM CFMAST WHERE CIFNO = P_CIFNO AND DELETED = 0 AND TRIM(tradingcode) IS NOT NULL OR TRIM(tradingcode) <> '';
           IF (V_COUNT = 0) THEN
                 SELECT tradingcode,tradingdate INTO V_TRAGCODE,V_TRAGDATE FROM AFMAST WHERE CIFNO = P_CIFNO AND DELETED = 0;
                 UPDATE CFMAST SET tradingcode = V_TRAGCODE,tradingdate = V_TRAGDATE WHERE CIFNO = P_CIFNO AND DELETED = 0;
           END IF;

           -- 20250515 duongvv xly nếu mà liên kết tk thì xly sinh gd vào bảng accountlinkreq,cftran
           SELECT CHAR03,TLID,CREATED_BY,BRID INTO V_CHARO3,V_TLID,V_CREATED_BY,V_BRID FROM CFTRAN WHERE TRANID = P_TXNUM AND DELETED = 0;
           IF V_CHARO3 IS NOT NULL THEN -- nếu có dlieu thì sẽ xly còn ko thì ko làm gì cả
                SELECT AF.AFACCTNO, KRX.SIDN
                INTO V_AFACCTNO,V_INVESTORID
                FROM CFMAST CF, AFMAST AF, KRX_VSD_AFCONFIRM KRX
                WHERE AF.AFACCTID = P_AFACCTID AND CF.DELETED = 0 AND AF.DELETED = 0
                AND CF.CIFNO = AF.CIFNO AND CF.CIFNO = KRX.CIFNO(+) AND CF.STATUS = 'A'
                AND AF.STATUS = 2;
                v_count := REGEXP_COUNT(V_CHARO3, '[^,]+');
                FOR i IN 1..v_count LOOP
                    -- Tách từng phần tử từ chuỗi
                    V_MARKET := TRIM(REGEXP_SUBSTR(V_CHARO3, '[^,]+', 1, i));

                    INSERT INTO accountlinkreq (ID,AFACCTNO,TRADINGACCOUNT,CLEARINGACCOUNT,INVESTORID,MARKET,STATUS,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE)
                    VALUES (accountlinkreq_seq.NEXTVAL,V_AFACCTNO,V_AFACCTNO,V_AFACCTNO,V_INVESTORID,V_MARKET,'N',0,V_CREATED_BY,V_BUSDATE,NULL,NULL);

                    INSERT INTO CFTRAN (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKID, AFACCTID, TXDESC,DELETED, CREATED_BY, CREATED_DATE, CHAR01)
                    VALUES (CFTRAN_SEQ.NEXTVAL,V_BUSDATE,'CIF.'||CFTRAN_TXNUM_SEQ.NEXTVAL,'1123',V_BUSDATE,1,0,V_BRID,V_TLID,V_TLID,P_AFACCTID,'Liên kết tài khoản: '||V_AFACCTNO,0,V_CREATED_BY,V_BUSDATE,V_MARKET);

                END LOOP;
           END IF;

        ELSIF P_TYPE = 'N' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE AFMAST SET STATUS = '5' WHERE AFACCTID = P_AFACCTID AND STATUS = '6';
        ELSIF P_TYPE = 'R' THEN --Di?n NAK
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE AFMAST SET STATUS = '5' WHERE AFACCTID = P_AFACCTID AND STATUS = '6';
        END IF;
        --PKG_LOG.LOGMSG('PRC_OPEND_ACCOUNT_P_RETURN = '||P_RETURN);

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

--Dong m? tai kho?n (MT598)
PROCEDURE PRC_CLOSE_ACCOUNT (
    P_TXNUM in VARCHAR2,
    P_AFACCTID in VARCHAR2 ,
    P_TYPE in VARCHAR2 ,
    P_RETURN OUT NUMBER
)
IS
V_COUNT number;

BEGIN
P_RETURN := 0;

       IF P_TYPE = 'N' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE AFMAST SET STATUS = '2' WHERE AFACCTID = P_AFACCTID AND STATUS = '3';
        ELSIF P_TYPE = 'R' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE AFMAST SET STATUS = '2' WHERE AFACCTID = P_AFACCTID AND STATUS = '3';
        END IF;

EXCEPTION WHEN OTHERS  THEN
   ROLLBACK ;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     COMMIT;
    P_RETURN:=-1;
END ;

--Dong m? tai kho?n (MT598C_ALL)
PROCEDURE PRC_CLOSE_ACCOUNT_ALL (
    P_TXNUM in VARCHAR2,
    P_AFACCTID in VARCHAR2 ,
    P_TYPE in VARCHAR2 ,
    P_RETURN OUT NUMBER
)
IS
V_COUNT number;
V_COUNT_EXIST number;
V_SQL VARCHAR2(1000);

BEGIN
P_RETURN := 0;
        /*V_SQL := 'SELECT CFTRAN_SEQ.NEXTVAL, TO_DATE(''' || F_BUSDATE || ''',''DD/MM/YYYY''), CFTRAN_TXNUM_SEQ.NEXTVAL, ''1107'', TO_DATE(''' || F_BUSDATE || ''',''DD/MM/YYYY''),
                                       ''1'', ''0'', BRID, TLID, NULL, AFACCTID, '||P_TXNUM||', ''0'', ''Hoan t?t yeu c?u dong tai kho?n'', CREATED_BY, TO_DATE(''' || F_BUSDATE || ''',''DD/MM/YYYY'') FROM CFTRAN
                                       WHERE DELETED = 0 AND TRANID = '||P_TXNUM||'' ;*/
        --pkg_log.LOGMSG('MT598C_ALL SQL: ' || V_SQL);

        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            SELECT COUNT(0) INTO V_COUNT FROM CFTRAN WHERE TRANID = P_TXNUM;
            SELECT COUNT(0) INTO V_COUNT_EXIST FROM CFTRAN WHERE REFTRANID = P_TXNUM;
            IF V_COUNT > 0 AND V_COUNT_EXIST = 0 THEN
                INSERT INTO CFTRAN (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CHKGRPID, AFACCTID, REFTRANID, TXDESC,
                                       DELETED, CREATED_BY, CREATED_DATE)
                                       SELECT CFTRAN_SEQ.NEXTVAL, TO_DATE('' || F_BUSDATE || '','DD/MM/RRRR'), CFTRAN_TXNUM_SEQ.NEXTVAL, '1107', TO_DATE('' || F_BUSDATE || '','DD/MM/RRRR'),
                                       '1', '0', BRID, TLID, NULL, AFACCTID, P_TXNUM, 'Hoan tất yêu cầu đóng tài khoản', '0', CREATED_BY, TO_DATE('' || F_BUSDATE || '','DD/MM/RRRR') FROM CFTRAN
                                       WHERE DELETED = 0 AND TRANID = P_TXNUM;
            END IF;
            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            --UPDATE AFMAST SET STATUS = '4' WHERE AFACCTID = P_AFACCTID AND STATUS = '3';
        END IF;


EXCEPTION WHEN OTHERS  THEN
   ROLLBACK ;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     COMMIT;
    P_RETURN:=-1;
END ;

--Xac nh?n ch?t danh sach THQ (MT595CF)
PROCEDURE PRC_ALLOCATION_LIST_SEND(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;
        V_COUNT_EXIST number;
        V_SYMBOL VARCHAR2(100);

        BEGIN
        P_RETURN := 0;
        /*IF P_TYPE = 'A' THEN -- Di?n xac nh?n
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE CAMAST SET STATUS = '03' WHERE CAID = P_CAID AND STATUS = '02';*/

        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE CAMAST SET STATUS = '03' WHERE CAID = P_CAID AND STATUS = '02';
        --ELSIF P_TYPE = 'N' THEN --Di?n t? ch?i
            --UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
        --ELSIF P_TYPE = 'R' THEN --Di?n NAK
            /*SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TRANID = P_TXNUM;
            SELECT COUNT(0) INTO V_COUNT_EXIST FROM CATRAN WHERE REFTRANID = P_TXNUM;
            IF V_COUNT > 0 AND V_COUNT_EXIST = 0 THEN
                SELECT SYMBOL INTO V_SYMBOL FROM CATRAN WHERE DELETED = 0 AND TRANID = P_TXNUM;
                INSERT INTO CATRAN (TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, SECID, SYMBOL, STATUS, OVRSTS, BRID, TLID, CHKGRPID, CAID, REFTRANID, TXDESC,
                                       DELETED, CREATED_BY, CREATED_DATE)
                                       SELECT CATRAN_SEQ.NEXTVAL, TO_DATE('' || F_BUSDATE || '','DD/MM/YYYY'), CATRAN_TXNUM_SEQ.NEXTVAL, '3390', TO_DATE('' || F_BUSDATE || '','DD/MM/YYYY'),SECID, SYMBOL,
                                       '1', '0', BRID, TLID, NULL, P_CAID, P_TXNUM, 'Hoan t?t ch?t phan b? th? cong[: ' || P_CAID || '-' || V_SYMBOL || ']', '0', CREATED_BY, TO_DATE('' || F_BUSDATE || '','DD/MM/YYYY') FROM CATRAN
                                       WHERE DELETED = 0 AND TRANID = P_TXNUM;
            END IF;*/

            --UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            --UPDATE CAMAST SET STATUS = '03' WHERE TRANID = P_TXNUM AND STATUS = '02';
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

--S?a thong tin tai kho?n (MT598/707)
PROCEDURE PRC_ACCOUNT_CHANGE (
            P_CIFNO in VARCHAR2 ,
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;
        V_COUNT_EXIST number;
        V_SQL_UPD_TPRL varchar(2000);
        V_SQL varchar(5000);

        V_EMAIL varchar(200) := NULL;
        V_IDCARDNO varchar(200) := NULL;
        V_PASSWORD varchar(200);
        V_CIFTYPE varchar(200);
        V_OPENBRID varchar(200);
        V_FULLNAME varchar(200);
        V_TRADINGONLINE varchar(200);

        BEGIN
        P_RETURN := 0;
        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            FOR V IN (SELECT * FROM cfchange WHERE TRANID = P_TXNUM)
        LOOP
            IF (V.ROWCHG = 'SHORTNAME' ) THEN
                V_SQL_UPD_TPRL :=  'SHORTNAME =''' || V.NEWVAL ||' '',';
            elsif (V.ROWCHG = 'FULLNAME') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'FULLNAME = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'TRADINGNAME') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'TRADINGNAME = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'ADDRESS') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'ADDRESS  = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'POSTCODE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'POSTCODE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'PROVINCE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'PROVINCE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'TAXCODE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'TAXCODE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'PHONE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'PHONE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'FAX') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'FAX = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'EMAIL') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'EMAIL = ''' ||V.NEWVAL || ''',' ;
                V_EMAIL := V.NEWVAL;
            elsif (V.ROWCHG = 'IDCARDNO') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'IDCARDNO = ''' ||V.NEWVAL || ''',' ;
                V_IDCARDNO := V.NEWVAL;
            elsif (V.ROWCHG = 'IDCARDISSUER') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'IDCARDISSUER = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'TRADINGCODE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'TRADINGCODE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'CIFTYPE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'CIFTYPE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'BRID') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'BRID = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'DORF') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'DORF = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'COUNTRY') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'COUNTRY = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'IDTYPE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'IDTYPE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'LISENCESTS') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'LISENCESTS = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'SURVEILLANCE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'SURVEILLANCE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'IDCARDDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'IDCARDDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'IDCARDDUEDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'IDCARDDUEDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'CELLPHONE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'CELLPHONE = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'CONTACTS') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'CONTACTS = ''' ||V.NEWVAL || ''',' ;
            elsif (V.ROWCHG = 'SEX') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'SEX = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'MARITALSTATUS') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'MARITALSTATUS = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'EDUCATION') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'EDUCATION = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'OCCUPATION') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'OCCUPATION = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'RESIDENT') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'RESIDENT = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'DOB') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'DOB = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),'  ;
            elsif (V.ROWCHG = 'CAPITAL') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'CAPITAL = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPCIFNO') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPCIFNO = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPNAME') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPNAME = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPIDCARDNO') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPIDCARDNO = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPIDCARDISSUER') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPIDCARDISSUER = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPPOSITION') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPPOSITION = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'AUTHNUMBER') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'AUTHNUMBER = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'REPIDCARDDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPIDCARDDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'REPIDCARDDUEDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'REPIDCARDDUEDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'SHAREHOLDERDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'SHAREHOLDERDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'CAPITALFINISH') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'CAPITALFINISH = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'AUTHDUEDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'AUTHDUEDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'LASTISSUERDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'LASTISSUERDATE = TO_DATE(SUBSTR(''' ||V.NEWVAL || ''',0,10),''dd/MM/yyyy''),' ;
            elsif (V.ROWCHG = 'OCNO') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'OCNO = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'ACTIVETIME') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'ACTIVETIME = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'OCISSUER') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'OCISSUER = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'FMCIFNO') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'FMCIFNO = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'FUNDTYPE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'FUNDTYPE = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'FUNDSCOPE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'FUNDSCOPE = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'INVESTCRITERIA') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'INVESTCRITERIA = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'BUSINESSLINE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'BUSINESSLINE = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'INVESTSCALE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'INVESTSCALE = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'OCDATE') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'OCDATE = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'BROKERID') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'BROKERID = ''' ||V.NEWVAL||''','  ;
            elsif (V.ROWCHG = 'ISSUEDBYMST') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'ISSUEDBYMST = ''' ||V.NEWVAL||''',' ;
            elsif (V.ROWCHG = 'NOTES') THEN
                V_SQL_UPD_TPRL := V_SQL_UPD_TPRL || 'NOTES = ''' ||V.NEWVAL||''','  ;
            END IF;
            V_SQL_UPD_TPRL := REPLACE(V_SQL_UPD_TPRL,', WHERE', 'WHERE');

        End LOOP;
        V_SQL := 'UPDATE CFMAST A SET ' || V_SQL_UPD_TPRL ||' A.MODIFIED_DATE = SYSDATE WHERE CIFNO = '|| P_CIFNO ;
        pkg_log.LOGMSG('HIEU_DEV_2_' || V_SQL);
        EXECUTE IMMEDIATE V_SQL;

            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';

            --pkg_log.LOGMSG('LINHPH_DEV_3_P_TXNUM = ' || P_TXNUM);

            --LinhPH_20240102_thêm phần xử lý dữ liệu của VPB
            SELECT COUNT(1) INTO V_COUNT_EXIST FROM CFCHANGE WHERE TRANID = P_TXNUM AND DELETED = 0;
            IF V_COUNT_EXIST > 0 THEN
                PKG_CFAUTH.PROC_CFAUTH_APPROVE(P_CIFNO,'VSD',F_BUSDATE,P_RETURN);
                PKG_CFSIGN.PROC_CFSIGN_APPROVE(P_CIFNO,'VSD',F_BUSDATE,P_RETURN);
            END IF;

            SELECT A.CIFTYPE ,A.OPENBRID,A.FULLNAME,A.TRADINGONLINE INTO V_CIFTYPE, V_OPENBRID, V_FULLNAME, V_TRADINGONLINE FROM CFMAST A WHERE A.CIFNO = P_CIFNO;
            IF V_IDCARDNO = NULL THEN
                SELECT A.IDCARDNO INTO V_IDCARDNO FROM CFMAST A WHERE A.CIFNO = P_CIFNO;
            END IF;
            IF V_EMAIL = NULL THEN
                SELECT A.EMAIL INTO V_EMAIL FROM CFMAST A WHERE A.CIFNO = P_CIFNO;
            END IF;
            SELECT A.CHAR01 INTO V_PASSWORD FROM CFTRAN A WHERE A.TRANID = P_TXNUM;

            PKG_OL_CFMAST.PRC_CREATE_USERONLINE(V_EMAIL,P_CIFNO,V_PASSWORD,V_FULLNAME,V_OPENBRID,'1113','VSD',F_BUSDATE,P_RETURN,'E',V_IDCARDNO);

        ELSIF P_TYPE = 'N' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
        ELSIF P_TYPE = 'R' THEN --Di?n NAK
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

--Lien k?t tai kho?n (MT598/702)
PROCEDURE PRC_LINK_ACCOUNT (
            P_TXNUM in VARCHAR2 ,
            P_AFACCTNO in VARCHAR2 ,
            P_MARKET in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;

        BEGIN
        P_RETURN := 0;
        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'A' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'N';
        ELSIF P_TYPE = 'N' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'D' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'N';
        ELSIF P_TYPE = 'R' THEN --Di?n NAK
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'D' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'N';
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

PROCEDURE PRC_CQSH_NDTNN (
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
)
IS
BEGIN
    IF p_type = 'Y' THEN
        UPDATE cftran SET status = 2 WHERE tranid = p_txnum;
    ELSE
        UPDATE cftran SET status = 4 WHERE tranid = p_txnum;
    END IF;
EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
END;

--H?y lien k?t tai kho?n (MT598/702)
PROCEDURE PRC_UNLINK_ACCOUNT (
            P_TXNUM in VARCHAR2 ,
            P_AFACCTNO in VARCHAR2 ,
            P_MARKET in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;

        BEGIN
        P_RETURN := 0;
        IF P_TYPE = 'Y' THEN -- Di?n xac nh?n
            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'C' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'P';
        ELSIF P_TYPE = 'N' THEN --Di?n t? ch?i
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'A' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'P';
        ELSIF P_TYPE = 'R' THEN --Di?n NAK
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE ACCOUNTLINKREQ SET STATUS = 'A' WHERE AFACCTNO = P_AFACCTNO AND MARKET = P_MARKET AND STATUS = 'P';
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

--Xac nh?n ngh?a v? ky qu? (MT598/904)
PROCEDURE PRC_OBLIGATION_CONFIRM (
            P_TXNUM in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS

        BEGIN
         P_RETURN := 0;
        IF P_TYPE = 'A' THEN -- Di?n xac nh?n
            UPDATE CSTRAN SET STATUS = '3' WHERE TRANID = P_TXNUM ;
        ELSIF P_TYPE = 'R' THEN --Di?n t? ch?i
            UPDATE CSTRAN SET STATUS = '4' WHERE TRANID = P_TXNUM ;
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;


-- Luu ky chung khoan(MT548, MT540NE, MT544) (TLLOG- 2203)
PROCEDURE PRC_LUU_KY_CK (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE,'DD/MM/RRRR');
    V_TXDESC VARCHAR(400);
    V_AFACCTNO VARCHAR(20);
    V_SYMBOL VARCHAR2(20);
    V_TXTYPE VARCHAR(10);
    V_DETAIL VARCHAR2(2);
    V_TLID NUMBER;
    V_SETRANID NUMBER;
    V_TRADEQTTY NUMBER;
    V_RESTRICTEDQTTY NUMBER;
    V_COSPRICE      NUMBER;
    V_SEACCTID  NUMBER;
    V_COSEACCTID  NUMBER;
    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
    SELECT AF.AFACCTNO,S.SYMBOL,SE.DETAIL,SE.QUANTITY,SE.RESTRICTEDQTTY,SE.COSTPRICE,SE.TLID,SE.TXTYPE,SE.SEACCTID,SE.CO_SEACCTID
    INTO V_AFACCTNO,V_SYMBOL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,V_COSPRICE,V_TLID,V_TXTYPE,V_SEACCTID,V_COSEACCTID
    FROM SETRAN SE, AFMAST AF, SECURITIES S WHERE SE.TRANID = V_TRANID AND SE.AFACCTID = AF.AFACCTID AND SE.SECID = S.SECID;

    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
    IF V_RESULT IN ('N', 'R') THEN
        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2204';
          PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,NULL,NULL,NULL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,
          V_COSPRICE,NULL,V_TLID,'2204',1,V_TXDESC,V_TXTYPE,V_SEACCTID,V_COSEACCTID);
    ELSIF V_RESULT = 'Y' THEN
        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2205';
        PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,NULL,NULL,NULL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,
            V_COSPRICE,NULL,V_TLID,'2205',1,V_TXDESC,V_TXTYPE,V_SEACCTID,V_COSEACCTID);
    END IF;
EXCEPTION WHEN OTHERS THEN
    ROLLBACK ;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    P_RETURN:=-1;
END ;
-- MGD NDTNN MT598/707
  PROCEDURE PRC_MSG_NDTNN_CANHAN_CK (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    P_ID NUMBER(20) := 0; P_FULLNAME VARCHAR2(200); P_SEX VARCHAR2(5); P_DOB DATE; P_POD VARCHAR2(200); P_NATIONALY VARCHAR2(200); P_ADDRESS VARCHAR2(200);
                                       P_TEL VARCHAR2(100); P_FAX VARCHAR2(200); P_CARDTYPE VARCHAR2(20); P_CARDNO VARCHAR2(200); P_CARDDATE DATE; P_CARDISSUER VARCHAR2(200);
                                       P_EXPIRYDATE DATE; P_MICODE VARCHAR2(200); P_NOTE VARCHAR2(200); P_TRADINGCODE VARCHAR2(200); P_TRANSTYPE VARCHAR2(10);
                                       P_STATUS NUMBER(2); P_CREATED_BY VARCHAR2(200); P_CREATED_DATE DATE; P_MODIFIED_BY VARCHAR2(200);
                                       P_MODIFIED_DATE DATE; P_DELETED NUMBER(1); P_BRID VARCHAR2(10); P_VSDLOCATION VARCHAR2(5); P_TAXCODE VARCHAR2(20);
                                       P_EMAIL VARCHAR2(50); P_CIFNO NUMBER; P_TRANID NUMBER;


    V_REFAUTOID NUMBER := 0;
    V_TRANID_CFTRAN NUMBER;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_CANHAN_ID NUMBER;
    V_COUNT NUMBER := 0;
    V_BUSDATE VARCHAR(50);


    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
            PKG_LOG.LOGMSGALL(' DUONGVV CHECK12:' ||  V_RESULT || '- V_TRANID -' || V_TRANID) ;

        IF V_RESULT = 'A' THEN -- ĐIện ACK
            SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'A';
        ELSIF V_RESULT = 'R' THEN --Điện NAK
            SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'R';
            UPDATE NDTNN_CANHAN_TRANS SET STATUS = '4' WHERE ID =  V_TRANID;
            SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_CANHAN_TRANS S WHERE S.ID = V_TRANID;
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = V_TRANID_CFTRAN;
        ELSIF V_RESULT = 'N' THEN --Điện Lỗi
            SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'N' AND S.TXSTATUS = '1';

            UPDATE NDTNN_CANHAN_TRANS SET STATUS = '4' WHERE ID =  V_TRANID;
            SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_CANHAN_TRANS S WHERE S.ID = V_TRANID;
            UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = V_TRANID_CFTRAN;
        ELSIF V_RESULT = 'Y' THEN --Điện xác nhận
            select f_busdate into V_BUSDATE from dual;
            SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'Y' AND S.TXSTATUS = '1';

            UPDATE NDTNN_CANHAN_TRANS SET STATUS = '2' WHERE ID =  V_TRANID;
            SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_CANHAN_TRANS S WHERE S.ID = V_TRANID;
            UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = V_TRANID_CFTRAN;

            SELECT LI.FLD41,LI.FLD42,LI.FLD43,ND.CIFNO,ND.ID INTO V_SIDN,V_PCOD,V_TRAC,V_CIFNO,V_NDTNN_CANHAN_ID FROM KRX_STPLOGIN LI
            INNER JOIN KRX_STPLOGOUT LO ON LI.REFAUTOID = LO.AUTOID
            INNER JOIN NDTNN_CANHAN_TRANS ND ON LO.TXNUM = ND.ID
            WHERE LI.TXNUM = V_TRANID AND LI.FLD01 = 'Y' AND LI.TXSTATUS = '1';
            SELECT COUNT(0) INTO V_COUNT FROM KRX_VSD_AFCONFIRM WHERE CIFNO = V_CIFNO;
            IF V_COUNT = 0 THEN
                INSERT INTO KRX_VSD_AFCONFIRM(CIFNO,SIDN,PCOD) VALUES (V_CIFNO,V_SIDN,V_PCOD);
            ELSIF V_COUNT > 0 THEN
                UPDATE KRX_VSD_AFCONFIRM SET SIDN = V_SIDN, PCOD = V_PCOD WHERE CIFNO = V_CIFNO;
            END IF;

            UPDATE CFMAST SET TRADINGCODE = V_TRAC,TRADINGDATE = V_BUSDATE WHERE CIFNO = V_CIFNO;
        END IF;
        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_NDTNN_TOCHUC_CK (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    P_ID NUMBER(20) := 0; P_FULLNAME VARCHAR2(200); P_BUSINESSNO VARCHAR2(200); P_BUSINESSDATE DATE; P_NATIONALY VARCHAR2(200); P_ADDRESS VARCHAR2(200);
                                       P_FTYPE VARCHAR2(10);P_ACCTYPE VARCHAR2(10); P_BPLAN VARCHAR2(10); P_IVPP VARCHAR2(20);P_MICODE VARCHAR2(200);P_NOTE VARCHAR2(200);
                                       P_TRADINGCODE VARCHAR2(200);P_TRANSTYPE VARCHAR2(10);P_STATUS NUMBER(2); P_CREATED_BY VARCHAR2(200); P_CREATED_DATE DATE; P_MODIFIED_BY VARCHAR2(200);
                                       P_MODIFIED_DATE DATE; P_DELETED NUMBER(1); P_BRID VARCHAR2(10); P_VSDLOCATION VARCHAR2(5);P_CIFNO NUMBER;P_TRANID NUMBER; P_TAXCODE VARCHAR2(20);
                                       P_EMAIL VARCHAR2(50); P_TEL VARCHAR2(100); P_IDCARDISSUER VARCHAR2(50); P_IDTYPE VARCHAR2(20);
                                        P_IDCARDDATE DATE; P_IDCARDNO VARCHAR2(50);


    V_REFAUTOID NUMBER := 0;
    V_TRANID_CFTRAN NUMBER;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID NUMBER;
    V_COUNT NUMBER := 0;
    V_BUSDATE VARCHAR(50) := '';


    BEGIN
    P_RETURN := 0;
    pkg_log.LOGMSG('HIHAABCD 12 V_RESULT:' || V_RESULT);
    --LAY THONG TIN GIAO DICH

         IF V_RESULT = 'A' THEN -- ĐIện ACK
                    SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'A';
            UPDATE KRX_STPLOGOUT SET TXSTATUS = '31' WHERE AUTOID =  V_REFAUTOID;
        ELSIF V_RESULT = 'R' THEN --Điện NAK
                    SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'R' AND S.TXSTATUS = '1';

            UPDATE KRX_STPLOGOUT SET TXSTATUS = '32' WHERE AUTOID =  V_REFAUTOID;
            UPDATE NDTNN_TOCHUC_TRANS SET STATUS = '4' WHERE ID =  V_TRANID;
              SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_TOCHUC_TRANS S WHERE S.ID = V_TRANID;
             UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = V_TRANID_CFTRAN;
        ELSIF V_RESULT = 'N' THEN --Điện Lỗi
                    SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'N' AND S.TXSTATUS = '1';

            UPDATE KRX_STPLOGOUT SET TXSTATUS = '33' WHERE AUTOID =  V_REFAUTOID;
            UPDATE NDTNN_TOCHUC_TRANS SET STATUS = '4' WHERE ID =  V_TRANID;
              SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_TOCHUC_TRANS S WHERE S.ID = V_TRANID;
             UPDATE CFTRAN SET STATUS = '4' WHERE TRANID = V_TRANID_CFTRAN;
        ELSIF V_RESULT = 'Y' THEN --Điện xác nhận

        select f_busdate into V_BUSDATE from dual;
            SELECT REFAUTOID INTO V_REFAUTOID FROM KRX_STPLOGIN S WHERE S.TXNUM = V_TRANID AND FLD01 = 'Y';

            UPDATE KRX_STPLOGOUT SET TXSTATUS = '30' WHERE AUTOID =  V_REFAUTOID;

            UPDATE NDTNN_TOCHUC_TRANS SET STATUS = '2' WHERE ID =  V_TRANID;
            UPDATE NDTNN_TOCHUC SET STATUS = '2' WHERE ID =  V_TRANID;

            SELECT TRANID  INTO V_TRANID_CFTRAN FROM NDTNN_TOCHUC_TRANS S WHERE S.ID = V_TRANID;
             UPDATE CFTRAN SET STATUS = '2' WHERE TRANID = V_TRANID_CFTRAN;

             SELECT LI.FLD41,LI.FLD42,LI.FLD43,ND.CIFNO,ND.ID INTO V_SIDN,V_PCOD,V_TRAC,V_CIFNO,V_NDTNN_TOCHUC_ID FROM KRX_STPLOGIN LI
            INNER JOIN KRX_STPLOGOUT LO ON LI.REFAUTOID = LO.AUTOID
             INNER JOIN NDTNN_TOCHUC_TRANS ND ON LO.TXNUM = ND.ID
            WHERE LI.TXNUM = V_TRANID AND LI.FLD01 = 'Y' AND LI.TXSTATUS = '1';
            SELECT COUNT(0) INTO V_COUNT FROM KRX_VSD_AFCONFIRM WHERE CIFNO = V_CIFNO;
            IF V_COUNT = 0 THEN

                INSERT INTO KRX_VSD_AFCONFIRM(CIFNO,SIDN,PCOD) VALUES (V_CIFNO,V_SIDN,V_PCOD);
            ELSIF V_COUNT > 0 THEN

                UPDATE KRX_VSD_AFCONFIRM SET SIDN = V_SIDN, PCOD = V_PCOD WHERE CIFNO = V_CIFNO;
            END IF;

            UPDATE CFMAST SET TRADINGCODE = V_TRAC,TRADINGDATE = V_BUSDATE WHERE CIFNO = V_CIFNO;
        END IF;
        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;
--HDB.DSB.2024HDBDSB-2768_HIEUDT_28102025: FEAT_THEM INSERT GD 2339
PROCEDURE PRC_CAMCOCK_MT540MORNE (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;
    V_SETRANID NUMBER := 0;
    BEGIN
    P_RETURN := 0;
    PKG_LOG.LOGMSGALL('Duongvv PRC_CAMCOCK_MT540MORNE NAK lay ra tranid: '|| V_TRANID || '- V_RESULT' ||  V_RESULT ) ;
        -- Update setran 2231
        --UPDATE setran se SET se.status = 2 WHERE se.tranid = v_tranid AND se.status = 11;
    --LAY THONG TIN GIAO DICH /
        IF V_RESULT = 'R'  THEN --Di?n NAK, Di?n l?i

            select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
             V_SETRANID := setran_seq.NEXTVAL;
                 INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT  V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;
                   /*P_RETURN := 5;*/
                 END IF;
        ELSIF V_RESULT = 'N' THEN
            select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
                 V_SETRANID := setran_seq.NEXTVAL;
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT  V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;
               /*P_RETURN := 5;*/
               END IF;
        ELSIF V_RESULT = 'Y' THEN
            select count(0) into V_COUNT  from krx_stplogin where txnum = V_TRANID and fld01 = 'Y' and MTCODE = 'MT540MORNE';
             /*if (V_COUNT > 0) THEN
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT SETRAN_SEQ.NEXTVAL, txdate, txnum, '2230', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hoàn tất cầm cố chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

               END IF;*/
             INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation)
             SELECT SETRAN_SEQ.NEXTVAL, txdate, txnum, '2230', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    V_TRANID, 'Hoàn tất cầm cố chứng khoán', deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation
               FROM setran WHERE TRANID = V_TRANID;
        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_CAMCOCK_MT540MORNE_2331 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;
    V_SETRANID NUMBER := 0;

    BEGIN
    P_RETURN := 0;

    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
    --LAY THONG TIN GIAO DICH /
        IF V_RESULT = 'R'  THEN --Điện NAK, Điện lỗi
            select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
                 V_SETRANID := setran_seq.NEXTVAL;
                 INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT  V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                   INSERT INTO SETRANDTL (TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE)
                 SELECT SETRANDTL_SEQ.NEXTVAL, V_SETRANID, AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,created_by,f_busdate FROM SETRANDTL WHERE TRANID = V_TRANID;
                   /*P_RETURN := 5;*/
                 END IF;
        ELSIF V_RESULT = 'N' THEN
                select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
                V_SETRANID := setran_seq.NEXTVAL;
                 INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT  V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                   INSERT INTO SETRANDTL (TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE)
                 SELECT SETRANDTL_SEQ.NEXTVAL, V_SETRANID, AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,created_by,f_busdate FROM SETRANDTL WHERE TRANID = V_TRANID;
                END IF;

               /*P_RETURN := 5;*/

        ELSIF V_RESULT = 'Y' THEN
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2330', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hoàn tất cầm cố chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2330', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        Tranid, 'Hoàn tất cầm cố chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                 INSERT INTO SETRANDTL (TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE)
                 SELECT SETRANDTL_SEQ.NEXTVAL, V_SETRANID, AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,created_by,f_busdate FROM SETRANDTL WHERE TRANID = V_TRANID;

        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;
--HDB.DSB.2024HDBDSB-2768_HIEUDT_28102025: FEAT_THEM INSERT GD 2339
PROCEDURE PRC_CAMCOCK_MT504MORNE (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;
    V_SETRANID NUMBER := 0;

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH /
        PKG_LOG.LOGMSGALL('Duongvv PRC_CAMCOCK_MT504MORNE NAK lay ra tranid: '|| V_TRANID || '- V_RESULT' ||  V_RESULT ) ;
        IF V_RESULT = 'R'  THEN --Di?n NAK, Di?n l?i
            -- tr??ng h?p n?u d? sinh di?n NAK v?i di?n MT540 r?i thi MT504 ko sinh vao setran n?a
            /*select count(0) into V_COUNT  from krx_stplogin where txnum = V_TRANID and fld01 = 'R' and MTCODE = 'MT540MORNE';*/
            PKG_LOG.LOGMSGALL('PRC_CAMCOCK_MT504MORNE_VCOUNT:' || V_COUNT);
            -- OLD V_COUNT > 0
            -- HIEUDT

             select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
                 V_SETRANID := setran_seq.NEXTVAL;
                 INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;


                 END IF;
        ELSIF V_RESULT = 'N' THEN
            select count(0) into V_COUNT  from setran where reftranid = V_TRANID AND tltxcd = '2339';
             if (V_COUNT = 0) THEN
            INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                 SELECT setran_detail_seq.nextval, txdate, txnum, '2339', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, 'Hủy cầm cố nhiều mã chứng khoán', deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                   /*INSERT INTO SETRANDTL (TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE)
                 SELECT SETRANDTL_SEQ.NEXTVAL, V_SETRANID, AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                 RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,created_by,f_busdate FROM SETRANDTL WHERE TRANID = V_TRANID;*/
            END IF;
        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_GIAITOACAMCOCK_MT542ACQNE (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;

    V_VN_TXDESC VARCHAR(50) := '';

    V_SETRANID NUMBER;
    V_TRANID_2232 NUMBER;
    V_TLTXCD VARCHAR(10);
    V_AUTOID NUMBER := 0;
    BEGIN

    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH /
        PKG_LOG.LOGMSG('CHECK OKEEE: '|| V_TRANID || '- V_RESULT-' ||  V_RESULT ) ;
        --HDB.DSB.2024HDBDSB-2907_HIEUDT: FIX LOI
        SELECT COUNT(*) INTO V_COUNT FROM SETRAN WHERE reftranid = V_TRANID AND  TLTXCD = '2244';

        SELECT AUTOID INTO V_AUTOID FROM krx_stplogout WHERE txnum = V_TRANID AND MTCODE = 'MT542ACQNE';

        IF V_COUNT = 0 THEN
            IF V_RESULT = 'R'  THEN --Điện NAK, Điện lỗi
            SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';
            SELECT setran_seq.NEXTVAL INTO V_SETRANID FROM DUAL ;
            /*PKG_LOG.LOGMSG('Duongvv PRC_CAMCOCK_MT540MORNE NAK lay ra tranid: '|| V_TRANID || '- V_RESULT' ||  V_RESULT ) ;*/
             INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation)
             SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation
               FROM setran WHERE TRANID = V_TRANID;

               SELECT REFTRANID INTO V_TRANID_2232 FROM SETRAN WHERE TRANID = V_TRANID;
               IF V_TRANID_2232 IS NOT NULL THEN
                   SELECT TLTXCD INTO V_TLTXCD FROM SETRAN WHERE TRANID = V_TRANID_2232;
                   IF(V_TLTXCD = '2331') THEN -- nếu là giao dịch cầm cố nhiều mã CK
                        INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                                ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                co_seacctid, secid, symbol, txtype, quantity,
                                restrictedqtty, votingrefqtty, dividendrefqtty,
                                returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                firmid, afacctno, co_afacctno, co_afacctname, detail,
                                reftranid, txdesc , deleted, created_by, created_date,
                                modified_by, modified_date, noi_nhan_phong_toa,
                                datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                         SELECT setran_detail_seq.nextval, txdate, txnum, '2244', busdate, '1',
                                ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                co_seacctid, secid, symbol, txtype, quantity,
                                restrictedqtty, votingrefqtty, dividendrefqtty,
                                returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                firmid, afacctno, co_afacctno, co_afacctname, detail,
                                V_TRANID, 'Huỷ giải tỏa cầm cố nhiều mã ck', deleted, created_by, created_date,
                                modified_by, modified_date, noi_nhan_phong_toa,
                                datecontract, connectvsd, vsdlocation,V_SETRANID
                           FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;
                   END IF;

               END IF;
               DELETE FROM RELEASE_MORTAGE A WHERE A.AUTOID_MT542 = V_AUTOID;

            ELSIF V_RESULT = 'N' THEN
                SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';
                SELECT setran_seq.NEXTVAL INTO V_SETRANID FROM DUAL ;
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   SELECT REFTRANID INTO V_TRANID_2232 FROM SETRAN WHERE TRANID = V_TRANID;
                   IF V_TRANID_2232 IS NOT NULL THEN

                       SELECT TLTXCD INTO V_TLTXCD FROM SETRAN WHERE TRANID = V_TRANID_2232;
                       IF(V_TLTXCD = '2331') THEN -- nếu là giao dịch cầm cố nhiều mã CK
                            INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                    co_seacctid, secid, symbol, txtype, quantity,
                                    restrictedqtty, votingrefqtty, dividendrefqtty,
                                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                                    reftranid, txdesc , deleted, created_by, created_date,
                                    modified_by, modified_date, noi_nhan_phong_toa,
                                    datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                             SELECT setran_detail_seq.nextval, txdate, txnum, '2244', busdate, '1',
                                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                    co_seacctid, secid, symbol, txtype, quantity,
                                    restrictedqtty, votingrefqtty, dividendrefqtty,
                                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                                    V_TRANID, 'Huỷ giải tỏa cầm cố nhiều mã ck', deleted, created_by, created_date,
                                    modified_by, modified_date, noi_nhan_phong_toa,
                                    datecontract, connectvsd, vsdlocation,V_SETRANID
                               FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;
                       END IF;
                   END IF;

                   DELETE FROM RELEASE_MORTAGE A WHERE A.AUTOID_MT542 = V_AUTOID;
                   /*P_RETURN := 5;*/
            ELSIF V_RESULT = 'Y' THEN
                SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2245';
                SELECT setran_seq.NEXTVAL INTO V_SETRANID FROM DUAL ;
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2245', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                   SELECT REFTRANID INTO V_TRANID_2232 FROM SETRAN WHERE TRANID = V_TRANID;
                   IF V_TRANID_2232 IS NOT NULL THEN

                       SELECT TLTXCD INTO V_TLTXCD FROM SETRAN WHERE TRANID = V_TRANID_2232;
                       IF(V_TLTXCD = '2331') THEN -- nếu là giao dịch cầm cố nhiều mã CK
                            INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                    co_seacctid, secid, symbol, txtype, quantity,
                                    restrictedqtty, votingrefqtty, dividendrefqtty,
                                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                                    reftranid, txdesc , deleted, created_by, created_date,
                                    modified_by, modified_date, noi_nhan_phong_toa,
                                    datecontract, connectvsd, vsdlocation,SETRAN_TRANID)
                             SELECT setran_detail_seq.nextval, txdate, txnum, '2245', busdate, '1',
                                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                                    co_seacctid, secid, symbol, txtype, quantity,
                                    restrictedqtty, votingrefqtty, dividendrefqtty,
                                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                                    V_TRANID, 'Hoàn tất giải tỏa cầm cố nhiều mã ck', deleted, created_by, created_date,
                                    modified_by, modified_date, noi_nhan_phong_toa,
                                    datecontract, connectvsd, vsdlocation,V_SETRANID
                               FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;
                       END IF;
                   END IF;
            END IF;
        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    V_MT506_542 IN VARCHAR2 DEFAULT '',
    V_MT506_505 IN VARCHAR2 DEFAULT '',
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;
    V_SETRANID NUMBER := 0;

    V_MT542_AUTOID VARCHAR(20);

    V_VN_TXDESC VARCHAR(50) := '';
    V_AUTOID NUMBER := 0;

    BEGIN
    P_RETURN := 0;

    --LAY THONG TIN GIAO DICH /
        SELECT setran_seq.NEXTVAL INTO V_SETRANID FROM DUAL ;
        --HDB.DSB.2024HDBDSB-2907_HIEUDT: FIX LOI
        SELECT COUNT(*) INTO V_COUNT FROM SETRAN WHERE reftranid = V_TRANID AND  TLTXCD = '2244';
        SELECT AUTOID INTO V_AUTOID FROM krx_stplogout WHERE txnum = V_TRANID AND MTCODE = 'MT542ACQNE';
        IF V_COUNT = 0 THEN
            IF V_RESULT = 'R'  THEN --Điện NAK, Điện lỗi
            SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';
            /*PKG_LOG.LOGMSG('Duongvv PRC_CAMCOCK_MT540MORNE NAK lay ra tranid: '|| V_TRANID || '- V_RESULT' ||  V_RESULT ) ;*/
             INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation)
             SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation
               FROM setran WHERE TRANID = V_TRANID;

                INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,setran_tranid)
             SELECT setran_detail_seq.nextval, txdate, setran_txnum_detail_seq.NEXTVAL, '2244', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    tranid, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,V_SETRANID
               FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

              /* update setran_detail a
            set    a.status = 4
            where  a.setran_tranid = V_TRANID;

             update setran a
            set    a.status = 4
            where  a.tranid = V_TRANID;
*/
            -- 20240206 - DUYNT - XOÁ BẢN GHI GIẢI TOẢ CỦA GIAO DỊCH CẦM CỐ TƯƠNG ỨNG GẦN NHẤT

            DELETE FROM RELEASE_MORTAGE A
            WHERE A.autoid_mt542 = V_AUTOID;

        ELSIF V_RESULT = 'A' THEN
               UPDATE KRX_STPLOGOUT A
               SET  A.txstatus = 1
               WHERE A.MTCODE = 'MT505ACQNE' AND A.txnum = V_TRANID;  -- ĐỔI TRẠNG THÁI ĐỂ SINH ĐIỆN MT505ACQNE
        ELSIF V_RESULT = 'N' THEN
            SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';
            INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation)
             SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation
               FROM setran WHERE TRANID = V_TRANID;

                  INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,setran_tranid)
             SELECT setran_detail_seq.nextval, txdate, setran_txnum_detail_seq.NEXTVAL, '2244', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    tranid, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,V_SETRANID
               FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

            DELETE FROM RELEASE_MORTAGE A
            WHERE A.autoid_mt542 = V_AUTOID;
              /* update setran_detail a
            set    a.status = 4
            where  a.setran_tranid = V_TRANID;

            update setran a
            set    a.status = 4
            where  a.tranid = V_TRANID;*/

               /*P_RETURN := 5;*/
        ELSIF V_RESULT = 'Y' then
            SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2245';
            INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation)
             SELECT V_SETRANID, txdate, txnum, '2245', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation
               FROM setran WHERE TRANID = V_TRANID;
             INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    reftranid, txdesc , deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,setran_tranid)
             SELECT setran_detail_seq.nextval, txdate, setran_txnum_detail_seq.NEXTVAL, '2245', busdate, '1',
                    ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                    offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                    co_seacctid, secid, symbol, txtype, quantity,
                    restrictedqtty, votingrefqtty, dividendrefqtty,
                    returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                    firmid, afacctno, co_afacctno, co_afacctname, detail,
                    tranid, V_VN_TXDESC, deleted, created_by, created_date,
                    modified_by, modified_date, noi_nhan_phong_toa,
                    datecontract, connectvsd, vsdlocation,V_SETRANID
               FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

/*            update setran_detail a
            set    a.status = 2
            where  a.setran_tranid = V_TRANID;

            update setran a
            set    a.status = 2
            where  a.tranid = V_TRANID;*/

        ELSIF V_RESULT = 'P' THEN

                SELECT A.AUTOID INTO V_MT542_AUTOID FROM KRX_STPLOGOUT A WHERE A.TXNUM = V_TRANID AND A.MTCODE = 'MT542ACQNE' ;

                UPDATE RELEASE_MORTAGE A
                SET A.mt506_542 = V_MT506_542
                WHERE A.autoid_mt542 = V_MT542_AUTOID;

        END IF;
        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

--HDB.DSB.2024HDBDSB-2768_HIEUDT_28102025: FEAT

PROCEDURE PRC_GIAITOACAMCOCK_MT505ACQNE (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
      V_REFAUTOID number := 0;
    V_TRANID_CFTRAN number;
    V_SIDN VARCHAR(50) := '';
    V_PCOD VARCHAR(50) := '';
    V_CIFNO VARCHAR(50) := '';
    V_TRAC VARCHAR(50) := '';
    V_NDTNN_TOCHUC_ID number;
    V_COUNT NUMBER := 0;
    V_SETRANID NUMBER := 0;

    V_MT542_AUTOID VARCHAR(20);

    V_VN_TXDESC VARCHAR(50) := '';
    V_AUTOID    NUMBER := 0;

    BEGIN

    P_RETURN := 0;

    --LAY THONG TIN GIAO DICH /
        SELECT setran_seq.NEXTVAL INTO V_SETRANID FROM DUAL ;
        SELECT COUNT(*) INTO V_COUNT FROM SETRAN WHERE reftranid = V_TRANID AND  TLTXCD = '2244';
        SELECT AUTOID INTO V_AUTOID FROM krx_stplogout WHERE txnum = V_TRANID AND MTCODE = 'MT542ACQNE';
        IF V_COUNT = 0 THEN

            IF V_RESULT = 'R'  THEN --Điện NAK, Điện lỗi
                SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';

                 INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                    INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,setran_tranid)
                 SELECT setran_detail_seq.nextval, txdate, setran_txnum_detail_seq.NEXTVAL, '2244', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        tranid, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                   DELETE FROM RELEASE_MORTAGE A WHERE A.AUTOID_MT542 = V_AUTOID;

            ELSIF V_RESULT = 'N' THEN
                SELECT VN_TXDESC INTO V_VN_TXDESC FROM TLTX WHERE TLTXCD = '2244';
                INSERT INTO setran (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation)
                 SELECT V_SETRANID, txdate, txnum, '2244', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        V_TRANID, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation
                   FROM setran WHERE TRANID = V_TRANID;

                      INSERT INTO setran_detail (tranid, txdate, txnum, tltxcd, busdate, status,
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        reftranid, txdesc , deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,setran_tranid)
                 SELECT setran_detail_seq.nextval, txdate, setran_txnum_detail_seq.NEXTVAL, '2244', busdate, '1',
                        ovrsts, brid, brid2, tlid, chkgrpid, chkid, rskid,
                        offid, ovrrqs, ibt, afacctid, co_afacctid, seacctid,
                        co_seacctid, secid, symbol, txtype, quantity,
                        restrictedqtty, votingrefqtty, dividendrefqtty,
                        returnrefqtty, otherrefqtty, amount, costprice, feeamt,
                        firmid, afacctno, co_afacctno, co_afacctname, detail,
                        tranid, V_VN_TXDESC, deleted, created_by, created_date,
                        modified_by, modified_date, noi_nhan_phong_toa,
                        datecontract, connectvsd, vsdlocation,V_SETRANID
                   FROM setran_detail WHERE SETRAN_TRANID = V_TRANID;

                   DELETE FROM RELEASE_MORTAGE A WHERE A.AUTOID_MT542 = V_AUTOID;
            END IF;
        END IF;
        commit;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MT544_XNHANVSD (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
          V_SETRANID varchar(20);
          V_SETRANTXNUMID varchar(20);
          V_TXDESC varchar(60);
          V_BRID varchar(20) := '';

          V_AFACCTNO varchar(50);
          V_SYMBOL varchar(20);
          V_SECID varchar(20);
          V_ISIN varchar(20);
          V_AFACCTID varchar(20);
          V_QUANTITY number := 0;
          V_RESTRICTEDQTTY number := 0;
          V_FLD07 number := 0;
          V_FLD14 varchar(20);
          V_CHECKPTA varchar(1) := '';
          V_TXTYPE varchar(20) := '';
          V_SEACCTID varchar(20);
          V_BUSDATE varchar(20);
          V_SEMASTID varchar(20);
          V_DETAIL varchar(1) := 'N';
        BEGIN
        P_RETURN := 0;
            PKG_LOG.LOGMSGALL('PRC_MT544_XNHANVSD - ' ||V_AUTOID ) ;

            select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1;
            if(V_COUNT = 1) THEN
                select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='544' AND FLD03='NOTICE' AND FLD15='REGI' ;
                if  V_COUNT = 1 then
                    select FLD05,FLD17,FLD14,FLD07 into V_ISIN,V_AFACCTNO,V_FLD14,V_FLD07 from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1;
                    -- check số tk đuôi PTA
                     SELECT CASE WHEN SUBSTR(V_AFACCTNO, -4) = '-PTA' THEN 'Y' ELSE 'N' END INTO V_CHECKPTA FROM dual;
                     if (V_FLD14 = 'AVAI' AND V_CHECKPTA = 'N') then --TDCN tài khoản giao dịch
                        V_QUANTITY := V_FLD07;
                        V_TXTYPE := '01|13';
                     ELSIF(V_FLD14 = 'AVAI' AND V_CHECKPTA = 'Y') then --TDCN tài khoản chờ giao dịch
                        V_QUANTITY := V_FLD07;
                        V_TXTYPE := '01|12';
                     ELSIF(V_FLD14 <> 'AVAI' AND V_CHECKPTA = 'N') then --HCCN tài khoản giao dịch
                        V_RESTRICTEDQTTY := V_FLD07;
                        V_TXTYPE := '01|13';
                     ELSIF(V_FLD14 <> 'AVAI' AND V_CHECKPTA = 'Y') then --HCCN tài khoản Chờ giao dịch
                        V_RESTRICTEDQTTY := V_FLD07;
                        V_TXTYPE := '01|12';
                     end if;

                    select secid,symbol into V_SECID,V_SYMBOL from securities where ISINCODE = V_ISIN and deleted = 0;
                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                   SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;
                   SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2227';
                   if  V_CHECKPTA = 'Y' then
                    SELECT SUBSTR(V_AFACCTNO, 1, INSTR(V_AFACCTNO, '-PTA') - 1) INTO V_AFACCTNO FROM dual;
                   end if;
                  SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                    SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;
                    select COUNT(0) INTO V_COUNT from semast s where s.secid = V_SECID and s.afacctid = V_AFACCTID and deleted = 0;
                    if V_COUNT = 1 then
                         select SEACCTID INTO V_SEACCTID from semast s where s.secid = V_SECID and s.afacctid = V_AFACCTID and deleted = 0;
                    elsif(V_COUNT = 0) then
                        select F_BUSDATE INTO V_BUSDATE from dual;
                        SELECT SEMAST_SEQ.NEXTVAL INTO V_SEMASTID FROM DUAL;
                            INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                            (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);
                            select SEACCTID INTO V_SEACCTID from semast s where s.SEACCTID = V_SEMASTID;
                    end if;

                    select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                    IF v_count > 0 then
                        V_DETAIL := 'Y';
                    end if;
                    INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                    SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                    RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                    DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                                VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2227',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,V_SEACCTID,
                                '',V_SECID,V_SYMBOL,V_TXTYPE,V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,'0000000000',
                                NULL,V_DETAIL,'',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID);
                    UPDATE krx_stplogin set txstatus = 2 where autoid = V_AUTOID;
                end if;
            end if;


        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL('PRC_MT544_XNHANVSD TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

-- Rut ch?ng khoan (MT548, MT542WSNE) (TLLOG- 2200)
PROCEDURE PRC_RUTCK(
    P_TXNUM IN VARCHAR2,
    P_RESULT IN VARCHAR2,
    --Them
    P_DETAIL OUT VARCHAR2,
    P_RETURN  OUT NUMBER
)IS
    V_COUNT NUMBER;
    V_TLTXCD VARCHAR2(4);
    V_TXDESC VARCHAR2(200);
    V_TXNUM VARCHAR2(20);
    V_BUSDATE DATE;
    V_QTTY NUMBER;
    V_ACCTNO VARCHAR2(20);
    v_DATE VARCHAR(20);
    v_autoid VARCHAR2(20);
    v_codeid VARCHAR(20);
    v_parvalue NUMBER;
BEGIN

    P_RETURN := 0;
EXCEPTION WHEN OTHERS  THEN
    RAISE;

        P_RETURN := -1;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    COMMIT;
END;
--MT542STNE CHUYỂN KHOẢN CHỨNG KHOÁN
PROCEDURE PRC_CHUYENKHOAN_CK(
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    V_FLD37 IN VARCHAR2,
    P_RETURN OUT NUMBER

)IS
    V_SETRANID NUMBER;
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE, 'DD/MM/RRRR');
    V_TLID VARCHAR2(10);
    V_BRID VARCHAR2(10);
    V_SEACCTID NUMBER;
    V_SECID NUMBER;
    V_SYMBOL VARCHAR2(20);
    V_CAID VARCHAR2(500);
    V_TXTYPE VARCHAR2(100);
    V_QUANTITY NUMBER;
    V_COSTPRICE NUMBER;
    V_RESTRICTEDQTTY NUMBER;
    V_FIRMID NUMBER;
    V_AFACCTNO VARCHAR2(20);
    V_CO_AFACCTNO VARCHAR2(20);
    V_CO_AFACCTNAME VARCHAR2(150);
    V_DETAIL VARCHAR2(1) := 'N';
    V_TXDESC VARCHAR2(200);
    V_TLTXCD VARCHAR2(20) := '';
    V_QTITY NUMBER;
    V_RIGHTQTTY NUMBER;
    V_AFACCTID NUMBER;
    V_CO_AFACCTID NUMBER;
    V_CO_SEACCTID NUMBER;
BEGIN
    SELECT TLID,SEACCTID,SECID,SYMBOL,TXTYPE,QUANTITY,COSTPRICE,RESTRICTEDQTTY,FIRMID,AFACCTNO,CO_AFACCTNO,CO_AFACCTNAME,DETAIL, TLTXCD, CO_AFACCTID, CO_SEACCTID, AFACCTID
    INTO V_TLID,V_SEACCTID,V_SECID,V_SYMBOL,V_TXTYPE,V_QUANTITY,V_COSTPRICE,V_RESTRICTEDQTTY,V_FIRMID,V_AFACCTNO,V_CO_AFACCTNO,V_CO_AFACCTNAME,V_DETAIL, V_TLTXCD, V_CO_AFACCTID, V_CO_SEACCTID, V_AFACCTID
    FROM SETRAN WHERE TLTXCD IN ('2224', '2221') AND TRANID = V_TRANID;

    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;

    IF V_RESULT IN ('N', 'R') THEN
        IF V_TLTXCD = '2224' THEN --Hủy CK ra ngoài
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2225';
            PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_CO_AFACCTID,V_CO_AFACCTNO,
            V_CO_AFACCTNAME,V_DETAIL,V_QUANTITY,V_RESTRICTEDQTTY,V_COSTPRICE,V_FIRMID,
            V_TLID,'2225',1,V_TXDESC,V_TXTYPE,V_SEACCTID,NULL);
        ELSIF V_TLTXCD = '2221' THEN --Hủy CK nội bộ
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2222';
            PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_CO_AFACCTID,V_CO_AFACCTNO,
            V_CO_AFACCTNAME,V_DETAIL,V_QUANTITY,V_RESTRICTEDQTTY,V_COSTPRICE,V_FIRMID,
            V_TLID,'2222',1,V_TXDESC,V_TXTYPE,V_SEACCTID,NULL);
        END IF;
    ELSIF V_RESULT = 'Y' THEN
        IF V_TLTXCD = '2224' THEN --Hoàn tất CK ra ngoài
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2226';
            PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_CO_AFACCTID,V_CO_AFACCTNO,
            V_CO_AFACCTNAME,V_DETAIL,V_QUANTITY,V_RESTRICTEDQTTY,V_COSTPRICE,V_FIRMID,
            V_TLID,'2226',1,V_TXDESC,V_TXTYPE,V_SEACCTID,NULL);

            INSERT INTO SETRANDTL
            (
                TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,  RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE
            )
            SELECT SETRANDTL_SEQ.NEXTVAL,V_SETRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,  RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,CREATED_BY,F_BUSDATE
            FROM SETRANDTL WHERE TRANID = V_TRANID;

            /*IF(V_FLD37 = 'A') then
                SELECT FLD38,FLD26 INTO V_CAID,V_QTITY from krx_stplogout where TXNUM = V_TRANID;
                V_BRID := 'VN0010404';
                FOR P_INSERT IN (
                SELECT (CASE WHEN DT.CATYPE = '01' THEN DT.QUANTITY  ELSE TRUNC((DT.QUANTITY / DT.R_LEFT) * DT.R_RIGHT, 4)  END) AS RIGHTQTTY,
                F_ROUND_RIGHT(DT.CATYPE, DT.ROUNDUORD, DT.ROUNDTYPE, DT.QUANTITY, DT.R_LEFT, DT.R_RIGHT, DT.EXPRICE) RIGHT_QTTY,
                DT.CAID
                FROM (SELECT CA.*, V_QTITY AS QUANTITY,
                    SUBSTR(CA.RIGHTRATE, 1, CASE WHEN INSTR(CA.RIGHTRATE, ':') = 0 THEN INSTR(CA.RIGHTRATE, '/') - 1 ELSE INSTR(CA.RIGHTRATE, ':') - 1 END) AS R_LEFT,
                    SUBSTR(CA.RIGHTRATE, CASE WHEN INSTR(CA.RIGHTRATE, ':') = 0 THEN INSTR(CA.RIGHTRATE, '/') + 1 ELSE INSTR(CA.RIGHTRATE, ':') + 1 END) AS R_RIGHT
                    FROM camast CA WHERE
                    CA.caid IN (SELECT REGEXP_SUBSTR(V_CAID, '[^|]+', 1, LEVEL) CAID FROM DUAL
                        CONNECT BY REGEXP_SUBSTR(V_CAID, '[^|]+', 1, LEVEL) IS NOT NULL)
                    AND CA.catype IN (01, 02, 03, 13, 06, 07)
                    AND CA.status = 03
                )DT)
                LOOP
                    PROC_INSERT_CATRAN(CATRAN_SEQ.NEXTVAL, V_TXDATE, V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_CO_AFACCTNO, V_CO_AFACCTNAME, V_CO_AFACCTID, '', V_QTITY,
                    P_INSERT.CAID, V_FIRMID, V_TLID, '3329', UNISTR('Ho\00E0n t\1EA5t chuy\1EC3n kho\1EA3n CK k\00E8m quy\1EC1n'), 1, V_BRID, V_SETRANID, 0, 0, V_SEACCTID);
                END LOOP;
            END IF;*/
        ELSIF V_TLTXCD = '2221' THEN --Hoàn tất CK nội bộ
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2223';
            PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_CO_AFACCTID,V_CO_AFACCTNO,
            V_CO_AFACCTNAME,V_DETAIL,V_QUANTITY,V_RESTRICTEDQTTY,V_COSTPRICE,V_FIRMID,
            V_TLID,'2223',1,V_TXDESC,V_TXTYPE,V_SEACCTID,V_CO_SEACCTID);
        END IF;
    END IF;
    P_RETURN := 0;
EXCEPTION WHEN OTHERS THEN
    P_RETURN := -1;
    ROLLBACK;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END;

PROCEDURE PRC_REVC_MT565NE(
    P_TXNUM IN VARCHAR2,
    P_RESULT IN VARCHAR2,
    P_DETAIL OUT VARCHAR2,
    P_RETURN  OUT NUMBER
)IS
    V_COUNT NUMBER;
    V_CODEID VARCHAR2(20);
    V_CUSTIDYCD VARCHAR2(20);
    V_SYMBOL VARCHAR2(20);
    V_CUSTID VARCHAR2(20);
    V_TLTXCD VARCHAR2(4);
    V_TXDESC VARCHAR2(200);
    V_TXNUM VARCHAR2(20);
    V_BUSDATE DATE;
    V_AFACCTNO VARCHAR2(20);
    V_BANKACCTNO VARCHAR2(200);
    N_AFACCTNO VARCHAR2(20);
    V_CAID VARCHAR2(20);
    v_rightqtty NUMBER;
    v_rightid VARCHAR2(20);
    V_PARVALUE NUMBER;
    V_AUTOID VARCHAR2(20);
    v_IdChuyen VARCHAR(20);
    p_tltxcd VARCHAR(5);
BEGIN
    P_RETURN := 0;
EXCEPTION WHEN OTHERS  THEN
    RAISE;
        P_RETURN := -1;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    COMMIT;
END;

PROCEDURE PRC_TLLOG_CAMCO (
            P_TXNUM IN VARCHAR2 ,
            P_TXLXCD IN VARCHAR2,
            P_STRRESUlT IN VARCHAR2,
            P_DETAIL OUT VARCHAR2,
            P_RETURN OUT NUMBER
        )
        IS
        V_TLTXCD VARCHAR2(10) DEFAULT '';
        V_TXNUM  VARCHAR2(10) DEFAULT '' ;
        V_BUSDATE DATE  ;
        V_CODEID VARCHAR2(10) ;
        V_CUSTCD VARCHAR2(10);
        V_FULLNAME VARCHAR2(200);
        v_desc VARCHAR2(200);
        V_ADDRESS varchar2(200);
        V_IDCODE varchar2(200);
        v_count number;
        V_SYMBOL varchar(10);
        V_FLD01 varchar2(200);
        V_FLD02 varchar2(200);
        V_FLD03 varchar2(200);
        V_FLD08 varchar2(200);
        V_FLD10 varchar2(200);
        V_FLD11 NUMBER;
        V_FLD30 varchar2(200);
        V_FLD31 NUMBER;
        V_FLD90 varchar2(200);
        V_FLD91 varchar2(200);
        V_FLD92 varchar2(200);
        V_FLD93 varchar2(200);
        V_FLD94 varchar2(200);
        V_FLD95 varchar2(200);
        V_FLD96 varchar2(200);
        V_FLD97 varchar2(200);
        V_FLD98 varchar2(200);


        BEGIN


            P_RETURN:=0 ;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
   PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;
--MT564 Thong bao THQ
PROCEDURE PRC_TLLOGMT564(
 P_AUTOID IN VARCHAR2 ,
 P_RETURN OUT NUMBER
  )
   IS
    V_STR_BUSDATE DATE := f_busdate ;
    V_CODEID VARCHAR2(20);
    V_COUNT NUMBER ;
    V_CATYPE VARCHAR2(20);
    V_CANAME VARCHAR2(200);
    V_CAID VARCHAR2(10);
    V_ROPRICE VARCHAR(200);
    V_FLD22 NUMBER ;
    v_FLD23 number;
    N_RTOCRATE NUMBER;
    N_RTOSRATE NUMBER;
    C_RTOCRATE VARCHAR(200);
    C_RTOSRATE VARCHAR(200);
    V_SYMBOL VARCHAR(200);


   BEGIN
    P_RETURN := 0;

   EXCEPTION
      WHEN OTHERS THEN
          PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   END;

      --MT565 Đặt mua quyền mua
   PROCEDURE PRC_TLTXCD_3331(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
)IS
    V_COUNT NUMBER;
    V_CATRANID NUMBER;
    V_BRID VARCHAR2(10);
    V_TLID VARCHAR2(10);
    V_CAID  NUMBER;
    V_TXDESC VARCHAR2(200);
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE,'DD/MM/YYYY');
    V_AFACCTNO  VARCHAR2(20);
    V_SYMBOL  VARCHAR2(50);
    V_AFACCTID NUMBER;
    V_COAFACCTNO VARCHAR2(50);
    V_COAFACCTNAME VARCHAR2(100);
    V_COAFACCTID NUMBER;
    V_DETAIL VARCHAR2(5);
    V_RIGHTQTTY NUMBER;
    V_SECID NUMBER ;
    V_EXERIGHTQTTY NUMBER;
    V_AMOUNT NUMBER;
    V_CIACCTID NUMBER;
    V_TLNAME VARCHAR2(50);
    V_COFIRMID VARCHAR2(20);
    V_TRANID NUMBER;
   CURSOR CUR_CATRANDETAIL(V_TLTXCD_CADETAIL VARCHAR2) IS
   (
    SELECT * FROM CATRAN WHERE REFTRANID = P_TRANID AND TLTXCD=V_TLTXCD_CADETAIL
   );

BEGIN
P_RETURN := 0;

IF(P_DETAIL ='Y') THEN
    --cap nhat trang thai GD da duyet
        UPDATE CATRAN SET STATUS = 2 WHERE TRANID = P_TRANID;
        UPDATE CATRAN SET STATUS = 2 WHERE REFTRANID = P_TRANID;
   ELSE
        --CAP NHAT TRANG THAI NOP TIEN MUA THANH DA DUYET DE CO THE HUY
    UPDATE CATRAN SET STATUS = 2 WHERE TRANID = P_TRANID;
    UPDATE CATRAN SET STATUS = 2 WHERE REFTRANID = P_TRANID;
    --LAY THONG TIN GIAO DICH
        SELECT BRID,TLID,CAID,AFACCTNO,AFACCTID,REFAFACCTID,
    SECID,SYMBOL,QUANTITY,EXERIGHTQTTY,AMOUNT,CIACCTID, CO_AFNAME,CO_AFACCTNO,DETAIL,CREATED_BY INTO V_BRID,V_TLID,V_CAID,V_AFACCTNO,
    V_AFACCTID,V_COAFACCTID,V_SECID,V_SYMBOL,V_RIGHTQTTY,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID,V_COAFACCTNAME,V_COAFACCTNO, V_DETAIL,V_TLNAME
    FROM CATRAN WHERE TRANID = P_TRANID AND DELETED = 0;
    --SINH GD HUY NOP TIEN MUA CK
       SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3332';
     SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
     PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,V_COAFACCTID,V_DETAIL,V_RIGHTQTTY,V_CAID,V_COFIRMID,
     V_TLID,'3332',V_TXDESC,1,V_BRID,P_TRANID,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID);
           --SINH GD CHO CAC TK CAP 2 TUONG UNG
             FOR ROW_CATRANDETAIL IN CUR_CATRANDETAIL('3331') LOOP
             SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
                 PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,ROW_CATRANDETAIL.AFACCTNO,V_SYMBOL,ROW_CATRANDETAIL.AFACCTID,ROW_CATRANDETAIL.CO_AFACCTNO,
                 ROW_CATRANDETAIL.CO_AFNAME,ROW_CATRANDETAIL.REFAFACCTID,ROW_CATRANDETAIL.DETAIL,ROW_CATRANDETAIL.QUANTITY,ROW_CATRANDETAIL.CAID,V_COFIRMID,
             V_TLID,'3332',V_TXDESC,1,V_BRID,P_TRANID,ROW_CATRANDETAIL.EXERIGHTQTTY,ROW_CATRANDETAIL.AMOUNT,ROW_CATRANDETAIL.CIACCTID);
            END LOOP;
    END IF;

    COMMIT;

EXCEPTION WHEN OTHERS  THEN
     P_RETURN := -1;
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END;

--MT565NE Đăng ký chuyển đổi trái phiếu thành tiền / Giảm vốn theo nhu cầu NĐT
   PROCEDURE PRC_TLTXCD_3394(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
)IS
    V_COUNT NUMBER;
    V_CATRANID NUMBER;
    V_BRID VARCHAR2(10);
    V_TLID VARCHAR2(10);
    V_CAID  NUMBER;
    V_TXDESC VARCHAR2(200);
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE,'DD/MM/YYYY');
    V_AFACCTNO  VARCHAR2(20);
    V_SYMBOL  VARCHAR2(50);
    V_AFACCTID NUMBER;
    V_COAFACCTNO VARCHAR2(50);
    V_COAFACCTNAME VARCHAR2(100);
    V_COAFACCTID NUMBER;
    V_DETAIL VARCHAR2(5);
    V_RIGHTQTTY NUMBER;
    V_SECID NUMBER ;
    V_EXERIGHTQTTY NUMBER;
    V_AMOUNT NUMBER;
    V_CIACCTID NUMBER;
    V_TLNAME VARCHAR2(50);
    V_COFIRMID VARCHAR2(20);
    V_TRANID NUMBER;
    V_CATYPE VARCHAR2(20);
    V_TAXAMT NUMBER;


BEGIN
P_RETURN := 0;
    PKG_LOG.LOGMSG('PRC_TLTXCD_3394_1 ');
    SELECT BRID,TLID,CAID,AFACCTNO,AFACCTID,REFAFACCTID,
        SECID,SYMBOL,QUANTITY,EXERIGHTQTTY,AMOUNT,CIACCTID, CO_AFNAME,CO_AFACCTNO,DETAIL,CREATED_BY,TAXAMT INTO V_BRID,V_TLID,V_CAID,V_AFACCTNO,
        V_AFACCTID,V_COAFACCTID,V_SECID,V_SYMBOL,V_RIGHTQTTY,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID,V_COAFACCTNAME,V_COAFACCTNO, V_DETAIL,V_TLNAME, V_TAXAMT
        FROM CATRAN WHERE TRANID = P_TRANID AND DELETED = 0;
PKG_LOG.LOGMSG('PRC_TLTXCD_3394_2 ');
    SELECT CATYPE INTO V_CATYPE FROM CAMAST WHERE CAID = V_CAID AND DELETED = 0;

    IF(P_DETAIL ='Y') THEN
    --cap nhat trang thai GD da duyet
        UPDATE CATRAN SET STATUS = 2 WHERE TRANID = P_TRANID;
        UPDATE CATRAN SET STATUS = 2 WHERE REFTRANID = P_TRANID;

    --SINH GD Hoàn tất đăng ký chuyển đổi
        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3396';

        SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
        /*PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,V_COAFACCTID,V_DETAIL,V_RIGHTQTTY,V_CAID,V_COFIRMID,
        V_TLID,'3396',V_TXDESC,1,V_BRID,P_TRANID,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID);*/

        INSERT INTO CATRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,CAID,AFACCTNO,AFACCTID,
        REFAFACCTID,SECID,SYMBOL,QUANTITY,EXERIGHTQTTY,AMOUNT,CIACCTID,CO_FIRM, TRFFROMDATE,TRFTODATE,CO_AFNAME,CO_AFACCTNO,DETAIL,REFTRANID,
        TXDESC,DELETED,CREATED_BY,CREATED_DATE,TAXAMT)
        VALUES (V_CATRANID,TO_DATE(V_TXDATE,'DD/MM/YYYY'),catran_txnum_seq.nextval,'3396',TO_DATE(V_TXDATE,'DD/MM/YYYY'),'1',0,V_BRID,
        V_TLID,V_TLID,V_CAID,V_AFACCTNO,V_AFACCTID,V_COAFACCTID,V_SECID,V_SYMBOL,V_RIGHTQTTY,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID,V_COFIRMID,
        TO_DATE(V_TXDATE,'DD/MM/YYYY'),TO_DATE(V_TXDATE,'DD/MM/YYYY'),V_COAFACCTNAME,V_COAFACCTNO,V_DETAIL,P_TRANID,V_TXDESC,0,
        V_TLID, SYSDATE, V_TAXAMT);

    ELSIF (P_DETAIL IN ('N','R')) THEN
        UPDATE CATRAN SET STATUS = 4 WHERE REFTRANID = P_TRANID;

        --SINH GD Hủy đăng ký chuyển đổi
        IF(V_CATYPE = '22' OR V_CATYPE = '27') THEN
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3401';

            SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
            PKG_LOG.LOGMSG('INSERT INTO CATRAN: TRANID = '||V_CATRANID);
            /*PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,V_COAFACCTID,V_DETAIL,V_RIGHTQTTY,V_CAID,V_COFIRMID,
            V_TLID,'3401',V_TXDESC,1,V_BRID,P_TRANID,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID);*/

            PKG_LOG.LOGMSG('INSERT INTO CATRAN: TRANID = '||V_CATRANID);
            INSERT INTO CATRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,CAID,AFACCTNO,AFACCTID,
            REFAFACCTID,SECID,SYMBOL,QUANTITY,EXERIGHTQTTY,AMOUNT,CIACCTID,CO_FIRM, TRFFROMDATE,TRFTODATE,CO_AFNAME,CO_AFACCTNO,DETAIL,REFTRANID,
            TXDESC,DELETED,CREATED_BY,CREATED_DATE,TAXAMT)
            VALUES (V_CATRANID,TO_DATE(V_TXDATE,'DD/MM/YYYY'),catran_txnum_seq.nextval,'3401',TO_DATE(V_TXDATE,'DD/MM/YYYY'),'1',0,V_BRID,
            V_TLID,V_TLID,V_CAID,V_AFACCTNO,V_AFACCTID,V_COAFACCTID,V_SECID,V_SYMBOL,V_RIGHTQTTY,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID,V_COFIRMID,
            TO_DATE(V_TXDATE,'DD/MM/YYYY'),TO_DATE(V_TXDATE,'DD/MM/YYYY'),V_COAFACCTNAME,V_COAFACCTNO,V_DETAIL,P_TRANID,V_TXDESC,0,
            V_TLID, SYSDATE, V_TAXAMT);
        END IF;
    END IF;

    COMMIT;

EXCEPTION WHEN OTHERS  THEN
     P_RETURN := -1;
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END;

--MT565NE Đặt mua quyền mua
   PROCEDURE PRC_TLTXCD_3343(
    P_TRANID IN VARCHAR2,
    P_DETAIL IN VARCHAR2,
    P_RETURN  OUT NUMBER
)IS
    V_COUNT NUMBER;
    V_CATRANID NUMBER;
    V_BRID VARCHAR2(10);
    V_TLID VARCHAR2(10);
    V_CAID  NUMBER;
    V_TXDESC VARCHAR2(200);
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE,'DD/MM/YYYY');
    V_AFACCTNO  VARCHAR2(20);
    V_SYMBOL  VARCHAR2(50);
    V_AFACCTID NUMBER;
    V_COAFACCTNO VARCHAR2(50);
    V_COAFACCTNAME VARCHAR2(100);
    V_COAFACCTID NUMBER;
    V_DETAIL VARCHAR2(5);
    V_RIGHTQTTY NUMBER;
    V_SECID NUMBER ;
    V_EXERIGHTQTTY NUMBER;
    V_AMOUNT NUMBER;
    V_CIACCTID NUMBER;
    V_TLNAME VARCHAR2(50);
    V_COFIRMID VARCHAR2(20);
    V_TRANID NUMBER;
    V_CATYPE VARCHAR2(20);


BEGIN
P_RETURN := 0;

    SELECT BRID,TLID,CAID,AFACCTNO,AFACCTID,REFAFACCTID,
        SECID,SYMBOL,QUANTITY,EXERIGHTQTTY,AMOUNT,CIACCTID, CO_AFNAME,CO_AFACCTNO,DETAIL,CREATED_BY INTO V_BRID,V_TLID,V_CAID,V_AFACCTNO,
        V_AFACCTID,V_COAFACCTID,V_SECID,V_SYMBOL,V_RIGHTQTTY,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID,V_COAFACCTNAME,V_COAFACCTNO, V_DETAIL,V_TLNAME
        FROM CATRAN WHERE TRANID = P_TRANID AND DELETED = 0;

    SELECT CATYPE INTO V_CATYPE FROM CAMAST WHERE CAID = V_CAID AND DELETED = 0;

    IF(P_DETAIL ='Y') THEN
    --cap nhat trang thai GD da duyet
        UPDATE CATRAN SET STATUS = 2 WHERE TRANID = P_TRANID;
        UPDATE CATRAN SET STATUS = 2 WHERE REFTRANID = P_TRANID;

    --SINH GD Hoàn tất đăng ký chuyển đổi
        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3345';

        SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
        PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,V_COAFACCTID,V_DETAIL,V_RIGHTQTTY,V_CAID,V_COFIRMID,
        V_TLID,'3398',V_TXDESC,1,V_BRID,P_TRANID,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID);
    ELSIF (P_DETAIL IN ('N','R')) THEN
        UPDATE CATRAN SET STATUS = 4 WHERE REFTRANID = P_TRANID;

        --SINH GD Hủy đăng ký chuyển đổi
        IF(V_CATYPE = '24' OR V_CATYPE = '27') THEN
            SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '3344';

            SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
            PROC_INSERT_CATRAN(V_CATRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,V_AFACCTID,V_COAFACCTNO,V_COAFACCTNAME,V_COAFACCTID,V_DETAIL,V_RIGHTQTTY,V_CAID,V_COFIRMID,
            V_TLID,'3344',V_TXDESC,1,V_BRID,P_TRANID,V_EXERIGHTQTTY,V_AMOUNT,V_CIACCTID);
        END IF;
    END IF;

    COMMIT;

EXCEPTION WHEN OTHERS  THEN
     P_RETURN := -1;
     PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END;

--MT508(c?) MT542(M?i) Thong bao thay d?i lo?i ck
PROCEDURE PRC_TLLOG_MT508 (
            P_AUTOID IN VARCHAR2 ,
            P_RETURN OUT NUMBER
)IS
        V_TLTXCD VARCHAR2(10) DEFAULT '';
        V_TXNUM  VARCHAR2(10) DEFAULT '' ;
        V_DESC VARCHAR2(200);
        V_BUSDATE DATE  ;
        V_COUNT number;
        V_CUSTODYCD VARCHAR2(20);
        V_SYMBOL VARCHAR(20);
        V_CUSTID VARCHAR2(20);
        V_CODEID VARCHAR2(20);
        V_QTTY VARCHAR2(20);
        V_CONTENT VARCHAR2(4000);
        V_VSDFILE VARCHAR2(200);
        v_fld09 VARCHAR(20);
        v_fld13 VARCHAR(20);
        v_ISIN VARCHAR(20);

BEGIN
     P_RETURN := 0;

EXCEPTION WHEN OTHERS  THEN
    ROLLBACK ;
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    COMMIT;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_KIQUY_5511 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS



    V_CSACCTID NUMBER := 0;
    V_COUNT NUMBER := 0;


    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'N' OR V_RESULT = 'R' THEN  --Di?n t? ch?i
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;
            UPDATE CSTRAN SET STATUS = '4' WHERE TRANID = V_TRANID;
            UPDATE CSMAST SET STATUS = '4' WHERE CSACCTID = V_CSACCTID;
        ELSIF V_RESULT = 'Y' THEN  --Di?n thong bao rut ti?n ky qu?
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;
            UPDATE CSTRAN SET STATUS = '3' WHERE TRANID = V_TRANID;
            UPDATE CSMAST SET STATUS = '3' WHERE CSACCTID = V_CSACCTID;
        END IF;
        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_KIQUY_5512 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS



    V_CSACCTID NUMBER := 0;
    V_COUNT NUMBER := 0;
    V_CHECK_FLD39 NUMBER := 0;

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'N' OR V_RESULT = 'R' THEN  --Di?n t? ch?i
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;
            UPDATE CSTRAN SET STATUS = '4' WHERE TRANID = V_TRANID;
            UPDATE CSMAST SET STATUS = '4' WHERE CSACCTID = V_CSACCTID;
        ELSIF V_RESULT = 'Y' THEN  --Di?n thong bao rut ti?n ky qu?
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;
            select count(0) into  V_CHECK_FLD39  from krx_stplogin s
            inner join krx_stplogout o on s.refautoid = o.autoid
            where s.mtcode = 'MT103CS' and o.tltxcd = '5512' and o.txnum = V_TRANID and s.fld39 in ('900','910') ;
            IF (V_CHECK_FLD39 != 2) then
                  P_RETURN := 5;
            ELSIF(V_CHECK_FLD39 = 2) THEN
                UPDATE CSTRAN SET STATUS = '3' WHERE TRANID = V_TRANID;
                UPDATE CSMAST SET STATUS = '3' WHERE CSACCTID = V_CSACCTID;
            END IF;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_KIQUY_5513 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS



    V_CSACCTID NUMBER := 0;
    V_COUNT NUMBER := 0;
    V_CHECK_FLD39 NUMBER := 0;

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'N' OR V_RESULT = 'R' THEN  --Di?n t? ch?i
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;
            UPDATE CSTRAN SET STATUS = '4' WHERE TRANID = V_TRANID;
            UPDATE CSMAST SET STATUS = '4' WHERE CSACCTID = V_CSACCTID;
        ELSIF V_RESULT = 'Y' THEN  --Di?n thong bao rut ti?n ky qu?
            select CSACCTID INTO V_CSACCTID from cstran s where s.tranid = V_TRANID;

            select count(0) into  V_CHECK_FLD39  from krx_stplogin s
            inner join krx_stplogout o on s.refautoid = o.autoid
            where s.mtcode = 'MT103CS' and o.tltxcd = '5513' and o.txnum = V_TRANID and s.fld39 in ('900','910') ;
            IF (V_CHECK_FLD39 != 2) then
                  P_RETURN := 5;
            ELSIF(V_CHECK_FLD39 = 2) THEN
                UPDATE CSTRAN SET STATUS = '3' WHERE TRANID = V_TRANID;
                UPDATE CSMAST SET STATUS = '3' WHERE CSACCTID = V_CSACCTID;
            END IF;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_RUTCK_2211 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE,'DD/MM/RRRR');
    V_TXDESC VARCHAR(400);
    V_AFACCTNO VARCHAR(20);
    V_SYMBOL VARCHAR2(20);
    V_TXTYPE VARCHAR(10);
    V_DETAIL VARCHAR2(2);
    V_TLID NUMBER;
    V_SETRANID NUMBER;
    V_TRADEQTTY NUMBER;
    V_RESTRICTEDQTTY NUMBER;
    V_COSPRICE      NUMBER;
    V_SEACCTID  NUMBER;
    V_COSEACCTID  NUMBER;
    V_BUSDATE VARCHAR(20);

    V_SECID  NUMBER;
    V_BRID  VARCHAR2(100);
    V_AFACCTID  NUMBER;
    V_TELLERNAME VARCHAR2(100);
    V_PCODRE VARCHAR2(100);
    V_SIDRE VARCHAR2(100);

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'R' OR V_RESULT = 'N' THEN

            SELECT AF.AFACCTNO,S.SYMBOL,SE.DETAIL,SE.QUANTITY,SE.RESTRICTEDQTTY,SE.COSTPRICE,SE.TLID,SE.TXTYPE,SE.SEACCTID,SE.CO_SEACCTID
            INTO V_AFACCTNO,V_SYMBOL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,V_COSPRICE,V_TLID,V_TXTYPE,V_SEACCTID,V_COSEACCTID
            FROM SETRAN SE, AFMAST AF, SECURITIES S WHERE SE.TRANID = V_TRANID AND SE.AFACCTID = AF.AFACCTID AND SE.SECID = S.SECID;

            SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
            IF V_RESULT = 'R'  THEN
                SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2212';
                  PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,NULL,NULL,NULL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,
                  V_COSPRICE,NULL,V_TLID,'2212',1,V_TXDESC,V_TXTYPE,V_SEACCTID,V_COSEACCTID);
            ELSIF V_RESULT = 'N'  THEN
                SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2212';
                 SELECT AF.AFACCTNO,S.SYMBOL,SE.DETAIL,SE.QUANTITY,SE.RESTRICTEDQTTY,SE.COSTPRICE,SE.TLID,SE.TXTYPE,SE.SEACCTID,SE.CO_SEACCTID
                INTO V_AFACCTNO,V_SYMBOL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,V_COSPRICE,V_TLID,V_TXTYPE,V_SEACCTID,V_COSEACCTID
                FROM SETRAN SE, AFMAST AF, SECURITIES S WHERE SE.TRANID = V_TRANID AND SE.AFACCTID = AF.AFACCTID AND SE.SECID = S.SECID;
                SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                SELECT SECID INTO V_SECID FROM SECURITIES WHERE SYMBOL = V_SYMBOL;
                SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;
                SELECT TLNAME INTO V_TELLERNAME FROM TLPROFILES WHERE TLID = V_TLID AND DELETED = 0;


                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                        SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                        RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                        DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE)
                    VALUES (V_SETRANID,TO_DATE(V_TXDATE,'DD/MM/RRRR'),setran_seq.nextval,'2212',TO_DATE(V_TXDATE,'DD/MM/RRRR'),1,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                    V_COSEACCTID,V_SECID,V_SYMBOL,V_TXTYPE,V_TRADEQTTY,V_RESTRICTEDQTTY,0,0,0,0,0,V_COSPRICE,0,NULL,V_AFACCTNO,NULL,NULL,
                    NULL,V_DETAIL,V_TRANID,V_TXDESC,0,V_TELLERNAME,TO_DATE(V_TXDATE,'DD/MM/RRRR'), NULL, NULL);

            END IF;
        ELSIF V_RESULT = 'Y' THEN
            SELECT AF.AFACCTNO,S.SYMBOL,SE.DETAIL,SE.QUANTITY,SE.RESTRICTEDQTTY,SE.COSTPRICE,SE.TLID,SE.TXTYPE,SE.SEACCTID,SE.CO_SEACCTID
            INTO V_AFACCTNO,V_SYMBOL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,V_COSPRICE,V_TLID,V_TXTYPE,V_SEACCTID,V_COSEACCTID
            FROM SETRAN SE, AFMAST AF, SECURITIES S WHERE SE.TRANID = V_TRANID AND SE.AFACCTID = AF.AFACCTID AND SE.SECID = S.SECID;

            SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
            IF V_RESULT = 'Y' THEN
                SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2213';
                  PROC_INSERT_SETRAN(V_SETRANID,V_TRANID,V_TXDATE,V_AFACCTNO,V_SYMBOL,NULL,NULL,NULL,V_DETAIL,V_TRADEQTTY,V_RESTRICTEDQTTY,
                  V_COSPRICE,NULL,V_TLID,'2213',1,V_TXDESC,V_TXTYPE,V_SEACCTID,V_COSEACCTID);
            END IF;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_XNGD_5515 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    V_CSACCTID VARCHAR(20);
    BEGIN
    P_RETURN := 0;
    pkg_log.LOGMSG('HIHAABCD V_RESULT:' || V_RESULT);

    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'Y'   THEN
            UPDATE KRX_STPLOGOUT SET TXSTATUS = 30 WHERE TXNUM = V_TRANID;
        END IF;

        IF (V_RESULT = 'R') THEN
            SELECT CSACCTID INTO V_CSACCTID FROM CSTRAN WHERE TRANID = V_TRANID AND DELETED = 0;
            UPDATE CSTRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND DELETED = 0;
            UPDATE CSMAST SET STATUS = 4 WHERE CSACCTID = V_CSACCTID AND DELETED = 0;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_TCXNGD_5516 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    V_CSACCTID VARCHAR(20);
    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'Y'   THEN
            UPDATE KRX_STPLOGOUT SET TXSTATUS = 33 WHERE TXNUM = V_TRANID;
        END IF;

        IF (V_RESULT = 'R') THEN
            SELECT CSACCTID INTO V_CSACCTID FROM CSTRAN WHERE TRANID = V_TRANID AND DELETED = 0;
            UPDATE CSTRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND DELETED = 0;
            UPDATE CSMAST SET STATUS = 4 WHERE CSACCTID = V_CSACCTID AND DELETED = 0;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_HUYMSGD_1129 (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        IF V_RESULT = 'Y'   THEN
            UPDATE CFTRAN SET STATUS = 2 WHERE TRANID = V_TRANID;
        ELSIF V_RESULT = 'N' THEN
            UPDATE CFTRAN SET STATUS = 4 WHERE TRANID = V_TRANID;
        ELSIF V_RESULT = 'R' THEN
            UPDATE CFTRAN SET STATUS = 4 WHERE TRANID = V_TRANID;
        END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_548_PHANHOI505_GIAITOA_1P (
    V_AUTOID IN NUMBER,
    V_RESULT IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    V_COUNT NUMBER := 0;
    V_FLD08 VARCHAR(20);
    V_VSDREFNUM_542 VARCHAR(20);
    V_VSDREFNUM_505 VARCHAR(20);
    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
          SELECT COUNT(0) INTO V_COUNT FROM krx_stplogin krx_548
          INNER JOIN krx_stplogin krx_542 ON  krx_548.FLD07 = krx_542.VSDREFNUM
          INNER JOIN krx_stplogin krx_505 ON  krx_542.VSDREFNUM = krx_505.FLD41
          where krx_548.AUTOID = V_AUTOID AND krx_548.txstatus = 1 AND krx_542.txstatus = 2 AND krx_542.MTCODE = '542PARE';
          if(V_COUNT = 1) THEN
                -- lấy ra trường fld08 để update vào bảng krx_semast_relive
             SELECT krx_548.FLD08,krx_542.vsdrefnum,krx_505.VSDREFNUM INTO V_FLD08,V_VSDREFNUM_542,V_VSDREFNUM_505 FROM krx_stplogin krx_548
              INNER JOIN krx_stplogin krx_542 ON  krx_548.FLD07 = krx_542.VSDREFNUM
              INNER JOIN krx_stplogin krx_505 ON  krx_542.VSDREFNUM = krx_505.FLD41
              where krx_548.AUTOID = V_AUTOID AND krx_548.txstatus = 1 AND krx_542.txstatus = 2 AND krx_542.MTCODE = '542PARE';

             select count(0) INTO V_COUNT from krx_semast_relive where VSDID = V_VSDREFNUM_542 and VSDREFNUM = V_VSDREFNUM_505;
             if (V_COUNT = 1) then
                update krx_semast_relive set REPOID_548 = V_FLD08 where VSDID = V_VSDREFNUM_542 and VSDREFNUM = V_VSDREFNUM_505;
             end if;
          END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;


 --THONG BAO GIAI TOA TOAN BO TAM GIU
    PROCEDURE PRC_MT542_GTTBTAMGIU (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT NUMBER := 0;
        V_VSDREFNUM504 VARCHAR(20);
        V_SETRANID VARCHAR(20);
        V_SETRANTXNUMID VARCHAR(20);
        V_TXDESC VARCHAR(100);
        V_AFACCTNO VARCHAR(20);
        V_AFACCTID VARCHAR(20);
        V_QUANTITY VARCHAR(20) := 0;
        V_BRID VARCHAR(20);
        V_REPOID VARCHAR(20);
        V_DETAIL VARCHAR(5);

        V_FLD15 VARCHAR(20);
        V_SYMBOL VARCHAR(200) := '';
        V_SECID VARCHAR(50) := '';
        V_REFID VARCHAR(200);
        BEGIN
              /*SELECT COUNT(0) INTO V_COUNT FROM krx_stplogin KRX
             INNER JOIN krx_semast_relive re on KRX.fld15 = re.repoid
             WHERE KRX.autoid = V_AUTOID AND KRX.mtcode = '542CORE' AND KRX.txstatus = 1; */
             /*IF (V_COUNT > 0) THEN  -- case đã từng giải toả 1 phần
                select FLD15 INTO V_REPOID from krx_stplogin where AUTOID = V_AUTOID;

             END IF;
             IF(V_COUNT = 0) THEN  -- case giải toả toàn phần luôn trực tiếp

             END IF;*/

             SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
               SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;
                SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2354';
                SELECT FLD06,FLD15 INTO V_AFACCTNO,V_FLD15 from krx_stplogin where autoid = V_AUTOID;
                 SELECT SUBSTR(V_AFACCTNO, 1, INSTR(V_AFACCTNO, '-') - 1) INTO V_AFACCTNO FROM dual;

                 select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                IF v_count > 0 then
                    V_DETAIL := 'Y';
                end if;

                select count(0) INTO v_count from krx_semast_relive where REPOID_548 = V_FLD15;
                if(v_count = 1) then
                    select REFID INTO V_REFID from krx_semast_relive where REPOID_548 = V_FLD15;
                    select secid,SYMBOL,QUANTITY INTO v_secid,V_SYMBOL,V_QUANTITY from setran where tranid = V_REFID and deleted = 0 and tltxcd = 2352;
                end if;


                 SELECT AFACCTID INTO V_AFACCTID FROM afmast where AFACCTNO = V_AFACCTNO And deleted = 0;
               SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);

                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                            VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2354',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,'',
                            '',v_secid,V_SYMBOL,'',V_QUANTITY,0,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,NULL,
                            NULL,V_DETAIL,'',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID);

             UPDATE krx_stplogin set txstatus = 2 where autoid = V_AUTOID;
        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

        --THONG BAO GIAI TOA TOAN BO TAM GIU
    PROCEDURE PRC_MT506_GTTBTAMGIU_1P (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT NUMBER := 0;
         V_FLD07 varchar(20);
         V_FLD10 varchar(20);
         V_AUTOID_KRX_RE varchar(20);

         V_MT506_542 VARCHAR(20);
         V_MT506_505 VARCHAR(20);
         V_MT542_AUTOID VARCHAR(20);
         V_REPO_MT540 VARCHAR(20);
        BEGIN


            SELECT FLD07,FLD10 INTO V_FLD07,V_FLD10 FROM krx_stplogin where AUTOID = V_AUTOID;
            SELECT COUNT(0) INTO V_COUNT FROM krx_semast_relive where REPOID_548 = V_FLD10;
            IF(V_COUNT = 1) THEN
                    SELECT AUTOID INTO V_AUTOID_KRX_RE FROM krx_semast_relive where REPOID_548 = V_FLD10;
                    UPDATE krx_semast_relive SET REPOID = V_FLD07 WHERE AUTOID = V_AUTOID_KRX_RE;
            END IF;

            UPdate krx_stplogin set txstatus = 2 where AUTOID = V_AUTOID;

            /* 20240204 - DUYNT - THÊM XỬ LÍ CHO ĐIỆN 506 GIẢI TOẢ CẦM CỐ 1 PHẦN*/

            SELECT FLD07,FLD14 INTO V_MT506_505,V_MT506_542 FROM krx_stplogin where AUTOID = V_AUTOID;
             SELECT FLD07 INTO V_MT542_AUTOID FROM krx_stplogin where FLD08 = V_MT506_542;
             SELECT FLD26 INTO V_REPO_MT540 FROM krx_stplogout where AUTOID = V_MT542_AUTOID AND MTCODE = 'MT542ACQNE';

            SELECT COUNT(*) INTO V_COUNT FROM RELEASE_MORTAGE A WHERE A.autoid_mt542 = V_MT542_AUTOID AND A.DELETED = 0;
            IF V_COUNT > 0 THEN
                PKG_LOG.LOGMSG('ĐIỆN 506 CỦA GIẢI TOẢ CẦM CỐ 1 PHẦN: V_AUTOID,  V_MT506_542' || V_AUTOID || ', ' || V_REPO_MT540);
                UPDATE RELEASE_MORTAGE A
                SET A.MT506_505 = V_MT506_505, A.mt506_542 = V_MT506_542
                WHERE A.autoid_mt542 = V_MT542_AUTOID;
            END IF;

        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

        PROCEDURE PRC_MT505_GTTBTAMGIU_1P (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
         V_VSDREFNUM varchar(20);
         V_AUTOID_KRX_RELIVE  varchar(20);
         V_REFID  varchar(20);
         V_QUANTITY  varchar(20);
         V_RE_REFID varchar(20);
         V_RE_AUTOID varchar(20);
         V_ISIN varchar(30);
         V_VALUE varchar(20);
         V_SYMBOL varchar(20);

        BEGIN
        P_RETURN := 0;
            /*xly update quantity đúng với số tiền giải toả 1 phần*/
            SELECT COUNT(0) INTO V_COUNT FROM KRX_STPLOGIN WHERE AUTOID = V_AUTOID AND TXSTATUS = 1;
            IF(V_COUNT = 1) then

                SELECT VSDREFNUM INTO V_VSDREFNUM FROM KRX_STPLOGIN WHERE AUTOID = V_AUTOID AND TXSTATUS = 1;
                select count(0) into V_COUNT from krx_semast_relive a where a.VSDREFNUM=V_VSDREFNUM;
                if(V_COUNT = 1)then

                    SELECT AUTOID,REFID INTO V_AUTOID_KRX_RELIVE,V_REFID FROM krx_semast_relive where VSDREFNUM=V_VSDREFNUM;
                   select sum(QTTY) INTO V_QUANTITY from krx_semast_relivefld s where s.reliveid = V_AUTOID_KRX_RELIVE;
                   UPDATE SETRAN SET QUANTITY = V_QUANTITY WHERE TLTXCD = 2352 AND TRANID = V_REFID;

                   select AUTOID,REFID into V_RE_AUTOID,V_RE_REFID from krx_semast_relive a where a.VSDREFNUM=V_VSDREFNUM;
                   SELECT COUNT(0) INTO V_COUNT FROM SETRAN S WHERE S.TRANID = V_RE_REFID AND DELETED = 0 AND TLTXCD = '2352';
                         IF(V_COUNT = 1) THEN
                             FOR V_DR IN (select * from krx_semast_relivefld s where s.RELIVEID = V_RE_AUTOID) LOOP
                                V_ISIN := V_DR.ISIN;
                                  select SYMBOL INTO V_SYMBOL from securities s where s.deleted = 0 and s.isincode = V_ISIN;
                                V_VALUE := V_VALUE || '|' || V_SYMBOL;
                            END LOOP;
                            SELECT REGEXP_REPLACE(V_VALUE, '^\|') INTO V_VALUE  FROM DUAL;
                             UPDATE SETRAN SET SYMBOL = V_VALUE WHERE TRANID = V_RE_REFID AND DELETED = 0 AND TLTXCD = '2352';
                     end if;
                end if;
            end if;

        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

PROCEDURE PRC_MSG_PHONGTOACK_YCAUTAMGIU (
    V_TRANID IN NUMBER,
    P_RETURN OUT NUMBER
    )
    IS
    V_REFNUM VARCHAR(20);
    V_PREPDATE VARCHAR(20);
    V_SYMBOL VARCHAR(20);
    V_QUANTITY VARCHAR(20);
    V_BLOCKPLACE VARCHAR(20);
    V_RELAMESSAGE VARCHAR(20);
    V_NOI_NHAN_PHONG_TOA VARCHAR(20);
    V_RESTRICTEDQTTY VARCHAR(20);
    V_TXDESC VARCHAR(100);
    V_SETRANID VARCHAR(20);
    V_AFACCTID VARCHAR(20);
    V_AFACCTNO VARCHAR(20);
    V_SECID VARCHAR(20);
    V_BRID VARCHAR(10);
    V_AUTOID VARCHAR(10);
    V_VSDREFNUM VARCHAR(20);
    V_ISINCODE VARCHAR(20);
    V_IDFINTRANINVSD VARCHAR(20);
    V_COUNT NUMBER := 0;

    BEGIN
    P_RETURN := 0;


    --LAY THONG TIN GIAO DICH
                SELECT COUNT(0) INTO V_COUNT FROM (
                    select krx504.AUTOID,krx504.VSDREFNUM,krx504.FLD04 ,krx504.FLD05 ,krx504.fld06 ,
                    krx504.FLD07 , krx504.FLD08  , krx504.FLD09  ,krx504.FLD10  ,
                    krx504.FLD11  ,krx504.FLD12
                      from krx_stplogin krx504,krx_stplogin krx540 where krx504.MTCODE  = '504' and krx540.mtcode = '540NOTI' and krx504.FLD09 = krx540.VSDREFNUM
                     and krx540.txstatus = 1   and krx504.autoid = V_TRANID
                );

                 IF   V_COUNT = 1 THEN
                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                     select krx504.AUTOID,krx504.VSDREFNUM,krx504.FLD04 ,krx504.FLD05 ,krx504.fld06 ,
                        krx504.FLD07 , krx504.FLD08  , krx504.FLD09  ,krx504.FLD10  ,
                        krx504.FLD11  ,krx504.FLD12,krx504.FLD13
                        INTO V_AUTOID,V_VSDREFNUM,V_REFNUM,V_PREPDATE,V_ISINCODE,V_QUANTITY,V_BLOCKPLACE,V_RELAMESSAGE,V_NOI_NHAN_PHONG_TOA,V_AFACCTNO,V_RESTRICTEDQTTY,V_IDFINTRANINVSD
                         from krx_stplogin krx504,krx_stplogin krx540 where krx504.MTCODE  = '504' and krx540.mtcode = '540NOTI' and krx504.FLD09 = krx540.VSDREFNUM
                         and krx540.txstatus = 1 and krx540.txstatus = 1 and krx504.autoid = V_TRANID;


                    SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2250';
                    SELECT SECID,SYMBOL INTO V_SECID,V_SYMBOL FROM SECURITIES WHERE ISINCODE = V_ISINCODE;
                    SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                    SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;


                    INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_AUTOID,'2250',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,'',
                        '',V_SECID,V_SYMBOL,'',V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,NULL,
                        NULL,'N','',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,V_NOI_NHAN_PHONG_TOA,V_IDFINTRANINVSD);
                    UPDATE KRX_STPLOGIN SET TXSTATUS = 3 WHERE VSDREFNUM = V_RELAMESSAGE;
                END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_GIAITOACK_GTOATAMGIU (
    V_TRANID IN NUMBER,
    P_RETURN OUT NUMBER
    )
    IS

    V_REFNUM VARCHAR(20);
    V_PREPDATE VARCHAR(20);
    V_SYMBOL VARCHAR(20);
    V_QUANTITY NUMBER := 0;
    V_BLOCKPLACE VARCHAR(20);
    V_RELAMESSAGE VARCHAR(20);
    V_NOI_NHAN_PHONG_TOA VARCHAR(20);
    V_RESTRICTEDQTTY VARCHAR(20);
    V_TXDESC VARCHAR(100);
    V_SETRANID VARCHAR(20);
    V_AFACCTID VARCHAR(20);
    V_AFACCTNO VARCHAR(20);
    V_SECID VARCHAR(20);
    V_BRID VARCHAR(10);
    V_AUTOID VARCHAR(10);
    V_VSDREFNUM VARCHAR(20);
    V_ISINCODE VARCHAR(20);
    V_COUNT NUMBER := 0;
    V_TXNUM VARCHAR(20);

    V_QUANTITYGIAITOA NUMBER := 0;

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
                 SELECT COUNT(0) INTO V_COUNT FROM (
                    SELECT s.AUTOID,s.VSDREFNUM,se.txnum,s1.FLD05 ,s1.fld06 ,
                    s1.FLD07 , s1.FLD08  , s1.FLD09  ,s1.FLD10  ,
                    s1.FLD11  ,s1.FLD12
                     from krx_stplogin s, setran se,krx_stplogin s1
                     where s.MTCODE  = '542NOTI' and se.tltxcd =  '2250' and s1.autoid = se.txnum and s.fld13 = s1.FLD09 and s1.TXSTATUS = 2 and s.autoid = V_TRANID
                 );
                IF   V_COUNT = 1 THEN

                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                    SELECT s.AUTOID,s.VSDREFNUM,se.txnum,s1.FLD05 ,s1.fld06 ,
                    s1.FLD07 , s1.FLD08  , s1.FLD09  ,s1.FLD10  ,
                    s1.FLD11  ,s1.FLD12,s.fld08
                    INTO V_AUTOID,V_VSDREFNUM,V_TXNUM,V_PREPDATE,V_ISINCODE,
                    V_QUANTITY,V_BLOCKPLACE,V_RELAMESSAGE,V_NOI_NHAN_PHONG_TOA,V_AFACCTNO,V_RESTRICTEDQTTY,V_QUANTITYGIAITOA
                     from krx_stplogin s, setran se,krx_stplogin s1
                     where s.MTCODE  = '542NOTI' and se.tltxcd =  '2250' and s1.autoid = se.txnum and s.fld13 = s1.FLD09 and s1.TXSTATUS = 2  and s.autoid = V_TRANID;

                    IF (V_QUANTITYGIAITOA = V_QUANTITY) THEN -- TOÀN PHẦN
                        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2255';
                        SELECT SECID,SYMBOL INTO V_SECID,V_SYMBOL FROM SECURITIES WHERE ISINCODE = V_ISINCODE;
                        SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                        SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;

                        INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA)
                            VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_AUTOID,'2255',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,'',
                            '',V_SECID,V_SYMBOL,'',V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,NULL,
                            NULL,'N','',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,V_NOI_NHAN_PHONG_TOA);
                                                    UPDATE KRX_STPLOGIN SET TXSTATUS = 3 WHERE VSDREFNUM = V_RELAMESSAGE;

                    END IF;
                END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_MSG_GIAITOACK_GTOATAMGIU_1PHAN (
    V_TRANID IN NUMBER,
    P_RETURN OUT NUMBER
    )
    IS

    V_REFNUM VARCHAR(20);
    V_PREPDATE VARCHAR(20);
    V_SYMBOL VARCHAR(20);
    V_QUANTITY NUMBER := 0;
    V_BLOCKPLACE VARCHAR(20);
    V_RELAMESSAGE_542 VARCHAR(20);
    V_RELAMESSAGE_504 VARCHAR(20);
    V_NOI_NHAN_PHONG_TOA VARCHAR(20);
    V_RESTRICTEDQTTY VARCHAR(20);
    V_TXDESC VARCHAR(100);
    V_SETRANID VARCHAR(20);
    V_AFACCTID VARCHAR(20);
    V_AFACCTNO VARCHAR(20);
    V_SECID VARCHAR(20);
    V_BRID VARCHAR(10);
    V_AUTOID VARCHAR(10);
    V_VSDREFNUM VARCHAR(20);
    V_ISINCODE VARCHAR(20);
    V_COUNT NUMBER := 0;
    V_TXNUM VARCHAR(20);

    V_QUANTITYGIAITOA1PHAN NUMBER := 0;

    BEGIN
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
                 SELECT COUNT(0) INTO V_COUNT FROM (
                    select krx_505.AUTOID,krx_505.VSDREFNUM,se.txnum,krx_505.FLD05 ,krx_505.fld06 ,
                    krx_505.FLD07 ,krx_505.FLD08  , krx_505.FLD09  ,krx_505.FLD10  ,
                    krx_505.FLD11  ,krx_504.FLD07
                    from krx_stplogin krx_505,krx_stplogin krx_542,setran se,krx_stplogin krx_504
                     where krx_542.VSDREFNUM = krx_505.FLD09
                      and krx_504.VSDREFNUM = krx_505.FLD10
                     and se.tltxcd =  '2250' and krx_504.autoid = se.txnum
                      and krx_504.autoid = se.txnum and krx_504.TXSTATUS = 2 and krx_505.autoid = V_TRANID
                 );
                IF   V_COUNT = 1 THEN
                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                    select krx_505.AUTOID,krx_505.VSDREFNUM,se.txnum,krx_505.FLD05 ,krx_505.fld06 ,
                    krx_505.FLD07 ,krx_505.FLD08  , krx_505.FLD09  ,krx_505.FLD10  ,
                    krx_505.FLD11,krx_505.FLD12  ,krx_504.FLD07
                    INTO V_AUTOID,V_VSDREFNUM,V_TXNUM,V_PREPDATE,V_ISINCODE,
                    V_QUANTITYGIAITOA1PHAN,V_BLOCKPLACE,V_RELAMESSAGE_542,V_RELAMESSAGE_504,V_AFACCTNO,V_RESTRICTEDQTTY,V_QUANTITY
                    from krx_stplogin krx_505,krx_stplogin krx_542,setran se,krx_stplogin krx_504
                     where krx_542.VSDREFNUM = krx_505.FLD09
                      and krx_504.VSDREFNUM = krx_505.FLD10
                     and se.tltxcd =  '2250' and krx_504.autoid = se.txnum
                      and krx_504.autoid = se.txnum and krx_504.TXSTATUS = 2 and krx_505.autoid = V_TRANID;

                    IF (V_QUANTITYGIAITOA1PHAN < V_QUANTITY) THEN -- 1 PHẦN
                        SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2256';
                        SELECT SECID,SYMBOL INTO V_SECID,V_SYMBOL FROM SECURITIES WHERE ISINCODE = V_ISINCODE;
                        SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                        SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;

                        INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA)
                            VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_AUTOID,'2256',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,'',
                            '',V_SECID,V_SYMBOL,'',V_QUANTITYGIAITOA1PHAN,V_RESTRICTEDQTTY,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,NULL,
                            NULL,'N','',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,V_NOI_NHAN_PHONG_TOA);
                     END IF;
                END IF;

        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END ;

PROCEDURE PRC_504_PHONGTOA (
            V_VSDREFNUM IN VARCHAR2,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
          V_REFID NUMBER := 0;
          V_ISIN VARCHAR(30);
          V_VALUE VARCHAR(200) := '';
          V_SYMBOL VARCHAR(20);

          V_FLD41 VARCHAR(20); --krx_custody.vsdid
        BEGIN
        P_RETURN := 0;
            /*xly update MCK cho setran = 2250*/

            SELECT COUNT(0) INTO V_COUNT FROM KRX_STPLOGIN WHERE VSDREFNUM = V_VSDREFNUM AND TXSTATUS = 1 AND MTCODE = '504';
            IF(V_COUNT = 1) then
                 SELECT  FLD41 INTO V_FLD41 FROM KRX_STPLOGIN WHERE VSDREFNUM = V_VSDREFNUM AND TXSTATUS = 1 AND MTCODE = '504';
                SELECT COUNT(0) INTO V_COUNT FROM krx_semast_custody WHERE VSDREFNUM = V_VSDREFNUM and vsdid = V_FLD41;
                    if(V_COUNT > 0)then
                        select distinct REFID INTO V_REFID from krx_semast_custody s where s.VSDREFNUM = V_VSDREFNUM and vsdid = V_FLD41;
                        SELECT COUNT(0) INTO V_COUNT FROM SETRAN S WHERE S.TRANID = V_REFID AND DELETED = 0;
                        IF(V_COUNT = 1) THEN
                            FOR V_DR IN (select * from krx_semast_custody s where s.VSDREFNUM = V_VSDREFNUM and vsdid = V_FLD41) LOOP
                                V_ISIN := V_DR.ISIN;
                                  select SYMBOL INTO V_SYMBOL from securities s where s.deleted = 0 and s.isincode = V_ISIN;
                                V_VALUE := V_VALUE || '|' || V_SYMBOL;
                            END LOOP;
                            SELECT REGEXP_REPLACE(V_VALUE, '^\|') INTO V_VALUE  FROM DUAL;
                            UPDATE SETRAN SET SYMBOL = V_VALUE WHERE TRANID = V_REFID AND DELETED = 0;
                     end if;
                end if;
            END IF;
            COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

PROCEDURE PRC_MSG_NHANCKTUNGOAI (
    V_TRANID IN NUMBER,
    V_RESULT IN VARCHAR2,
    V_TLTXCD IN VARCHAR2,
    P_RETURN OUT NUMBER
    )
    IS
    -- SETRAN 2243
    V_SETRANID NUMBER;
    V_SETRANTXNUM NUMBER;
    V_SEMASTID NUMBER;
    V_COUNT NUMBER := 0;
    V_AFACCTID VARCHAR(20);
    V_SECID VARCHAR(20);
    V_BUSDATE VARCHAR(20);
    V_REFAUTOID VARCHAR(20);
    V_FLD24 NUMBER;
    V_TXTYPE VARCHAR(20);
    V_QUANTITY NUMBER;
    V_TRADEQTTY NUMBER;
    V_METHOD_TRANS VARCHAR(20);
    V_TXDESC VARCHAR(50);
    V_CHECK_HCCN NUMBER;
    V_CAID VARCHAR(25);
    V_QTITY NUMBER;
    V_BRID VARCHAR(50);
    V_TXDATE VARCHAR2(20) := TO_CHAR(F_BUSDATE, 'DD/MM/RRRR');
    V_TLID VARCHAR2(10);
    V_SEACCTID NUMBER;
    V_SYMBOL VARCHAR2(20);
    V_COSTPRICE NUMBER;
    V_RESTRICTEDQTTY NUMBER;
    V_FIRMID NUMBER;
    V_AFACCTNO VARCHAR2(20);
    V_CO_AFACCTNO VARCHAR2(20);
    V_CO_AFACCTNAME VARCHAR2(150);
    V_DETAIL VARCHAR2(1) := 'N';
    V_TLTX VARCHAR2(20) := '';
    V_CO_AFACCTID NUMBER;
    V_CO_SEACCTID NUMBER;
    V_TXDESC_3330 VARCHAR2(150);

    --CATRAN 3314
    V_CATRANID VARCHAR2(20);
    V_CATRANTXNUM VARCHAR2(20);
    V_TXDESC_3325 VARCHAR2(2000);
    V_EXSYMBOL VARCHAR2(30);
    V_INSINCODE VARCHAR2(30);

    BEGIN
    P_RETURN := 0;
        IF V_TLTXCD = '2243' THEN
            IF V_RESULT = 'Y'   THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                PKG_LOG.LOGMSGALL('DUONGVV CEHCK -' || V_TRANID) ;

                    select REFAUTOID INTO V_REFAUTOID from krx_stplogin s where s.TXNUM = V_TRANID and s.fld01 = 'Y' AND s.mtcode = 'MT540NER';
                    /*SELECT krx.fld24 INTO V_FLD24 FROM krx_stplogout krx where krx.AUTOID = V_REFAUTOID;
                    IF V_FLD24 = 0 THEN
                        V_TXTYPE := '09|12'; -- lấy ra txtype là chờ giao dịch
                    ELSIF V_FLD24 = 1 THEN
                        V_TXTYPE := '09|13'; -- lấy ra txtype là giao dịch
                    END IF;*/
                     select METHOD_TRANS INTO V_METHOD_TRANS from krx_receive_case s where s.reftranid = V_TRANID;
                     IF V_METHOD_TRANS = 'Y' THEN
                        V_TXTYPE := '09|12'; -- lấy ra txtype là chờ giao dịch
                    ELSIF V_METHOD_TRANS = 'N' THEN
                        V_TXTYPE := '09|13'; -- lấy ra txtype là giao dịch
                    END IF;
                    select F_BUSDATE INTO V_BUSDATE from dual;
                    SELECT AFACCTID,SECID,QUANTITY INTO V_AFACCTID,V_SECID,V_QUANTITY FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                    /*INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                        (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);*/
                    SELECT COUNT(0) INTO V_COUNT FROM SEMAST S WHERE S.afacctid = V_AFACCTID and s.secid = V_SECID AND s.DELETED = 0;
                    IF (V_COUNT = 1) THEN -- xly số dư trong semast
                        SELECT SEACCTID,TRADEQTTY INTO V_SEMASTID,V_TRADEQTTY FROM SEMAST S WHERE S.afacctid = V_AFACCTID and s.secid = V_SECID AND s.DELETED = 0;
/*                        UPDATE SEMAST SET TRADEQTTY = V_TRADEQTTY + V_QUANTITY WHERE afacctid = V_AFACCTID and secid = V_SECID AND DELETED = 0;
*/                    ELSE -- ko có trong semast thì thêm mới bản ghi
                        SELECT SEMAST_SEQ.NEXTVAL INTO V_SEMASTID FROM DUAL;
                        INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                        (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);
                    END IF;

                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                    SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUM FROM DUAL;
                    SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2227';
                    select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                             IF v_count > 0 then
                                V_DETAIL := 'Y';
                            end if;
                    SELECT FLD24,FLD38,FLD26 INTO V_CHECK_HCCN,V_CAID,V_QTITY FROM krx_stplogout where TXNUM = V_TRANID and AUTOID = V_REFAUTOID; -- check là hạn chế nhượng hay tdo chuyển nhượng
                    IF V_CHECK_HCCN = 0 then -- HCNN
                        INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,RESTRICTEDQTTY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                        SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2227',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,V_SEMASTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,V_TXTYPE,RESTRICTEDQTTY,V_TRANID,V_DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                        FROM SETRAN WHERE TRANID =  V_TRANID ;
                    ELSIF V_CHECK_HCCN = 1 THEN --TDCN
                        INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                        SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2227',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,V_SEMASTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,V_TXTYPE,QUANTITY,V_TRANID,V_DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                        FROM SETRAN WHERE TRANID =  V_TRANID ;
                    END IF;
                     UPDATE SETRAN SET STATUS = 2 WHERE TLTXCD = '2243' AND TRANID = V_TRANID AND DELETED = 0;
                     UPDATE krx_receive_case SET STATUS = 2 WHERE TLTXCD = '2243' AND REFTRANID = V_TRANID AND DELETED = 0;

                    /* IF LENGTH(V_CAID) > 0 THEN

                        SELECT TLID,SEACCTID,SECID,SYMBOL,TXTYPE,QUANTITY,COSTPRICE,RESTRICTEDQTTY,FIRMID,AFACCTNO,CO_AFACCTNO,CO_AFACCTNAME,DETAIL, TLTXCD, CO_AFACCTID, CO_SEACCTID, AFACCTID
                        INTO V_TLID,V_SEACCTID,V_SECID,V_SYMBOL,V_TXTYPE,V_QUANTITY,V_COSTPRICE,V_RESTRICTEDQTTY,V_FIRMID,V_AFACCTNO,V_CO_AFACCTNO,V_CO_AFACCTNAME,V_DETAIL, V_TLTX, V_CO_AFACCTID, V_CO_SEACCTID, V_AFACCTID
                        FROM SETRAN WHERE TLTXCD IN ('2243') AND TRANID = V_TRANID;
                        SELECT VN_TXDESC INTO V_TXDESC_3330 FROM tltx WHERE TLTXCD = '3330';
                        V_BRID := 'VN0010404';
                        FOR P_INSERT IN (
                        SELECT (CASE WHEN DT.CATYPE = '01' THEN DT.QUANTITY  ELSE TRUNC((DT.QUANTITY / DT.R_LEFT) * DT.R_RIGHT, 4)  END) AS RIGHTQTTY,
                        F_ROUND_RIGHT(DT.CATYPE, DT.ROUNDUORD, DT.ROUNDTYPE, DT.QUANTITY, DT.R_LEFT, DT.R_RIGHT, DT.EXPRICE) RIGHT_QTTY,
                        DT.CAID
                        FROM (SELECT CA.*, V_QTITY AS QUANTITY,
                            SUBSTR(CA.RIGHTRATE, 1, CASE WHEN INSTR(CA.RIGHTRATE, ':') = 0 THEN INSTR(CA.RIGHTRATE, '/') - 1 ELSE INSTR(CA.RIGHTRATE, ':') - 1 END) AS R_LEFT,
                            SUBSTR(CA.RIGHTRATE, CASE WHEN INSTR(CA.RIGHTRATE, ':') = 0 THEN INSTR(CA.RIGHTRATE, '/') + 1 ELSE INSTR(CA.RIGHTRATE, ':') + 1 END) AS R_RIGHT
                            FROM camast CA WHERE
                            CA.caid IN (SELECT REGEXP_SUBSTR(V_CAID, '[^|]+', 1, LEVEL) CAID FROM DUAL
                                CONNECT BY REGEXP_SUBSTR(V_CAID, '[^|]+', 1, LEVEL) IS NOT NULL)
                            AND CA.catype IN (01, 02, 03, 13, 06, 07)
                            AND CA.status = 03
                        )DT)
                        LOOP
                            PROC_INSERT_CATRAN(CATRAN_SEQ.NEXTVAL, V_TXDATE, V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_CO_AFACCTNO, V_CO_AFACCTNAME, V_CO_AFACCTID, '', V_QTITY,
                            P_INSERT.CAID, V_FIRMID, V_TLID, '3330', V_TXDESC_3330, 1, V_BRID, V_SETRANID, 0, 0, V_SEACCTID);
                        END LOOP;
                     END IF;*/
                END IF;
            END IF;
            IF V_RESULT = 'R' OR  V_RESULT = 'N' THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
/*                     UPDATE SETRAN SET STATUS = 4 WHERE TRANID = V_TRANID ;*/
                       UPDATE krx_receive_case SET STATUS = 1,reftranid = null where reftranid = V_TRANID;
                       UPDATE SETRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND TLTXCD = '2243';
                END IF;
            END IF;
        ELSIF V_TLTXCD = '2356' THEN
            IF V_RESULT = 'Y'   THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                    select REFAUTOID INTO V_REFAUTOID from krx_stplogin s where s.TXNUM = V_TRANID and s.fld01 = 'Y' AND s.mtcode = 'MT540NER';
                    SELECT se.txtype INTO V_TXTYPE FROM setran se WHERE se.tranid = v_tranid AND se.deleted = 0;
                    select F_BUSDATE INTO V_BUSDATE from dual;
                    SELECT AFACCTID,SECID,QUANTITY INTO V_AFACCTID,V_SECID,V_QUANTITY FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                    SELECT COUNT(0) INTO V_COUNT FROM SEMAST S WHERE S.afacctid = V_AFACCTID and s.secid = V_SECID AND s.DELETED = 0;
                    IF (V_COUNT = 1) THEN -- xly số dư trong semast
                        SELECT SEACCTID,TRADEQTTY INTO V_SEMASTID,V_TRADEQTTY FROM SEMAST S WHERE S.afacctid = V_AFACCTID and s.secid = V_SECID AND s.DELETED = 0;
                    ELSE -- ko có trong semast thì thêm mới bản ghi
                        SELECT SEMAST_SEQ.NEXTVAL INTO V_SEMASTID FROM DUAL;
                        INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                        (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);
                    END IF;

                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                    SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUM FROM DUAL;
                    SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2227';

                    SELECT FLD24,FLD38,FLD26 INTO V_CHECK_HCCN,V_CAID,V_QTITY FROM krx_stplogout where TXNUM = V_TRANID and AUTOID = V_REFAUTOID; -- check là hạn chế nhượng hay tdo chuyển nhượng
                    SELECT COUNT(1) INTO v_count FROM afmast af WHERE af.refafacctid = (
                        SELECT se.afacctid FROM setran se WHERE se.tranid = v_tranid
                    ) AND af.status = 2 AND af.deleted = 0;

                    IF V_COUNT <> 0 THEN
                        V_DETAIL := 'Y';
                    END IF;
                    IF V_CHECK_HCCN = 0 then -- HCNN
                        INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,RESTRICTEDQTTY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                        SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2227',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,V_SEMASTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,V_TXTYPE,RESTRICTEDQTTY,V_TRANID,DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                        FROM SETRAN WHERE TRANID =  V_TRANID ;
                    ELSIF V_CHECK_HCCN = 1 THEN --TDCN
                        INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                        SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2227',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,V_SEMASTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,V_TXTYPE,QUANTITY,V_TRANID,DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                        FROM SETRAN WHERE TRANID =  V_TRANID ;
                    END IF;
                     UPDATE SETRAN SET STATUS = 2 WHERE TLTXCD = V_TLTXCD AND TRANID = V_TRANID AND DELETED = 0;
                     UPDATE krx_receive_case SET STATUS = 2 WHERE TLTXCD = V_TLTXCD AND REFTRANID = V_TRANID AND DELETED = 0;
                END IF;
            END IF;
            IF V_RESULT = 'R' OR  V_RESULT = 'N' THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                       UPDATE krx_receive_case SET STATUS = 1,reftranid = null where reftranid = V_TRANID;
                       UPDATE SETRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND TLTXCD = V_TLTXCD;
                END IF;
            END IF;
        ELSIF (V_TLTXCD = '3314') THEN
             IF V_RESULT = 'Y'   THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                     -- xử lý insert vào setran
                    SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
                    SELECT CATRAN_TXNUM_SEQ.NEXTVAL INTO V_CATRANTXNUM FROM DUAL;
                    SELECT VN_TXDESC INTO V_TXDESC_3325 FROM TLTX WHERE TLTXCD = '3325';
                    SELECT SYMBOL INTO V_INSINCODE FROM CATRAN WHERE TRANID =  V_TRANID;
                    SELECT SECID INTO V_SECID  FROM camast s where s.EXSYMBOL = V_INSINCODE;
                    SELECT s.symbol into V_SYMBOL  FROM securities s where s.SECID = V_SECID;

                    INSERT INTO CATRAN  (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,CAID,SECID
                                        ,AFACCTID,REFAFACCTID, CO_AFACCTNO,SYMBOL,QUANTITY,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE,AFACCTNO)
                    SELECT V_CATRANID,TXDATE,V_CATRANTXNUM,'3325',BUSDATE,1,OVRSTS,BRID,TLID,CHKID,CAID,V_SECID,
                                        AFACCTID,REFAFACCTID,CO_AFACCTNO,V_SYMBOL,QUANTITY,DETAIL,V_TXDESC_3325,DELETED,CREATED_BY,CREATED_DATE,AFACCTNO
                    FROM CATRAN WHERE TRANID = V_TRANID ;

                     UPDATE CATRAN SET STATUS = 2 WHERE TLTXCD = '3314' AND TRANID = V_TRANID AND DELETED = 0;
                     UPDATE krx_receive_case SET STATUS = 2 WHERE TLTXCD = '3314' AND REFTRANID = V_TRANID AND DELETED = 0;

                END IF;
            END IF;
            IF V_RESULT = 'R' OR  V_RESULT = 'N' THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
/*                     UPDATE SETRAN SET STATUS = 4 WHERE TRANID = V_TRANID ;*/
                       UPDATE krx_receive_case SET STATUS = 1,reftranid = null where reftranid = V_TRANID;
                       UPDATE CATRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND TLTXCD = '3314';
                END IF;
            END IF;
        ELSIF V_TLTXCD = '3350' THEN
            IF V_RESULT = 'Y' THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                     -- xử lý insert vào setran
                    SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
                    SELECT CATRAN_TXNUM_SEQ.NEXTVAL INTO V_CATRANTXNUM FROM DUAL;
                    SELECT VN_TXDESC INTO V_TXDESC_3325 FROM TLTX WHERE TLTXCD = '3325';
                    SELECT SYMBOL, CAID INTO V_INSINCODE, V_CAID FROM CATRAN WHERE TRANID =  V_TRANID;
                    SELECT SECID INTO V_SECID  FROM camast s where s.caid = V_CAID;
                    SELECT s.symbol into V_SYMBOL  FROM securities s where s.SECID = V_SECID;

                    INSERT INTO CATRAN  (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,CHKID,CAID,SECID
                                        ,AFACCTID,REFAFACCTID, CO_AFACCTNO,SYMBOL,QUANTITY,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE,AFACCTNO,
                                        co_firm, co_afname)
                    SELECT V_CATRANID,TXDATE,V_CATRANTXNUM,'3325',BUSDATE,1,OVRSTS,BRID,TLID,CHKID,CAID,V_SECID,
                                        AFACCTID,REFAFACCTID,CO_AFACCTNO,V_SYMBOL,QUANTITY,DETAIL,V_TXDESC_3325,DELETED,CREATED_BY,CREATED_DATE,AFACCTNO,
                                        co_firm, co_afname
                    FROM CATRAN WHERE TRANID = V_TRANID;

                     UPDATE CATRAN SET STATUS = 2 WHERE TLTXCD = '3350' AND TRANID = V_TRANID AND DELETED = 0;
                     UPDATE krx_receive_case SET STATUS = 2 WHERE TLTXCD = '3350' AND REFTRANID = V_TRANID AND DELETED = 0;

                END IF;
            ELSIF v_result IN ('R','N') THEN
                IF V_RESULT = 'R' OR  V_RESULT = 'N' THEN
                -- xly insert dlieu vào semast
                SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TRANID = V_TRANID AND DELETED = 0;
                IF V_COUNT = 1 THEN
                       UPDATE krx_receive_case SET STATUS = 1,reftranid = null where reftranid = V_TRANID;
                       UPDATE CATRAN SET STATUS = 4 WHERE TRANID = V_TRANID AND TLTXCD = '3350';
                END IF;
            END IF;
            END IF;
        END IF;
    P_RETURN := 0;
    --LAY THONG TIN GIAO DICH
        COMMIT;
EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    ROLLBACK ;
    P_RETURN:=-1;
END;

--Xác nhận chuyển nhượng quyền ra ngoài (MT542RTNE)
PROCEDURE PRC_TRANSRIGHTOFFOUTWARD(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;
        V_COUNT_EXIST number;
        V_SYMBOL VARCHAR2(100);
        V_CATRANID NUMBER;
        V_AFACCTID NUMBER;
        V_COAFACCTNIN VARCHAR2(20);
        V_COAFNAME VARCHAR2(200);
        V_REAFACCTID NUMBER;
        V_DETAIL VARCHAR2(100);
        V_QUANTITY NUMBER;
        V_CAID NUMBER;
        V_COFIRMID NUMBER;
        V_TELLTERID NUMBER;
        V_TLTXCD VARCHAR2(5);
        V_TXDESC VARCHAR2(100);
        V_STATUS NUMBER;
        V_BRID VARCHAR2(10);
        V_REFTRANID NUMBER;
        V_EXERIGHTQTTY NUMBER;
        V_AMOUNT NUMBER;
        V_CIACCTID NUMBER;
        V_AFACCTNO VARCHAR2(30);
        V_COAFACCTNO VARCHAR2(30);

        BEGIN
        P_RETURN := 0;
        /*IF P_TYPE = 'A' THEN -- Điện xác nhận
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE CAMAST SET STATUS = '03' WHERE CAID = P_CAID AND STATUS = '02';*/
        SELECT A.AFACCTNO, A.SYMBOL, A.AFACCTID, A.CO_AFACCTNO, A.CO_AFNAME, A.REFAFACCTID, A.DETAIL, A.QUANTITY, A.CAID, A.CO_FIRM, A.TLID, A.TXDESC, A.BRID, A.EXERIGHTQTTY, A.AMOUNT, A.CIACCTID
            INTO V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TXDESC, V_BRID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID
        FROM catran A WHERE A.tranid = P_TXNUM;

        SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
        V_REFTRANID := P_TXNUM;

        IF P_TYPE = 'Y' THEN -- Điện xác nhận
            V_STATUS := 1;
            V_TLTXCD := '3324';
            V_TXDESC := 'Hoàn tất chuyển nhượng quyền mua ra ngoài';
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        ELSIF P_TYPE = 'N' THEN --Điện từ chối
            v_status := 1;
            V_TLTXCD := '3327';
            V_TXDESC := 'Hoàn tất huỷ chuyển nhượng quyền mua ra ngoài';
            UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        ELSIF P_TYPE = 'R' THEN --Điện NAK
            v_status := 1;
            v_tltxcd := '3327';
            v_txdesc := 'Hoàn tất huỷ chuyển nhượng quyền mua ra ngoài';
            UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        END IF;

        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSG('PRC_TRANSRIGHTOFFOUTWARD TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

PROCEDURE PRC_TRANSRIGHTOFFINWARD(
            P_TXNUM in VARCHAR2 ,
            P_CAID in VARCHAR2 ,
            P_TYPE in VARCHAR2 ,
            P_RETURN OUT NUMBER
        )
        IS
        V_COUNT number;
        V_COUNT_EXIST number;
        V_SYMBOL VARCHAR2(100);
        V_CATRANID NUMBER;
        V_AFACCTID NUMBER;
        V_COAFACCTNIN VARCHAR2(50);
        V_COAFNAME VARCHAR2(200);
        V_REAFACCTID NUMBER;
        V_DETAIL VARCHAR2(100);
        V_QUANTITY NUMBER;
        V_CAID NUMBER;
        V_COFIRMID NUMBER;
        V_TELLTERID NUMBER;
        V_TLTXCD VARCHAR2(5);
        V_TXDESC VARCHAR2(100);
        V_STATUS NUMBER;
        V_BRID VARCHAR2(10);
        V_REFTRANID NUMBER;
        V_EXERIGHTQTTY NUMBER;
        V_AMOUNT NUMBER;
        V_CIACCTID NUMBER;
        V_AFACCTNO VARCHAR2(30);
        V_COAFACCTNO VARCHAR2(30);

        BEGIN
        P_RETURN := 0;
        /*IF P_TYPE = 'A' THEN -- Điện xác nhận
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            UPDATE CAMAST SET STATUS = '03' WHERE CAID = P_CAID AND STATUS = '02';*/
        SELECT A.AFACCTNO, A.SYMBOL, A.AFACCTID, A.CO_AFACCTNO, A.CO_AFNAME, A.REFAFACCTID, A.DETAIL, A.QUANTITY, A.CAID, A.CO_FIRM, A.TLID, A.TXDESC, A.BRID, A.EXERIGHTQTTY, A.AMOUNT, A.CIACCTID
            INTO V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TXDESC, V_BRID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID
        FROM catran A WHERE A.tranid = P_TXNUM;

        SELECT CATRAN_SEQ.NEXTVAL INTO V_CATRANID FROM DUAL;
        V_REFTRANID := P_TXNUM;

        IF P_TYPE = 'Y' THEN -- Điện xác nhận
            V_TLTXCD := '3322';
            V_STATUS := 1;
            V_TXDESC := 'Hoàn tất chuyển nhượng quyền mua nội bộ';
            UPDATE CATRAN SET STATUS = '2' WHERE TRANID = P_TXNUM AND STATUS = '11';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        ELSIF P_TYPE = 'N' THEN --Điện từ chối
            V_TLTXCD := '3327';
            V_STATUS := 1;
            V_TXDESC := 'Hoàn tất huỷ chuyển nhượng quyền mua nội bộ';
            UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        ELSIF P_TYPE = 'R' THEN --Điện NAK
            UPDATE CATRAN SET STATUS = '4' WHERE TRANID = P_TXNUM AND STATUS = '11';
            v_status := 1;
            v_tltxcd := '3327';
            v_txdesc := 'Hoàn tất huỷ chuyển nhượng quyền mua nội bộ';
            PROC_INSERT_CATRAN(V_CATRANID, TO_CHAR(F_BUSDATE, 'DD/MM/YYYY'), V_AFACCTNO, V_SYMBOL, V_AFACCTID, V_COAFACCTNO, V_COAFNAME, V_REAFACCTID, V_DETAIL, V_QUANTITY, V_CAID, V_COFIRMID, V_TELLTERID, V_TLTXCD, V_TXDESC, V_STATUS, V_BRID, V_REFTRANID, V_EXERIGHTQTTY, V_AMOUNT, V_CIACCTID);
        END IF;

        EXCEPTION WHEN OTHERS THEN
           ROLLBACK ;
            PKG_LOG.LOGMSG('PRC_TRANSRIGHTOFFINWARD TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:=-1;
        END ;

PROCEDURE PRC_MT548_GIAITOATUDONG (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
         V_FLD16 VARCHAR(20) := '';
         V_FLD08 VARCHAR(20) := ''; -- id dien 540
         V_FLD07 VARCHAR(20) := ''; -- REFNUM
         V_FLD17 VARCHAR(20) := ''; -- QUANTITY
         V_COUNT_2254 NUMBER := 0;
         V_COUNT_2354 NUMBER := 0;
         V_TXDESC VARCHAR(500) := '';
         V_DETAIL VARCHAR(1) := 'N';
         V_AFACCTNO VARCHAR(20) := '';
         V_TXNUM VARCHAR(20) := '';
         V_SECID VARCHAR(20) := '';
         V_SYMBOL VARCHAR(20) := '';
         V_SEACCTID VARCHAR(20) := '';
         V_AFACCTID VARCHAR(20) := '';
         V_BRID VARCHAR(10) := '';
         V_SETRANTXNUMID VARCHAR(20) := '';
         V_SETRANID VARCHAR(20) := '';
         V_SETRANTXNUMID_DT VARCHAR(20) := '';
         V_SETRANID_DT VARCHAR(20) := '';
         V_QUANITY NUMBER;

         V_SYMBOL_CON VARCHAR2(100);
         V_SEACCTID_CON VARCHAR(100) := '';
         V_SECID_CON VARCHAR(100) := '';

         valuesd SYS.ODCIVARCHAR2LIST;
         V_CHECK VARCHAR(1) := 'N';
         V_TLID VARCHAR(20);
         V_CHECKKYTU  CHAR(1); -- C/T C: Cầm cố, T: Tạm Giữ'

        BEGIN
         P_RETURN := 0;
        select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND MTCODE = '548';
        IF(V_COUNT = 1) THEN
            SELECT FLD07,FLD08,FLD16,FLD17 INTO V_FLD07,V_FLD08,V_FLD16,V_QUANITY FROM KRX_STPLOGIN WHERE AUTOID = V_AUTOID AND TXSTATUS = 1 AND MTCODE = '548';
             IF (V_FLD16 = 'YCOL') THEN --nếu là điện xly giải toả tự động
                 SELECT COUNT(0) INTO V_COUNT FROM KRX_STPLOGIN
                 WHERE MTCODE = '548' AND FLD01 = 'A' AND TXSTATUS = 3 AND FLD10 = 'PEND'
                 AND FLD08 = V_FLD08 ;
                 SELECT TLID into V_TLID FROM tlprofiles where deleted = 0 ORDER BY DBMS_RANDOM.VALUE FETCH FIRST 1 ROWS ONLY;

                 SELECT CASE
                           WHEN REGEXP_LIKE(V_FLD08, '[A-Za-z]') THEN 'T'
                           ELSE 'C'
                         END
                  INTO V_CHECKKYTU
                  FROM dual;


                 IF (V_COUNT = 1) THEN --Check co tồn tại điện chờ xử lý giải toả or cầm cố tự động
                        IF (V_CHECKKYTU = 'C') THEN
                            SELECT COUNT(0) INTO V_COUNT_2254 FROM ( select AUTOID from krx_stplogout  union all select AUTOID from krx_stplogouthist ) A WHERE A.AUTOID = V_FLD08;
                        END IF;
                        If( V_COUNT_2254 = 1 ) THEN -- nếu có dlieu điện cầm cố tự động
                            V_TXDESC := 'Giải toả cầm cố tự động';
                            SELECT TXNUM INTO V_TXNUM FROM ( select AUTOID,TXNUM from krx_stplogout  union all select AUTOID,TXNUM from krx_stplogouthist ) A WHERE A.AUTOID = V_FLD08;
                            SELECT  SYMBOL,AFACCTNO,SECID  INTO  V_SYMBOL,V_AFACCTNO,V_SECID FROM SETRAN S WHERE S.TRANID = V_TXNUM AND S.DELETED = 0;
                            SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;
                            SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                            SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                            SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;

                            select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                             IF v_count > 0 then
                                V_DETAIL := 'Y';
                            end if;
                             select count(0) INTO V_COUNT from setran_detail s where s.setran_tranid = V_TXNUM;
                            if V_COUNT > 0  THEN
                                 FOR result IN ( SELECT * FROM setran_detail s WHERE s.setran_tranid = V_TXNUM
                                ) LOOP
                                     select COUNT(0) INTO V_COUNT from semast s where s.seacctid = result.seacctid and s.DELETED = 0;
                                            if (V_COUNT = 1) then -- nếu có tk thì sẽ update luôn số dư
                                                 UPDATE semast SET MORTAGEQTTY = CASE WHEN (MORTAGEQTTY - result.quantity) < 0 THEN 0 ELSE (MORTAGEQTTY - result.quantity) END,
                                                mor_re_wait_tran = mor_re_wait_tran + result.quantity WHERE seacctid = result.seacctid and DELETED = 0;
                                            else
                                                V_CHECK := 'Y';
                                            end if;


                                    SELECT setran_detail_seq.NEXTVAL INTO V_SETRANID_DT FROM DUAL;
                                    SELECT SETRAN_TXNUM_DETAIL_SEQ.NEXTVAL INTO V_SETRANTXNUMID_DT FROM DUAL;
                                     INSERT INTO setran_detail(TRANID,SETRAN_TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                                        VALUES (V_SETRANID_DT,V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID_DT,'2254',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),2,RESULT.brid,RESULT.tlid,RESULT.AFACCTID,0,RESULT.SEACCTID,
                                        '',RESULT.secid,RESULT.symbol,RESULT.TXTYPE,RESULT.QUANTITY,0,0,0,0,0,0,0,0,NULL,RESULT.AFACCTNO,NULL,RESULT.CO_AFACCTNO,
                                        NULL,RESULT.detail,V_TXNUM,V_TXDESC,0,RESULT.CREATED_BY,TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,RESULT.NOI_NHAN_PHONG_TOA,V_AUTOID);
                                END LOOP;
                            ELSE
                                V_CHECK := 'Y';
                             end if;

                            --if(V_CHECK = 'N') THEN
                                 --insert setran
                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2254',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),2,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,'13',V_QUANITY,0,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,'0000000000',
                                        NULL,V_DETAIL,V_TXNUM,V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID);

                            --end if;
                        END IF;
                        IF (V_CHECKKYTU = 'T') THEN
                            SELECT COUNT(0) INTO V_COUNT_2354 FROM ( select char01,tltxcd,deleted from setran  union all select char01,tltxcd,deleted from setrana ) A WHERE A.char01 = V_FLD08 AND A.tltxcd = 2250 AND A.deleted = 0;
                         END IF;
                        if (V_COUNT_2354 = 1) THEN --xử lý luồng tạm giữ tự động
                             V_TXDESC := 'Giải toả tạm giữ toàn phần CK tự động';
                            SELECT TRANID,SYMBOL,QUANTITY,AFACCTNO,SECID INTO V_TXNUM,V_SYMBOL,V_QUANITY,V_AFACCTNO,V_SECID FROM ( select TRANID,SYMBOL,SECID,QUANTITY,AFACCTNO,char01,tltxcd,deleted from setran  union all select TRANID,SYMBOL,SECID,QUANTITY,AFACCTNO,char01,tltxcd,deleted from setrana ) A WHERE A.char01 = V_FLD08 AND A.tltxcd = 2250 AND A.deleted = 0;
                           SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;
                            SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                            SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                            SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;
                            select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                            IF v_count > 0 then
                                V_DETAIL := 'Y';
                            end if;

                            select count(0) INTO V_COUNT from krx_semast_custody s where s.refid = V_TXNUM;
                            if V_COUNT > 0  then
                                FOR result IN (
                                    SELECT  S.SYMBOL,S.AFACCTNO ,krx.seacctid,sc.secid,krx.qtty FROM SETRAN S
                                    INNER JOIN krx_semast_custody krx   ON  S.TRANID = krx.REFID
                                    INNER JOIN securities sc ON krx.isin = sc.isincode
                                    WHERE S.TRANID = V_TXNUM AND S.DELETED = 0 AND sc.deleted = 0

                                ) LOOP
                                     select COUNT(0) INTO V_COUNT from semast s where s.seacctid = result.seacctid and s.DELETED = 0;
                                            if (V_COUNT = 1) then -- nếu có tk thì sẽ update luôn số dư
                                                 UPDATE semast SET blockedqtty = CASE WHEN (blockedqtty - result.qtty) < 0 THEN 0 ELSE (blockedqtty - result.qtty) END,
                                                RE_BLOCK_WAITING_QTTY = RE_BLOCK_WAITING_QTTY + result.qtty WHERE seacctid = result.seacctid and DELETED = 0;
                                            else
                                                V_CHECK := 'Y';
                                            end if;
                                END LOOP;
                            ELSE
                                V_CHECK := 'Y';
                            end if;

                            --if V_CHECK = 'N' THEN
                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2354',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),2,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,'',V_QUANITY,0,0,0,0,0,0,0,0,NULL,V_AFACCTNO,NULL,'0000000000',
                                        NULL,V_DETAIL,V_TXNUM,V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID);

                            --END if;
                        END IF;
                        IF(V_COUNT_2254 = 0 AND V_COUNT_2354 = 0) THEN
                           PKG_LOG.LOGMSGALL('PRC_MT548_GIAITOATUDONG VUI LÒNG CHECK LẠI DL ĐIỆN GTTĐ') ;
                        END IF;
                 END IF;
            END IF;

        END IF;

        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

        --20240507 duongvv xly điện 546 sinh gd hoàn tất giải toả tự động
        PROCEDURE PRC_MT546_GIAITOATUDONG (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
         AUTOID_546 VARCHAR(20) := '';
         AUTOID_548 VARCHAR(20) := '';
         TRANID_SETRAN VARCHAR(20) := '';
         TLTXCD_SETRAN VARCHAR(20) := '';
         V_TXDESC VARCHAR(500) := '';
         V_SETRANID VARCHAR(20) := '';
         V_SETRANTXNUM VARCHAR(20) := '';
         V_SETRANTXNUMID_DT VARCHAR(20) := '';
         V_SETRANID_DT VARCHAR(20) := '';
         V_CHECK VARCHAR(1) := 'N';

        BEGIN
        P_RETURN := 0;
            select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1;
            if(V_COUNT = 1) then
                select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='546' AND FLD03='NOTICE' ;
                if  V_COUNT = 1 THEN

                    select krx_546.autoid,krx_548.autoid,SE.tranid,SE.tltxcd INTO AUTOID_546,AUTOID_548,TRANID_SETRAN,TLTXCD_SETRAN
                    from krx_stplogin krx_546
                    INNER JOIN krx_stplogin krx_548 ON krx_546.REFAUTOID = krx_548.FLD07
                    INNER JOIN SETRAN SE ON TO_CHAR(KRX_548.AUTOID) = TO_CHAR(SE.CHAR01)
                    where krx_546.MTCODE = '546' and krx_546.TXSTATUS = 1 and krx_546.FLD03 = 'NOTICE'
                    AND krx_548.TXSTATUS = 2 AND krx_548.FLD01 = 'P' AND SE.status = 2 and se.tltxcd in (2254,2354) and krx_546.autoid = V_AUTOID;

                    SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                    SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUM FROM DUAL;
                    if(TLTXCD_SETRAN = 2254)then --xly hoàn tất của gd 2254
                        SELECT VN_TXDESC INTO V_TXDESC FROM tltx where tltxcd = '2245';
                        select count(0) INTO V_COUNT from setran_detail s where s.setran_tranid = TRANID_SETRAN;
                            if V_COUNT > 0  then
                                FOR result IN ( SELECT * FROM setran_detail s WHERE s.setran_tranid = TRANID_SETRAN
                                ) LOOP

                                    SELECT setran_detail_seq.NEXTVAL INTO V_SETRANID_DT FROM DUAL;
                                    SELECT SETRAN_TXNUM_DETAIL_SEQ.NEXTVAL INTO V_SETRANTXNUMID_DT FROM DUAL;
                                     INSERT INTO setran_detail(TRANID,SETRAN_TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                                        VALUES (V_SETRANID_DT,V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID_DT,'2245',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,RESULT.brid,RESULT.tlid,RESULT.AFACCTID,0,RESULT.SEACCTID,
                                        '',RESULT.secid,RESULT.symbol,RESULT.TXTYPE,RESULT.QUANTITY,0,0,0,0,0,0,0,0,NULL,RESULT.AFACCTNO,NULL,RESULT.CO_AFACCTNO,
                                        NULL,RESULT.detail,TRANID_SETRAN,V_TXDESC,0,RESULT.CREATED_BY,TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,RESULT.NOI_NHAN_PHONG_TOA,V_AUTOID);
                                END LOOP;
                            ELSE
                                V_CHECK := 'Y';
                            end if;

                            IF V_CHECK = 'N' THEN
                                INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                                       SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                                SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2245',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                                       SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,TRANID_SETRAN,DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                                FROM SETRAN WHERE TRANID =  TRANID_SETRAN ;
                                UPDATE SETRAN SET CHAR01 =  V_AUTOID WHERE TRANID = V_SETRANID;
                            END IF;


                    elsif(TLTXCD_SETRAN = 2354) then --xly hoàn tất của gd 2354
                        SELECT VN_TXDESC INTO V_TXDESC FROM tltx where tltxcd = '2355';
                        INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,REFTRANID,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                        SELECT V_SETRANID,TXDATE,V_SETRANTXNUM,'2355',BUSDATE,1,OVRSTS,BRID,CHKID,TLID,AFACCTID,CO_AFACCTID,SEACCTID,
                                               SECID,SYMBOL,AFACCTNO,CO_AFACCTNO,TXTYPE,QUANTITY,TRANID_SETRAN,DETAIL,V_TXDESC,DELETED,CREATED_BY,CREATED_DATE
                        FROM SETRAN WHERE TRANID =  TRANID_SETRAN ;

                        UPDATE SETRAN SET CHAR01 =  V_AUTOID WHERE TRANID = V_SETRANID;
                    end if;

                    UPDATE krx_stplogin set TXSTATUS = 2 where autoid = AUTOID_546;
                end if;
            end if;


        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

        --20240506 duongvv xly điện 542MOST thông báo chuyển trạng thái chứng khoán
 PROCEDURE PRC_MT542MOST_TBCHAGESTATUS (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
         V_COUNT NUMBER := 0;
         V_FLD06 VARCHAR2(50) := ''; --stk
         V_FLD07 VARCHAR2(50) := ''; --qantity
         V_FLD08 VARCHAR2(50) := ''; --isincode
         V_FLD18 VARCHAR2(50) := '';
         V_FLD19 VARCHAR2(50) := '';
         V_FLD20 VARCHAR2(50) := '';
         V_FLD21 VARCHAR2(50) := '';
         V_FLD22 NUMBER := 0;
         V_CHECK_FLD18  VARCHAR2(4) := '';
         V_CHECK_FLD19  VARCHAR2(4) := '';
         V_BICCODE VARCHAR2(50) := '';
         V_CHECK VARCHAR2(1) := 'N';

         V_TLTXCD VARCHAR(4) := '';
          V_TXDESC VARCHAR(500) := '';
         V_DETAIL VARCHAR(1) := 'N';
         V_AFACCTNO VARCHAR(20) := '';
         V_COAFACCTNO VARCHAR(20) := '';
         V_TXNUM VARCHAR(20) := '';
         V_SECID VARCHAR(20) := '';
         V_SYMBOL VARCHAR(20) := '';
         V_SEACCTID VARCHAR(20) := '';
         V_AFACCTID VARCHAR(20) := '';
         V_BRID VARCHAR(10) := '';
         V_SETRANTXNUMID VARCHAR(20) := '';
         V_SETRANID VARCHAR(20) := '';
         V_TLID VARCHAR(20);
         V_TYPE VARCHAR(20) := '';
         V_QUANTITY NUMBER := 0;
         V_RESTRICTEDQTTY NUMBER := 0;
         V_FIRMID VARCHAR(20) := '';

         V_SEMASTID VARCHAR(20) := '';
         V_BUSDATE VARCHAR(20) := '';
         V_TRANID  NUMBER := 0;
        BEGIN
        P_RETURN := 0;

            select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='542MOST' AND FLD03='NOTICE' AND FLD01 = 'Y';
            if(V_COUNT = 1) then
                select FLD06,FLD07,FLD08,FLD18,FLD19,FLD20,FLD21,FLD22 INTO V_FLD06,V_FLD07,V_FLD08,V_FLD18,V_FLD19,V_FLD20,V_FLD21,V_FLD22 from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='542MOST' AND FLD03='NOTICE';
                       SELECT SUBSTR(V_FLD18, 1, INSTR(V_FLD18, '/') - 1) INTO V_CHECK_FLD18 FROM dual;
                        SELECT SUBSTR(V_FLD19, 1, INSTR(V_FLD19, '/') - 1) INTO V_CHECK_FLD19 FROM dual;
                       SELECT TLID into V_TLID FROM tlprofiles where deleted = 0 ORDER BY DBMS_RANDOM.VALUE FETCH FIRST 1 ROWS ONLY;
                       SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
                       SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;

                       --HDB.DSB.2024HDBDSB-2820_HIEUDT_13112025 SINH 2226
                       SELECT COUNT(*) INTO V_COUNT FROM KRX_STPLOGIN S
                        INNER JOIN (SELECT SA.AFACCTNO, SA.SYMBOL,CASE WHEN  SUBSTR(SA.TXTYPE, INSTR(SA.TXTYPE, '|') + 1, 2) = 13 THEN 0 WHEN SUBSTR(SA.TXTYPE, INSTR(SA.TXTYPE, '|') + 1, 2) = 12 THEN 1 END   AS TXTYPE, CASE WHEN SA.QUANTITY > 0 THEN 'AVAI' WHEN SA.RESTRICTEDQTTY > 0 THEN 'NAVL' END AS TYPEX,
                        CASE WHEN SA.QUANTITY > 0 THEN SA.QUANTITY WHEN SA.RESTRICTEDQTTY > 0 THEN SA.RESTRICTEDQTTY END AS QUANTITY   FROM SETRAN SA WHERE SA.TLTXCD = '2224' AND SA.DELETED = 0 AND SA.STATUS = '2' AND SA.CONNECTVSD = 'N' AND (SA.tranid NOT IN (SELECT NVL(reftranid,0) FROM setran WHERE status IN ('1','2') AND deleted = 0 AND tltxcd = '2226'))) SE ON S.FLD06 = SE.AFACCTNO
                        WHERE S.AUTOID = V_AUTOID AND  TXSTATUS = 1 AND  S.MTCODE='542MOST' AND S.FLD03='NOTICE' AND S.FLD01 = 'Y'
                        AND SUBSTR(S.FLD08, 9, 3) = SE.SYMBOL AND S.FLD07 = SE.QUANTITY AND  INSTR(S.FLD18, SE.TYPEX) = 1 AND SIGN(INSTR(S.FLD18, 'PTA')) = SE.TXTYPE;


                        IF (V_COUNT > 0) THEN -- NEU KHOP VOI GIAO DICH CHUYEN KHOAN NGOAI THI SINH GD HOAN TAT LUON
                            V_TLTXCD := '2226';
                            select VN_TXDESC INTO V_TXDESC from tltx  s where s.tltxcd = '2226';
                        ELSIF (V_CHECK_FLD18 = 'AVAI' AND V_CHECK_FLD19 = 'NAVL') THEN --GD chuyển CK từ TDCN -> HCCN
                            V_TLTXCD := '2269';
                            select VN_TXDESC INTO V_TXDESC from tltx  s where s.tltxcd = '2269';
                        ELSIF (V_CHECK_FLD18 = 'NAVL' AND V_CHECK_FLD19 = 'AVAI') THEN   --GD chuyển CK từ HCCN -> TDCN
                            V_TLTXCD := '2261';
                            select VN_TXDESC INTO V_TXDESC from tltx  s where s.tltxcd = '2261';
                        ELSIF(V_CHECK_FLD18 = 'AVAI' AND V_CHECK_FLD19 = 'AVAI' OR V_CHECK_FLD18 = 'NAVL' AND V_CHECK_FLD19 = 'NAVL') THEN -- GD nhận/chuyển chứng khoán
                            SELECT FUN_GET_BICCODE INTO V_BICCODE from dual;
                            IF(V_FLD20 = V_BICCODE AND V_FLD21 <> V_BICCODE) THEN
                                V_TLTXCD := '2224';
                                select VN_TXDESC INTO V_TXDESC from tltx  s where s.tltxcd = '2224';
                            ELSIF (V_FLD20 <> V_BICCODE AND V_FLD21 = V_BICCODE) THEN
                                V_TLTXCD := '2227';
                                select VN_TXDESC INTO V_TXDESC from tltx  s where s.tltxcd = '2227';
                            END IF;
                        END IF;

                        -- đoạn lấy dlieu theo từng TLTXCD
                        IF(V_TLTXCD = '2261' OR V_TLTXCD = '2269') THEN
                            SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_FLD06  AND DELETED = 0;
                            SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_FLD06 AND DELETED = 0);
                            select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_FLD06 ||'%' and AFLEVEL = 2 and deleted = 0;
                            select SYMBOL,SECID INTO V_SYMBOL,V_SECID from securities s where s.isincode = V_FLD08;
                            IF v_count > 0 then
                                V_DETAIL := 'Y';
                            end if;

                            SELECT COUNT(0) INTO V_COUNT FROM semast WHERE SECID = V_SECID AND AFACCTID = V_AFACCTID AND DELETED = 0 ;
                            IF V_COUNT = 1 THEN
                                SELECT SEACCTID INTO V_SEACCTID FROM semast WHERE SECID = V_SECID AND AFACCTID = V_AFACCTID AND DELETED = 0 ;
                            ELSIF V_COUNT = 0 THEN
                                select F_BUSDATE INTO V_BUSDATE from dual;
                                SELECT SEMAST_SEQ.NEXTVAL INTO V_SEMASTID FROM DUAL;
                                INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                                (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);
                                select SEACCTID INTO V_SEACCTID from semast s where s.SEACCTID = V_SEMASTID;
                            END IF;
                        ELSIF (V_TLTXCD = '2224' OR V_TLTXCD = '2227' OR V_TLTXCD = '2226') THEN
                            IF (V_TLTXCD = '2224') THEN
                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_AFACCTNO
                                FROM (SELECT V_FLD18 AS input_str FROM dual);

                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_COAFACCTNO
                                FROM (SELECT V_FLD19 AS input_str FROM dual);

                                IF (V_FLD18 LIKE '%-PTA%') THEN
                                    V_TYPE := '30|12' ;
                                ELSE
                                    V_TYPE := '30|13' ;
                                END IF;

                                IF (V_FLD18 LIKE '%AVAI%') THEN
                                    V_RESTRICTEDQTTY := 0 ;
                                    V_QUANTITY := V_FLD07 ;
                                ELSIF (V_FLD18 LIKE '%NAVL%') THEN
                                    V_RESTRICTEDQTTY := V_FLD07 ;
                                    V_QUANTITY := 0 ;
                                END IF;
                                SELECT COUNT(0) INTO V_COUNT FROM firms s WHERE s.biccode = V_FLD21 AND deleted = 0;
                                IF V_COUNT = 1 THEN
                                    SELECT FIRMID INTO V_FIRMID FROM firms s WHERE s.biccode = V_FLD21;
                                END IF;
                            ELSIF(V_TLTXCD = '2227') THEN
                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_AFACCTNO
                                FROM (SELECT V_FLD19 AS input_str FROM dual);

                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_COAFACCTNO
                                FROM (SELECT V_FLD18 AS input_str FROM dual);

                                IF (V_FLD19 LIKE '%-PTA%') THEN
                                    V_TYPE := '30|12' ;
                                ELSE
                                    V_TYPE := '30|13' ;
                                END IF;

                                IF (V_FLD19 LIKE '%AVAI%') THEN
                                    V_RESTRICTEDQTTY := 0 ;
                                    V_QUANTITY := V_FLD07 ;
                                ELSIF (V_FLD18 LIKE '%NAVL%') THEN
                                    V_RESTRICTEDQTTY := V_FLD07 ;
                                    V_QUANTITY := 0 ;
                                END IF;

                                SELECT COUNT(0) INTO V_COUNT FROM firms s WHERE s.biccode = V_FLD20 AND deleted = 0;
                                IF V_COUNT = 1 THEN
                                    SELECT FIRMID INTO V_FIRMID FROM firms s WHERE s.biccode = V_FLD20;
                                END IF;
                            ELSIF (V_TLTXCD = '2226') THEN
                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_AFACCTNO
                                FROM (SELECT V_FLD18 AS input_str FROM dual);

                                SELECT
                                   CASE  WHEN INSTR(input_str, '-') > 0 THEN SUBSTR(input_str, INSTR(input_str, '/') + 1, INSTR(input_str, '-') - INSTR(input_str, '/') - 1)
                                      ELSE SUBSTR(input_str, INSTR(input_str, '/') + 1)
                                   END INTO V_COAFACCTNO
                                FROM (SELECT V_FLD19 AS input_str FROM dual);

                                IF (V_FLD18 LIKE '%-PTA%') THEN
                                    V_TYPE := '30|12' ;
                                ELSE
                                    V_TYPE := '30|13' ;
                                END IF;

                                IF (V_FLD18 LIKE '%AVAI%') THEN
                                    V_RESTRICTEDQTTY := 0 ;
                                    V_QUANTITY := V_FLD07 ;
                                ELSIF (V_FLD18 LIKE '%NAVL%') THEN
                                    V_RESTRICTEDQTTY := V_FLD07 ;
                                    V_QUANTITY := 0 ;
                                END IF;
                                SELECT COUNT(0) INTO V_COUNT FROM firms s WHERE s.biccode = V_FLD21 AND deleted = 0;
                                IF V_COUNT = 1 THEN
                                    SELECT FIRMID INTO V_FIRMID FROM firms s WHERE s.biccode = V_FLD21;
                                END IF;
                            END IF;


                            SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_AFACCTNO  AND DELETED = 0;
                            select count(*) INTO v_count from afmast  where AFACCTNO like '%'||V_AFACCTNO ||'%' and AFLEVEL = 2 and deleted = 0;
                            IF v_count > 0 then
                                V_DETAIL := 'Y';
                            end if;
                            SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = V_AFACCTNO AND DELETED = 0);
                             select SYMBOL,SECID INTO V_SYMBOL,V_SECID from securities s where s.isincode = V_FLD08;

                            SELECT COUNT(0) INTO V_COUNT FROM semast WHERE SECID = V_SECID AND AFACCTID = V_AFACCTID AND DELETED = 0 ;
                            IF V_COUNT = 1 THEN
                                SELECT SEACCTID INTO V_SEACCTID FROM semast WHERE SECID = V_SECID AND AFACCTID = V_AFACCTID AND DELETED = 0 ;
                            ELSIF V_COUNT = 0 THEN
                                select F_BUSDATE INTO V_BUSDATE from dual;
                                SELECT SEMAST_SEQ.NEXTVAL INTO V_SEMASTID FROM DUAL;
                                INSERT INTO SEMAST (SEACCTID,AFACCTID,SECID,OPNDATE,LASTDATE,STATUS,CREATED_BY,CREATED_DATE) values
                                                (V_SEMASTID,V_AFACCTID,V_SECID,V_BUSDATE,V_BUSDATE,'A','',V_BUSDATE);
                                select SEACCTID INTO V_SEACCTID from semast s where s.SEACCTID = V_SEMASTID;
                            END IF;



                        END IF;


                         if(V_CHECK = 'N') THEN
                              --PKG_LOG.LOGMSGALL('PRC_MT542MOST_TBCHAGESTATUS TLTXCD = ' ||  V_TLTXCD) ;

                            IF (V_TLTXCD = '2269') THEN
                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01,IS_REV_VSD)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,V_TLTXCD,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,'13',V_FLD07,0,0,0,0,0,0,0,0,NULL,V_FLD06,NULL,'0000000000',
                                        NULL,V_DETAIL,'','VSD: ' || V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID,'Y');
                            ELSIF(V_TLTXCD = '2261') THEN
                                 INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01,IS_REV_VSD)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,V_TLTXCD,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,'13',0,V_FLD07,0,0,0,0,0,0,0,NULL,V_FLD06,NULL,'0000000000',
                                        NULL,V_DETAIL,'','VSD: ' || V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,V_AUTOID,'Y');
                            ELSIF (V_TLTXCD = '2224') THEN
                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CONNECTVSD,VSDLOCATION,TRANSFER_WITH_RIGHT,IS_REV_VSD,CHAR01)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,V_TLTXCD,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,V_TYPE,V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,V_FLD22,0,V_FIRMID,V_AFACCTNO,NULL,V_COAFACCTNO,
                                        NULL,V_DETAIL,'',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,'N','HN','N','',V_AUTOID);
                            ELSIF (V_TLTXCD = '2227') THEN
                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CONNECTVSD,VSDLOCATION,TRANSFER_WITH_RIGHT,IS_REV_VSD,CHAR01)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,V_TLTXCD,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,V_TYPE,V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,V_FLD22,0,V_FIRMID,V_AFACCTNO,NULL,V_COAFACCTNO,
                                        NULL,V_DETAIL,'',V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,'','','','Y',V_AUTOID);
                            ELSIF (V_TLTXCD = '2226') THEN
                                SELECT SE.TRANID INTO V_TRANID  FROM KRX_STPLOGIN S
                                INNER JOIN (SELECT SA.AFACCTNO, SA.SYMBOL,CASE WHEN  SUBSTR(SA.TXTYPE, INSTR(SA.TXTYPE, '|') + 1, 2) = 13 THEN 0 WHEN SUBSTR(SA.TXTYPE, INSTR(SA.TXTYPE, '|') + 1, 2) = 12 THEN 1 END   AS TXTYPE, CASE WHEN SA.QUANTITY > 0 THEN 'AVAI' WHEN SA.RESTRICTEDQTTY > 0 THEN 'NAVL' END AS TYPEX,
                                CASE WHEN SA.QUANTITY > 0 THEN SA.QUANTITY WHEN SA.RESTRICTEDQTTY > 0 THEN SA.RESTRICTEDQTTY END AS QUANTITY  , TRANID FROM SETRAN SA WHERE SA.TLTXCD = '2224' AND SA.DELETED = 0 AND SA.STATUS = '2' AND SA.CONNECTVSD = 'N' AND (SA.tranid NOT IN (SELECT NVL(reftranid,0) FROM setran WHERE status IN ('1','2') AND deleted = 0 AND tltxcd = '2226'))) SE ON S.FLD06 = SE.AFACCTNO
                                WHERE S.AUTOID = V_AUTOID AND  TXSTATUS = 1 AND  S.MTCODE='542MOST' AND S.FLD03='NOTICE' AND S.FLD01 = 'Y'
                                AND SUBSTR(S.FLD08, 9, 3) = SE.SYMBOL AND S.FLD07 = SE.QUANTITY AND  INSTR(S.FLD18, SE.TYPEX) = 1 AND SIGN(INSTR(S.FLD18, 'PTA')) = SE.TXTYPE;


                                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                            SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                            RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                            DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CONNECTVSD,VSDLOCATION,TRANSFER_WITH_RIGHT,IS_REV_VSD,CHAR01)
                                        VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,V_TLTXCD,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,V_TLID,V_AFACCTID,0,V_SEACCTID,
                                        '',V_SECID,V_SYMBOL,V_TYPE,V_QUANTITY,V_RESTRICTEDQTTY,0,0,0,0,0,V_FLD22,0,V_FIRMID,V_AFACCTNO,NULL,V_COAFACCTNO,
                                        NULL,V_DETAIL,V_TRANID,V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,'N','HN','N','',V_AUTOID);
                                --HDB.DSB.2024HDBDSB-3017: FIX LOI DUYET BAO LOI CHUA PHAN BO
                                SELECT COUNT(*) INTO V_COUNT FROM SETRANDTL A WHERE A.tranid = V_TRANID;
                                IF V_COUNT > 0 THEN
                                    INSERT INTO SETRANDTL (TRANDTLID,TRANID,AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                                     RESTRICTEDQTTY, COSTPRICE, AFACCTNO, NOTES, DELETED, CREATED_BY, CREATED_DATE)
                                     SELECT SETRANDTL_SEQ.NEXTVAL, V_SETRANID, AFACCTID,CO_AFACCTID,SEACCTID,CO_SEACCTID,SECID,SYMBOL,QUANTITY,
                                     RESTRICTEDQTTY, COSTPRICE, AFACCTNO,NOTES,0,created_by,f_busdate FROM SETRANDTL WHERE TRANID = V_TRANID;
                                END IF;
                            END IF;

                        end if;
            end if;



        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

        /*PROCEDURE PRC_MT501REGI (
            V_AUTOID IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
        V_FLD11 VARCHAR2(20); --SYMBOL
        V_FLD12 VARCHAR2(100);--NAME
        V_FLD13 VARCHAR2(20);--TYPE
        V_FLD14 VARCHAR2(20);--ISSUERID
        V_FLD15 NUMBER;--PARVALUE
        V_FLD16 NUMBER;--ISSUEDQTTY
        V_FLD17 NUMBER;--CIRCULATIONQTTY
        V_FLD18 VARCHAR2(50);--MARKETID
        V_FLD19 VARCHAR2(50);--ISSUEDATE
        V_FLD20 VARCHAR2(50);--ISINCODE

        V_IDSECU NUMBER;
        V_IDSECU_TRANS NUMBER;
        V_TYPE VARCHAR2(3);
        V_MARKET_CODE VARCHAR2(10);
        V_MARKETID NUMBER;
        V_COUNT NUMBER := 0;
        V_ISSUERID NUMBER;
        BEGIN
            P_RETURN := 0;
             select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='501REGI' AND FLD03='NOTICE' AND FLD01 = 'Y';
            IF (V_COUNT = 1) THEN
                -- CÁC FLD check thêm trong KRX_STPPARAM để biết chi tiết
                SELECT FLD11,FLD12,FLD13,FLD14,FLD15,FLD16,FLD17,FLD18,FLD19,FLD20
                INTO   V_FLD11,V_FLD12,V_FLD13,V_FLD14,V_FLD15,V_FLD16,V_FLD17,V_FLD18,V_FLD19,V_FLD20 from krx_stplogin where AUTOID = V_AUTOID;
                SELECT COUNT(0) INTO V_COUNT FROM securities WHERE SYMBOL =  V_FLD11 AND ISINCODE = V_FLD20 AND DELETED = 0;
                IF V_COUNT = 0 THEN -- nếu có r thì ko làm gì cả
                    IF(V_FLD13 LIKE 'GOV%') THEN
                        V_TYPE := '031';
                    ELSIF(V_FLD13 IN ('CWAEUC', 'CLEFND')) THEN
                        V_TYPE := '141';
                    ELSIF(V_FLD13 IN ('CORBND', 'TRBILL')) THEN
                        V_TYPE := '011';
                    ELSIF(V_FLD13 = 'MUNBND') THEN
                        V_TYPE := '033';
                    ELSIF(V_FLD13 = 'ETFUND') THEN
                        V_TYPE := '111';
                    ELSE
                        V_TYPE := '001';
                    END IF;

                    SELECT REGEXP_SUBSTR(V_FLD18, '[^/]+', 1, 2) INTO V_MARKET_CODE FROM dual;
                    SELECT COUNT(0) INTO V_COUNT FROM markets WHERE DELETED = 0 AND MARKET_CODE = V_MARKET_CODE;
                    IF(V_COUNT = 1) THEN
                        SELECT MARKET_ID INTO V_MARKETID FROM markets WHERE DELETED = 0 AND MARKET_CODE = V_MARKET_CODE;
                    ELSIF(V_COUNT = 0) THEN -- nếu ko có thì lấy tạm của HOSE
                        SELECT MARKET_ID INTO V_MARKETID FROM markets WHERE DELETED = 0 AND MARKET_CODE = 'HOSE';
                    END IF;

                    SELECT COUNT(0) INTO V_COUNT FROM issuers WHERE DELETED = 0 AND BICCODE = V_FLD14;
                    IF (V_COUNT = 1) THEN
                        SELECT ISSUERID INTO V_ISSUERID FROM issuers WHERE DELETED = 0 AND STATUS = 'A' AND BICCODE = V_FLD14;
                    ELSE
                        V_ISSUERID := 1;
                    END IF;
                    SELECT  SECURITIES_SEQ.NEXTVAL INTO V_IDSECU FROM DUAL;

                    INSERT INTO securities (SECID,SYMBOL,NAME,TYPE,ISSUERID,FORM,PARVALUE,ISSUEDQTTY,CIRCULATIONQTTY,MARKETID,ISSUEDATE,ISINCODE,NOTES,STATUS)
                    VALUES (V_IDSECU,V_FLD11,V_FLD12,V_TYPE,V_ISSUERID,'Q',V_FLD15,V_FLD16,V_FLD17,V_MARKETID,TO_DATE(V_FLD19,'DD/MM/YYYY'),V_FLD20,'501 - Mã CK tự động','N');

                    SELECT  SEQ_SECURITES_TRANS.NEXTVAL INTO V_IDSECU_TRANS FROM DUAL;
                    INSERT INTO securities_trans (TRANID,STATUS,SECID,SYMBOL,NAME,TYPE,ISSUERID,FORM,PARVALUE,ISSUEDQTTY,CIRCULATIONQTTY,MARKETID,ISSUEDATE,ISINCODE,NOTES,
                    TYPEOFBOND,ACTION,CCYCD)
                    VALUES (V_IDSECU_TRANS,'N',V_IDSECU,V_FLD11,V_FLD12,V_TYPE,V_ISSUERID,'Q',V_FLD15,V_FLD16,V_FLD17,V_MARKETID,TO_DATE(V_FLD19,'DD/MM/YYYY'),V_FLD20,'501 - Mã CK tự động',
                    'F','N','00');
                END IF;
            END IF;
        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;*/

        PROCEDURE PRC_MT996 (
            V_AUTOID  IN NUMBER,
            P_RETURN OUT NUMBER
        )
        IS
        V_ISINCODE VARCHAR2(20);
        V_SECID NUMBER;
        V_SYMBOL VARCHAR2(50);
        V_DETAIL VARCHAR2(1);

        V_CAID NUMBER;
        V_QUANTITY NUMBER;
        V_RESTRICTEDQTTY NUMBER;

        V_COUNT NUMBER := 0;
        V_COUNT_CA NUMBER := 0;
        V_BUSDATE DATE := F_BUSDATE;
        V_BRID VARCHAR2(20) := PKG_COMMON.C_BRID_DEFAULT;
        V_TXDESC VARCHAR(200) := 'Chuyển chứng khoán chờ giao dịch sang giao dịch';
        BEGIN
            P_RETURN := 0;
            PKG_LOG.LOGMSG('PRC_MT996: V_AUTOID = '||V_AUTOID);

            select count(0) into V_COUNT from krx_stplogin where AUTOID = V_AUTOID AND TXSTATUS = 1 AND  MTCODE='996' AND FLD03='NOTICE' AND FLD01 = 'Y';
            IF (V_COUNT = 1) THEN
                -- Lấy dữ liệu FLD06 = SECURITIES.ISINCODE
                SELECT FLD06 INTO V_ISINCODE from KRX_STPLOGIN where AUTOID = V_AUTOID;

                --Kiểm tra xem mã chứng khoán có tồn tại hay không
                SELECT COUNT(0) INTO V_COUNT FROM SECURITIES WHERE ISINCODE = V_ISINCODE;
                IF V_COUNT > 0 THEN
                    SELECT SECID, SYMBOL INTO V_SECID, V_SYMBOL FROM SECURITIES WHERE ISINCODE = V_ISINCODE;
                ELSE
                    RETURN;
                END IF;

                -- Đếm xem có đợt thực hiện quyền nào đang gán cho mã chứng khoán này không - đối với các quyền - quyền 07
                SELECT COUNT(0) INTO V_COUNT FROM
                (
                    SELECT  CA.CAID, CA.SECID, S.SYMBOL
                    FROM CAMAST CA, SECURITIES S
                    WHERE CA.DELETED=0 AND CA.SECID=S.SECID AND (CA.STATUS IN ('08','09'))
                    AND CAID IN (SELECT CAID FROM CATRAN WHERE DELETED = 0 AND TLTXCD IN ('3365','3366','3371') AND AFACCTNO IS NOT NULL)
                    AND CAID IN (SELECT CAID FROM CATRAN WHERE TLTXCD = '3301' AND DELETED = 0 AND STATUS = 2 )
                    AND CA.SECTYPE = 'NY'  AND CA.SECID = V_SECID
                    UNION ALL
                    SELECT  CA.CAID, CA.REFSECID SECID, S.SYMBOL
                    FROM CAMAST CA, SECURITIES S
                    WHERE CA.DELETED=0 AND CA.REFSECID=S.SECID AND (CA.STATUS IN ('08','09'))
                    AND CAID IN (SELECT CAID FROM CATRAN WHERE DELETED = 0 AND TLTXCD IN ('3368','3369','3372','3387','3388','3389') AND AFACCTNO IS NOT NULL)
                    AND CAID IN (SELECT CAID FROM CATRAN WHERE TLTXCD = '3301' AND DELETED = 0 AND STATUS = 2 )
                    AND CA.SECTYPE = 'NY'  AND CA.REFSECID = V_SECID
                );

                IF V_COUNT > 0 THEN -- nếu có bản ghi thì thực hiện tạo bản ghi duyệt
                    DECLARE
                        CURSOR CUR_CATRANDETAIL IS
                        (
                            -- LIST CATYPE QUYỀN DÙNG TRUYỀN CAMAST.SECID = 02, 03, 06
                            -- LIST CATYPE QUYỀN DÙNG TRUYỀN CAMAST.REFSECID = 05, 07, 08, 23, 24, 27
                            SELECT  CA.CAID, CA.SECID, S.SYMBOL
                            FROM CAMAST CA, SECURITIES S
                            WHERE CA.DELETED=0 AND CA.SECID=S.SECID AND (CA.STATUS IN ('08','09'))
                            AND CAID IN (SELECT CAID FROM CATRAN WHERE DELETED = 0 AND TLTXCD IN ('3365','3366','3371') AND AFACCTNO IS NOT NULL)
                            AND CAID IN (SELECT CAID FROM CATRAN WHERE TLTXCD = '3301' AND DELETED = 0 AND STATUS = 2 )
                            AND CA.SECTYPE = 'NY'  AND CA.SECID = V_SECID
                            UNION ALL
                            SELECT  CA.CAID, CA.REFSECID SECID, S.SYMBOL
                            FROM CAMAST CA, SECURITIES S
                            WHERE CA.DELETED=0 AND CA.REFSECID=S.SECID AND (CA.STATUS IN ('08','09'))
                            AND CAID IN (SELECT CAID FROM CATRAN WHERE DELETED = 0 AND TLTXCD IN ('3368','3369','3372','3387','3388','3389') AND AFACCTNO IS NOT NULL)
                            AND CAID IN (SELECT CAID FROM CATRAN WHERE TLTXCD = '3301' AND DELETED = 0 AND STATUS = 2 )
                            AND CA.SECTYPE = 'NY'  AND CA.REFSECID = V_SECID
                        );
                    BEGIN
                        FOR ROW_CATRANDETAIL IN CUR_CATRANDETAIL LOOP
                            --Kiểm tra đã tồn tại bản ghi giao dịch 3373 có trạng thái = 1 hoặc 2 chưa
                            SELECT COUNT(0) INTO V_COUNT FROM CATRAN WHERE TLTXCD = '3373' AND CAID = ROW_CATRANDETAIL.CAID AND SECID = ROW_CATRANDETAIL.SECID AND STATUS IN ('1','2') AND DELETED = 0;
                            PKG_LOG.LOGMSG('PRC_MT996: ROW_CATRANDETAIL.CAID = '||ROW_CATRANDETAIL.CAID||',ROW_CATRANDETAIL.SECID = '||ROW_CATRANDETAIL.SECID||',V_COUNT = '||V_COUNT);
                            IF V_COUNT = 0 THEN
                                --Tạo giao dịch 3373 - Chuyển đổi chứng khoán chờ giao dịch sang giao dịch
                                INSERT INTO CATRAN(TRANID, TXDATE, TXNUM, TLTXCD, BUSDATE, STATUS, OVRSTS, BRID, TLID, CAID,
                                TXDESC, DELETED, CREATED_BY, CREATED_DATE, REFTRANID, SECID, SYMBOL)
                                SELECT CATRAN_SEQ.NEXTVAL, V_BUSDATE, 'CA.'||TO_CHAR(CATRAN_TXNUM_SEQ.NEXTVAL),
                                '3373', BUSDATE, '1', '0', CATRAN.BRID, CATRAN.TLID, ROW_CATRANDETAIL.CAID, V_TXDESC, 0, CATRAN.CREATED_BY, V_BUSDATE,
                                CATRAN.TRANID, ROW_CATRANDETAIL.SECID, ROW_CATRANDETAIL.SYMBOL FROM CATRAN
                                WHERE DELETED = 0 AND CAID = ROW_CATRANDETAIL.CAID AND TLTXCD IN ('3365','3366','3368','3369','3371','3372','3387','3388','3389') AND STATUS = 2 AND AFACCTNO IS NULL AND ROWNUM = 1;

                                --Update trang thai vao CAMAST (status = 10 - Cho duyet chuyen chung khoan cho giao dich sang giao dich)
                                UPDATE CAMAST SET STATUS = '10' WHERE CAID = ROW_CATRANDETAIL.CAID;

                                --Nếu có giao dịch THQ sẽ +1 để không xử lý luồng Lưu ký nữa
                                V_COUNT_CA := V_COUNT_CA +1;
                            END IF;
                        END LOOP;
                    END;
                END IF;


                --Thực hiện xử lý luồng lưu ký
                SELECT COUNT(0) INTO V_COUNT
                FROM SEMAST SE
                INNER JOIN AFMAST AF ON SE.AFACCTID = AF.AFACCTID
                WHERE ( LISTINGQTTY >0 OR RELISTINGQTTY >0) AND AF.AFLEVEL=1 AND SE.SECID = V_SECID;

                PKG_LOG.LOGMSG('PRC_MT996: V_COUNT_CA = '||V_COUNT_CA||', V_COUNT = '||V_COUNT||', V_SECID = '||V_SECID);

                IF V_COUNT > 0 AND V_COUNT_CA = 0 THEN -- nếu có bản ghi thì thực hiện tạo bản ghi duyệt và không tồn tại giao dịch THQ nào
                    DECLARE
                        CURSOR CUR_SETRANDETAIL IS
                        (
                            SELECT SE.AFACCTID, AF.AFACCTNO, SE.LISTINGQTTY , SE.RELISTINGQTTY, SE.SECID , SE.SEACCTID
                            FROM SEMAST SE
                            INNER JOIN AFMAST AF ON SE.AFACCTID = AF.AFACCTID
                            WHERE ( LISTINGQTTY >0 OR RELISTINGQTTY >0) AND AF.AFLEVEL=1 AND SE.SECID = V_SECID
                        );
                    BEGIN
                        FOR ROW_SETRANDETAIL IN CUR_SETRANDETAIL LOOP
                            SELECT COUNT(0) INTO V_COUNT FROM AFMAST AF WHERE AF.AFACCTNO LIKE ROW_SETRANDETAIL.AFACCTNO||'%' AND AF.DELETED = 0 AND AF.STATUS = 2 AND AF.AFLEVEL = 2;
                            IF V_COUNT > 0 THEN
                                V_DETAIL := 'Y';
                            ELSE
                                V_DETAIL := 'N';
                            END IF;

                            IF ROW_SETRANDETAIL.LISTINGQTTY > 0 THEN
                                V_QUANTITY := ROW_SETRANDETAIL.LISTINGQTTY;

                                --Kiểm tra đã tồn tại bản ghi giao dịch 2268 có trạng thái = 1 hoặc 2 chưa
                                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TLTXCD = '2268' AND AFACCTID = ROW_SETRANDETAIL.AFACCTID AND SECID = V_SECID
                                AND SEACCTID = ROW_SETRANDETAIL.SEACCTID AND STATUS IN ('1','2') AND DELETED = 0 AND QUANTITY > 0;

                                IF V_COUNT = 0 THEN
                                    INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,AFACCTID,SEACCTID,SECID,
                                    SYMBOL,TXTYPE,QUANTITY,AFACCTNO,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                                    VALUES (SETRAN_SEQ.NEXTVAL,V_BUSDATE,SETRAN_TXNUM_SEQ.NEXTVAL,'2268',V_BUSDATE,1,0,V_BRID,F_GET_SYS_USER,ROW_SETRANDETAIL.AFACCTID,ROW_SETRANDETAIL.SEACCTID, V_SECID,
                                    V_SYMBOL,'12',V_QUANTITY,ROW_SETRANDETAIL.AFACCTNO,V_DETAIL,'Chuyển CK chờ giao dịch sang CK giao dịch',0,'1515',V_BUSDATE);
                                END IF;
                            END IF;

                            IF ROW_SETRANDETAIL.RELISTINGQTTY > 0 THEN
                                V_RESTRICTEDQTTY := ROW_SETRANDETAIL.RELISTINGQTTY;

                                --Kiểm tra đã tồn tại bản ghi giao dịch 2268 có trạng thái = 1 hoặc 2 chưa
                                SELECT COUNT(0) INTO V_COUNT FROM SETRAN WHERE TLTXCD = '2268' AND AFACCTID = ROW_SETRANDETAIL.AFACCTID AND SECID = V_SECID
                                AND SEACCTID = ROW_SETRANDETAIL.SEACCTID AND STATUS IN ('1','2') AND DELETED = 0 AND RESTRICTEDQTTY > 0;

                                IF V_COUNT = 0 THEN
                                    INSERT INTO SETRAN (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,AFACCTID,SEACCTID,SECID,
                                    SYMBOL,TXTYPE,RESTRICTEDQTTY,AFACCTNO,DETAIL,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
                                    VALUES (SETRAN_SEQ.NEXTVAL,V_BUSDATE,SETRAN_TXNUM_SEQ.NEXTVAL,'2268',V_BUSDATE,1,0,V_BRID,F_GET_SYS_USER,ROW_SETRANDETAIL.AFACCTID,ROW_SETRANDETAIL.SEACCTID, V_SECID,
                                    V_SYMBOL,'12',V_RESTRICTEDQTTY,ROW_SETRANDETAIL.AFACCTNO,V_DETAIL,'Chuyển CK chờ giao dịch sang CK giao dịch',0,'1515',V_BUSDATE);
                                END IF;
                            END IF;
                        END LOOP;
                    END;
                END IF;
            END IF;
        COMMIT;
        EXCEPTION WHEN OTHERS  THEN
           ROLLBACK ;
            PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
             COMMIT;
            P_RETURN:=-1;
        END ;

END;
/
