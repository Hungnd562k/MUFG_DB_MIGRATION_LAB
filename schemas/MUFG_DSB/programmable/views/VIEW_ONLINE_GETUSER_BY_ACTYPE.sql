CREATE OR REPLACE FORCE VIEW "VIEW_ONLINE_GETUSER_BY_ACTYPE" AS
select unique
    firmid,
    firmno,
    fullname,
    actype
from (
    select distinct TO_CHAR(c.cifno) as firmid,
        TO_CHAR(c.cifno) as firmno,
        c.fullname as fullname,
        '04' ACTYPE
        FROM cfmast c
        left join afmast a on a.cifno = c.cifno
        where a.ciftype = '003' and a.aflevel = 1 and a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND TO_CHAR(c.cifno) NOT IN (select u.username from useronline u)
    UNION ALL
    select
        to_char(f.firmid),
        f.tradecode firmno,
        f.firmname fullname,
        '02' ACTYPE
        FROM firms f
        WHERE f.TYPE = 'C' AND f.deleted = 0
            AND f.tradecode not in (select u.username from useronline u)
    UNION ALL
    select
        TO_CHAR(a.cifno) firmid ,
        TO_CHAR(a.afacctno) firmno,
         a.afname fullname,
         '05' ACTYPE
        from afmast a
        where a.aflevel = 2 AND a.deleted = 0 AND a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    select
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '06' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 And a.ciftype = '001' AND a.deleted = 0 and a.status = 2 AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '07' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 And a.ciftype = '002' AND a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '08' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 and a.ciftype = '008' AND a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '09' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 And a.ciftype = '005' AND a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '10' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 And a.ciftype = '006' AND a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (a.cifno) firmid,
        TO_CHAR (a.afacctno) firmno,
        a.afname fullname,
        '11' ACTYPE
        FROM afmast a
        WHERE a.aflevel = 1 And a.ciftype = '007' AND a.deleted = 0 and a.status = 2  AND nvl(a.isintenal,0) = 0
            AND a.afacctno  NOT IN (select u.username from useronline u)
    UNION ALL
    SELECT
        TO_CHAR (c.cifno) firmid,
        TO_CHAR (c.idcardno) firmno,
        c.fullname fullname,
        '12' ACTYPE
        FROM cfmast c join afmast a on c.cifno = a.cifno
        WHERE c.deleted = 0 and a.status = 2
            AND c.idcardno  NOT IN (select u.username from useronline u)
)
;
