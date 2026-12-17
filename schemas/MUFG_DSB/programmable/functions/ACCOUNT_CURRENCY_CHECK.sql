CREATE OR REPLACE FUNCTION               account_currency_check(p_afacctno IN VARCHAR2)
   RETURN VARCHAR2
IS
   v_currency VARCHAR2(20);
BEGIN
    SELECT DISTINCT api.currency INTO v_currency 
    FROM afmast a 
    INNER JOIN api_account_balance api ON api.accountnumber = NVL(a.fee_bankaccount, a.cashaccount)
    WHERE a.deleted = 0 AND a.status = 2 AND a.AFACCTNO = p_afacctno;
   RETURN v_currency;
END;
/
