CREATE OR REPLACE FORCE VIEW "V_INTEREST_CATRAN" AS
select "TRANID","CAID","TXDATE","TXNUM","TLTXCD","BUSDATE","TLID","CHKID","AFACCTNO","AFACCTID","SYMBOL","EXERIGHTQTTY","AMOUNT","INTEREST_AMOUNT","PRINCIPAL_AMOUNT","OWNCODE","TXDESC","DELETED","CREATED_BY","CREATED_DATE","MODIFIED_BY","MODIFIED_DATE","PAYTAX","TAX_AMOUNT","STATUS","REFTRANID","TS_SEACCTID","PAYMONEY","PRINCIPAL_EXERIGHTQTTY","KEEPINGQTTY","EDIT_AMT" from ( 
  SELECT a.tranid, a.caid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.tlid,
         a.chkid, a.afacctno, a.afacctid, a.symbol, a.exerightqtty,
         a.amount, a.interest_amount, a.principal_amount, a.owncode,
         a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
         a.modified_date, a.paytax, a.tax_amount, a.status, a.reftranid,
         a.ts_seacctid, a.paymoney, a.principal_exerightqtty,
         a.keepingqtty, a.edit_amt
    FROM ts_interest_catran a
    union 
      SELECT a.tranid, a.caid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.tlid,
         a.chkid, a.afacctno, a.afacctid, a.symbol, a.exerightqtty,
         a.amount, a.interest_amount, a.principal_amount, a.owncode,
         a.txdesc, a.deleted, a.created_by, a.created_date, a.modified_by,
         a.modified_date, a.paytax, a.tax_amount, a.status, a.reftranid,
         a.ts_seacctid, a.paymoney, a.principal_exerightqtty,
         a.keepingqtty, a.edit_amt
    FROM ts_interest_catran_hist a )
;
