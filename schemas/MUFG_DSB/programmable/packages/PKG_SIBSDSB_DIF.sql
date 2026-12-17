CREATE OR REPLACE package                             pkg_sibsdsb_dif is

procedure  UpdateSIBS_DSB (Stock nvarchar2,Amt NUMBER);
end PKG_SIBSDSB_DIF;
/

CREATE OR REPLACE package body                             pkg_sibsdsb_dif is
procedure UpdateSIBS_DSB
(Stock nvarchar2,Amt NUMBER) is
begin
  -- Created on 7/9/2015 by HUYNH_DT 
--declare 
  -- Local variables here
 -- code nvarchar2(20):='BIDB500068';
--  amt numeric(18,0):=2050000000;
--begin
  -- Test statements here
IF(trim(Stock)='') then 
  return;
end if;
-- backup
insert into cimast_bk(datelog,ciacctid, afacctid, ccycd, opndate, clsdate, dormdate, lastdate, tradeamt, blockamt, securedamt, nettingamt, receiveamt, caamt, aamt, loanamt, trustedamt, cramt, dramt, avgbal, bankaccount, bankbal, bankholdbal, deleted, created_by, created_date, modified_by, modified_date, odrblockamt, sibssyn, odolblockamt) 
select sysdate,ciacctid, afacctid, ccycd, opndate, clsdate, dormdate, lastdate, tradeamt, blockamt, securedamt, nettingamt, receiveamt, caamt, aamt, loanamt, trustedamt, cramt, dramt, avgbal, bankaccount, bankbal, bankholdbal, deleted, created_by, created_date, modified_by, modified_date, odrblockamt, sibssyn, odolblockamt 
from cimast where afacctid =
(select afacctid from cimast t where t.afacctid  in(select afacctid from afmast where afacctno =trim(Stock)) );
-- update db
update cimast a set a.tradeamt=a.tradeamt+Amt
  --,a.securedamt=a.securedamt+1853880
where afacctid =
(select afacctid from cimast t where t.afacctid  in(select afacctid from afmast where afacctno =trim(Stock)) );
-- bk
-- tk cap 2
if(length(trim(Stock))=10) then
commit;
return;
end if;

insert into cimast_bk(datelog,ciacctid, afacctid, ccycd, opndate, clsdate, dormdate, lastdate, tradeamt, blockamt, securedamt, nettingamt, receiveamt, caamt, aamt, loanamt, trustedamt, cramt, dramt, avgbal, bankaccount, bankbal, bankholdbal, deleted, created_by, created_date, modified_by, modified_date, odrblockamt, sibssyn, odolblockamt) 
select sysdate,ciacctid, afacctid, ccycd, opndate, clsdate, dormdate, lastdate, tradeamt, blockamt, securedamt, nettingamt, receiveamt, caamt, aamt, loanamt, trustedamt, cramt, dramt, avgbal, bankaccount, bankbal, bankholdbal, deleted, created_by, created_date, modified_by, modified_date, odrblockamt, sibssyn, odolblockamt 
 from cimast where afacctid =
(select MIN(afacctid) from cimast t where t.afacctid  in(select afacctid from afmast where 
afacctno like substr(trim(Stock),1,10)||'%') );
-- update
update cimast a set a.tradeamt=a.tradeamt+Amt
--,a.securedamt=a.securedamt+amt
where afacctid =
(select MIN(afacctid) from cimast t where t.afacctid  in(select afacctid from afmast where 
afacctno like substr(trim(Stock),1,10)||'%') );
commit;
dbms_output.put_line('Update Successfull: '||trim(Stock)||', Amt: '|| to_number(Amt));
exception 
  when others
    then return;
--end;
end UpdateSIBS_DSB;
  
end PKG_SIBSDSB_DIF;
/
