CREATE OR REPLACE FORCE VIEW "V_BANK_ACCT" AS
select distinct bankaccount from cimast where LENGTH(TRIM(bankaccount))  > 0
and  isnumber(bankaccount)>0
;
