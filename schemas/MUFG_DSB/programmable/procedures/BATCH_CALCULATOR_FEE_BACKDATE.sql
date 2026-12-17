CREATE OR REPLACE PROCEDURE                             batch_calculator_fee_backdate ( P_DATE VARCHAR2, ERR OUT NUMBER )
IS

    v_lrate     number;
    V_ABC NUMBER;
    t_date date;
    next_date date;

CURSOR  cur_trans_se_credit  is
(
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(ST.QUANTITY + ST.RESTRICTEDQTTY)QUANTITY,ST.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S,
   SETRANDTL ST
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD ='2227' AND STATUS = 2
    AND ST.TRANID = S.TRANID
    GROUP BY S.BUSDATE,ST.AFACCTID, (S.TXDATE - S.BUSDATE)
    UNION ALL
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(S.QUANTITY + S.RESTRICTEDQTTY)QUANTITY,S.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD ='2267' AND STATUS = 2
    GROUP BY S.BUSDATE,S.AFACCTID, (S.TXDATE - S.BUSDATE)
    UNION ALL
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(S.QUANTITY + S.RESTRICTEDQTTY)QUANTITY,S.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD ='2227' AND STATUS = 2 AND S.DETAIL ='N'
    GROUP BY S.BUSDATE,S.AFACCTID, (S.TXDATE - S.BUSDATE)
    );
    row_trans_se_credit  cur_trans_se_credit%ROWTYPE;

CURSOR  cur_trans_se_debit  is
(
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(ST.QUANTITY + ST.RESTRICTEDQTTY)QUANTITY,ST.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S,
   SETRANDTL ST
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD IN (2221,2224,2251,2211) AND S.STATUS = 3
    AND ST.TRANID = S.TRANID
    GROUP BY S.BUSDATE,ST.AFACCTID, (S.TXDATE - S.BUSDATE)
    UNION ALL
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(S.QUANTITY + S.RESTRICTEDQTTY)QUANTITY,S.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD ='2266' AND STATUS = 2
    GROUP BY S.BUSDATE,S.AFACCTID, (S.TXDATE - S.BUSDATE)
    UNION ALL
    SELECT MAX(S.TXDATE)TXDATE,MAX(S.SECID)SECID, S.BUSDATE,SUM(S.QUANTITY + S.RESTRICTEDQTTY)QUANTITY,S.AFACCTID, (S.TXDATE - S.BUSDATE) COUNTDAY FROM SETRAN S
    WHERE S.BUSDATE < S.TXDATE AND TO_DATE(S.TXDATE,'DD/MM/YYYY') = TO_DATE(t_date,'DD/MM/YYYY')
    AND S.TLTXCD IN (2221,2224,2251,2211) AND STATUS = 3 AND S.DETAIL='N'
    GROUP BY S.BUSDATE,S.AFACCTID, (S.TXDATE - S.BUSDATE)
    );
    row_trans_se_debit  cur_trans_se_debit%ROWTYPE;

BEGIN

 t_date := TO_DATE(P_DATE,'DD/MM/RRRR');
    select to_date(paramvalue,'DD/MM/RRRR') into next_date  from sysparams where paramname = 'NEXTDATE' and paramgrp = 'SYSTEM';
    if next_date - t_date > 1 then
        WHILE (t_date < next_date) AND (t_date <> next_date) LOOP
            BEGIN
            FOR row_trans_se_credit IN cur_trans_se_credit LOOP
   INSERT INTO fee_tranfer (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,TLID,CHKID,OVRSTS,
                    ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,DELETED,CREATED_BY,CREATED_DATE,SECID,BANKACCTNO,BRID)
   select FEE_TRANFER_SEQ.NEXTVAL,row_trans_se_credit.txdate,FEE_TRANFER_TXNUM_SEQ.NEXTVAL,'6802' TLTXCD,row_trans_se_credit.busdate,1,1,1,0,
                    '001',row_trans_se_credit.AFACCTID,row_trans_se_credit.QUANTITY,
   ROUND(row_trans_se_credit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_credit.COUNTDAY,10),
   ROUND(row_trans_se_credit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_credit.COUNTDAY,10),
                    IT.LRATE,A.AFACCTNO,0,TRUNC(SYSDATE),TRUNC(SYSDATE),SE.SECID,
                    (CASE WHEN NVL(A.FEAFACCTNO,0) = 0 OR LENGTH(A.FEAFACCTNO) <> 12  THEN A.CASHACCOUNT ELSE A.FEAFACCTNO END) BANKACCTNO,C.BRID
   FROM semast S, AFMAST A,CFMAST C,ICCFTYPE IC,ICCFMAP IM,ICCFRULES IR , iccftiers IT,
                (SELECT SECID, DECODE(S.TYPE,'001','S','002','S','B') STOCK_TYPE FROM SECURITIES S WHERE S.type IN ('001','011','013','021','002','022')) SE
                WHERE S.afacctid = A.afacctid AND S.deleted = 0 AND A.deleted = 0 and C.DELETED = 0 AND IT.deleted = 0
                AND IC.DELETED = 0 AND IM.deleted = 0 AND IR.deleted = 0
                AND  A.iccfid = ic.iccfid AND ic.iccfid = im.iccfid AND im.icrulecd = ir.icrulecd AND IR.ICCFTYPE = '001' AND IR.RULETYPE = 'L'
                AND A.CIFNO = C.CIFNO AND IT.icrulecd = IR.icrulecd AND S.secid = SE.secid AND IT.STOCK_TYPE = SE.STOCK_TYPE
                AND S.afacctid IN ( SELECT afacctid FROM afmast WHERE afacctid NOT IN ( SELECT afacctid FROM afmast
                WHERE ciftype = 003 AND dorc = 'C' AND aflevel = 1))
                AND S.AFACCTID = row_trans_se_credit.AFACCTID
                AND S.SECID = row_trans_se_credit.SECID
                AND S.SECID IN (SELECT SECID FROM SECURITIES WHERE TYPE IN ('001','002','011','002','022'));
   END LOOP;

   FOR row_trans_se_debit IN cur_trans_se_debit LOOP
   INSERT INTO fee_tranfer (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,TLID,CHKID,OVRSTS,
                    ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,DELETED,CREATED_BY,CREATED_DATE,SECID,BANKACCTNO,BRID)
   select FEE_TRANFER_SEQ.NEXTVAL,row_trans_se_debit.txdate,FEE_TRANFER_TXNUM_SEQ.NEXTVAL,'6802' TLTXCD,row_trans_se_debit.busdate,1,1,1,0,
                    '001',row_trans_se_debit.AFACCTID,row_trans_se_debit.QUANTITY,
   ROUND((0 - row_trans_se_debit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_debit.COUNTDAY),10),
   ROUND((0 - row_trans_se_debit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_debit.COUNTDAY),10),
                    IT.LRATE,A.AFACCTNO,0,TRUNC(SYSDATE),TRUNC(SYSDATE),SE.SECID,
                    (CASE WHEN NVL(A.FEAFACCTNO,0) = 0 OR LENGTH(A.FEAFACCTNO) <> 12  THEN A.CASHACCOUNT ELSE A.FEAFACCTNO END) BANKACCTNO,C.BRID
   FROM semast S, AFMAST A,CFMAST C,ICCFTYPE IC,ICCFMAP IM,ICCFRULES IR , iccftiers IT,
                (SELECT SECID, DECODE(S.TYPE,'001','S','002','S','B') STOCK_TYPE FROM SECURITIES S WHERE S.type IN ('001','011','013','021','002','022')) SE
                WHERE S.afacctid = A.afacctid AND S.deleted = 0 AND A.deleted = 0 and C.DELETED = 0 AND IT.deleted = 0
                AND IC.DELETED = 0 AND IM.deleted = 0 AND IR.deleted = 0
                AND  A.iccfid = ic.iccfid AND ic.iccfid = im.iccfid AND im.icrulecd = ir.icrulecd AND IR.ICCFTYPE = '001' AND IR.RULETYPE = 'L'
                AND A.CIFNO = C.CIFNO AND IT.icrulecd = IR.icrulecd AND S.secid = SE.secid AND IT.STOCK_TYPE = SE.STOCK_TYPE
                AND S.afacctid IN ( SELECT afacctid FROM afmast WHERE afacctid NOT IN ( SELECT afacctid FROM afmast
                WHERE ciftype = 003 AND dorc = 'C' AND aflevel = 1))
                AND S.AFACCTID = row_trans_se_debit.AFACCTID
                 AND S.SECID = row_trans_se_debit.SECID
                AND S.SECID IN (SELECT SECID FROM SECURITIES WHERE TYPE IN ('001','002','011','002','022'));
   END LOOP;
            END;
            t_date := to_date(t_date,'DD/MM/RRRR') + 1;
        END LOOP;
ELSE

   FOR row_trans_se_credit IN cur_trans_se_credit LOOP
   INSERT INTO fee_tranfer (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,TLID,CHKID,OVRSTS,
                    ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,DELETED,CREATED_BY,CREATED_DATE,SECID,BANKACCTNO,BRID)
   select FEE_TRANFER_SEQ.NEXTVAL,row_trans_se_credit.txdate,FEE_TRANFER_TXNUM_SEQ.NEXTVAL,'6802' TLTXCD,row_trans_se_credit.busdate,1,1,1,0,
                    '001',row_trans_se_credit.AFACCTID,row_trans_se_credit.QUANTITY,
  ROUND(row_trans_se_credit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_credit.COUNTDAY,10),
   ROUND(row_trans_se_credit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_credit.COUNTDAY,10),
                    IT.LRATE,A.AFACCTNO,0,TRUNC(SYSDATE),TRUNC(SYSDATE),SE.SECID,
                    (CASE WHEN NVL(A.FEAFACCTNO,0) = 0 OR LENGTH(A.FEAFACCTNO) <> 12  THEN A.CASHACCOUNT ELSE A.FEAFACCTNO END) BANKACCTNO,C.BRID
   FROM semast S, AFMAST A,CFMAST C,ICCFTYPE IC,ICCFMAP IM,ICCFRULES IR , iccftiers IT,
                (SELECT SECID, DECODE(S.TYPE,'001','S','002','S','B') STOCK_TYPE FROM SECURITIES S WHERE S.type IN ('001','011','013','021','002','022')) SE
                WHERE S.afacctid = A.afacctid AND S.deleted = 0 AND A.deleted = 0 and C.DELETED = 0 AND IT.deleted = 0
                AND IC.DELETED = 0 AND IM.deleted = 0 AND IR.deleted = 0
                AND  A.iccfid = ic.iccfid AND ic.iccfid = im.iccfid AND im.icrulecd = ir.icrulecd AND IR.ICCFTYPE = '001' AND IR.RULETYPE = 'L'
                AND A.CIFNO = C.CIFNO AND IT.icrulecd = IR.icrulecd AND S.secid = SE.secid AND IT.STOCK_TYPE = SE.STOCK_TYPE
                AND S.afacctid IN ( SELECT afacctid FROM afmast WHERE afacctid NOT IN ( SELECT afacctid FROM afmast
                WHERE ciftype = 003 AND dorc = 'C' AND aflevel = 1))
                AND S.AFACCTID = row_trans_se_credit.AFACCTID
                AND S.SECID = row_trans_se_credit.SECID
                AND S.SECID IN (SELECT SECID FROM SECURITIES WHERE TYPE IN ('001','002','011','002','022'));
   END LOOP;

   FOR row_trans_se_debit IN cur_trans_se_debit LOOP
   INSERT INTO fee_tranfer (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,TLID,CHKID,OVRSTS,
                    ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,DELETED,CREATED_BY,CREATED_DATE,SECID,BANKACCTNO,BRID)
   select FEE_TRANFER_SEQ.NEXTVAL,row_trans_se_debit.txdate,FEE_TRANFER_TXNUM_SEQ.NEXTVAL,'6802' TLTXCD,row_trans_se_debit.busdate,1,1,1,0,
                    '001',row_trans_se_debit.AFACCTID,row_trans_se_debit.QUANTITY,
    ROUND((0 - row_trans_se_debit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_debit.COUNTDAY),10),
    ROUND((0 - row_trans_se_debit.QUANTITY * (IT.LRATE / 10 / 30)* row_trans_se_debit.COUNTDAY),10),
                    IT.LRATE,A.AFACCTNO,0,TRUNC(SYSDATE),TRUNC(SYSDATE),SE.SECID,
                    (CASE WHEN NVL(A.FEAFACCTNO,0) = 0 OR LENGTH(A.FEAFACCTNO) <> 12  THEN A.CASHACCOUNT ELSE A.FEAFACCTNO END) BANKACCTNO,C.BRID
   FROM semast S, AFMAST A,CFMAST C,ICCFTYPE IC,ICCFMAP IM,ICCFRULES IR , iccftiers IT,
                (SELECT SECID, DECODE(S.TYPE,'001','S','002','S','B') STOCK_TYPE FROM SECURITIES S WHERE S.type IN ('001','011','013','021','002','022')) SE
                WHERE S.afacctid = A.afacctid AND S.deleted = 0 AND A.deleted = 0 and C.DELETED = 0 AND IT.deleted = 0
                AND IC.DELETED = 0 AND IM.deleted = 0 AND IR.deleted = 0
                AND  A.iccfid = ic.iccfid AND ic.iccfid = im.iccfid AND im.icrulecd = ir.icrulecd AND IR.ICCFTYPE = '001' AND IR.RULETYPE = 'L'
                AND A.CIFNO = C.CIFNO AND IT.icrulecd = IR.icrulecd AND S.secid = SE.secid AND IT.STOCK_TYPE = SE.STOCK_TYPE
                AND S.afacctid IN ( SELECT afacctid FROM afmast WHERE afacctid NOT IN ( SELECT afacctid FROM afmast
                WHERE ciftype = 003 AND dorc = 'C' AND aflevel = 1))
                AND S.AFACCTID = row_trans_se_debit.AFACCTID
                 AND S.SECID = row_trans_se_debit.SECID
                AND S.SECID IN (SELECT SECID FROM SECURITIES WHERE TYPE IN ('001','002','011','002','022'));
   END LOOP;

END if;
    COMMIT;
EXCEPTION
   WHEN OTHERS THEN
   BEGIN
        dbms_output.put_line('CALCULATOR_FEE Error Msg='|| substr(SQLERRM,1,230));
       ROLLBACK;
       RAISE;
   END;
END;
/
