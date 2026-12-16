CREATE OR REPLACE procedure                   proc_vsd_transaction_compare(
    p_txdate in varchar,
    p_status in varchar,
    p_cursor out pkg_common.tcursor
)
IS
    -- Ver: 1.0.8
    -- Task: https://qlda.navisoft.com.vn/browse/HDBDSB-3055
BEGIN
    open p_cursor for
    WITH vsd AS (
        -- CTE Gốc 1: Dữ liệu VSD đã được nhóm theo 5 trường (4 Key + OrderPrice)
        -- LƯU Ý: Đảm bảo Txdate chỉ là ngày (trunc(s.txdate)) để tránh lỗi so sánh
        SELECT 
            s.fld06 AS afacctno, 
            s1.symbol, 
            TRUNC(s.txdate) AS txdate, 
            s.fld09 AS orderprice, 
            SUM(s.fld08) AS orderqtty, 
            SUM(s.fld10) AS contrt_amt,
            CASE 
                WHEN s.fld12 = 'DELI' THEN 'Bán' 
                WHEN s.fld12 = 'RECE' THEN 'Mua' 
                ELSE '' 
            END AS odtype
        FROM krx_stplogin s
        LEFT JOIN securities s1 ON s1.isincode = s.fld11
        WHERE s.mtcode = '586' AND s.fld03 = 'NOTICE' AND TRUNC(s.txdate) = TO_DATE(p_txdate, 'DD/MM/YYYY')
        GROUP BY s.fld06, s1.symbol, TRUNC(s.txdate), s.fld09, s.fld12
    ), 
    dsb AS (
        -- CTE Gốc 2: Dữ liệu DSB đã được nhóm theo 5 trường (4 Key + OrderPrice)
        SELECT
            CASE WHEN COUNT(od.orderid) = 1 THEN MIN(od.orderid) ELSE 0 END AS orderid,
            od.afacctno, 
            od.symbol, 
            TRUNC(od.txdate) AS txdate, -- LƯU Ý: TRUNC(od.txdate) để đồng nhất với VSD
            od.orderprice, 
            SUM(od.orderqtty) AS orderqtty, 
            (SUM(NVL(od.orderqtty, 0)) * NVL(od.orderprice, 0)) AS contrt_amt,
            CASE WHEN od.odtype = 'B' THEN 'Mua' WHEN od.odtype = 'S' THEN 'Bán' ELSE '' END AS odtype
        FROM odmast od
        WHERE TRUNC(od.txdate) = TO_DATE(p_txdate, 'DD/MM/YYYY') AND od.status = p_status AND od.deleted = 0
        GROUP BY od.afacctno, od.symbol, TRUNC(od.txdate), od.orderprice, od.odtype
    ),

    -- BƯỚC 1: TÍNH TỔNG CONTRI_AMT THEO 4 TRƯỜNG (4-Key Aggregation) CHO VSD
    VSD_TOTALS AS (
        SELECT afacctno, symbol, txdate, odtype, sum(orderqtty) as total_orderqtty, (sum(contrt_amt) / sum(orderqtty)) as avg_orderprice, SUM(contrt_amt) AS total_vsd_amt
        FROM vsd
        GROUP BY afacctno, symbol, txdate, odtype
    ),

    -- BƯỚC 2: TÍNH TỔNG CONTRI_AMT THEO 4 TRƯỜNG CHO DSB
    DSB_TOTALS AS (
        SELECT afacctno, symbol, txdate, odtype, sum(orderqtty) as total_orderqtty, (sum(contrt_amt) / sum(orderqtty)) as avg_orderprice, SUM(contrt_amt) AS total_dsb_amt
        FROM dsb
        GROUP BY afacctno, symbol, txdate, odtype
    ),

    -- BƯỚC 3: XÁC ĐỊNH CÁC NHÓM 4-KEY CÓ TỔNG KHỚP NHAU (Aggregate Match)
    MATCHED_GROUPS AS (
        SELECT T1.afacctno, T1.symbol, T1.txdate, T1.odtype
        FROM VSD_TOTALS T1
        INNER JOIN DSB_TOTALS T2 
            ON T1.afacctno = T2.afacctno
        AND T1.symbol = T2.symbol
        AND T1.txdate = T2.txdate
        AND T1.odtype = T2.odtype
        -- Điều kiện khớp tổng: tổng Contrt_Amt phải bằng nhau
        AND T1.total_vsd_amt = T2.total_dsb_amt
    ),
    dsb_unmatch as (
        select
            dsb.afacctno, dsb.txdate, dsb.symbol, dsb.odtype
        from dsb
        where not exists (
            select 1 from matched_groups mg
            where mg.afacctno = dsb.afacctno
                and mg.symbol = dsb.symbol
                and mg.txdate = dsb.txdate
                and mg.odtype = dsb.odtype
        )
    )
    select
        dsb.orderid,
        dsb.afacctno,
        dsb.symbol,
        dsb.odtype,
        dsb.txdate,
        dsb.orderqtty as dsb_orderqtty,
        dsb.orderqtty as vsd_orderqtty,
        dsb.orderprice as dsb_orderprice,
        --round(vt.avg_orderprice,2) as vsd_orderprice,
        dsb.orderprice as vsd_orderprice,
        dsb.contrt_amt as dsb_contrt_amt,
        --vt.total_vsd_amt as vsd_contrt_amt,
        dsb.contrt_amt as vsd_contrt_amt,
        'KHOP' as status
    from dsb
    inner join matched_groups mg on dsb.afacctno = mg.afacctno and dsb.symbol = mg.symbol and dsb.txdate = mg.txdate and dsb.odtype = mg.odtype
    left join vsd_totals vt on dsb.afacctno = vt.afacctno and dsb.symbol = vt.symbol and dsb.txdate = vt.txdate and dsb.odtype = vt.odtype
    union all
    select
        dsb.orderid,
        dsb.afacctno,
        dsb.symbol,
        dsb.odtype as odtype,
        dsb.txdate,
        dsb.orderqtty as dsb_orderqtty,
        nvl(vt.total_orderqtty, 0),
        dsb.orderprice as dsb_orderprice,
        -- Sửa lấy 5 số sau dấu phẩy
        round(nvl(vt.avg_orderprice, 0), 5) as vsd_orderprice,
        dsb.contrt_amt as dsb_contrt_amt,
        nvl(vt.total_vsd_amt, 0) as vsd_contrt_amt,
        'LECH' as status
    from dsb
    --full outer join vsd on dsb.afacctno = vsd.afacctno and dsb.symbol = vsd.symbol and dsb.txdate = vsd.txdate and dsb.odtype = vsd.odtype
    left join vsd_totals vt on dsb.afacctno = vt.afacctno and dsb.symbol = vt.symbol and dsb.txdate = vt.txdate and dsb.odtype = vt.odtype
    where not exists (
        select 1 from matched_groups mg
        where mg.afacctno = dsb.afacctno
            and mg.symbol = dsb.symbol
            and mg.txdate = dsb.txdate
            and mg.odtype = dsb.odtype
    )
    union all
    select
        0 as orderid,
        vsd.afacctno,
        vsd.symbol,
        vsd.odtype,
        vsd.txdate,
        0 as dsb_orderqtty,
        to_number(vsd.orderqtty) as vsd_orderqtty,
        0 as vsd_orderprice,
        to_number(vsd.orderprice) as vsd_orderprice,
        0 as dsb_contrt_amt,
        to_number(vsd.contrt_amt) as vsd_contrt,
        'LECH' as status
    from vsd
    where not exists (
        select 1 from matched_groups mg
        where mg.afacctno = vsd.afacctno
            and mg.symbol = vsd.symbol
            and mg.txdate = vsd.txdate
            and mg.odtype = vsd.odtype
    ) and not exists (
        select 1 from dsb_unmatch du
        where du.afacctno = vsd.afacctno
            and du.symbol = vsd.symbol
            and du.txdate = vsd.txdate
            and du.odtype = vsd.odtype
    );
END;
/
