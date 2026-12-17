CREATE OR REPLACE PACKAGE pkg_holdamount_manual
  IS
-- Hungnd 28.08.2025
-- Version: 04.20250930.01
-- Bỏ commit bên trong PROC_HOLDAMOUNT đi để sử dụng transaction bên ngoài
-- Insert thêm reftranid để track lại gd citran ứng với lệnh nào
    C_INVALID_HOLD_AMOUNT NUMBER DEFAULT -550057;
    C_INVALID_ODRDER_LV1 NUMBER DEFAULT -660002;
    C_SUCCESS VARCHAR2(500) DEFAULT 'Thực hiện giao dịch thành công!';
    C_SUCCESS_AFFIX VARCHAR2(200) DEFAULT 'Số tiền còn thiếu: ';
    C_FAIL VARCHAR(500) DEFAULT 'Lỗi không xác định';

    PROCEDURE PROC_HOLDAMOUNT(
        P_ORDERID IN NUMBER,
        P_REF_ORDERNO IN NUMBER,
        P_SEACCTID IN NUMBER,
        P_HOLD_AMOUNT IN NUMBER,
        P_TXDATE IN VARCHAR,
        P_USERID IN NUMBER,
        P_BRID IN VARCHAR2,
        P_RETURN OUT VARCHAR,
        P_RETURN_ERROR OUT VARCHAR
    );

   PROCEDURE PROC_CTCK_PAYMENT(
    P_ORDERNO NUMBER,
    P_RETURN OUT NUMBER
   );

    PROCEDURE PROC_GET_PHONGTOANPR_INFO(
        P_AFACCTNO IN VARCHAR2,
        P_ORDERNO IN NUMBER,
        P_CURSOR OUT pkg_common.TCURSOR
    );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_holdamount_manual
IS


    PROCEDURE PROC_HOLDAMOUNT(
        P_ORDERID IN NUMBER,
        P_REF_ORDERNO IN NUMBER,
        P_SEACCTID IN NUMBER,
        P_HOLD_AMOUNT IN NUMBER,
        P_TXDATE IN VARCHAR,
        P_USERID IN NUMBER,
        P_BRID IN VARCHAR2,
        P_RETURN OUT VARCHAR,
        P_RETURN_ERROR OUT VARCHAR
    )
    IS
        v_count NUMBER := 0;
        v_afacctno VARCHAR(20 char);
        v_afacctid NUMBER;
        v_secid NUMBER;
        v_symbol VARCHAR(20 char);
        v_orderno NUMBER;
        v_ciacctid NUMBER;
        v_citranid NUMBER;
        v_citrandtlid NUMBER;
        v_detail VARCHAR (2 char);
        v_aflevel NUMBER:= 1;
        v_check_hold_amount NUMBER DEFAULT -1;
        v_npf_tfee VARCHAR(1) DEFAULT 'N';
        v_created_date DATE;
        v_feeamt NUMBER DEFAULT 0;
        v_refafacctid NUMBER;
        v_txdate DATE;
        v_odtype VARCHAR2(5);
        --
        v_check_c1 NUMBER DEFAULT 3;
        v_order_value NUMBER DEFAULT 0;
    BEGIN
        pkg_log.logmsg('PROC_HOLDAMOUNT: P_ORDERID: ' || P_ORDERID || ', P_REF_ORDERNO: ' || P_REF_ORDERNO || ', P_SEACCTID: ' || P_SEACCTID || ', P_HOLD_AMOUNT: ' || P_HOLD_AMOUNT || ', P_TXDATE: ' || P_TXDATE || ', P_USERID: ' || P_USERID || ', P_BRID: ' || P_BRID);
        P_RETURN_ERROR := '';
        SELECT citran_seq.NEXTVAL INTO V_CITRANID FROM DUAL;

        SELECT COUNT(1) INTO v_count FROM odmast od WHERE od.orderid = P_ORDERID AND od.deleted = 0 AND od.status = 2;
        IF v_count = 0 THEN
            P_RETURN := -1;
            RETURN;
        END IF;

        -- Nếu là lệnh c2, validate xem lệnh c1 chọn có khớp c2 đang phong toả không
        /*IF P_REF_ORDERNO IS NOT NULL THEN
            SELECT ABS(TO_NUMBER(P_REF_ORDERNO) - (SELECT TO_NUMBER(od.orderno) FROM odmast od WHERE od.orderid = P_ORDERID)) INTO v_check_c1 FROM dual;
            IF v_check_c1 > 2 THEN
                P_RETURN := C_INVALID_ODRDER_LV1;
                RETURN;
            END IF;
        END IF;*/

        -- Check giá trị phong toả có vượt quá giá trị lệnh không
        SELECT od.orderqtty * od.orderprice + od.feerecord + DECODE(od.npf_tfee,'Y',od.feeamt,0) INTO v_order_value FROM odmast od WHERE od.orderid = P_ORDERID;
        IF P_HOLD_AMOUNT > NVL(v_order_value, 0) THEN
            P_RETURN := C_INVALID_HOLD_AMOUNT;
            RETURN;
        END IF;

        IF P_REF_ORDERNO <> 0 THEN
            -- Check holdt0 + holdt1 + số tiền phong toả thêm > tổng giá trị lệnh thì chặn
            SELECT (od.holdamountt0 + od.holdamountt1 + P_HOLD_AMOUNT) - (od.orderqtty * od.orderprice + od.feerecord + DECODE(od.npf_tfee,'Y',od.feeamt,0)) INTO v_order_value FROM odmast od WHERE od.orderno = P_REF_ORDERNO;
            IF v_order_value > 0 THEN
                P_RETURN := C_INVALID_HOLD_AMOUNT;
                RETURN;
            END IF;
        END IF;

        SELECT od.afacctno, od.afacctid, od.secid, od.symbol, od.ciacctid, od.created_date, od.txdate, DECODE(od.npf_tfee,'Y',od.feeamt,0), od.odtype
            INTO v_afacctno, v_afacctid, v_secid, v_symbol, v_ciacctid, v_created_date, v_txdate, v_feeamt, v_odtype
        FROM odmast od WHERE od.orderid = P_ORDERID AND od.deleted = 0 AND od.status = 2 AND od.tltxcd = '5503';

        -- Kiểm tra là lệnh c1 hay c2
        SELECT af.aflevel INTO v_aflevel FROM afmast af WHERE af.afacctid = v_afacctid AND af.deleted = 0 AND af.status = 2;
        IF v_aflevel = 2 THEN -- C2
            SELECT COUNT(1) INTO v_count FROM odmast od WHERE od.orderno = P_REF_ORDERNO;
            IF v_count = 0 THEN
                P_RETURN := -1;
                RETURN;
            END IF;
            -- TODO: mặc định đến bước này là đã pass bước kiểm tra phân bổ c1, c2 rồi
            -- Thực thi luôn logic phong toả t1
            SELECT citran_seq.NEXTVAL INTO v_citranid FROM dual;
            -- Lấy afacctid c1
            SELECT af.refafacctid INTO v_refafacctid FROM afmast af WHERE af.afacctid = v_afacctid AND af.deleted = 0 AND af.status = 2;
            -- Lấy orderid, feeamt od c1
            SELECT DECODE(od.npf_tfee,'Y',od.feeamt,0) INTO v_feeamt FROM odmast od WHERE od.orderno = P_REF_ORDERNO AND od.tltxcd = '5503' AND od.deleted = 0 AND od.status = 2;
            SELECT ci.ciacctid INTO v_ciacctid FROM cimast ci WHERE ci.afacctid = v_refafacctid;
            -- citran c1
            INSERT INTO CITRAN (tranid,txdate,txnum,tltxcd,busdate,status,ovrsts,brid,afacctno,afacctid,ciacctid, ccycd, ccyname, amount,txdesc,deleted,created_date,tlid,feeamt,detail,reftranid)
            SELECT v_citranid, v_created_date, citran_txnum_seq.NEXTVAL, '4443', f_busdate,1,0,P_BRID,SUBSTR(v_afacctno,0,10),v_refafacctid,v_ciacctid, '00', 'VND', P_HOLD_AMOUNT,'Phong toả tiền manual cho giao dịch NPF',0,sysdate,P_USERID,v_feeamt,'Y',P_REF_ORDERNO FROM DUAL;

            -- citran c2
            SELECT citrandtl_seq.NEXTVAL INTO v_citrandtlid FROM dual;
            SELECT ci.ciacctid INTO v_ciacctid FROM cimast ci WHERE ci.afacctid = v_afacctid;
            -- Lấy feeamt (Phí môi giới cấp 2)
            SELECT DECODE(od.npf_tfee,'Y',od.feeamt,0) INTO v_feeamt FROM odmast od WHERE od.orderid = P_ORDERID AND od.deleted = 0 AND od.status = 2;
            INSERT INTO citrandtl (trandtlid,tranid,status,afacctno,afacctid,ciacctid, ccycd, ccyname, amount,deleted,created_date, feeamt, reftranid)
            SELECT v_citrandtlid,v_citranid,1,v_afacctno,v_afacctid,v_ciacctid, '00', 'VND',P_HOLD_AMOUNT ,0,TO_DATE(sysdate,'DD/MM/YYYY'), v_feeamt,
                (SELECT od.orderno FROM odmast od WHERE od.orderid = P_ORDERID) -- orderno lệnh c2
            FROM DUAL;

            -- update lệnh c2
            UPDATE odmast od SET od.holdamountt1 = od.holdamountt1 + P_HOLD_AMOUNT WHERE od.orderid = P_ORDERID AND NVL(od.checkholdt1,'N') = 'N' AND od.deleted = 0 AND od.status = 2;
            -- update lệnh c1
            UPDATE odmast od SET od.holdamountt1 = od.holdamountt1 + P_HOLD_AMOUNT WHERE od.orderno = P_REF_ORDERNO AND NVL(od.checkholdt1,'N') = 'N' AND od.deleted = 0 AND od.status = 2;

            -- Update đã hold đủ t1
            -- c2
            SELECT
                (od.orderprice * od.orderqtty) + od.feerecord + DECODE(od.npf_tfee,'Y',od.feeamt,0)
                    -
                (od.holdamountt0 + od.holdamountt1)
                INTO v_check_hold_amount
            FROM odmast od WHERE od.orderid = P_ORDERID AND od.deleted = 0 AND od.status = 2;
            IF v_check_hold_amount = 0 THEN
                UPDATE odmast od SET od.checkholdt1 = 'Y', od.ctckpay = 'N' WHERE od.orderid = P_ORDERID;
            ELSE
                P_RETURN_ERROR := C_SUCCESS || ' [' || C_SUCCESS_AFFIX || TO_CHAR(v_check_hold_amount,'FM999,999,999,990') || ']';
            END IF;
            -- c1
            SELECT
                (od.orderprice * od.orderqtty) + od.feerecord + DECODE(od.npf_tfee,'Y',od.feeamt,0)
                    -
                (od.holdamountt0 + od.holdamountt1)
                INTO v_check_hold_amount
            FROM odmast od WHERE od.orderno = P_REF_ORDERNO AND od.deleted = 0 AND od.status = 2;
            IF v_check_hold_amount = 0 THEN
                UPDATE odmast od SET od.checkholdt1 = 'Y', od.ctckpay = 'N' WHERE od.orderno = P_REF_ORDERNO;
            END IF;
            -- End update đã hold đủ t1

        ELSIF v_aflevel = 1 THEN
            SELECT citran_seq.NEXTVAL INTO v_citranid FROM dual;
            -- citran c1
            INSERT INTO CITRAN (tranid,txdate,txnum,tltxcd,busdate,status,ovrsts,brid,afacctno,afacctid,ciacctid, ccycd, ccyname, amount,txdesc,deleted,created_date,tlid,feeamt,detail,reftranid)
            SELECT v_citranid, v_created_date, citran_txnum_seq.NEXTVAL, '4443', f_busdate,1,0,P_BRID,v_afacctno,v_afacctid,v_ciacctid, '00', 'VND', P_HOLD_AMOUNT,'Phong toả tiền manual cho giao dịch NPF',0,sysdate,P_USERID,v_feeamt,'Y',
                (SELECT od.orderno FROM odmast od WHERE od.orderid = P_ORDERID) -- orderno c1
            FROM DUAL;

            UPDATE odmast od SET od.holdamountt1 = od.holdamountt1 + P_HOLD_AMOUNT WHERE od.orderid = p_orderid AND od.deleted = 0 AND od.status = 2;

            -- Update đã hold đủ t1
            SELECT
                (od.orderprice * od.orderqtty) + od.feerecord + DECODE(od.npf_tfee,'Y',od.feeamt,0)
                    -
                (od.holdamountt0 + od.holdamountt1)
                INTO v_check_hold_amount
            FROM odmast od WHERE od.orderid = P_ORDERID AND od.deleted = 0 AND od.status = 2;
            IF v_check_hold_amount = 0 THEN
                UPDATE odmast od SET od.checkholdt1 = 'Y', od.ctckpay = 'N' WHERE od.orderid = P_ORDERID;
            ELSE
                P_RETURN_ERROR := C_SUCCESS || ' [' || C_SUCCESS_AFFIX || TO_CHAR(v_check_hold_amount,'FM999,999,999,990') || ']';
            END IF;
        END IF;

        p_return := v_citranid;
        RETURN;
    EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        P_RETURN_ERROR := C_FAIL;
        PKG_LOG.LOGMSG('PROC_HOLDAMOUNT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;

    -- Hungnd update:
    -- Nếu set ctckpay cho lệnh c2 thì update ctckpay cho lệnh c2 đó và c1 tương ứng luôn
    -- Các lệnh c2 còn lại giữ nguyên
    PROCEDURE PROC_CTCK_PAYMENT(
        P_ORDERNO NUMBER,
        P_RETURN OUT NUMBER
    )
    IS
        V_COUNT NUMBER := 0;
        v_txdate DATE;
        v_afacctid NUMBER;
    BEGIN
        pkg_log.logmsg('PROC_CTCK_PAYMENT: P_ORDERNO: ' || P_ORDERNO);
        P_RETURN := 0;
        SELECT COUNT(*) INTO V_COUNT FROM odmast WHERE ORDERNO = P_ORDERNO AND  DELETED = 0 AND STATUS = 2;
        IF V_COUNT > 0  THEN
            SELECT od.txdate, od.afacctid INTO v_txdate, v_afacctid FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2;
            -- Lấy tkc1 (nếu có)
            SELECT NVL(af.refafacctid, 0) INTO v_afacctid FROM afmast af WHERE af.afacctid = v_afacctid;
            UPDATE ODMAST SET CTCKPAY = 'Y' WHERE orderno = P_ORDERNO AND  DELETED = 0 AND STATUS = 2;
            -- Nếu lệnh trên là tkc2, thì update luôn tkc1
            IF v_afacctid <> 0 THEN
                UPDATE odmast od SET od.ctckpay = 'Y' WHERE od.afacctid = v_afacctid AND od.txdate = v_txdate AND od.deleted = 0 AND od.status = 2;
            END IF;

            P_RETURN := 0;
            RETURN;
        END IF;
        P_RETURN := -1;
        RETURN;
    EXCEPTION WHEN OTHERS THEN
        P_RETURN := -1;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;

    PROCEDURE PROC_GET_PHONGTOANPR_INFO(
        P_AFACCTNO IN VARCHAR2,
        P_ORDERNO IN NUMBER,
        P_CURSOR OUT pkg_common.TCURSOR
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_afacctid NUMBER;
        v_deposited_margin NUMBER DEFAULT 0;
        v_tradeamt NUMBER DEFAULT 0;
        v_deficit_amount NUMBER DEFAULT 0;
        v_hold_amount NUMBER DEFAULT 0;
        v_npf_tfee VARCHAR(1) DEFAULT 'N';
        --
        v_aflevel NUMBER DEFAULT 1;
        v_refOrderNo NUMBER DEFAULT 0;
    BEGIN
        -- feerecord: phí giao dịch
        -- feeamt: phí môi giới thu hộ
        -- ctckpay: ctck thanh toán lệnh hộ
        -- npf_tfee: môi giới thu hộ
        pkg_log.logmsg('PROC_GET_PHONGTOANPR_INFO P_AFACCTNO: ' || P_AFACCTNO || ', P_ORDERNO: ' || P_ORDERNO);
        SELECT af.afacctid, af.aflevel INTO v_afacctid, v_aflevel FROM afmast af WHERE af.afacctno = P_AFACCTNO AND af.deleted = 0 AND af.status = '2';
        -- Tiền đã ký quỹ
        SELECT od.holdamountt0 + od.holdamountt1 INTO v_deposited_margin FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2;
        -- Số dư khả dụng
        SELECT ci.tradeamt INTO v_tradeamt FROM cimast ci WHERE ci.afacctid = v_afacctid;
        SELECT NVL(od.npf_tfee,'N') INTO v_npf_tfee FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2;
        -- Số tiền còn thiếu
        IF v_npf_tfee = 'Y' THEN
            -- Nếu thu hộ thì cộng feeamt
            SELECT ((od.orderqtty * od.orderprice) + od.feeamt + od.feerecord) - v_deposited_margin INTO v_deficit_amount FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2;
        ELSE
            -- Nếu môi giới ko thu hộ thì không cộng feeamt
            SELECT ((od.orderqtty * od.orderprice) + od.feerecord) - v_deposited_margin INTO v_deficit_amount FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2;
        END IF;
        -- Số tiền hold
        v_hold_amount := v_deficit_amount;
        -- Nếu là phong toả cho lệnh c2, tự động fill lên lệnh c1, nếu tìm được
        IF v_aflevel = 2 THEN
            FOR v_r IN (
                SELECT od.afacctid, od.tltxcd, od.secid, od.odtype, od.txdate, od.firmid FROM odmast od WHERE od.orderno = P_ORDERNO AND od.deleted = 0 AND od.status = 2
            )
            LOOP
                SELECT COUNT(1) INTO v_count
                FROM odmast od WHERE 0=0
                    AND od.afacctid = (SELECT af.refafacctid FROM afmast af WHERE af.afacctid = v_r.afacctid)
                    AND od.secid = v_r.secid AND od.tltxcd = v_r.tltxcd AND od.odtype = v_r.odtype AND od.txdate = v_r.txdate AND od.firmid = v_r.firmid
                    AND (od.holdamountt0 + od.holdamountt1) < (od.orderprice * od.orderqtty + DECODE(od.npf_tfee,'Y',od.feeamt,0) + od.feerecord)
                    AND NVL(od.checkholdt1,'N') = 'N'
                AND od.deleted = 0 AND od.status = 2;
                IF v_count = 1 THEN
                    SELECT od.orderno INTO v_refOrderNo
                    FROM odmast od WHERE 0=0
                        AND od.afacctid = (SELECT af.refafacctid FROM afmast af WHERE af.afacctid = v_r.afacctid)
                        AND od.secid = v_r.secid AND od.tltxcd = v_r.tltxcd AND od.odtype = v_r.odtype AND od.txdate = v_r.txdate AND od.firmid = v_r.firmid
                        AND (od.holdamountt0 + od.holdamountt1) < (od.orderprice * od.orderqtty + DECODE(od.npf_tfee,'Y',od.feeamt,0) + od.feerecord)
                        AND NVL(od.checkholdt1,'N') = 'N'
                    AND od.deleted = 0 AND od.status = 2;
                END IF;
            END LOOP;
        END IF;
        pkg_log.logmsg('PROC_GET_PHONGTOANPR_INFO: v_deposited_margin: ' || v_deposited_margin || ', v_tradeamt: ' || v_tradeamt || ', v_deficit_amount: ' || v_deficit_amount || ', v_hold_amount: ' || v_hold_amount || ', v_refOrderNo: ' || v_refOrderNo);
        OPEN P_CURSOR FOR
        SELECT v_deposited_margin AS DEPOSITED_MARGIN, v_tradeamt AS AVAILABLE_BALANCE, v_deficit_amount AS DEFICIT_AMOUNT, v_hold_amount AS HOLD_AMOUNT, v_refOrderNo AS REF_ORDERNO FROM dual;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
