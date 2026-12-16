CREATE OR REPLACE PROCEDURE                             check_dest_se_history
  ( p_TranID IN NUMBER,
    p_date IN varchar)
IS
-- HAINN


    v_date  DATE;
    t_date  DATE;
    c_date  DATE;
    v_count number;
    p_SEACCTID number;
    v_TLTXCD varchar2(4);
   -- Declare program variables as shown above
BEGIN
t_date := TO_DATE(p_date,'DD/MM/RRRR');
select to_date(paramvalue,'DD/MM/RRRR') into c_date  from sysparams where paramname = 'BUSDATE' and paramgrp = 'SYSTEM';
select CO_SEACCTID, TLTXCD into p_SEACCTID, v_TLTXCD from setran where tranid = p_TranID and BUSDATE = to_date(p_date,'DD/MM/RRRR');
begin 
select min(HISTDATE) INTO v_date from (
SELECT to_date(HISTDATE,'DD/MM/RRRR') HISTDATE
FROM SEMAST_HIST
WHERE SEACCTID = p_SEACCTID 
union all
select to_date(paramvalue,'DD/MM/RRRR') HISTDATE  from sysparams where paramname = 'BUSDATE' and paramgrp = 'SYSTEM'
) ;
--where HISTDATE >= p_date;
if v_date = '' then 
    V_DATE := c_date;
end if ;

EXCEPTION    
    when others then
        V_DATE := c_date;
end;
-- SET TRANSACTION READ WRITE;
WHILE (t_date < v_date) AND (t_date <> c_date) LOOP
    BEGIN
    -- kiem tra xem co ban ghi hay khong 
    select count(1) into v_count from SEMAST_HIST where SEACCTID = p_SEACCTID and histdate = to_date (t_date,'DD/MM/RRRR');
    if v_count = 0 then 
-- insert tai khoan cap 1 
        INSERT INTO SEMAST_HIST
        (HISTDATE, SEACCTID, AFACCTID, SECID, STATUS, TRADEQTTY, RESTRICTEDQTTY,
        VOTINGREFQTTY, DIVIDENDREFQTTY, RETURNREFQTTY,OTHERREFQTTY, MORTAGEQTTY, BLOCKEDQTTY, SECUREDQTTY,
        WITHDRAWQTTY, DEPOSITQTTY, TRANSFERQTTY, CAQTTY,LISTINGQTTY, RELISTINGQTTY, NETTINGQTTY, RECEIVINGQTTY,
        LOANQTTY, CUSTODYQTTY, KEEPINGQTTY, ASSETVALUE)
        SELECT to_date(t_date,'DD/MM/RRRR'), CO_SEACCTID, CO_AFACCTID, SECID, 'A',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        from SETRAN WHERE TRANID = p_TranID ;
-- insert tai khoan cap 2         
        INSERT INTO SEMAST_HIST
        (HISTDATE, SEACCTID, AFACCTID, SECID, STATUS, TRADEQTTY, RESTRICTEDQTTY,
        VOTINGREFQTTY, DIVIDENDREFQTTY, RETURNREFQTTY,OTHERREFQTTY, MORTAGEQTTY, BLOCKEDQTTY, SECUREDQTTY,
        WITHDRAWQTTY, DEPOSITQTTY, TRANSFERQTTY, CAQTTY,LISTINGQTTY, RELISTINGQTTY, NETTINGQTTY, RECEIVINGQTTY,
        LOANQTTY, CUSTODYQTTY, KEEPINGQTTY, ASSETVALUE)
        SELECT to_date(t_date,'DD/MM/RRRR'), CO_SEACCTID, CO_AFACCTID, SECID, 'A',0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
        from SETRANdtl WHERE TRANID = p_TranID ;
        t_date := to_date(t_date,'DD/MM/RRRR') + 1;
        end if;        

    END;
END LOOP;
   
COMMIT;
EXCEPTION
   WHEN OTHERS THEN
       BEGIN
            RAISE;
            RETURN;
       END;

END;
/
