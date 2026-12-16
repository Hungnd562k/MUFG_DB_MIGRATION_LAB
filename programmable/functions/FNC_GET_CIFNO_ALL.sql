CREATE OR REPLACE FUNCTION               fnc_get_cifno_all
    ( p_tlid IN varchar2)
    RETURN  obj_cfmast_tab IS
    v_tab obj_cfmast_tab := obj_cfmast_tab();
    n number := 0 ;
BEGIN
   null ;
   --doan nay lay theo cac tai khoan duoc phan quyen
   for vrow in (
   select cf.CIFNO from
(SELECT * FROM useronline connect by prior upper(staff_code) = upper(broker_man) and deleted =0 ) BR, cfmast cf
where cf.brokerid = br.id and cf.status = 'A'


) loop
 v_tab.extend;
 n := n + 1;
 --pkg_log.LOGMSG(vrow.CIFNO);
  v_tab(n) := obj_cfmast(vrow.CIFNO );
end loop;
   --doan nay lay theo cac tai khoan thuoc quyen so huu neu tai khoan dang nhap la loai customer
    RETURN v_tab ;
EXCEPTION
   WHEN others THEN
      return v_tab ;
END;
/
