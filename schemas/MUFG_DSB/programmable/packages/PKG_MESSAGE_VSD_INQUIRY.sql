CREATE OR REPLACE PACKAGE                                 pkg_message_vsd_inquiry
  IS
    PROCEDURE Proc_OnInitData4LeftGrid(
        p_strBrid IN VARCHAR,
        p_strStatus IN VARCHAR2,
        p_strAfacctno IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE proc_VsdNotifySearch(
        p_from_date IN DATE,
        p_to_date IN DATE,
        p_strSymbol IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE CancelTHQSearch(
        p_from_date IN DATE,
        p_to_date IN DATE,
        p_strSymbol IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE proc_Searchdata4LeftGrid(
        p_branch_id IN VARCHAR2,
        p_date_old IN VARCHAR2,
        p_result IN VARCHAR2,
        p_so_tk IN VARCHAR2,
        p_selected_index IN NUMBER,
        p_bus_date IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE proc_OnSearchVSDRPTInfo(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_message_vsd_inquiry
IS
    PROCEDURE Proc_OnInitData4LeftGrid(
        p_strBrid IN VARCHAR,
        p_strStatus IN VARCHAR2,
        p_strAfacctno IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
        v_strSql VARCHAR2(2000);
    BEGIN
        OPEN p_cursor FOR
        SELECT DISTINCT *
        FROM (
            SELECT *
            FROM (
                SELECT DISTINCT
                    S.AUTOID,
                    S.TXNUM TRANID,
                    S.MTCODE,
                    S.BUSDATE TXDATE,
                    S.TXTIME,
                    BR.BRNAME BRANCH,
                    S.FLD05 AFACCTNO,
                    AF.AFNAME AFACCTNAME,
                    CASE S.TXSTATUS
                        WHEN '1' THEN 'Chưa gửi lên VSD'
                        WHEN '3' THEN 'Đã gửi lên VSD'
                        WHEN '4' THEN 'Gửi điện lỗi'
                        WHEN '5' THEN 'Chờ gửi điện lên VSD'
                        WHEN '30' THEN 'VSD đã xác nhận'
                        WHEN '31' THEN 'Chờ VSD duyệt'
                        WHEN '32' THEN 'Điện không hợp lệ'
                        WHEN '33' THEN 'VSD từ chối yêu cầu'
                        WHEN '34' THEN 'Xác nhận thủ công'
                        WHEN '35' THEN 'Hủy thủ công'
                        WHEN '36' THEN 'Đã nhận phản hồi'
                        ELSE S.TXSTATUS
                    END AS TXSTATUS,
                    S.FLD15 TXDESC,
                    CASE
                        WHEN S.TXSTATUS IN ('34', '35') THEN ''
                        ELSE ST.FLD02
                    END AS NOTE,
                    S.TXSTATUS AS STATUS_1
                FROM STPLOGOUT S
                LEFT JOIN BRGRP BR ON S.BRID = BR.BRID
                JOIN AFMAST AF ON S.FLD05 = AF.AFACCTNO AND AF.DELETED = 0
                LEFT JOIN (
                    SELECT *
                    FROM STPLOGIN
                    WHERE AUTOID IN (SELECT MAX(AUTOID) FROM STPLOGIN GROUP BY REFAUTOID)
                ) ST ON ST.REFAUTOID = S.AUTOID
                WHERE S.MTCODE NOT IN ('MT598B1','MT598C1','MT598C2', 'MT598A1', 'MT598A2')
            )
            UNION ALL
            SELECT *
            FROM (
                SELECT DISTINCT
                    S.AUTOID,
                    S.TXNUM TRANID,
                    S.MTCODE,
                    S.BUSDATE TXDATE,
                    S.TXTIME,
                    BR.BRNAME BRANCH,
                    S.FLD05 AFACCTNO,
                    S.FLD90 AFACCTNAME,
                    CASE S.TXSTATUS
                        WHEN '1' THEN 'Chưa gửi lên VSD'
                        WHEN '3' THEN 'Đã gửi lên VSD'
                        WHEN '4' THEN 'Gửi điện lỗi'
                        WHEN '30' THEN 'VSD đã xác nhận'
                        WHEN '31' THEN 'VSD đã xác nhận'
                        WHEN '32' THEN 'Điện không hợp lệ'
                        WHEN '33' THEN 'VSD từ chối yêu cầu'
                        WHEN '34' THEN 'Xác nhận thủ công'
                        WHEN '35' THEN 'Hủy thủ công'
                        WHEN '36' THEN 'Đã nhận phản hồi'
                        ELSE S.TXSTATUS
                    END AS TXSTATUS,
                    CASE S.MTCODE
                        WHEN 'MT598B1' THEN S.FLD10
                        WHEN 'MT598C1' THEN S.FLD07
                        WHEN 'MT598C2' THEN S.FLD07
                        WHEN 'MT598A1' THEN S.FLD10
                        WHEN 'MT598A2' THEN S.FLD10
                    END AS TXDESC,
                    CASE S.MTCODE
                        WHEN 'MT598B1' THEN 'ID THQ: ' || CA.CAID || ' - Mã CK: '|| CA.SYMBOL || ' - Tên THQ: '|| CAM.CANAME
                        WHEN 'MT598C1' THEN 'Mã BC : '|| S.FLD09
                        WHEN 'MT598C2' THEN 'Mã BC : '|| S.FLD09
                    END AS NOTE,
                    S.TXSTATUS AS STATUS_1
                FROM STPLOGOUT S
                LEFT JOIN BRGRP BR ON S.BRID = BR.BRID
                LEFT JOIN STPLOGIN ST ON S.AUTOID = ST.REFAUTOID
                LEFT JOIN CATRAN CA ON S.TXNUM = CA.TRANID
                LEFT JOIN CAMAST CAM ON CA.CAID = CAM.CAID
                WHERE S.MTCODE IN ('MT598B1','MT598C1','MT598C2', 'MT598A1', 'MT598A2')
            )
        )
        WHERE 1 = 1
        --AND (p_strStatus IS NULL OR STATUS_1 = p_strStatus)
        --AND (p_strAfacctno IS NULL OR AFACCTNO LIKE '%' || UPPER(p_strAfacctno) || '%')
        ORDER BY AUTOID DESC, TXDATE DESC;
    END Proc_OnInitData4LeftGrid;

    PROCEDURE proc_VsdNotifySearch(
        p_from_date IN DATE,
        p_to_date IN DATE,
        p_strSymbol IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM V_DATA_INIT_VSDNOTICE A
        WHERE 1 = 1
          AND (p_from_date IS NULL OR TXDATE >= p_from_date)
          AND (p_to_date IS NULL OR TXDATE <= p_to_date)
          AND (p_strSymbol IS NULL OR UPPER(MACK) LIKE '%' || UPPER(p_strSymbol) || '%')
        ORDER BY TXDATE DESC;
    END proc_VsdNotifySearch;

    PROCEDURE CancelTHQSearch(
        p_from_date IN DATE,
        p_to_date IN DATE,
        p_strSymbol IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM V_STPLOGIN_CANCEL A
        WHERE 1 = 1
          AND (p_from_date IS NULL OR TXDATE >= p_from_date)
          AND (p_to_date IS NULL OR TXDATE <= p_to_date)
          AND (p_strSymbol IS NULL OR UPPER(MACK) LIKE '%' || UPPER(p_strSymbol) || '%')
        ORDER BY TXDATE DESC;
    END CancelTHQSearch;

    PROCEDURE proc_Searchdata4LeftGrid(
        p_branch_id IN VARCHAR2,
        p_date_old IN VARCHAR2,
        p_result IN VARCHAR2,
        p_so_tk IN VARCHAR2,
        p_selected_index IN NUMBER,
        p_bus_date IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN
        pkg_log.logmsg('p_branch_id: ' || p_branch_id ||
                        ', p_date_old: ' || p_date_old ||
                        ', p_result: ' || p_result ||
                        ', p_so_tk: ' || p_so_tk ||
                        ', p_selected_index: ' || p_selected_index ||
                        ', p_bus_date: ' || p_bus_date);

        -- Kiểm tra SelectedIndex
        IF p_selected_index <> 0 THEN
            OPEN p_cursor FOR
            select distinct *
            from (
            select distinct s.autoid,
                            s.txnum tranid,
                            s.mtcode,
                            s.busdate txdate,
                            s.txtime,
                            br.brname branch,
                            s.fld05 afacctno,
                            af.afname afacctname,
                            case s.txstatus
                                when '1'  then
                                    'Chưa gửi lên VSD'
                                when '3'  then
                                    'Đã gửi lên VSD'
                                when '4'  then
                                    'Gửi điện lỗi'
                                when '5'  then
                                    'Chờ gửi điện lên VSD'
                                when '30' then
                                    'VSD đã xác nhận'
                                when '31' then
                                    'Chờ VSD duyệt'
                                when '32' then
                                    'Điện không hợp lệ'
                                when '33' then
                                    'VSD từ chối yêu cầu'
                                when '34' then
                                    'Xác nhận thủ công'
                                when '35' then
                                    'Hủy thủ công'
                                when '36' then
                                    'Đã nhận phản hồi'
                                else
                                    s.txstatus
                            end as txstatus,
                            case
                                when s.mtcode = 'MT598C2'       then
                                    s.fld07
                                when s.mtcode = 'MT598PBT_TPRL' then
                                    s.fld11
                                else
                                    s.fld15
                            end as txdesc,
                            CASE WHEN S.TXSTATUS IN ('34', '35') THEN '' ELSE  ST.FLD02 END AS NOTE,
                            s.txstatus as status_1
                from stplogouthist s
                left join brgrp br
            on s.brid = br.brid
                and br.brid = p_branch_id
                left join afmast af
            on s.fld05 = af.afacctno
                and af.deleted = 0
                left join (
                select *
                    from stploginhist
                where autoid in (
                    select max(autoid)
                    from stploginhist
                    group by refautoid
                )
            ) st
            on st.refautoid = s.autoid
            where s.mtcode not in ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2')
            union all
            select distinct s.autoid,
                            s.txnum tranid,
                            s.mtcode,
                            s.busdate txdate,
                            s.txtime,
                            br.brname branch,
                            s.fld05 afacctno,
                            s.fld90 afacctname,
                            case s.txstatus
                                when '1'  then
                                    'Chưa gửi lên VSD'
                                when '3'  then
                                    'Đã gửi lên VSD'
                                when '4'  then
                                    'Gửi điện lỗi'
                                when '30' then
                                    'VSD đã xác nhận'
                                when '31' then
                                    'VSD đã xác nhận'
                                when '32' then
                                    'Điện không hợp lệ'
                                when '33' then
                                    'VSD từ chối yêu cầu'
                                when '34' then
                                    'Xác nhận thủ công'
                                when '35' then
                                    'Hủy thủ công'
                                when '36' then
                                    'Đã nhận phản hồi'
                                else
                                    s.txstatus
                            end as txstatus,
                            case s.mtcode
                                when 'MT598B1' then
                                    s.fld10
                                when 'MT598C1' then
                                    s.fld07
                                when 'MT598C2' then
                                    s.fld07
                                when 'MT598A1' then
                                    s.fld10
                                when 'MT598A2' then
                                    s.fld10
                            end as txdesc,
                            case s.mtcode
                                when 'MT598B1' then
                                    'ID THQ: '
                                    || ca.caid
                                    || ' - Mã CK: '
                                    || ca.symbol
                                    || ' - Tên THQ: '
                                    || cam.caname
                                when 'MT598C1' then
                                    'Mã BC : ' || s.fld09
                                when 'MT598C2' then
                                    'Mã BC : ' || s.fld09
                            end as note,
                            s.txstatus as status_1
                from stplogouthist s
                join brgrp br
            on s.brid = br.brid
                and br.brid = p_branch_id
                left join stploginhist st
            on s.autoid = st.refautoid
                left join catran ca
            on s.txnum = ca.tranid
                left join camast cam
            on ca.caid = cam.caid
                where s.mtcode in ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2')
            )
            where txdate = to_date(p_date_old,'DD/MM/YYYY')
            and (p_result is null or (p_result is not null and status_1 = p_result))
            and (p_so_tk is null or (p_so_tk is not null and afacctno like '%' || upper(p_so_tk) || '%'))
            order by autoid desc, txdate desc;
        ELSE
            OPEN p_cursor FOR
            select distinct * from (select * from (select distinct s.autoid, s.txnum tranid, s.mtcode, s.busdate txdate, s.txtime, br.brname branch,
                s.fld05 afacctno, af.afname afacctname,
                case s.txstatus
                    when '1'  then
                        'Chưa gửi lên VSD'
                    when '3'  then
                        'Đã gửi lên VSD'
                    when '4'  then
                        'Gửi điện lỗi'
                    when '5'  then
                        'Chờ gửi điện lên VSD'
                    when '30' then
                        'VSD đã xác nhận'
                    when '31' then
                        'Chờ VSD duyệt'
                    when '32' then
                        'Điện không hợp lệ'
                    when '33' then
                        'VSD từ chối yêu cầu'
                    when '34' then
                        'Xác nhận thủ công'
                    when '35' then
                        'Hủy thủ công'
                    when '36' then
                        'Đã nhận phản hồi'
                    else
                        s.txstatus
                end as txstatus,
                case
                    when s.mtcode = 'MT598C2'       then
                        s.fld07
                    when s.mtcode = 'MT598PBT_TPRL' then
                        s.fld11
                    else
                        s.fld15
                end as txdesc,
                CASE WHEN S.TXSTATUS IN ('34', '35') THEN '' ELSE  ST.FLD02 END AS NOTE, s.txstatus as status_1
                from stplogout s
                left join brgrp br on s.brid = br.brid
                left join afmast af on s.fld05 = af.afacctno and af.deleted = 0
                left join (
                    select *
                    from stplogin
                    where autoid in (
                        select max(autoid)
                        from stplogin
                        group by refautoid
                    )
                ) st
                on st.refautoid = s.autoid
                where s.mtcode not in ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2')
            )
            union all
            select *
            from (
            select distinct s.autoid,
                            s.txnum tranid,
                            s.mtcode,
                            s.busdate txdate,
                            s.txtime,
                            br.brname branch,
                            s.fld05 afacctno,
                            s.fld90 afacctname,
                            case s.txstatus
                                when '1'  then
                                    'Chưa gửi lên VSD'
                                when '3'  then
                                    'Đã gửi lên VSD'
                                when '4'  then
                                    'Gửi điện lỗi'
                                when '30' then
                                    'VSD đã xác nhận'
                                when '31' then
                                    'VSD đã xác nhận'
                                when '32' then
                                    'Điện không hợp lệ'
                                when '33' then
                                    'VSD từ chối yêu cầu'
                                when '34' then
                                    'Xác nhận thủ công'
                                when '35' then
                                    'Hủy thủ công'
                               when '36' then
                                'Đã nhận phản hồi'
                                else
                                    s.txstatus
                            end as txstatus,
                            case s.mtcode
                                when 'MT598B1' then
                                    s.fld10
                                when 'MT598C1' then
                                    s.fld07
                                when 'MT598C2' then
                                    s.fld07
                                when 'MT598A1' then
                                    s.fld10
                                when 'MT598A2' then
                                    s.fld10
                            end as txdesc,
                            case s.mtcode
                                when 'MT598B1' then
                                    'ID THQ: '
                                    || ca.caid
                                    || ' - Mã CK: '
                                    || ca.symbol
                                    || ' - Tên THQ: '
                                    || cam.caname
                                when 'MT598C1' then
                                    'Mã BC : ' || s.fld09
                                when 'MT598C2' then
                                    'Mã BC : ' || s.fld09
                            end as note,
                            s.txstatus as status_1
                from stplogout s
                left join brgrp br
            on s.brid = br.brid
                left join stplogin st
            on s.autoid = st.refautoid
                left join catran ca
            on s.txnum = ca.tranid
                left join camast cam
            on ca.caid = cam.caid
            where s.mtcode in ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2')
            )
            )
            where 1 = 1
            and txdate = to_date(p_date_old,'DD/MM/YYYY')
            and (p_result is null or (p_result is not null and status_1 = p_result))
            and (p_so_tk is null or (p_so_tk is not null and afacctno like '%' || upper(p_so_tk) || '%'))
            order by autoid desc, txdate desc;
        END IF;


    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('proc_Searchdata4LeftGrid TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END proc_Searchdata4LeftGrid;

    PROCEDURE proc_OnSearchVSDRPTInfo(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN

     PKG_LOG.LOGMSG('proc_OnSearchVSDRPTInfo.p_fromDate:' || p_fromDate || ',:'|| p_toDate);
        OPEN p_cursor FOR
        SELECT * FROM V_SENT_RPT598 A
        WHERE 1 = 1
        AND (p_fromDate IS NULL OR (p_fromDate IS NOT NULL AND txdate >= TO_DATE(p_fromDate,'dd/MM/yyyy')))
        AND (p_fromDate IS NULL OR (p_toDate IS NOT NULL AND txdate <= TO_DATE(p_toDate,'dd/MM/yyyy')))
        ORDER BY TXDATE DESC;
    END proc_OnSearchVSDRPTInfo;
END pkg_message_vsd_inquiry;
/
