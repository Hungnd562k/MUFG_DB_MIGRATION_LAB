CREATE OR REPLACE TRIGGER "MUFG_DSB"."CIMAST_TRG_WRITE_TLLOGTRAN" 
 BEFORE
  INSERT OR UPDATE
 ON cimast
REFERENCING NEW AS NEW OLD AS OLD
 FOR EACH ROW
BEGIN

proc_write_cimast_logtran(:NEW.afacctid,:NEW.TRADEAMT, :OLD.TRADEAMT, 
                            :NEW.BLOCKAMT,       :OLD.BLOCKAMT, 
                            :NEW.SECUREDAMT,     :OLD.SECUREDAMT, 
                            :NEW.RECEIVEAMT,     :OLD.RECEIVEAMT,
                            :NEW.NETTINGAMT,     :OLD.NETTINGAMT,
                            :NEW.ODRBLOCKAMT,    :OLD.ODRBLOCKAMT,
                            :NEW.ODOLBLOCKAMT,   :OLD.ODOLBLOCKAMT,
                            :NEW.BUYSEC_BLOCKAMT,:OLD.BUYSEC_BLOCKAMT,
                            :NEW.MORTAGEVALUE ,   :OLD.MORTAGEVALUE);

EXCEPTION WHEN OTHERS THEN
NULL;
END;
/
