CREATE OR REPLACE PACKAGE pkg_afmast
  IS
  -- Version 4.1031.1

-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- LinhPH   26/08/2025, Sửa hàm PROC_CREATE_AF_FIRMS_TRANS chỉnh sửa P_RETURN_MESSAGE khi thành công
-- Hungnd   29/10/2025, Sửa proc_check_fee_before_close... check thêm nợ phí
-- Hungnd   31/10/2025, Sửa proc_check_fee_before_close... check thêm nợ phí

     TYPE TCURSOR IS REF CURSOR ;

     PROCEDURE PROC_ADD_FIRMS_TO_CUSACCOUNT(
        P_AFACCTID IN NUMBER,
        P_FIRMID IN NUMBER,
        P_CREATED_BY IN NUMBER,
        P_CREATEDATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT NVARCHAR2
     );

     PROCEDURE PROC_DELETE_FIRMS_TO_CUSACCOUNT(
        P_AFACCTID IN NUMBER,
        P_FIRMID IN NUMBER,
        P_CREATED_BY IN NUMBER,
        P_CREATEDATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT NVARCHAR2
    );

    PROCEDURE PRC_CLOSE_CASH_ACCOUNT(
        P_TRANID IN NUMBER,
        P_AFACCTNO IN VARCHAR2,
        P_CASHACCOUNT IN VARCHAR2,
        P_TXDATE IN DATE,
        P_CREATED_BY IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );

    PROCEDURE PRC_GET_CASHACCOUNT(
        P_AFACCTNO IN VARCHAR2,
        P_CURSOR OUT TCURSOR
    );

    PROCEDURE PROC_CHECK_FEE_BEFORE_CLOSE(
        P_AFACCTID IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_CREATE_AF_FIRMS_TRANS(
        P_TRANID IN NUMBER,
        P_AFACCTID IN NUMBER,
        P_FIRM_ADD IN VARCHAR2,
        P_FIRM_DEL IN VARCHAR2,
        P_INVALID_FIRMS OUT VARCHAR,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    );

    PROCEDURE PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS(
        P_TRANID IN NUMBER,
        P_AFACCTID IN NUMBER,
        P_ACTION IN VARCHAR2,
        P_APPROVED_BY IN VARCHAR2,
        P_APPROVED_DATE IN VARCHAR2,
        P_RETURN_MESSAGE OUT VARCHAR2,
        P_RETURN OUT NUMBER
    );

    PROCEDURE PROC_GET_CFTRANID(
        P_AFACCTID IN NUMBER,
        P_TRANID OUT VARCHAR2
    );

    PROCEDURE Proc_GetListFirm(
        p_strAfacctid IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE Proc_GetCftranId(
        p_strAfacctno IN VARCHAR2,
        p_decTranId OUT NUMBER
    );

    PROCEDURE AccountLinkRequest
    (
      P_AFACCTNO IN VARCHAR2,
      P_MARKET IN VARCHAR2,
      P_RETURN OUT NUMBER
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_afmast
IS
    -- Procedure to add firms to customer account
    PROCEDURE PROC_ADD_FIRMS_TO_CUSACCOUNT(
        P_AFACCTID IN NUMBER,
        P_FIRMID IN NUMBER,
        P_CREATED_BY IN NUMBER,
        P_CREATEDATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT NVARCHAR2
    )
    IS
        v_count number default 0;
        v_new_status varchar(10) default 'N';
        v_approved_status varchar(10) default 'A';
        v_status VARCHAR2(10);
        v_deleted number default 0;
    BEGIN
        -- Begin validate
        select count(1) into v_count from AFMAST af where af.AFACCTID = P_AFACCTID and af.STATUS = 'A' and af.DELETED = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy TKLK!';
        end if;

        select count (1) into v_count from FIRMS f where f.FIRMID = P_FIRMID and f.STATUS = 'A' and f.DELETED = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm CTCK đặt lệnh!';
        END IF;
        -- End validate

        SELECT af.status INTO v_status FROM afmast af WHERE af.afacctid = P_AFACCTID AND af.deleted = 0;
        IF v_status = '2' THEN -- TH sửa tk đã duyệt thì thêm ctck TT A luôn
            v_status := 'A';
        ELSE
            v_status := 'N';
        END IF;

        -- Xoa ban ghi cho duyet neu co thay doi
        /*Chua lam -D*/

        -- Insert chi nhung ban ghi chua thuoc TKLK
        INSERT INTO AF_FIRMS(
            AFACCTID,
            FIRMID,
            DELETED,
            CREATED_BY,
            CREATED_DATE,
            MODIFIED_BY,
            MODIFIED_DATE,
            ISSHOW,
            STATUS
        )
        SELECT
            P_AFACCTID,
            P_FIRMID,
            0,
            P_CREATED_BY,
            TO_DATE(P_CREATEDATE, 'yyyy/MM/dd'),
            NULL,
            NULL,
            1,
            v_status
        FROM DUAL
        WHERE
            P_AFACCTID NOT IN (
                SELECT
                    A.AFACCTID
                FROM
                    AF_FIRMS A
                WHERE
                    A.DELETED = 0
                    AND A.STATUS IN (v_new_status, v_approved_status)
                    AND A.AFACCTID = P_AFACCTID
                    AND A.FIRMID = P_FIRMID
            )
            AND P_FIRMID NOT IN (
                SELECT
                    A.FIRMID
                FROM
                    AF_FIRMS A
                WHERE
                    A.DELETED = 0
                    AND A.STATUS IN (v_new_status, v_approved_status)
                    AND A.AFACCTID = P_AFACCTID
                    AND A.FIRMID = P_FIRMID
            );

        FOR v_dr IN (
            select i.FIRMID, i.ID as BROKER_ID from
            BROKER_INFO i
            where i.FIRMID = P_FIRMID
                and i.DELETED = 0
                and i.STATUS = V_APPROVED_STATUS
            AND i.FIRMID not in (
                select a.FIRMID from AF_BROKER a where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = 0 and a.STATUS = v_approved_status
            )
        )
        LOOP
            INSERT INTO AF_BROKER (
                AFACCTID,
                ID,
                DELETED,
                CREATED_BY,
                CREATED_DATE,
                MODIFIED_BY,
                MODIFIED_DATE,
                ISSHOW,
                FIRMID,
                STATUS
            )
            select P_AFACCTID, v_dr.BROKER_ID, v_deleted, P_CREATED_BY, TO_DATE(P_CREATEDATE, 'yyyy/MM/dd'), NULL, NULL, 1 /*ISSHOW*/, v_dr.FIRMID, v_status from DUAL;

        END LOOP;

        P_RETURN := 0;
        P_RETURN_ERROR := 'Thêm mới thành công';
    EXCEPTION
            WHEN OTHERS THEN
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

            P_RETURN := -1;
            P_RETURN_ERROR := 'Lỗi không xác định!';
            RETURN;
    END PROC_ADD_FIRMS_TO_CUSACCOUNT;

    PROCEDURE PROC_DELETE_FIRMS_TO_CUSACCOUNT(
        P_AFACCTID IN NUMBER,
        P_FIRMID IN NUMBER,
        P_CREATED_BY IN NUMBER,
        P_CREATEDATE IN DATE,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT NVARCHAR2
    )
    IS
        v_count number default 0;
        v_new_status varchar(10) default 'N';
        v_approved_status varchar(10) default 'A';
        v_reject_status VARCHAR(10) DEFAULT 'R';
        v_deleted number default 0;
        v_check_status varchar(10);
    BEGIN
        PKG_LOG.LOGMSG('PROC_DELETE_FIRMS_TO_CUSACCOUNT TRACE: P_AFACCTID: ' || P_AFACCTID || ', P_FIRMID: ' || P_FIRMID || ', P_CREATEDATE: ' || P_CREATEDATE);

        -- Begin validate
        select count(1) into v_count from AFMAST af where af.AFACCTID = P_AFACCTID and af.STATUS = 'A' and af.DELETED = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy TKLK!';
        end if;

        select count (1) into v_count from FIRMS f where f.FIRMID = P_FIRMID and f.STATUS = 'A' and f.DELETED = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm CTCK đặt lệnh!';
        END IF;

        select a.STATUS into v_check_status from AF_FIRMS a where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = v_deleted;
        IF v_check_status IN (v_reject_status) THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
            return;
        END IF;

        SELECT COUNT(1) INTO v_count FROM AF_BROKER a where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = v_deleted;
        IF v_count <> 0 THEN
            SELECT DISTINCT a.STATUS into v_check_status from AF_BROKER a where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = v_deleted;
            IF v_check_status IN (v_reject_status) THEN
                P_RETURN := -1;
                P_RETURN_ERROR := 'Trạng thái bản ghi không hợp lệ';
                return;
            END IF;
        END IF;
        -- End validate

        -- Thêm giao dịch vào cftran để tạo bản ghi chờ duyệt
        /*IF v_check_status = v_approved_status THEN
            SELECT COUNT(1) INTO v_count FROM cftran a WHERE a.afacctid = P_AFACCTID AND a.deleted = 0 AND a.status = '1';
            IF v_count > 1 THEN
                GOTO END_PKG;
            END IF;

            INSERT INTO cftran (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,BRID2,TLID,CHKGRPID,CHKID,RSKID,OFFID,OVRRQS,IBT,CIFNO,AFACCTID,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE,MODIFIED_BY,MODIFIED_DATE,IDTYPE,IDCARDNO,CASHACCOUNT,CFDTLID)
            VALUES(cftran_seq.nextval,SYSDATE(),'CIF.'||cftran_txnum_seq.nextval,'1104',SYSDATE(),'1',0,NULL,NULL,P_CREATED_BY,NULL,P_CREATED_BY,NULL,NULL,NULL,NULL,NULL,P_AFACCTID,NULL,'Thay đổi thông tin tài khoản khách hàng',0,'662',SYSDATE(),'662',SYSDATE(),NULL,NULL,NULL,NULL);
        END IF;*/

        -- Begin update
        IF v_check_status = v_approved_status THEN
            update AF_BROKER a set a.DELETED = 1 where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = 0;
            update AF_FIRMS a set a.DELETED = 1 where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = 0;
        ELSE
            update AF_BROKER a set a.DELETED = 1 where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = 0 and a.STATUS = v_new_status;
            update AF_FIRMS a set a.DELETED = 1 where a.AFACCTID = P_AFACCTID and a.FIRMID = P_FIRMID and a.DELETED = 0 and a.STATUS = v_new_status;
        END IF;
        -- End update

        -- <<END_PKG>>
        P_RETURN := 0;
        P_RETURN_ERROR := 'Xoá bản ghi thành công';
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

            P_RETURN := -1;
            P_RETURN_ERROR := 'Lỗi không xác định!';
            RETURN;
    END PROC_DELETE_FIRMS_TO_CUSACCOUNT;

    PROCEDURE PRC_CLOSE_CASH_ACCOUNT(
        P_TRANID IN NUMBER,
        P_AFACCTNO IN VARCHAR2,
        P_CASHACCOUNT IN VARCHAR2,
        P_TXDATE IN DATE,
        P_CREATED_BY IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
        V_COUNT NUMBER;
        V_TRANID NUMBER;
        V_TXNUM NUMBER;
        V_BRID VARCHAR2(100);
        V_TLID VARCHAR2(100);
        V_AFACCTID NUMBER;
        V_NEW_STATUS NUMBER DEFAULT 1;
    BEGIN
        -- Edit:
        IF P_TRANID IS NOT NULL THEN
            SELECT COUNT(1) INTO v_count FROM cftran cf WHERE cf.afacctid = (SELECT af.afacctid FROM afmast af WHERE af.afacctno = P_AFACCTNO)
            AND cf.tltxcd = '1117' AND cf.status = '1';
            IF v_count <> 0 THEN
                P_RETURN := -1;
                P_RETURN_ERROR := 'Tồn tại bản ghi chờ duyệt';
                RETURN;
            END IF;

            SELECT COUNT(1) INTO v_count FROM cftran cf WHERE cf.tranid = P_TRANID AND cf.deleted = 0;
            IF v_count = 0 THEN
                P_RETURN := -1;
                P_RETURN_ERROR := 'Không tìm thấy giao dịch';
                RETURN;
            END IF;

            SELECT af.afacctid INTO V_AFACCTID FROM afmast af WHERE af.afacctno = P_AFACCTNO;
            UPDATE cftran cf SET cf.afacctid = V_AFACCTID, cf.cashaccount = P_CASHACCOUNT, cf.modified_by = P_CREATED_BY, cf.modified_date = f_busdate WHERE cf.tranid = P_TRANID;

            p_return := 0;
            P_RETURN_ERROR := 'Sửa giao dịch thành công';
            COMMIT;
            RETURN;
        END IF;

        -- Add new:
        SELECT COUNT(1) INTO v_count FROM afmast af WHERE af.afacctno = P_AFACCTNO AND af.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Không tìm thấy tài khoản';
            RETURN;
        END IF;

        SELECT COUNT(1) INTO v_count FROM afmast af WHERE af.afacctno = P_AFACCTNO AND af.deleted = 0 AND af.cashaccount = P_CASHACCOUNT;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Thông tin TK tiền không chính xác';
            RETURN;
        END IF;

        IF P_CASHACCOUNT IS NULL THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Thông tin TK tiền không được để trống';
            RETURN;
        END IF;

        -- Check gd chờ duyệt
        SELECT COUNT(1) INTO v_count FROM cftran cf
        LEFT JOIN afmast af ON cf.afacctid = af.afacctid
        WHERE cf.tltxcd = '1117' AND af.afacctno = P_AFACCTNO AND af.cashaccount = P_CASHACCOUNT AND cf.status = 1 AND cf.deleted = 0;
        IF v_count <> 0 THEN
            P_RETURN := -1;
            P_RETURN_ERROR := 'Tài khoản còn giao dịch chưa duyệt';
            RETURN;
        END IF;

        SELECT cftran_seq.NEXTVAL INTO V_TRANID FROM dual;
        SELECT cftran_txnum_seq.NEXTVAL INTO V_TXNUM FROM dual;
        SELECT t.brid, t.tlid INTO V_BRID, V_TLID FROM tlprofiles t WHERE t.tlid = P_CREATED_BY;
        SELECT af.afacctid INTO V_AFACCTID FROM afmast af WHERE af.afacctno = P_AFACCTNO;

        INSERT INTO cftran (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,OVRSTS,BRID,TLID,AFACCTID,TXDESC,DELETED,CREATED_BY,CREATED_DATE,CASHACCOUNT)
        VALUES(V_TRANID, f_busdate, V_TXNUM, '1117', f_busdate, V_NEW_STATUS, 0, V_BRID, V_TLID, V_AFACCTID, 'Yêu cầu đóng tài khoản tiền', 0, P_CREATED_BY, f_busdate, P_CASHACCOUNT);

        P_RETURN := 0;
        P_RETURN_ERROR := 'Thêm mới thành công';
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PRC_CLOSE_CASH_ACCOUNT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        P_RETURN := -1;
        P_RETURN_ERROR := 'Lỗi không xác định!';
        RETURN;
    END PRC_CLOSE_CASH_ACCOUNT;

    PROCEDURE PRC_GET_CASHACCOUNT(
        P_AFACCTNO IN VARCHAR2,
        P_CURSOR OUT TCURSOR
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR
        SELECT af.cashaccount FROM afmast af WHERE af.afacctno = P_AFACCTNO AND af.deleted = 0;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PRC_CLOSE_CASH_ACCOUNT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PRC_GET_CASHACCOUNT;

    PROCEDURE PROC_CHECK_FEE_BEFORE_CLOSE(
        P_AFACCTID IN NUMBER,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        V_COUNT NUMBER DEFAULT 0;
        V_COUNT2 NUMBER DEFAULT 0;
        v_count3 number default 0; -- Check phí giao dịch chứng khoán
        v_current_month_year varchar(10); -- Busdate
        v_current_fee_period varchar(10); -- Kỳ thu phí phát sinh
        v_is_block varchar(1) default 'N'; -- Flag block or not
        v_afacctno varchar(10);
        v_txnum varchar(10);
        v_strlog varchar2(500);
    BEGIN
    -- kiem tra no phi

    -- phi tong hop cuoi thang
        SELECT COUNT(0) INTO V_COUNT FROM FEETRAN_PAYMENT A INNER JOIN AFMAST AF ON A.AFACCTNO =  AF.AFACCTNO AND AF.DELETED = 0
        WHERE A.DELETED = 0 AND A.STATUS   IN ('N' , 'A') AND af.afacctid = P_AFACCTID;

        -- phi phat sinh
        SELECT COUNT(0) INTO V_COUNT2 FROM FEETRAN_EXT A INNER JOIN AFMAST AF ON A.AFACCTNO =  AF.AFACCTNO AND AF.DELETED = 0
        WHERE A.DELETED = 0 AND A.STATUS   IN ('N')  AND af.afacctid = P_AFACCTID;

        V_COUNT := NVL(V_COUNT,0) + NVL( V_COUNT2,0);

        -- KIEM TRA PHI LUU KY + PHI CHUYEN KHOAN
        SELECT COUNT(0) INTO V_COUNT2 FROM   FEE_DESPOSIT_TRANFER A WHERE A.DELETED =  0 AND A.STATUS = 1 AND a.afacctid = P_AFACCTID
        AND NVL(DES_QUANTITY,0) +  NVL(DES_FEE_AMOUNT,0) > 0;

        -- Kiểm tra kỳ thu phí phát sinh
        select af.afacctno into v_afacctno from afmast af where af.afacctid = p_afacctid and af.deleted = 0; --and af.status = 2;
        select to_char(f_busdate, 'MM/RRRR') into v_current_month_year from dual;
        -- select cf.txnum into v_txnum from cftran cf where cf.tltxcd = '1105' and cf.deleted = 0 and cf.status = 1 and cf.afacctid = p_afacctid;
        begin
            select a.txdate into v_current_fee_period from (
                -- Lấy các giao dịch thu phí phát sinh gốc, nếu có gd cancel reftranid link tới gd gốc thì gd đó đã bị cancel -> bỏ qua
                select a.afacctno, a.status, a.direct_payment, a.status, to_char(a.txdate, 'MM/RRRR') txdate from feetran_ext a where a.afacctno = v_afacctno and a.tltxcd = '6101'
                and a.direct_payment = 'N'
                and a.tranid not in (select a.reftranid from feetran_ext a where a.deleted = 0 and a.status = 'A' and a.tltxcd = '6105')
                /*union all
                select a.afacctno, a.status, a.direct_payment, a.status, to_char(a.txdate, 'MM/RRRR') txdate from feetran_ext_hist a where a.afacctno = v_afacctno and a.tltxcd = '6101'
                and a.direct_payment = 'N'
                and a.tranid not in (select a.reftranid from feetran_ext_hist a where a.deleted = 0 and a.status = 'A' and a.tltxcd = '6105')*/
            ) a order by to_date(a.txdate,'MM/RRRR') desc fetch first 1 row only;

            v_strlog := UTL_LMS.FORMAT_MESSAGE('PRC_CLOSE_CASH_ACCOUNT DEBUG - GD: %s, v_current_fee_period: %s, v_current_month_year: %s', v_txnum, v_current_fee_period, v_current_month_year);
            pkg_log.logmsg(v_strlog);
            if to_date(v_current_fee_period, 'MM/RRRR') >= to_date(v_current_month_year, 'MM/RRRR') then
                v_is_block := 'Y';
                -- Log check chặn nếu tồn tại kỳ thu phí phát sinh
                pkg_log.logmsg('PRC_CLOSE_CASH_ACCOUNT DEBUG - GD: ' || v_txnum || ', AFACCTNO: ' || v_afacctno || ', Kỳ thu phí: ' || v_current_fee_period || ', is_block: yes');
            end if;
        exception when no_data_found then
            v_strlog := UTL_LMS.FORMAT_MESSAGE('PRC_CLOSE_CASH_ACCOUNT DEBUG - GD: %s, không có gd thu phí phát sinh', v_txnum);
            pkg_log.logmsg(v_strlog);
        end;

        -- Check giao dịch bán chứng khoán gán biểu phí giao dịch chứng khoán --> Hold phí giao dịch
        select count(1) into V_COUNT3 from feetran fe where fe.afacctid = p_afacctid and fe.deleted = 0 and fe.status = 1 and fe.tltxcd = '6804';
        if v_count3 > 0 then
            pkg_log.logmsg('PRC_CLOSE_CASH_ACCOUNT DEBUG - GD: ' || v_txnum || ', AFACCTNO: ' || v_afacctno || ', Còn ' || v_count3 || ' gd thu phí gdck chờ thực hiện');
        end if;


        V_COUNT := NVL(V_COUNT,0) + NVL( V_COUNT2,0) + nvl(v_count3,0);

        IF V_COUNT > 0 OR v_is_block = 'Y' THEN
          P_RETURN := -1;
          P_RETURN_MESSAGE := 'Tài khoản còn phí chưa thu, vui lòng thu phí trước khi đóng tài khoản.';
          RETURN ;
        END IF;

        P_RETURN := 0;
        RETURN;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PRC_CLOSE_CASH_ACCOUNT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RETURN;
    END PROC_CHECK_FEE_BEFORE_CLOSE;

    PROCEDURE PROC_CREATE_AF_FIRMS_TRANS(
        P_TRANID IN NUMBER,
        P_AFACCTID IN NUMBER,
        P_FIRM_ADD IN VARCHAR2,
        P_FIRM_DEL IN VARCHAR2,
        P_INVALID_FIRMS OUT VARCHAR,
        P_RETURN OUT NUMBER,
        P_RETURN_MESSAGE OUT VARCHAR2
    )
    IS
        v_count NUMBER DEFAULT 0;
        v_decLvl NUMBER;
        v_decRefAfacctid NUMBER;
        v_strInvalidFirms VARCHAR(4000);
    BEGIN
        pkg_log.logmsg('PROC_CREATE_AF_FIRMS_TRANS TRACE P_AFACCTID: ' || P_AFACCTID || ', P_FIRM_ADD: ' || P_FIRM_ADD || ', P_FIRM_DEL: ' || P_FIRM_DEL);

        -- Xoá hẳn luôn cho đỡ rối, dùng khi sửa giao dịch ở trạng thái chờ duyệt
        DELETE af_firm_trandtl a WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1;

        SELECT COUNT(1) INTO v_count FROM afmast af WHERE af.afacctid = P_AFACCTID AND af.deleted = 0;
        IF v_count = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'Không tìm thấy TKLK';
        END IF;

        IF LENGTH(P_FIRM_ADD) = 0 AND LENGTH(P_FIRM_DEL) = 0 THEN
            P_RETURN := -1;
            P_RETURN_MESSAGE := 'List không được để trống';
        END IF;

        -- check tkc2
        SELECT af.aflevel, af.refafacctid INTO v_decLvl, v_decRefAfacctid FROM afmast af WHERE af.afacctid = P_AFACCTID AND af.deleted = 0;
        IF v_decLvl = 2 THEN
            WITH lst_firmid AS (
                SELECT
                    REGEXP_SUBSTR(P_FIRM_ADD, '[^,]+', 1, LEVEL) AS firmid
                FROM
                    dual
                CONNECT BY
                    LEVEL <= REGEXP_COUNT(P_FIRM_ADD, ',') + 1
            )
            SELECT COUNT(1) INTO v_count FROM lst_firmid WHERE lst_firmid.firmid NOT IN (
                SELECT af.firmid FROM af_firms af WHERE af.afacctid = v_decRefAfacctid AND af.deleted = 0 AND af.status = 'A'
            );

            IF v_count <> 0 THEN
                WITH lst_firmid AS (
                    SELECT
                        REGEXP_SUBSTR(P_FIRM_ADD, '[^,]+', 1, LEVEL) AS firmid
                    FROM
                        dual
                    CONNECT BY
                        LEVEL <= REGEXP_COUNT(P_FIRM_ADD, ',') + 1
                )
                SELECT listagg(firmid,',') within GROUP (ORDER BY firmid) INTO v_strInvalidFirms FROM lst_firmid WHERE lst_firmid.firmid NOT IN (
                    SELECT af.firmid FROM af_firms af WHERE af.afacctid = v_decRefAfacctid AND af.deleted = 0 AND af.status = 'A'
                );

                P_INVALID_FIRMS := v_strInvalidFirms;
                p_return := -1;
                P_RETURN_MESSAGE := 'CTCK không hợp lệ';
                RETURN;
            END IF;
        END IF;

        WITH lst_firmid AS (
            SELECT
                REGEXP_SUBSTR(P_FIRM_ADD, '[^,]+', 1, LEVEL) AS firmid
            FROM
                dual
            CONNECT BY
                LEVEL <= REGEXP_COUNT(P_FIRM_ADD, ',') + 1
        )
        SELECT COUNT(1) INTO v_count FROM lst_firmid;
        pkg_log.logmsg('PROC_CREATE_AF_FIRMS_TRANS:P_FIRM_ADD.v_count = '||v_count);

        IF v_count <> 0 THEN
            INSERT INTO af_firm_trandtl(MASTERID, AFACCTID, FIRMID, ACTION, STATUS, DELETED)
            WITH lst_firmid AS (
                SELECT
                    REGEXP_SUBSTR(P_FIRM_ADD, '[^,]+', 1, LEVEL) AS firmid
                FROM
                    dual
                CONNECT BY
                    LEVEL <= REGEXP_COUNT(P_FIRM_ADD, ',') + 1
            )
            SELECT P_TRANID, P_AFACCTID, firmid, 'ADD_NEW', 1, 0
            FROM lst_firmid WHERE firmid IS NOT NULL;
        END IF;

        WITH lst_firmid AS (
            SELECT
                REGEXP_SUBSTR(P_FIRM_DEL, '[^,]+', 1, LEVEL) AS firmid
            FROM
                dual
            CONNECT BY
                LEVEL <= REGEXP_COUNT(P_FIRM_DEL, ',') + 1
        )
        SELECT COUNT(1) INTO v_count FROM lst_firmid;
        pkg_log.logmsg('PROC_CREATE_AF_FIRMS_TRANS:P_FIRM_DEL.v_count = '||v_count);

        IF v_count <> 0 THEN
            INSERT INTO af_firm_trandtl(MASTERID, AFACCTID, FIRMID, ACTION, STATUS, DELETED)
            WITH lst_firmid AS (
                SELECT
                    REGEXP_SUBSTR(P_FIRM_DEL, '[^,]+', 1, LEVEL) AS firmid
                FROM
                    dual
                CONNECT BY
                    LEVEL <= REGEXP_COUNT(P_FIRM_DEL, ',') + 1
            )
            SELECT P_TRANID, P_AFACCTID, firmid, 'DEL', 1, 0
            FROM lst_firmid  WHERE firmid IS NOT NULL;
        END IF;

        P_RETURN := 0;
        P_RETURN_MESSAGE := 'Thêm CTCK thành công';
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PROC_CREATE_AF_FIRMS_TRANS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        ROLLBACK;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định';
        RETURN;
    END PROC_CREATE_AF_FIRMS_TRANS;

    PROCEDURE PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS(
        P_TRANID IN NUMBER,
        P_AFACCTID IN NUMBER,
        P_ACTION IN VARCHAR2,
        P_APPROVED_BY IN VARCHAR2,
        P_APPROVED_DATE IN VARCHAR2,
        P_RETURN_MESSAGE OUT VARCHAR2,
        P_RETURN OUT NUMBER
    )
    IS
        v_count NUMBER;
        v_count_USERONLINE NUMBER;
        v_count_USER_AFMAST NUMBER;
        v_firmid NUMBER;
        v_afacctno VARCHAR(50);
        v_USERONLINE_USERNAME VARCHAR(100);
    BEGIN
        pkg_log.logmsg('PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS TRACE: P_TRANID: ' || P_TRANID || ', P_AFACCTID: ' || P_AFACCTID || ', P_ACTION: ' || P_ACTION);
        IF P_ACTION = 'APPROVE' THEN
            FOR v_r IN (
                SELECT a.firmid, a.action FROM af_firm_trandtl a WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1
            )
            LOOP
                IF v_r.action = 'ADD_NEW' THEN
                    INSERT INTO af_firms(afacctid, firmid, deleted, created_by, created_date, isshow, status)
                    VALUES(P_AFACCTID, v_r.firmid, 0, P_APPROVED_BY, f_busdate, 0, 'A');

                    FOR v_r_1 IN (
                        SELECT b.id FROM broker_info b WHERE b.firmid = v_r.firmid AND b.deleted = 0
                    )
                    LOOP
                        INSERT INTO af_broker(AFACCTID, ID, DELETED, CREATED_BY, CREATED_DATE, ISSHOW, FIRMID, STATUS)
                        VALUES(P_AFACCTID, v_r_1.id, 0, P_APPROVED_BY, f_busdate, 1, v_r.firmid, 'A');
                    END LOOP;

                    --LinhPH_Thêm dữ liệu vào quản lý user khi duyệt thêm mới tài khoản khách hàng
                    --Lấy số tài khoản theo P_AFACCTID
                    SELECT AFACCTNO INTO v_afacctno FROM AFMAST WHERE AFACCTID = P_AFACCTID AND DELETED = 0;

                    --Nếu tồn tại bản ghi tại USERONLINE thì lấy USERNAME
                    SELECT COUNT(0) INTO v_count_USERONLINE FROM USERONLINE WHERE FIRMID = v_r.firmid;
                     pkg_log.logmsg('PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS TRACE: v_count_USERONLINE = '||v_count_USERONLINE);
                    IF v_count_USERONLINE > 0 THEN
                        FOR v_r_2 IN (
                            SELECT USERNAME FROM USERONLINE WHERE FIRMID = v_r.firmid
                        )
                        LOOP
                            --Nếu bảng không tồn tại bản ghi tại bảng USER_AFMAST thì Insert dữ liệu mới
                            SELECT COUNT(0) INTO v_count_USER_AFMAST FROM USER_AFMAST WHERE USERNAME = v_r_2.USERNAME AND AFACCTNO = v_afacctno;
                            IF v_count_USER_AFMAST = 0 THEN
                                INSERT INTO USER_AFMAST A ( a.username, a.afacctno, a.status, a.deleted)
                                VALUES(v_r_2.USERNAME,v_afacctno,'A',0);
                            END IF;
                        END LOOP;
                    END IF;
                ELSIF v_r.action = 'DEL' THEN
                    UPDATE af_firms a SET a.deleted = 1 WHERE a.afacctid = P_AFACCTID AND a.firmid IN (SELECT a.firmid FROM af_firm_trandtl a WHERE a.masterid = p_tranid AND a.action = 'DEL');
                    UPDATE af_broker a SET a.deleted = 1 WHERE a.afacctid = P_AFACCTID AND a.firmid IN (SELECT a.firmid FROM af_firm_trandtl a WHERE a.masterid = p_tranid AND a.action = 'DEL');
                END IF;
            END LOOP;

            UPDATE af_firm_trandtl a SET a.status = 2 WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        ELSIF P_ACTION = 'REJECT' THEN
            UPDATE af_firm_trandtl a SET a.status = 4 WHERE a.masterid = P_TRANID AND a.deleted = 0 AND a.status = 1;
        END IF;

        P_RETURN := 0;
        COMMIT;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
        ROLLBACK;
        P_RETURN := -1;
        P_RETURN_MESSAGE := 'Lỗi không xác định';
        RETURN;
    END PROC_APPROVE_OR_REJECT_AF_FIRMS_TRANS;

    PROCEDURE PROC_GET_CFTRANID(
        P_AFACCTID IN NUMBER,
        P_TRANID OUT VARCHAR2
    )
    IS
        v_check_status VARCHAR2(10) DEFAULT '';
        v_tranid NUMBER DEFAULT 0;
    BEGIN
        SELECT af.status INTO v_check_status FROM afmast af WHERE af.afacctid = P_AFACCTID AND af.deleted = 0;
        IF v_check_status = 2 THEN
            SELECT CF.TRANID INTO v_tranid FROM CFTRAN CF WHERE CF.STATUS = 1 AND CF.TLTXCD = '1104' AND CF.DELETED = 0 AND CF.AFACCTID = P_AFACCTID;
        ELSIF v_check_status = 1 THEN
            SELECT CF.TRANID INTO v_tranid FROM CFTRAN CF WHERE CF.STATUS = 1 AND CF.TLTXCD = '1102' AND CF.DELETED = 0 AND CF.AFACCTID = P_AFACCTID;
        END IF;

        P_TRANID := v_tranid;
    END PROC_GET_CFTRANID;

    PROCEDURE Proc_GetListFirm(
        p_strAfacctid IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN
        OPEN p_cursor FOR
            SELECT A.FIRMID FROM AF_FIRMS A WHERE A.DELETED = 0 AND A.AFACCTID = p_strAfacctid;
    END Proc_GetListFirm;

    PROCEDURE Proc_GetCftranId(
        p_strAfacctno IN VARCHAR2,
        p_decTranId OUT NUMBER
    )
    IS
        v_decAfacctid NUMBER;
        v_decTranId NUMBER;
    BEGIN
        SELECT af.afacctid INTO v_decAfacctid FROM afmast af WHERE af.afacctno = p_strAfacctno AND af.deleted = 0 AND af.status NOT IN ('4','5');
        SELECT CF.TRANID INTO v_decTranId FROM CFTRAN CF WHERE CF.STATUS = 1 AND CF.TLTXCD = '1102' AND CF.DELETED = 0 AND CF.AFACCTID = v_decAfacctid;
        p_decTranId := v_decTranId;
    END Proc_GetCftranId;

    PROCEDURE AccountLinkRequest
    (
      P_AFACCTNO IN VARCHAR2,
      P_MARKET IN VARCHAR2,
      P_RETURN OUT NUMBER
    )
    IS
    V_COUNT NUMBER;
    BEGIN
        P_RETURN:=0;
         SELECT COUNT(0) INTO V_COUNT FROM ACCOUNTLINKREQ A WHERE  A.AFACCTNO  = P_AFACCTNO  AND A.MARKET = P_MARKET AND A.STATUS IN ('N','A') AND A.DELETED = 0;
         PKG_LOG.LOGMSG('AccountLinkRequest: P_AFACCTNO = '||P_AFACCTNO||', P_MARKET = '||P_MARKET);
         P_RETURN:= V_COUNT;
         RETURN;

    EXCEPTION
        WHEN OTHERS THEN
        P_RETURN:=-1;
        PKG_LOG.LOGMSG('PROC_VSD_ACCOUNT_COUNT TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
    END;

END pkg_afmast;
/
