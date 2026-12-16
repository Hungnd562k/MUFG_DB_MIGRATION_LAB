CREATE OR REPLACE PROCEDURE                             batch_tranfer_fee ( P_DATE VARCHAR2, ERR OUT NUMBER )
IS

    v_lrate     number;
    V_ABC NUMBER;
BEGIN
    INSERT INTO fee_tranfer (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,TLID,CHKID,OVRSTS,
        ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,DELETED,CREATED_BY,CREATED_DATE,BANKACCTNO,TXDESC,BRID,secid)
    select FEE_TRANFER_SEQ.NEXTVAL,txdate,FEE_TRANFER_TXNUM_SEQ.NEXTVAL,TLTXCD,busdate,1,1,1,0,
        '002',AFACCTID,QUANTITY,AMOUNT,AMOUNT,lrate,AFACCTNO,0,TRUNC(SYSDATE),TRUNC(SYSDATE),BANKACCTNO,'Phi chuyen khoan CK',BRID,secid
        from (
        SELECT TO_DATE(P_DATE,'DD/MM/YYYY') txdate,'6801' TLTXCD,TO_DATE(P_DATE,'DD/MM/YYYY') busdate ,1,1,1,0,
        '002',AFACCTID, AFACCTNO, SEACCTID,SECID,0 CLEARDAY,QUANTITY, SYMBOL ,
          amount, BANKACCTNO,lrate,BRID FROM
        (SELECT t.afacctid, t.afacctno, t.seacctid, t.secid, t.symbol,T.quantity ,ir.lrate , CF.brid,
        IR.maxval, IR.minval,
        CASE WHEN round(lrate / 10 * T.quantity) >= maxval THEN
            maxval
        WHEN round(lrate / 10 * T.quantity) <= MINVAL THEN
            minval
        ELSE
            round(lrate / 10 * T.quantity)
        END  amount,a.cashaccount BANKACCTNO
        FROM VIEW_FEE_TRANFER  T, AFMAST A, ICCFTYPE IC,ICCFRULES IR, CFMAST CF, ICCFMAP IP
        WHERE IC.deleted = 0 AND  IR.deleted = 0 AND A.deleted = 0 AND CF.deleted = 0  AND IP.deleted = 0
        AND T.afacctid  = A.afacctid AND A.iccfid = IC.iccfid
        AND A.cifno = CF.cifno and IP.iccfid = IC.iccfid AND IP.icrulecd = IR.icrulecd
        AND IR.ICCFTYPE = '002' AND IR.RULETYPE = 'L' ));

    COMMIT;
END;
/
