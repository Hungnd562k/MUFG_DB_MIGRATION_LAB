CREATE OR REPLACE PROCEDURE                             caculator_costprice_se
(p_afacctid number,
 p_secid NUMBER,
 p_seacctid number,
 p_qtty NUMBER,
 p_price NUMBER
)
   IS

   V_COSTPRICE NUMBER;
   V_QTTY NUMBER;
   V_AMOUNT NUMBER;
   pdate DATE;
   V_GLTYPE NUMBER;

        --CURSOR C_AFACCTNO(Pdate date) IS
-- TINH GIA VON DANH CHO CAC GIAO DICH LUU KY


BEGIN
--    SELECT TO_DATE(PARAMVALUE'DD/MM/YYYY') CURRDATE INTO pdate FROM sysparams WHERE paramgrp = 'SYSTEM' and paramname = 'BUSDATE';
BEGIN
    SELECT (NVL(TRADEQTTY,0) + NVL(MORTAGEQTTY,0) + NVL(BLOCKEDQTTY,0) + NVL(TRANSFERQTTY,0) + NVL(CAQTTY,0) + NVL(NETTINGQTTY,0) + NVL(RECEIVINGQTTY,0) + NVL(CA_QTTY_TMP,0)) QTTY,
    ((NVL(TRADEQTTY,0) + NVL(MORTAGEQTTY,0) + NVL(BLOCKEDQTTY,0) + NVL(TRANSFERQTTY,0) + NVL(CAQTTY,0) + NVL(NETTINGQTTY,0) + NVL(RECEIVINGQTTY,0) + NVL(CA_QTTY_TMP,0)) * COST_PRICE) AMOUNT
    into v_QTTY, V_AMOUNT FROM SEMAST
    WHERE AFACCTID = p_afacctid AND SECID = p_secid AND SEACCTID = p_seacctid;
EXCEPTION
WHEN OTHERS THEN
    V_AMOUNT :=0;
    v_QTTY :=0;
END ;
    if  nvl(v_QTTY,0) + nvl(p_qtty,0) > 0 then
        V_COSTPRICE := ROUND((V_AMOUNT + (nvl(p_qtty,0) * nvl(p_price,0))) / (nvl(v_QTTY,0) + nvl(p_qtty,0)),10);
    else
        V_COSTPRICE :=0;
    end if;
    UPDATE SEMAST SET cost_price = V_COSTPRICE,BEGIN_COST_PRICE = V_COSTPRICE   WHERE AFACCTID = p_afacctid AND SECID = p_secid AND SEACCTID = p_seacctid ;

COMMIT;
EXCEPTION
    WHEN OTHERS THEN

            Rollback;
            Return;

END;
/
