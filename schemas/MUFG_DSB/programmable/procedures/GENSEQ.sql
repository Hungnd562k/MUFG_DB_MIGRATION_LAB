CREATE OR REPLACE PROCEDURE                             genseq

IS
 V_SQL VARCHAR2(4000):='';
 V_CHECK NUMBER:=0;
 V_SEQNAME VARCHAR2(50):='';
BEGIN

    FOR ITEM IN (
        select distinct securities.symbol  from ts_cf_bond_owner A
        INNER JOIN ts_semast B ON A.ts_seacctid = B.ts_seacctid
        INNER JOIN securities ON B.symbol=securities.symbol
         where --owncode like 'TNR.B00%' AND
          A.STATUS='A'
    )
    LOOP
        V_CHECK:=0;
        V_SEQNAME:= SUBSTR('SEQ_BOND_OWNER_' || REPLACE(REPLACE( REPLACE(REPLACE(REPLACE(ITEM.SYMBOL,'.',''),'-',''),' ',''),'/',''),'\','') , 0,30);
        SELECT count(*) INTO V_CHECK FROM user_sequences WHERE sequence_name =V_SEQNAME;
        IF (V_CHECK=0) THEN
            V_SQL:='CREATE SEQUENCE '||  V_SEQNAME||' INCREMENT BY 1
              START WITH 1
              MINVALUE 1
              MAXVALUE 9999999999999999999999999999
              NOCYCLE
              NOORDER
              CACHE 20
              NOKEEP
              GLOBAL';
              EXECUTE IMMEDIATE V_SQL;

      END IF;
      V_SQL:='';
    END LOOP;

END;
/
