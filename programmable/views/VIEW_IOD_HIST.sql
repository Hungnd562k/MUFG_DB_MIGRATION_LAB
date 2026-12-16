CREATE OR REPLACE FORCE VIEW "VIEW_IOD_HIST" AS
SELECT ac.vn_cdcontent AS status_name, a.EXORDERID,a.ORDERID,a.ODTRANID,a.CIFNO,a.AFACCTNO,a.SYMBOL,a.ORDER_QTTY,
a.ORDER_PRICE,a.MATCH_QTTY,a.MATCH_PRICE,a.TXDATE,a.STATUS,a.DELETED,a.TIME_EXECUTE,a.REF_ORDERID,a.NUM01,a.NUM02,
a.NUM03,a.CHAR01,a.CHAR02,a.CHAR03,a.REF_CIFNO,a.REF_AFACCTNO,a.REF_ORDER_QTTY,a.REF_ORDER_PRICE,a.REF_ODTRANID ,
a.rejectdes, a.ref_yield, a.checked, a.side, ac1.vn_cdcontent AS side_name,
af.afname, af1.afname ref_afname, s.name symbol_name, a.ref_interest_rate,
a.feeamt,a.yield,a.tax_esop, a.tax_otc, a.vat,
a.ref_feeamt,a.ref_tax_esop, a.ref_tax_otc, a.ref_vat, od.side as od_side, A.seacctid, a.ref_seacctid, a.setranid, a.ref_setranid, a.bankacctno_buy, 
a.bankacctno_sell, a.payment_time, a.approvedate, A.product_exp_date, a.createby, a.aprroveby,a.HO_REJECT_BY,A.HO_APPROVE_DATE

from (
    SELECT  a.EXORDERID,a.ORDERID,a.ODTRANID,a.CIFNO,a.AFACCTNO,a.SYMBOL,a.ORDER_QTTY,
    a.ORDER_PRICE,a.MATCH_QTTY,a.MATCH_PRICE,a.TXDATE,a.STATUS,a.DELETED,a.TIME_EXECUTE,a.REF_ORDERID,a.NUM01,a.NUM02,
    a.NUM03,a.CHAR01,a.CHAR02,a.CHAR03,a.REF_CIFNO,a.REF_AFACCTNO,a.REF_ORDER_QTTY,a.REF_ORDER_PRICE,a.REF_ODTRANID ,
    a.rejectdes, a.ref_yield, a.checked, a.side,a.ref_interest_rate,
    a.feeamt,a.yield,a.tax_esop, a.tax_otc, a.vat,
    a.ref_feeamt,a.ref_tax_esop, a.ref_tax_otc, a.ref_vat, A.seacctid, a.ref_seacctid, a.setranid, a.ref_setranid, a.bankacctno_buy, 
    a.bankacctno_sell, a.payment_time, a.approvedate, A.product_exp_date, a.createby, a.aprroveby,a.HO_REJECT_BY,A.HO_APPROVE_DATE
    FROM ts_iod_hist a 
    union
    SELECT  a.EXORDERID,a.ORDERID,a.ODTRANID,a.CIFNO,a.AFACCTNO,a.SYMBOL,a.ORDER_QTTY,
    a.ORDER_PRICE,a.MATCH_QTTY,a.MATCH_PRICE,a.TXDATE,a.STATUS,a.DELETED,a.TIME_EXECUTE,a.REF_ORDERID,a.NUM01,a.NUM02,
    a.NUM03,a.CHAR01,a.CHAR02,a.CHAR03,a.REF_CIFNO,a.REF_AFACCTNO,a.REF_ORDER_QTTY,a.REF_ORDER_PRICE,a.REF_ODTRANID ,
    a.rejectdes, a.ref_yield, a.checked, a.side, a.ref_interest_rate,
    a.feeamt,a.yield,a.tax_esop, a.tax_otc, a.vat,
    a.ref_feeamt,a.ref_tax_esop, a.ref_tax_otc, a.ref_vat, A.seacctid, a.ref_seacctid, a.setranid, a.ref_setranid,
    a.bankacctno_buy, a.bankacctno_sell, a.payment_time, a.approvedate, A.product_exp_date, a.createby, a.aprroveby,a.HO_REJECT_BY,A.HO_APPROVE_DATE
    FROM ts_iod a 
)a
LEFT JOIN allcode ac ON a.status = ac.cdval AND ac.cdname = 'STATUS' AND ac.cdtype = 'TS_IOD'
LEFT JOIN allcode ac1 ON a.side = ac1.cdval AND ac1.cdname = 'SIDE' AND ac1.cdtype = 'TS_ODMAST'
LEFT JOIN afmast af on a.afacctno = af.afacctno and af.deleted = 0
LEFT JOIN afmast af1 on a.ref_afacctno = af1.afacctno and af1.deleted = 0
LEFT JOIN SECURITIES S ON A.SYMBOL = S.SYMBOL and S.deleted = 0
left join view_odmast_hist od on a.orderid = od.orderid
;
