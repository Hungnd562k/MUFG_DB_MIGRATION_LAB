CREATE OR REPLACE FORCE VIEW "V_ONSEARCH_LIST_EXCHANGE_VSD_INFO_HIST" AS
SELECT DISTINCT "AUTOID","TRANID","MTCODE","TXDATE","TXTIME","BRANCH","AFACCTNO","AFACCTNAME","TXSTATUS","TXDESC","NOTE","STATUS_1","BRID" FROM (
    SELECT s.autoid, s.txnum tranid, s.mtcode, s.busdate txdate, s.txtime, br.brname branch, s.fld05 afacctno, af.afname afacctname,
           CASE s.txstatus WHEN '1' THEN 'Chưa gửi lên VSD' WHEN '3' THEN 'Đã gửi lên VSD' WHEN '4' THEN 'Gửi điện lỗi' WHEN '5' THEN 'Chờ gửi điện lên VSD' 
           WHEN '30' THEN 'VSD đã xác nhận' WHEN '31' THEN 'Chờ VSD duyệt' WHEN '32' THEN 'Điện không hợp lệ' WHEN '33' THEN 'VSD từ chối yêu cầu' 
           WHEN '34' THEN 'Xác nhận thủ công' WHEN '35' THEN 'Hủy thủ công' WHEN '36' THEN 'Đã nhận phản hồi' ELSE s.txstatus END AS txstatus,
           CASE WHEN s.mtcode = 'MT598C2' THEN s.fld07 WHEN s.mtcode = 'MT598PBT_TPRL' THEN s.fld11 ELSE s.fld15 END AS txdesc,
           CASE WHEN S.TXSTATUS IN ('34', '35') THEN '' ELSE ST.FLD02 END AS NOTE, s.txstatus as status_1, br.brid
    FROM stplogouthist s
    LEFT JOIN brgrp br ON s.brid = br.brid
    LEFT JOIN afmast af ON s.fld05 = af.afacctno AND af.deleted = 0
    LEFT JOIN (SELECT * FROM stploginhist WHERE autoid IN (SELECT max(autoid) FROM stploginhist GROUP BY refautoid)) st ON st.refautoid = s.autoid
    WHERE s.mtcode NOT IN ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2')
UNION ALL
SELECT s.autoid, s.txnum tranid, s.mtcode, s.busdate txdate, s.txtime, br.brname branch, s.fld05 afacctno, s.fld90 afacctname,
       CASE s.txstatus WHEN '1' THEN 'Chưa gửi lên VSD' WHEN '3' THEN 'Đã gửi lên VSD' WHEN '4' THEN 'Gửi điện lỗi' WHEN '30' THEN 'VSD đã xác nhận' 
       WHEN '31' THEN 'VSD đã xác nhận' WHEN '32' THEN 'Điện không hợp lệ' WHEN '33' THEN 'VSD từ chối yêu cầu' WHEN '34' THEN 'Xác nhận thủ công' 
       WHEN '35' THEN 'Hủy thủ công' WHEN '36' THEN 'Đã nhận phản hồi' ELSE s.txstatus END AS txstatus,
       CASE s.mtcode WHEN 'MT598B1' THEN s.fld10 WHEN 'MT598C1' THEN s.fld07 WHEN 'MT598C2' THEN s.fld07 WHEN 'MT598A1' THEN s.fld10 WHEN 'MT598A2' THEN s.fld10 END AS txdesc,
       CASE s.mtcode WHEN 'MT598B1' THEN 'ID THQ: '||ca.caid||' - Mã CK: '||ca.symbol||' - Tên THQ: '||cam.caname 
       WHEN 'MT598C1' THEN 'Mã BC : '||s.fld09 WHEN 'MT598C2' THEN 'Mã BC : '||s.fld09 END AS note, s.txstatus as status_1, br.brid
FROM stplogouthist s
JOIN brgrp br ON s.brid = br.brid
LEFT JOIN stploginhist st ON s.autoid = st.refautoid
LEFT JOIN catran ca ON s.txnum = ca.tranid
LEFT JOIN camast cam ON ca.caid = cam.caid
WHERE s.mtcode IN ('MT598B1','MT598C1','MT598C2','MT598A1','MT598A2'))
-- Version: 01.20250714.01
-- Hungnd sửa tra cứu vsd
;
