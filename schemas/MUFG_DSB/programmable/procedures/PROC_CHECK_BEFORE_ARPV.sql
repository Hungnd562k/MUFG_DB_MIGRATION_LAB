CREATE OR REPLACE PROCEDURE proc_check_before_arpv(
    P_TRANID IN NUMBER,
    P_APPROVED_BY IN VARCHAR2,
    P_TABLE_NAME IN VARCHAR2,
    P_RETURN OUT varchar2
)
   IS
    -- Author: Hungnd
    -- Purpose: check trùng checker/maker khi thao tác giao dịch
    -- version: 04.20250923.01
   V_COUNT NUMBER DEFAULT 0;
   V_CREATED_BY VARCHAR2(100);
   V_IS_CHECK VARCHAR(10);
   V_TRACEID VARCHAR(50);
BEGIN
    SELECT TO_CHAR(SYSDATE, 'ddMMRRRRhhmmss') INTO v_traceid FROM dual;
    pkg_log.logmsg('PROC_CHECK_BEFORE_ARPV_P_TRANID: ' || P_TRANID ||
        ', P_APPROVED_BY: ' || P_APPROVED_BY ||
        ', P_TABLE_NAME: ' || P_TABLE_NAME ||
        ' - TRACEID: ' || v_traceid);

    -- Config
    SELECT s.paramvalue INTO V_IS_CHECK FROM sysparams s WHERE s.paramgrp = 'SYSTEM' AND s.paramname = 'CHECKER_MAKER';
    IF V_IS_CHECK = 'N' THEN
        P_RETURN := 'TRUE';
        RETURN;
    END IF;

    ------------------------ SA ------------------------
    IF P_TABLE_NAME = 'SECURITIES_INFO_TRANS' THEN -- Cập nhật thông tin giá chứng khoán
        SELECT COUNT(1) INTO v_count FROM securities_info_trans s WHERE s.importid = P_TRANID;
        IF v_count <> 0 THEN
            SELECT s.created_by INTO V_CREATED_BY FROM securities_info_trans s WHERE s.importid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'VSD_TRANS_MANUAL' THEN -- Hoàn tất GD kết nối VSD-duyệt hoàn tất
        SELECT COUNT(1) INTO v_count FROM VSD_TRANS_MANUAL s WHERE s.id = P_TRANID AND s.deleted = 0;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM VSD_TRANS_MANUAL s
            INNER JOIN cte ON s.created_by = cte.approved_by AND s.id = P_TRANID;
            pkg_log.logmsg('### DEBUG: V_COUNT: ' || V_COUNT);
            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'CMDMENU_TRANS' THEN -- Duyệt quản lý chức năng
        SELECT COUNT(1) INTO v_count FROM CMDMENU_TRANS c WHERE c.id = P_TRANID;
        IF v_count <> 0 THEN
            SELECT c.created_by INTO V_CREATED_BY FROM CMDMENU_TRANS c WHERE c.id = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'APPRO_MASTER' THEN -- Duyệt quản lý thông tin danh mục, duyệt quản lý người dùng
        SELECT COUNT(1) INTO v_count FROM APPRO_MASTER c WHERE c.id = P_TRANID;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM APPRO_MASTER s
            INNER JOIN cte ON s.created_by = cte.approved_by AND s.id = P_TRANID;

            IF v_count <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'SECURITIES_TRANS' THEN -- Duyệt thông tin chứng khoán
        SELECT COUNT(1) INTO v_count FROM SECURITIES_TRANS s WHERE s.tranid = P_TRANID;
        IF v_count <> 0 THEN
            SELECT s.created_by INTO V_CREATED_BY FROM SECURITIES_TRANS s WHERE s.tranid = P_TRANID;
            IF V_CREATED_BY = 'SYS' THEN
                P_RETURN := 'TRUE';
                RETURN;
            END IF;

            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM securities_trans s
            INNER JOIN cte ON s.created_by = cte.approved_by AND s.tranid = P_TRANID;

            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ CF ------------------------
    ELSIF P_TABLE_NAME = 'CFTRAN' THEN
        SELECT COUNT(1) INTO v_count FROM cftran c WHERE c.tranid = P_TRANID; -- Duyệt thông tin khách hàng
        IF v_count <> 0 THEN
            SELECT c.created_by INTO V_CREATED_BY FROM cftran c WHERE c.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ SE ------------------------
    ELSIF P_TABLE_NAME = 'SETRAN' THEN
        SELECT COUNT(1) INTO v_count FROM setran se WHERE se.tranid = p_tranid; -- Duyệt lưu ký
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM setran se
            INNER JOIN cte ON se.created_by = cte.approved_by AND se.tranid = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'ETFTRAN' THEN
        SELECT COUNT(1) INTO v_count FROM etftran se WHERE se.tranid = p_tranid; -- Duyệt lưu ký
        IF v_count <> 0 THEN
            SELECT se.created_by INTO V_CREATED_BY FROM etftran se WHERE se.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'SECURITIES_BALANCE' THEN
        SELECT COUNT(1) INTO v_count FROM SECURITIES_BALANCE se WHERE se.BALANCEID = p_tranid; -- Duyệt lưu ký
        IF v_count <> 0 THEN
            SELECT se.created_by INTO V_CREATED_BY FROM SECURITIES_BALANCE se WHERE se.BALANCEID = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ CI ------------------------
    ELSIF P_TABLE_NAME = 'CITRAN' THEN
        SELECT COUNT(1) INTO v_count FROM citran ci WHERE ci.tranid = p_tranid; -- Duyệt tiền
        IF v_count <> 0 THEN
            SELECT ci.created_by INTO V_CREATED_BY FROM citran ci WHERE ci.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ CA ------------------------
    ELSIF P_TABLE_NAME = 'CATRAN' THEN
        SELECT COUNT(1) INTO v_count FROM catran ca WHERE ca.tranid = p_tranid; -- Duyệt gd quyền
        IF v_count <> 0 THEN
            SELECT ca.created_by INTO V_CREATED_BY FROM catran ca WHERE ca.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'CAMAST' THEN
        SELECT COUNT(1) INTO v_count FROM camast ca WHERE ca.caid = P_TRANID; -- Duyệt thông tin đợt thực hiện quyền
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM camast ca
            INNER JOIN cte ON ca.created_by = cte.approved_by
            WHERE ca.caid = P_TRANID;
            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ OD ------------------------
    ELSIF P_TABLE_NAME = 'OOD' THEN
        SELECT COUNT(1) INTO v_count FROM ood o WHERE o.oodid = p_tranid; -- Duyệt import lệnh
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO V_COUNT FROM ood o
            INNER JOIN cte ON cte.approved_by = o.created_by
            WHERE o.oodid = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'OODTL' THEN -- Duyệt import lệnh chi tiết
        SELECT COUNT(1) INTO v_count FROM ooddtl o WHERE o.oodid = p_tranid; -- Duyệt import lệnh
        IF v_count <> 0 THEN
            SELECT o.created_by INTO V_CREATED_BY FROM ood o WHERE o.oodid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;

    ELSIF P_TABLE_NAME = 'OODTL_V1' THEN -- Duyệt xác nhận lệnh
        SELECT COUNT(1) INTO v_count FROM ooddtl o WHERE o.impkey = p_tranid; -- Duyệt import lệnh
        IF v_count <> 0 THEN
            SELECT created_by INTO V_CREATED_BY
            FROM (
              SELECT created_by FROM ooddtl a WHERE a.impkey = P_TRANID ORDER BY a.seacctid
            )
            WHERE ROWNUM = 1;

            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'OD_PAYMENT_EXTERNAL' THEN
        SELECT COUNT(1) INTO v_count FROM od_payment_external o WHERE o.tranid = p_tranid;
        IF v_count <> 0 THEN
            SELECT o.created_by INTO V_CREATED_BY FROM od_payment_external o WHERE o.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'ODMAST' THEN
        SELECT COUNT(1) INTO v_count FROM odmast od WHERE od.orderid = p_tranid;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM odmast od
            INNER JOIN cte ON cte.approved_by = od.created_by
            WHERE od.orderid = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'STSCHD' THEN -- Duyệt thanh toán
        SELECT COUNT(1) INTO v_count FROM stschd s WHERE s.stschdid = P_TRANID;
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM stschd s
            INNER JOIN cte ON s.created_by = cte.approved_by
            WHERE s.stschdid = P_TRANID;
            IF V_COUNT <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ FE ------------------------
    ELSIF P_TABLE_NAME = 'FEETRAN_PAYMENT' THEN
        SELECT COUNT(1) INTO v_count FROM FEETRAN_PAYMENT fe WHERE fe.tranid = p_tranid;
        IF v_count <> 0 THEN
            SELECT fe.created_by INTO V_CREATED_BY FROM FEETRAN_PAYMENT fe WHERE fe.tranid = P_TRANID;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'FEETRAN_EXT' THEN
        SELECT COUNT(1) INTO v_count FROM feetran_ext f WHERE f.tranid = P_TRANID;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlid = P_APPROVED_BY OR t.tlname = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO V_COUNT FROM feetran_ext f
            INNER JOIN cte ON cte.approved_by = f.created_by
            WHERE f.tranid = P_TRANID;
            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ------------------------ OL ------------------------
    ELSIF P_TABLE_NAME = 'TS_GROUP_USER_TRAN' THEN
        SELECT COUNT(1) INTO v_count FROM TS_GROUP_USER_TRAN ts WHERE ts.tranid = p_tranid; -- Duyệt quyền
        IF v_count <> 0 THEN
            SELECT ts.createby INTO V_CREATED_BY FROM TS_GROUP_USER_TRAN ts WHERE ts.tranid = P_TRANID AND ROWNUM = 1;
            IF P_APPROVED_BY = V_CREATED_BY THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'TS_USERONLINE_TRAN' THEN
        SELECT COUNT(1) INTO v_count FROM TS_USERONLINE_TRAN ts WHERE ts.tranid = p_tranid; -- Duyệt quyền
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM ts_useronline_tran t
            INNER JOIN cte ON cte.approved_by = t.createby
            WHERE t.tranid = P_TRANID;
            IF v_count <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'TS_GROUPINFO_TRAN' THEN
        SELECT COUNT(1) INTO V_COUNT FROM ts_groupinfo_tran t WHERE t.tranid = P_TRANID;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM ts_groupinfo_tran t
            INNER JOIN cte ON cte.approved_by = t.created_by
            WHERE t.tranid = P_TRANID;
            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'TS_GROUP_FUNCTION_TRAN' THEN
        SELECT COUNT(1) INTO V_COUNT FROM ts_group_function_tran t WHERE t.tranid = P_TRANID;
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM ts_group_function_tran t
            INNER JOIN cte ON cte.approved_by = t.createby
            WHERE t.tranid = P_TRANID;
            IF v_count <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'TRAN_FEE_TAX' THEN
        SELECT COUNT(1) INTO V_COUNT FROM tran_fee_tax t WHERE t.id = P_TRANID;
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO V_COUNT FROM tran_fee_tax t
            INNER JOIN cte ON t.created_by = cte.approved_by
            WHERE t.id = P_TRANID;
            IF V_COUNT <> 0 THEN
                P_RETURN := 'FALSE';
                RETURN;
            END IF;
        END IF;
    ELSIF P_TABLE_NAME = 'CITRAN_REVERT' THEN
        SELECT COUNT(1) INTO v_count FROM citran_revert a WHERE a.id = P_TRANID;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM citran_revert a
            INNER JOIN cte ON a.created_by = cte.approved_by
            WHERE a.id = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;

    ELSIF P_TABLE_NAME = 'BANKTRANSFER' THEN
        SELECT COUNT(1) INTO v_count FROM BANKTRANSFER a WHERE a.id = P_TRANID;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM BANKTRANSFER a
            INNER JOIN cte ON a.created_by = cte.approved_by
            WHERE a.id = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;

    ELSIF P_TABLE_NAME = 'TPCP_THUCHIENHTHANHTOAN' THEN
        SELECT COUNT(1) INTO v_count FROM TPCP_THUCHIENHTHANHTOAN a WHERE a.identify_id = P_TRANID AND a.deleted = 0 AND a.status = 1;
        IF v_count <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM TPCP_THUCHIENHTHANHTOAN a
            INNER JOIN cte ON a.created_by = cte.approved_by
            WHERE a.identify_id = P_TRANID AND a.deleted = 0 AND a.status = 1;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;

    ELSIF P_TABLE_NAME = 'NOP_RUT_NHTT_VCB' THEN
        SELECT COUNT(1) INTO V_COUNT FROM NOP_RUT_NHTT_VCB a WHERE a.tranid = P_TRANID;
        IF V_COUNT <> 0 THEN
            WITH cte AS (
                SELECT TO_CHAR(t.tlid) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
                UNION ALL
                SELECT TO_CHAR(t.tlname) AS approved_by FROM tlprofiles t WHERE t.tlname = P_APPROVED_BY OR t.tlid = P_APPROVED_BY
            )
            SELECT COUNT(1) INTO v_count FROM NOP_RUT_NHTT_VCB a
            INNER JOIN cte ON a.created_by = cte.approved_by
            WHERE a.tranid = P_TRANID;
            IF v_count <> 0 THEN
                p_return := 'FALSE';
                RETURN;
            END IF;
        END IF;
    END IF;
    P_RETURN := 'TRUE';

    UPDATE wloge a SET
        a.msg = a.msg || ' - RESULT: ' || P_RETURN
    WHERE a.msg LIKE '%' || V_TRACEID || '%';
    COMMIT;
    RETURN;
EXCEPTION WHEN OTHERS THEN
PKG_LOG.LOGMSG('PROC_CHECK_BEFORE_ARPV ERROR TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
 p_return:=-1;
 ROLLBACK;
 Return;

END;
/
