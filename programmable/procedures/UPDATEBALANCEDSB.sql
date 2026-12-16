CREATE OR REPLACE PROCEDURE                             updatebalancedsb
  ( p_tk IN varchar, p_val in Number,  p_type IN number)
IS
-- HuynhDt
-- 27 - Jan -2015
    v_Verified varchar2(4);
    v_parentid varchar(32);
   -- Declare program variables as shown above
BEGIN
if p_tk = '' then
  return;
end if;
if p_tk<>'' then
  v_parentid := substr(p_tk,1,10);
end if;

update cimast t set t.tradeamt=p_val
 where t.afacctid  in(select afacctid from afmast where afacctno =trim(p_tk)) ;
-- update tk cap 1
update cimast t set t.tradeamt=(
 select sum(t.tradeamt) from cimast t where t.afacctid in(select afacctid from afmast where afacctno like trim(p_tk)||'%'
 and t.afacctid not in (select min(afacctid) afacctid from afmast where afacctno like trim(p_tk)||'%')
 ))
 where t.afacctid in (select min(afacctid) afacctid from afmast where afacctno like trim(p_tk)||'%');

COMMIT;
EXCEPTION
   WHEN OTHERS THEN
       BEGIN
            RAISE;
            RETURN;
       END;

END;
/
