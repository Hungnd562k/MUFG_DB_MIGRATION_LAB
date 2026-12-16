CREATE OR REPLACE FORCE VIEW "VI_TS_OD_TRAN" AS
SELECT a."ODTRAN_ID",a."TLTXCD",a."TXDATE",a."CIFNO",a."AFACCTNO",a."PRODUCTID",
a."SYMBOL",a."ORDERID",DECODE(a.iod_id,0,iod.exorderid,a.iod_id) IOD_ID,a."TRAN_TYPE",a."ORDER_QTTY",a."ORDER_PRICE",a."PRICE_TYPE",
a."STATUS",a."SIDE",a."DELETED",a."NUM01",a."NUM02",a."NUM03",a."CHAR01",a."CHAR02",a."CHAR03",
a."INTEREST_RATE",a."CREATEBY",a."CREATEDATE",a."APRROVEBY",a."APPROVEDATE",a."REJECTBY",a."REJECTDATE",
a."REJECTDES",a."YIELD", ac.vn_cdcontent AS status_name,ac1.vn_cdcontent TRAN_TYPE_NAME 
FROM ts_odtran a
left join ts_iod iod on iod.odtranid = a.odtran_id
LEFT JOIN allcode ac ON a.status = ac.cdval AND ac.cdname = 'STATUS' AND ac.cdtype = 'TS_ODTRAN'
LEFT JOIN allcode ac1 ON a.TRAN_TYPE = ac1.cdval AND ac1.cdname = 'TRAN_TYPE' AND ac1.cdtype = 'TS_ODTRAN'
;
