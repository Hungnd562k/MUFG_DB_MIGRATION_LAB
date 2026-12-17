CREATE OR REPLACE FUNCTION               func_get_trantype
        (
         pEXORDERID VARCHAR
        )
        RETURN  VARCHAR IS

      V_RESULT VARCHAR(10):='TC';
      V_CHECK                    NUMBER :=0;
BEGIN

     select COUNT(1) INTO V_CHECK FROM view_ts_iod A
     left join ts_cf_bond_owner TSBUY on TSBUY.TS_SEACCTID = (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
     left join ts_cf_bond_owner TSSELL on TSSELL.TS_SEACCTID = ( CASE WHEN A.SIDE ='S' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
     left join securities ON securities.symbol=A.SYMBOL
     left join issuers ON securities.issuerid=issuers.issuerid
     left join CFMAST ON issuers.issuerid = CFMAST.issuerid and CFMAST.ciftype='009'
     where TSSELL.cifno=CFMAST.cifno
     AND A.exorderid= pEXORDERID;
    IF (V_CHECK>0) THEN
        V_RESULT:='SC';
    else
        select COUNT(1) INTO V_CHECK FROM view_ts_iod A
        --left join ts_cf_bond_owner TSBUY on TSBUY.TS_SEACCTID = (CASE WHEN A.SIDE ='B' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
        inner join ts_cf_bond_owner TSSELL on TSSELL.TS_SEACCTID = ( CASE WHEN A.SIDE ='S' THEN  A.SEACCTID ELSE A.REF_SEACCTID END)
        inner join securities ON securities.symbol=A.SYMBOL
        inner join ts_product_symbol on A.SYMBOL=ts_product_symbol.symbol and ( CASE WHEN A.SIDE ='S' THEN  A.REF_PRODUCT_ID ELSE A.product_id END)=ts_product_symbol.productid
        and TSSELL.cifno= ts_product_symbol.cifno
         where  A.exorderid= pEXORDERID;

        if (V_CHECK>0) then
            V_RESULT:='TCX';
        end if;

    end if;
    RETURN V_RESULT;
EXCEPTION  WHEN OTHERS  THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RETURN 'SC' ;
END;
/
