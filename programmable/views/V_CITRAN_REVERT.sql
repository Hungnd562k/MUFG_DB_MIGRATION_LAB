CREATE OR REPLACE FORCE VIEW "V_CITRAN_REVERT" AS
SELECT "TXNUM","TLTXCD","TLTXCD_DESC","SECID","SYMBOL","TXDATE","BUSDATE","AFACCTNO","QUANTITY","AMOUNT","TLTXCD_REF" FROM (
    -- thanh toan tien mua 
  SELECT STSCHDID txnum, t.tltxcd tltxcd,t.vn_txdesc tltxcd_desc,SECID,SYMBOL, TXDATE, SETTLEDATE busdate, AFACCTNO, QUANTITY, AMOUNT, '4455' as TLTXCD_REF
   FROM STSCHD a, tltx t where a.SETTLETYPE = 'SM' and a.status = 'C' and a.deleted = 0 and t.tltxcd = '4500'
  
    -- nhập rút kho
   union all  
   (
         SELECT TRANID txnum, 
        ( Case when s.TLTXCD = '2291' then '4507'  
                when s.TLTXCD = '2295' then '4508' END 
         ) as  TLTXCD ,t.vn_txdesc tltxcd_desc, SECID,SYMBOL,TXDATE, BUSDATE busdate, AFACCTNO, QUANTITY, AMOUNT,s.TLTXCD as TLTXCD_REF 
        FROM setran s,tltx t where s.TLTXCD in ('2291','2295')  and s.deleted = 0 and s.status = 2  and t.tltxcd = s.TLTXCD
      and ( ( s.TLTXCD  = '2291' and nvl(s.UP_DEPOSITORY, 'N') = 'Y')  or  ( s.TLTXCD  = '2295' and nvl(s.DOW_DEPOSITORY , 'N') = 'Y') )  
        union all
        SELECT TRANID txnum, 
        ( Case when a.TLTXCD = '2291' then '4507'  
                when a.TLTXCD = '2295' then '4508' END 
         ) as TLTXCD ,t.vn_txdesc tltxcd_desc,SECID,SYMBOL, TXDATE, BUSDATE busdate, AFACCTNO, QUANTITY, AMOUNT,a.TLTXCD as TLTXCD_REF 
        FROM setrana a,tltx t  where a.TLTXCD in  ('2291','2295')  and a.deleted = 0 and a.status = 2  and t.tltxcd = a.TLTXCD
           and ( ( A.TLTXCD  = '2291' and nvl(A.UP_DEPOSITORY, 'N') = 'Y')  or  ( A.TLTXCD  = '2295' and nvl(A.DOW_DEPOSITORY , 'N') = 'Y') )  
        
   )
    -- tăng giảm ck 
    union all
    ( 
    SELECT  TRANID txnum, 
        ( Case when a.TLTXCD = '3304' then '4504' 
        when a.TLTXCD = '3306' then '4505' 
        when a.TLTXCD = '2294' then '4506'
        when a.TLTXCD = '2205' then '4509'
        when a.TLTXCD = '2227' then '4510'
        when a.TLTXCD = '2228' then '4511'
        when a.TLTXCD = '2213' then '4512'
        when a.TLTXCD = '2226' then '4513'
        when a.TLTXCD = '2223' then '4514'
          END) as TLTXCD ,
          (case when t.TLTXCD = '2294' and a.txtype in (10,12,13,14,15,17) then 'Giao dịch tăng số dư OTC' when t.TLTXCD = '2294' and a.txtype in (11,16,18,19) then 'Giao dịch giảm số dư OTC'
                else t.vn_txdesc
          end) as tltxcd_desc,
         SECID,SYMBOL, TXDATE, BUSDATE busdate, AFACCTNO, QUANTITY, AMOUNT,a.TLTXCD as TLTXCD_REF 
       FROM setran  a,tltx t  where a.TLTXCD in ('3304','3306','2294','2205','2227','2228','2213','2226','2223') and a.deleted = 0 and a.status = 2  and t.tltxcd = a.TLTXCD
        union all
        SELECT TRANID txnum, 
        ( Case when a.TLTXCD = '3304' then '4504' 
        when a.TLTXCD = '3306' then '4505' 
        when a.TLTXCD = '2294' then '4506'
        when a.TLTXCD = '2205' then '4509'
        when a.TLTXCD = '2227' then '4510'
        when a.TLTXCD = '2228' then '4511'
        when a.TLTXCD = '2213' then '4512'
        when a.TLTXCD = '2226' then '4513'
        when a.TLTXCD = '2223' then '4514'
          END) as TLTXCD ,
          (case when t.TLTXCD = '2294' and a.txtype in (10,12,13,14,15,17) then 'Giao dịch tăng số dư OTC' when t.TLTXCD = '2294' and a.txtype in (11,16,18,19) then 'Giao dịch giảm số dư OTC'
                else t.vn_txdesc
          end) as tltxcd_desc,
         SECID,SYMBOL, TXDATE, BUSDATE busdate, AFACCTNO, QUANTITY, AMOUNT,a.TLTXCD as TLTXCD_REF 
        FROM setrana a,tltx t  where a.TLTXCD in ('3304','3306','2294','2205','2227','2228','2213','2226','2223') and a.deleted = 0 and a.status = 2  and t.tltxcd = a.TLTXCD
    )
 )T WHERE 0=0
;
