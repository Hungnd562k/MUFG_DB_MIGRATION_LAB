CREATE OR REPLACE PACKAGE pkg_message_vsd_inquiry_krx
  IS
    PROCEDURE Proc_OnInitData4LeftGrid(
        p_strBrid IN VARCHAR,
        p_strStatus IN VARCHAR2,
        p_strAfacctno IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE proc_VsdNotifySearch(
        p_from_date IN VARCHAR2,
        p_to_date IN VARCHAR2,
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

     PROCEDURE Proc_OnSearchVSDMarginObligation(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    );

    PROCEDURE Proc_OnSearchVSDEscrowAccount(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    );


END;
/

CREATE OR REPLACE PACKAGE BODY pkg_message_vsd_inquiry_krx
IS
    --
    -- directory of SQL Navigator
    -- Version: 4.0518.1
    -- Purpose: Lấy lên trường stk cho điện 598/702 cho đúng
    --
    -- MODIFICATION HISTORY
    -- Hungnd      01.08.2025    Comments
    -- ---------   ------  -------------------------------------------
    -- Declare program variables as shown above
    PROCEDURE Proc_OnInitData4LeftGrid(
        p_strBrid IN VARCHAR,
        p_strStatus IN VARCHAR2,
        p_strAfacctno IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
        v_strSql VARCHAR2(2000);
    BEGIN
        pkg_log.logmsg('p_strBrid: ' || p_strBrid || ', p_strBrid: ' || p_strBrid || ', p_strAfacctno: ' || p_strAfacctno);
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
                    CASE WHEN s.mtcode IN ('MT598/703') THEN ''
                               WHEN s.mtcode IN ('MT598/702') THEN s.fld06
                               ELSE s.fld05 END AS afacctno,
                    AF.AFNAME AFACCTNAME,
                    CASE
                        WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                        WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                        WHEN s.mtcode IN ('MT578') THEN s.fld07
                        WHEN s.mtcode IN (
                            'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                            'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                            'MT566', 'MT542NOTI'
                        ) THEN s.fld08
                        WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                        WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                        WHEN s.mtcode IN ('DE013') THEN s.fld14
                        WHEN s.mtcode IN ('DE065') THEN s.fld17
                        WHEN s.mtcode IN (
                            'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                            'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                            'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                        ) THEN s.fld21
                        WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                        WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                        WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                        WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                        ELSE ''
                    END AS symbol,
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
                        ELSE S.TXSTATUS
                    END AS TXSTATUS,
                    s.txdesc AS txdesc,
                    CASE
                        WHEN S.TXSTATUS IN ('34', '35') THEN ''
                        ELSE ST.FLD02
                    END AS NOTE,
                    S.TXSTATUS AS STATUS_1
                FROM KRX_STPLOGOUT S
                LEFT JOIN BRGRP BR ON S.BRID = BR.BRID
                JOIN AFMAST AF ON S.FLD05 = AF.AFACCTNO AND AF.DELETED = 0
                LEFT JOIN (
                    SELECT *
                    FROM KRX_STPLOGIN
                    WHERE AUTOID IN (SELECT MAX(AUTOID) FROM KRX_STPLOGIN GROUP BY REFAUTOID)
                ) ST

                --ON ST.REFAUTOID = S.AUTOID
                  on to_char( st.refautoid) =to_char( s.autoid)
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
                    CASE
                        WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                        WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                        WHEN s.mtcode IN ('MT578') THEN s.fld07
                        WHEN s.mtcode IN (
                            'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                            'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                            'MT566', 'MT542NOTI'
                        ) THEN s.fld08
                        WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                        WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                        WHEN s.mtcode IN ('DE013') THEN s.fld14
                        WHEN s.mtcode IN ('DE065') THEN s.fld17
                        WHEN s.mtcode IN (
                            'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                            'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                            'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                        ) THEN s.fld21
                        WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                        WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                        WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                        WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                        ELSE ''
                    END AS symbol,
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
                        ELSE S.TXSTATUS
                    END AS TXSTATUS,
                    CASE WHEN s.mtcode IN ('MT598B1','MT598A1','MT598A2') THEN s.fld10
                        WHEN s.mtcode IN ('MT598C2','MT598C2') THEN s.fld07
                    ELSE s.txdesc
                    END AS TXDESC,
                    CASE S.MTCODE
                        WHEN 'MT598B1' THEN 'ID THQ: ' || CA.CAID || ' - Mã CK: '|| CA.SYMBOL || ' - Tên THQ: '|| CAM.CANAME
                        WHEN 'MT598C1' THEN 'Mã BC : '|| S.FLD09
                        WHEN 'MT598C2' THEN 'Mã BC : '|| S.FLD09
                    END AS NOTE,
                    S.TXSTATUS AS STATUS_1
                FROM KRX_STPLOGOUT S
                LEFT JOIN BRGRP BR ON S.BRID = BR.BRID
                LEFT JOIN KRX_STPLOGIN ST ON S.AUTOID = ST.REFAUTOID
                LEFT JOIN CATRAN CA ON S.TXNUM = CA.TRANID
                LEFT JOIN CAMAST CAM ON CA.CAID = CAM.CAID
                WHERE S.MTCODE IN ('MT598B1','MT598C1','MT598C2', 'MT598A1', 'MT598A2')
            )
        )
        WHERE 1 = 1
        AND (p_strStatus IS NULL OR STATUS_1 = p_strStatus)
        AND (p_strAfacctno IS NULL OR AFACCTNO LIKE '%' || UPPER(p_strAfacctno) || '%')
        ORDER BY AUTOID DESC, TXDATE DESC;
    END Proc_OnInitData4LeftGrid;

    PROCEDURE proc_VsdNotifySearch(
        p_from_date IN VARCHAR2,
        p_to_date IN VARCHAR2,
        p_strSymbol IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    v_from_date DATE;
    v_to_date DATE;

    BEGIN
        OPEN p_cursor FOR
        SELECT *
        FROM v_data_init_vsdnotice_krx A
        WHERE 1 = 1
          AND (p_from_date IS NULL OR TXDATE >= TO_DATE(p_from_date,'dd/MM/RRRR'))
          AND (p_to_date IS NULL OR TXDATE <= TO_DATE(p_to_date,'dd/MM/RRRR'))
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
        FROM v_stplogin_cancel_KRX A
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
        pkg_log.logmsg('p_branch_id 2023: ' || p_branch_id ||
                        ', p_date_old: ' || p_date_old ||
                        ', p_result: ' || p_result ||
                        ', p_so_tk: ' || p_so_tk ||
                        ', p_selected_index: ' || p_selected_index ||
                        ', p_bus_date: ' || p_bus_date);

        -- Kiểm tra SelectedIndex
        IF p_selected_index <> 0 THEN
            OPEN p_cursor FOR
            SELECT DISTINCT *
            FROM (SELECT *
                  FROM (SELECT DISTINCT
                               s.autoid,
                               s.txnum tranid,
                               s.mtcode,
                               s.busdate txdate,
                               s.txtime,
                               br.brname branch,
                               CASE WHEN s.mtcode IN ('MT598/703') THEN ''
                               WHEN s.mtcode IN ('MT598/702') THEN s.fld06
                               ELSE s.fld05 END AS afacctno,
                               af.afname afacctname,
                               CASE
                                    WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                                    WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                                    WHEN s.mtcode IN ('MT578') THEN s.fld07
                                    WHEN s.mtcode IN (
                                        'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                                        'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                                        'MT566', 'MT542NOTI'
                                    ) THEN s.fld08
                                    WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                                    WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                                    WHEN s.mtcode IN ('DE013') THEN s.fld14
                                    WHEN s.mtcode IN ('DE065') THEN s.fld17
                                    WHEN s.mtcode IN (
                                        'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                                        'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                                        'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                                    ) THEN s.fld21
                                    WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                                    WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                                    WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                                    WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                                    ELSE ''
                                END AS symbol,
                               CASE s.txstatus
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
                                   ELSE s.txstatus
                               END AS txstatus,
                               s.txdesc AS txdesc,
                               CASE
                                   WHEN s.txstatus IN ('34', '35') THEN ''
                                   ELSE st.fld02
                               END AS note,
                               s.txstatus AS status_1, s.brid
                        FROM krx_stplogouthist s
                             LEFT JOIN brgrp br ON s.brid = br.brid
                             LEFT JOIN afmast af ON s.fld05 = af.afacctno AND af.deleted = 0
                             LEFT JOIN (SELECT *
                                        FROM krx_stploginhist
                                        WHERE autoid IN (SELECT MAX (autoid)
                                                         FROM krx_stploginhist
                                                         GROUP BY refautoid)) st
                                 --ON ST.REFAUTOID = S.AUTOID
                                 ON TO_CHAR (st.refautoid) = TO_CHAR (s.autoid)
                        WHERE s.mtcode NOT IN ('MT598B1',
                                               'MT598C1',
                                               'MT598C2',
                                               'MT598A1',
                                               'MT598A2'))
                  UNION ALL
                  SELECT *
                  FROM (SELECT DISTINCT
                               s.autoid,
                               s.txnum tranid,
                               s.mtcode,
                               s.busdate txdate,
                               s.txtime,
                               br.brname branch,
                               s.fld05 afacctno,
                               s.fld90 afacctname,
                               CASE
                                    WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                                    WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                                    WHEN s.mtcode IN ('MT578') THEN s.fld07
                                    WHEN s.mtcode IN (
                                        'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                                        'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                                        'MT566', 'MT542NOTI'
                                    ) THEN s.fld08
                                    WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                                    WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                                    WHEN s.mtcode IN ('DE013') THEN s.fld14
                                    WHEN s.mtcode IN ('DE065') THEN s.fld17
                                    WHEN s.mtcode IN (
                                        'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                                        'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                                        'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                                    ) THEN s.fld21
                                    WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                                    WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                                    WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                                    WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                                    ELSE ''
                                END AS symbol,
                               CASE s.txstatus
                                   WHEN '1' THEN 'Chưa gửi lên VSD'
                                   WHEN '3' THEN 'Đã gửi lên VSD'
                                   WHEN '4' THEN 'Gửi điện lỗi'
                                   WHEN '30' THEN 'VSD đã xác nhận'
                                   WHEN '31' THEN 'VSD đã xác nhận'
                                   WHEN '32' THEN 'Điện không hợp lệ'
                                   WHEN '33' THEN 'VSD từ chối yêu cầu'
                                   WHEN '34' THEN 'Xác nhận thủ công'
                                   WHEN '35' THEN 'Hủy thủ công'
                                   ELSE s.txstatus
                               END AS txstatus,
                               CASE
                                   WHEN s.mtcode IN ('MT598B1', 'MT598A1', 'MT598A2')
                                   THEN
                                       s.fld10
                                   WHEN s.mtcode IN ('MT598C2', 'MT598C2')
                                   THEN
                                       s.fld07
                                   ELSE
                                       s.txdesc
                               END AS txdesc,
                               CASE s.mtcode
                                   WHEN 'MT598B1'
                                   THEN
                                          'ID THQ: '
                                       || ca.caid
                                       || ' - Mã CK: '
                                       || ca.symbol
                                       || ' - Tên THQ: '
                                       || cam.caname
                                   WHEN 'MT598C1'
                                   THEN
                                       'Mã BC : ' || s.fld09
                                   WHEN 'MT598C2'
                                   THEN
                                       'Mã BC : ' || s.fld09
                               END AS note,
                               s.txstatus AS status_1, s.brid
                        FROM krx_stplogouthist s
                             LEFT JOIN brgrp br ON s.brid = br.brid
                             LEFT JOIN krx_stploginhist st ON s.autoid = st.refautoid
                             LEFT JOIN catran ca ON s.txnum = ca.tranid
                             LEFT JOIN camast cam ON ca.caid = cam.caid
                        WHERE s.mtcode IN ('MT598B1',
                                           'MT598C1',
                                           'MT598C2',
                                           'MT598A1',
                                           'MT598A2')))
            WHERE     1 = 1
                  AND (p_branch_id IS NULL OR (p_branch_id IS NOT NULL AND brid = p_branch_id))
                  AND (p_date_old IS NULL OR (p_date_old IS NOT NULL AND txdate = to_date(p_date_old,'DD/MM/YYYY')))
                  AND (p_so_tk IS NULL OR (p_so_tk IS NOT NULL AND afacctno = p_so_tk))
            ORDER BY autoid DESC, txdate DESC;
        ELSE
            OPEN p_cursor FOR
            SELECT DISTINCT *
            FROM (SELECT *
                  FROM (SELECT DISTINCT
                               s.autoid,
                               s.txnum tranid,
                               s.mtcode,
                               s.busdate txdate,
                               s.txtime,
                               br.brname branch,
                               CASE WHEN s.mtcode IN ('MT598/703') THEN ''
                               WHEN s.mtcode IN ('MT598/702') THEN s.fld06
                               ELSE s.fld05 END AS afacctno,
                               af.afname afacctname,
                               CASE
                                    WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                                    WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                                    WHEN s.mtcode IN ('MT578') THEN s.fld07
                                    WHEN s.mtcode IN (
                                        'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                                        'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                                        'MT566', 'MT542NOTI'
                                    ) THEN s.fld08
                                    WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                                    WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                                    WHEN s.mtcode IN ('DE013') THEN s.fld14
                                    WHEN s.mtcode IN ('DE065') THEN s.fld17
                                    WHEN s.mtcode IN (
                                        'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                                        'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                                        'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                                    ) THEN s.fld21
                                    WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                                    WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                                    WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                                    WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                                    ELSE ''
                                END AS symbol,
                               CASE s.txstatus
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
                                   ELSE s.txstatus
                               END AS txstatus,
                               s.txdesc AS txdesc,
                               CASE
                                   WHEN s.txstatus IN ('34', '35') THEN ''
                                   ELSE st.fld02
                               END AS note,
                               s.txstatus AS status_1, s.brid
                        FROM krx_stplogout s
                             LEFT JOIN brgrp br ON s.brid = br.brid
                             LEFT JOIN afmast af ON s.fld05 = af.afacctno AND af.deleted = 0
                             LEFT JOIN (SELECT *
                                        FROM krx_stplogin
                                        WHERE autoid IN (SELECT MAX (autoid)
                                                         FROM krx_stplogin
                                                         GROUP BY refautoid)) st
                                 --ON ST.REFAUTOID = S.AUTOID
                                 ON TO_CHAR (st.refautoid) = TO_CHAR (s.autoid)
                        WHERE s.mtcode NOT IN ('MT598B1',
                                               'MT598C1',
                                               'MT598C2',
                                               'MT598A1',
                                               'MT598A2'))
                  UNION ALL
                  SELECT *
                  FROM (SELECT DISTINCT
                               s.autoid,
                               s.txnum tranid,
                               s.mtcode,
                               s.busdate txdate,
                               s.txtime,
                               br.brname branch,
                               s.fld05 afacctno,
                               s.fld90 afacctname,
                               CASE
                                    WHEN s.mtcode IN ('MT544', 'MT598ISSU') THEN s.fld05
                                    WHEN s.mtcode IN ('MT598CHAN', 'MT598DLST', 'MT598ISIN', 'CONFIRM') THEN s.fld04
                                    WHEN s.mtcode IN ('MT578') THEN s.fld07
                                    WHEN s.mtcode IN (
                                        'MT564', 'MT508', 'MT504', 'MT504MORNE', 'MT505', 'MT506',
                                        'MT546', 'MT540MORNE', 'MT540NOTI', 'MT542CORE', 'MT542PARE',
                                        'MT566', 'MT542NOTI'
                                    ) THEN s.fld08
                                    WHEN s.mtcode IN ('MT564RIGHT') THEN s.fld08  -- SYMBOL, fld08
                                    WHEN s.mtcode IN ('CA001', 'CA005', 'CA009', 'CA012', 'CA014', 'MT586') THEN s.fld11
                                    WHEN s.mtcode IN ('DE013') THEN s.fld14
                                    WHEN s.mtcode IN ('DE065') THEN s.fld17
                                    WHEN s.mtcode IN (
                                        'MT504NE', 'MT524CA', 'MT524NE', 'MT542STCA', 'MT542STNE',
                                        'MT542WSCA', 'MT542WSNE', 'MT540CA', 'MT540NE', 'MT540NER',
                                        'MT565CA', 'MT565NE', 'MT542RTCA', 'MT542RTNE'
                                    ) THEN s.fld21
                                    WHEN s.mtcode IN ('MT505ACQNE', 'MT542ACQNE') THEN s.fld16
                                    WHEN s.mtcode IN ('MT598_607') THEN s.fld13
                                    WHEN s.mtcode IN ('MT501REGI') THEN s.fld06
                                    WHEN s.mtcode IN ('CONFIRM') THEN s.fld07
                                    ELSE ''
                                END AS symbol,
                               CASE s.txstatus
                                   WHEN '1' THEN 'Chưa gửi lên VSD'
                                   WHEN '3' THEN 'Đã gửi lên VSD'
                                   WHEN '4' THEN 'Gửi điện lỗi'
                                   WHEN '30' THEN 'VSD đã xác nhận'
                                   WHEN '31' THEN 'VSD đã xác nhận'
                                   WHEN '32' THEN 'Điện không hợp lệ'
                                   WHEN '33' THEN 'VSD từ chối yêu cầu'
                                   WHEN '34' THEN 'Xác nhận thủ công'
                                   WHEN '35' THEN 'Hủy thủ công'
                                   ELSE s.txstatus
                               END AS txstatus,
                               CASE
                                   WHEN s.mtcode IN ('MT598B1', 'MT598A1', 'MT598A2')
                                   THEN
                                       s.fld10
                                   WHEN s.mtcode IN ('MT598C2', 'MT598C2')
                                   THEN
                                       s.fld07
                                   ELSE
                                       s.fld15
                               END AS txdesc,
                               CASE s.mtcode
                                   WHEN 'MT598B1'
                                   THEN
                                          'ID THQ: '
                                       || ca.caid
                                       || ' - Mã CK: '
                                       || ca.symbol
                                       || ' - Tên THQ: '
                                       || cam.caname
                                   WHEN 'MT598C1'
                                   THEN
                                       'Mã BC : ' || s.fld09
                                   WHEN 'MT598C2'
                                   THEN
                                       'Mã BC : ' || s.fld09
                               END AS note,
                               s.txstatus AS status_1, s.brid
                        FROM krx_stplogout s
                             LEFT JOIN brgrp br ON s.brid = br.brid
                             LEFT JOIN krx_stplogin st ON s.autoid = st.refautoid
                             LEFT JOIN catran ca ON s.txnum = ca.tranid
                             LEFT JOIN camast cam ON ca.caid = cam.caid
                        WHERE s.mtcode IN ('MT598B1',
                                           'MT598C1',
                                           'MT598C2',
                                           'MT598A1',
                                           'MT598A2')))
            WHERE     1 = 1
                  AND (p_branch_id IS NULL OR (p_branch_id IS NOT NULL AND brid = p_branch_id))
                  AND (p_date_old IS NULL OR (p_date_old IS NOT NULL AND txdate = to_date(p_date_old,'DD/MM/YYYY')))
                  AND (p_so_tk IS NULL OR (p_so_tk IS NOT NULL AND afacctno = p_so_tk))
            ORDER BY autoid DESC, txdate DESC;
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
        SELECT * FROM V_SENT_RPT598_KRX A
        WHERE 1 = 1
        AND (p_fromDate IS NULL OR (p_fromDate IS NOT NULL AND txdate >= TO_DATE(p_fromDate,'dd/MM/yyyy')))
        AND (p_fromDate IS NULL OR (p_toDate IS NOT NULL AND txdate <= TO_DATE(p_toDate,'dd/MM/yyyy')))
        ORDER BY TXDATE DESC;

      EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('proc_Searchdata4LeftGrid TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END proc_OnSearchVSDRPTInfo;


     PROCEDURE Proc_OnSearchVSDMarginObligation(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
    BEGIN

     PKG_LOG.LOGMSG('Proc_OnSearchVSDMarginObligation.p_fromDate:' || p_fromDate || ',:'|| p_toDate);
        OPEN p_cursor FOR
        SELECT * FROM V_RECEIVE_MARGIN_OBLIGATION A
        WHERE 1 = 1
        AND (p_fromDate IS NULL OR (p_fromDate IS NOT NULL AND txdate >= TO_DATE(p_fromDate,'dd/MM/yyyy')))
        AND (p_fromDate IS NULL OR (p_toDate IS NOT NULL AND txdate <= TO_DATE(p_toDate,'dd/MM/yyyy')))
        ORDER BY TXDATE DESC;

      EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;


 PROCEDURE Proc_OnSearchVSDEscrowAccount(
        p_fromDate IN varchar2 ,
        p_toDate IN varchar2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
     BEGIN

     PKG_LOG.LOGMSG('Proc_OnSearchVSDEscrowAccount.p_fromDate:' || p_fromDate || ',:'|| p_toDate);
        OPEN p_cursor FOR
        SELECT * FROM V_RECEIVE_ESCROW_ACCOUNT A
        WHERE 1 = 1
        AND (p_fromDate IS NULL OR (p_fromDate IS NOT NULL AND txdate >= TO_DATE(p_fromDate,'dd/MM/yyyy')))
        AND (p_fromDate IS NULL OR (p_toDate IS NOT NULL AND txdate <= TO_DATE(p_toDate,'dd/MM/yyyy')))
        ORDER BY TXDATE DESC;

      EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' ||SQLCODE || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
    END;


END pkg_message_vsd_inquiry_krx;
/
