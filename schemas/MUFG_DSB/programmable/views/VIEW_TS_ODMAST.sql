CREATE OR REPLACE FORCE VIEW "VIEW_TS_ODMAST" AS
SELECT a.txdate busdate , a.orderid, a.odtranid, a.txnum, a.txdate, a.expdate, a.txtime,
        a.cifno, a.afacctno, a.productid, a.symbol, a.seacctid, a.side,
        a.norp, a.via, a.status, a.clearday, a.ref_orderid, a.order_qtty,
        a.order_price, a.remain_qtty, a.exec_qtty, a.exec_price,
        a.exec_amt, a.cancel_qtty, a.adjust_qtty, a.reject_qtty,
        a.secured_amt, a.release_amt, a.txdesc, a.deleted, a.num01,
        a.num02, a.num03, a.char01, a.char02, a.char03, a.odsmart,
        a.activeview, a.ipaddress, a.order_type, a.price_type,
        a.interest_rate, a.created_by, a.created_date, a.sedetailtid,
        a.tlid, a.brid, a.brokerid, a.feeamt, a.fee_discount, a.tax_esop,
        a.tax_otc, a.vat, a.aprroveby, a.approvedate, a.rejectby,
        a.rejectdate, a.rejectdes, a.yield, a.real_exec_qtty,
        a.real_cancel_qtty, a.ho_approve,a.own_qtty, a.AGENCYCODE
   FROM ts_odmast a
   UNION ALL 
   SELECT b.txdate busdate, b.orderid, b.odtranid, b.txnum, b.txdate, b.expdate,
          b.txtime, b.cifno, b.afacctno, b.productid, b.symbol, b.seacctid,
          b.side, b.norp, b.via, b.status, b.clearday, b.ref_orderid,
          b.order_qtty, b.order_price, b.remain_qtty, b.exec_qtty,
          b.exec_price, b.exec_amt, b.cancel_qtty, b.adjust_qtty,
          b.reject_qtty, b.secured_amt, b.release_amt, b.txdesc, b.deleted,
          b.num01, b.num02, b.num03, b.char01, b.char02, b.char03,
          b.odsmart, b.activeview, b.ipaddress, b.order_type, b.price_type,
          b.interest_rate, b.created_by, b.created_date, b.sedetailtid,
          b.tlid, b.brid, b.brokerid, b.feeamt, b.fee_discount, b.tax_esop,
          b.tax_otc, b.vat, b.aprroveby, b.approvedate, b.rejectby,
          b.rejectdate, b.rejectdes, b.yield, b.real_exec_qtty,
          b.real_cancel_qtty, b.ho_approve,b.own_qtty,b.AGENCYCODE
     FROM ts_odmast_hist b
;
