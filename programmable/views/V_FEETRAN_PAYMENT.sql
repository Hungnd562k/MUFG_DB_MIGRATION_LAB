CREATE OR REPLACE FORCE VIEW "V_FEETRAN_PAYMENT" AS
SELECT a.tranid, a.txdate, a.afacctno, a.bankaccount, a.status,
       a.feetranid, a.reftable, a.tltxcd, SUBSTR(A.ICCFTYPE, 0, 3)  iccftype, a.chargecode,
       a.currency, a.fromdate, a.todate, a.amount, a.vat_amount,
       a.created_date, a.created_by, a.modified_date, a.modified_by,
       a.approve_by, a.approved_date, a.txdesc, a.char01, a.char02,
       a.char03, a.num01, a.num02, a.num03, a.deleted, a.payfeetype,
       a.num04, a.num05, a.num06, a.num07, a.num08, a.num09, a.num10
  FROM feetran_payment a
UNION ALL 
SELECT a.tranid, a.txdate, a.afacctno, a.bankaccount, a.status,
       a.feetranid, a.reftable, a.tltxcd, SUBSTR(A.ICCFTYPE, 0, 3)  iccftype, a.chargecode,
       a.currency, a.fromdate, a.todate, a.amount, a.vat_amount,
       a.created_date, a.created_by, a.modified_date, a.modified_by,
       a.approve_by, a.approved_date, a.txdesc, a.char01, a.char02,
       a.char03, a.num01, a.num02, a.num03, a.deleted, a.payfeetype,
       a.num04, a.num05, a.num06, a.num07, a.num08, a.num09, a.num10
  FROM feetran_payment_hist a
;
