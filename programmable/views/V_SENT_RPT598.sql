CREATE OR REPLACE FORCE VIEW "V_SENT_RPT598" AS
SELECT unique A.ID, A.NAME, A.TXDATE, A.TXTIME,A.TXSTATUS FROM 
  (
  SELECT FLD07 AS ID,FLD17 AS NAME,  TXDATE,TXTIME,TXSTATUS AS TXSTATUS_1 ,CASE TXSTATUS WHEN '1' THEN 'Chưa gửi lên VSD' WHEN '3' THEN 'Ðã gửi lên VSD' WHEN '4' THEN 'Gửi điện lại' WHEN '5' THEN 'Chờ gửi điện lên VSD'   WHEN '30' THEN 'VSD đã xác nhận' WHEN '31' THEN 'Chờ VSD duyệt' WHEN '32' THEN 'Điện không hợp lệ' WHEN '33' THEN 'VSD từ chối yêu cầu'  WHEN '34' THEN 'Hoàn tất thủ công'  WHEN '35' THEN 'Hủy thủ công'  WHEN '36' THEN 'Đã nhận phản hồi' Else TXSTATUS End As TXSTATUS FROM STPLOGOUT WHERE MTCODE = 'MT598RPT'
      
  UNION ALL 
  SELECT FLD07 AS ID,FLD17 AS NAME,  TXDATE,TXTIME,TXSTATUS AS TXSTATUS_1 ,CASE TXSTATUS WHEN '1' THEN 'Chưa gửi lên VSD' WHEN '3' THEN 'Ðã gửi lên VSD' WHEN '4' THEN 'Gửi điện lại' WHEN '5' THEN 'Chờ gửi điện lên VSD'   WHEN '30' THEN 'VSD đã xác nhận' WHEN '31' THEN 'Chờ VSD duyệt' WHEN '32' THEN 'Điện không hợp lệ' WHEN '33' THEN 'VSD từ chối yêu cầu'  WHEN '34' THEN 'Hoàn tất thủ công'  WHEN '35' THEN 'Hủy thủ công'  WHEN '36' THEN 'Đã nhận phản hồi' Else TXSTATUS End As TXSTATUS FROM STPLOGOUTHIST WHERE MTCODE = 'MT598RPT'
) A ORDER BY A.TXDATE
;
