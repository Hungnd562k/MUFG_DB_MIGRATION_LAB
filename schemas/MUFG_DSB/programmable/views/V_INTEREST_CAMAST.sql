CREATE OR REPLACE FORCE VIEW "V_INTEREST_CAMAST" AS
select "CAID","CACODE","CATYPE","CANAME","SYMBOL","STARTDATE","ENDDATE","SETTLEDATE","REALSETTLEDATE","REPORTDATE","RESETDATE","DAYOFPRID","BASICRATE","MARGINRATE","REALRATE","ROUNDTYPE","ROUNDNUMBER","AMOUNT","STATUS","NOTES","DELETED","CREATED_BY","CREATED_DATE","MODIFIED_BY","MODIFIED_DATE","INTEREST_AMOUNT","PRINCIPAL_AMOUNT" from (
SELECT a.caid, a.cacode, a.catype, a.caname, a.symbol, a.startdate,
       a.enddate, a.settledate, a.realsettledate, a.reportdate,
       a.resetdate, a.dayofprid, a.basicrate, a.marginrate, a.realrate,
       a.roundtype, a.roundnumber, a.amount, a.status, a.notes,
       a.deleted, a.created_by, a.created_date, a.modified_by,
       a.modified_date, a.interest_amount, a.principal_amount
  FROM ts_interest_camast a
  union 
SELECT a.caid, a.cacode, a.catype, a.caname, a.symbol, a.startdate,
       a.enddate, a.settledate, a.realsettledate, a.reportdate,
       a.resetdate, a.dayofprid, a.basicrate, a.marginrate, a.realrate,
       a.roundtype, a.roundnumber, a.amount, a.status, a.notes,
       a.deleted, a.created_by, a.created_date, a.modified_by,
       a.modified_date, a.interest_amount, a.principal_amount
  FROM ts_interest_camast_hist a )
;
