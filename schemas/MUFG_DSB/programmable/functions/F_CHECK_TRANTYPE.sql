CREATE OR REPLACE FUNCTION               f_check_trantype
  ( P_EXORDERID   IN  VARCHAR2)
  RETURN  number IS
V_CHECK NUMBER;
BEGIN

     select COUNT(1) INTO V_CHECK  FROM vi_ts_iod A     
     left join ts_cf_bond_owner TSBUY on TSBUY.TS_SEACCTID = (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
     left join ts_cf_bond_owner TSSELL on TSSELL.TS_SEACCTID = ( CASE WHEN A.SIDE ='S' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
     left join securities ON securities.symbol=A.SYMBOL
     left join issuers ON securities.issuerid=issuers.issuerid
     left join CFMAST ON issuers.issuerid = CFMAST.issuerid and CFMAST.ciftype='009'
     where TSSELL.cifno=CFMAST.cifno
     and A.exorderid=P_EXORDERID;
     
     RETURN V_CHECK;
     
EXCEPTION
   WHEN others THEN
       return 0 ;
END;




-- End of DDL Script for Function DSB_TRAINING.F_GET_BUSDATE
/
