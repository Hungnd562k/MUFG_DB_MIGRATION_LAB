CREATE OR REPLACE PROCEDURE                             caculator_costprice_od
(p_afacctid number,
 p_secid NUMBER,
 p_seacctid number,
 p_orderid number
)
   IS
   V_COSTPRICE NUMBER;
   V_QTTY NUMBER;
   V_AMOUNT NUMBER;
   pdate DATE;
   V_GLTYPE NUMBER;
   v_EXECQTTY number;
   v_EXECAMT number;

-- TINH GIA VON DANH CHO GIAO DICH LENH

BEGIN
--    SELECT TO_DATE(PARAMVALUE'DD/MM/YYYY') CURRDATE INTO pdate FROM sysparams WHERE paramgrp = 'SYSTEM' and paramname = 'BUSDATE';
BEGIN
    SELECT (NVL(TRADEQTTY,0) + NVL(MORTAGEQTTY,0) + NVL(BLOCKEDQTTY,0) + NVL(TRANSFERQTTY,0) + NVL(CAQTTY,0) + NVL(NETTINGQTTY,0) + NVL(RECEIVINGQTTY,0) + NVL(CA_QTTY_TMP,0)) QTTY,
    ((NVL(TRADEQTTY,0) + NVL(MORTAGEQTTY,0) + NVL(BLOCKEDQTTY,0) + NVL(TRANSFERQTTY,0) + NVL(CAQTTY,0) + NVL(NETTINGQTTY,0) + NVL(RECEIVINGQTTY,0) + NVL(CA_QTTY_TMP,0)) * COST_PRICE) AMOUNT
    into v_QTTY, V_AMOUNT FROM SEMAST
    WHERE AFACCTID = p_afacctid AND SECID = p_secid AND SEACCTID = p_seacctid;
-- KIEM TRA LOAI HINH TINH GIA VON CUA KHACH HANG
EXCEPTION
WHEN OTHERS THEN
    V_AMOUNT :=0;
    v_QTTY :=0;
END ;

    SELECT NVL(GLTYPE,0) INTO V_GLTYPE FROM AFMAST WHERE AFACCTID = p_afacctid;

    IF V_GLTYPE = 1 THEN --  GIA TRI MUA
        select nvl(execqtty,0) execqtty, nvl(execamt,0) execamt into v_EXECQTTY,v_EXECAMT from odmast
        where orderid = p_orderid and afacctid = p_afacctid and odtype = 'B';
    ELSIF V_GLTYPE = 2 THEN -- GIA TRI MUA + PHI MOI GIOI
        select nvl(execqtty,0) execqtty, (nvl(execamt,0) + nvl(feeacr,0)) execamt into v_EXECQTTY,v_EXECAMT from odmast
        where orderid = p_orderid and afacctid = p_afacctid and odtype = 'B' ;
    ELSIF V_GLTYPE = 3 THEN -- GIA TRI MUA + PHI MOI GIOI + PHI XLHS
        select nvl(execqtty,0) execqtty, (nvl(execamt,0) + nvl(feeacr,0) + nvl(FEERECORD,0)) execamt into v_EXECQTTY,v_EXECAMT from odmast
        where orderid = p_orderid and afacctid = p_afacctid and odtype = 'B' ;
    ELSE
        v_EXECQTTY :=0;
        v_EXECAMT :=0;
    END IF;
    if  nvl(v_QTTY,0) + nvl(v_EXECQTTY,0) > 0 then
        V_COSTPRICE := ROUND((V_AMOUNT + nvl(v_EXECAMT,0)) / (nvl(v_QTTY,0) + nvl(v_EXECQTTY,0)),10);
        UPDATE SEMAST SET cost_price = V_COSTPRICE  WHERE AFACCTID = p_afacctid AND SECID = p_secid AND SEACCTID = p_seacctid ;
    else
        V_COSTPRICE :=0;
    end if;


COMMIT;
EXCEPTION
 WHEN OTHERS THEN
   -- dbms_output.put_line('');
            Rollback;
           Return;
END;
/
