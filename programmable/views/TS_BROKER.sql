CREATE OR REPLACE FORCE VIEW "TS_BROKER" AS
SELECT id, staff_code, staff_name, position, branch_code,
       area_code, phone, email, fax, account_payment,
       idtype, idcode, tax_code, username, password, status,
       actype, firmno, tokenid, is_active, createby,
       createdate, modifiedby, modifieddate, deleted,
       bankcode, branch_bank, department,  changepass,
       brokerfeeid, month_revenue ,BROKER_MAN, broker_auth
  FROM useronline a WHERE  deleted =0
;
