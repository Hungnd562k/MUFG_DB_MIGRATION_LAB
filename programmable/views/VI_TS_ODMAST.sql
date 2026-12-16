CREATE OR REPLACE FORCE VIEW "VI_TS_ODMAST" AS
SELECT a."ORDERID",a."ODTRANID",a."TXNUM",a."TXDATE",a."EXPDATE",a."TXTIME",a."CIFNO",a."AFACCTNO",a."PRODUCTID",a."SYMBOL",a."SEACCTID",
a."SIDE",a."NORP",a."VIA",a."STATUS",a."CLEARDAY",a."REF_ORDERID",a."ORDER_QTTY",a."ORDER_PRICE",a."REMAIN_QTTY",a."EXEC_QTTY",a."EXEC_PRICE",
a."EXEC_AMT",a."CANCEL_QTTY",a."ADJUST_QTTY",a."REJECT_QTTY",a."SECURED_AMT",a."RELEASE_AMT",a."TXDESC",a."DELETED",a."NUM01",
a."NUM02",a."NUM03",a."CHAR01",a."CHAR02",a."CHAR03",a."ODSMART",a."ACTIVEVIEW",a."IPADDRESS",a."ORDER_TYPE",a."PRICE_TYPE",
a."INTEREST_RATE",a."CREATED_BY",a."CREATED_DATE",a."SEDETAILTID",a."TLID",a."BRID",a."BROKERID",a."FEEAMT",a."FEE_DISCOUNT",
a."TAX_ESOP",a."TAX_OTC",a."VAT",a."APRROVEBY",a."APPROVEDATE",a."REJECTBY",a."REJECTDATE",a."REJECTDES",a."YIELD",a."REAL_EXEC_QTTY",
a."REAL_CANCEL_QTTY", ac.vn_cdcontent AS status_name, ac1.vn_cdcontent AS side_name, ac2.vn_cdcontent AS price_type_name,
a.ho_approve
FROM ts_odmast a
LEFT JOIN allcode ac ON a.status = ac.cdval AND ac.cdname = 'STATUS' AND ac.cdtype = 'TS_ODMAST'
LEFT JOIN allcode ac1 ON a.side = ac1.cdval AND ac1.cdname = 'SIDE' AND ac1.cdtype = 'TS_ODMAST'
LEFT JOIN allcode ac2 ON a.price_type = ac2.cdval AND ac2.cdname = 'PRICE_TYPE' AND ac2.cdtype = 'TS_ODMAST'
;
