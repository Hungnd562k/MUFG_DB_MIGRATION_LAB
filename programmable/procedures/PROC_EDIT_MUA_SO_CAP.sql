CREATE OR REPLACE PROCEDURE                             proc_edit_mua_so_cap
   (
     P_CIF IN VARCHAR2,
     p_ORDERID IN NUMBER, -- so hieu lenh
     p_NEWDATE IN VARCHAR2, -- ngay mua moi
     P_OWNCODE IN VARCHAR2 -- ma trai chu
     )
   IS
   v_setranid number;
   v_seacctid number;
   V_COUNT    NUMBER DEFAULT 0;
BEGIN
    -- lay ra thong tin setranid
    select setranid, seacctid into v_setranid, v_seacctid from ts_iod_hist where orderid = p_ORDERID;
    -- cap nhat ts_odmast_hist
    update ts_odmast_hist set busdate = to_date(p_NEWDATE,'DD/MM/YYYY'),txdate = to_date(p_NEWDATE,'DD/MM/YYYY'),
        expdate = to_date(p_NEWDATE,'DD/MM/YYYY'),approvedate = to_date(p_NEWDATE,'DD/MM/YYYY')
    where cifno = P_CIF and orderid = p_ORDERID;
    -- cap nhat iod_hist
    update  ts_iod_hist set busdate = to_date(p_NEWDATE,'DD/MM/YYYY'),txdate = to_date(p_NEWDATE,'DD/MM/YYYY'),
    approvedate = to_date(p_NEWDATE,'DD/MM/YYYY')--,ho_approve_date,payment_date
    where cifno = P_CIF and orderid = p_ORDERID ;
    -- cap nhat ts_odtran_hist
    update ts_odtran_hist set busdate = to_date(p_NEWDATE,'DD/MM/YYYY'),txdate = to_date(p_NEWDATE,'DD/MM/YYYY')
    where cifno = P_CIF and orderid = p_ORDERID;
    -- cap nhat ts_setran
    -- do trung voi ngay ho_approve_date nen ko can cap nhat txdate va busdate
    -- txdate = to_date(p_NEWDATE,'DD/MM/YYYY') ,busdate = to_date(p_NEWDATE,'DD/MM/YYYY')
    update ts_setran_hist set olapprove_date = to_date(p_NEWDATE,'DD/MM/YYYY')
    -- approvedate,
    where cifno = P_CIF and TRANID = v_setranid;
    -- sinh giao dich ngay qua khu

    -- KIEM TRA XEM CO TRONG BANG TS_SEMAST_HIST HAY CHUA
    -- buydate,.
--pro_expdate,pro_amount_tmp,pro_right_amount_tmp,pro_taxamount
    -- cap nhat lai thong tin trong semast
    begin
        proc_ts_semast_edit_buydate('1', P_OWNCODE, p_NEWDATE);
    end;

--  proc_ts_semast_edit_buydate
    SELECT COUNT(*) INTO V_COUNT FROM TS_SEMAST_HIST WHERE HISTDATE = to_date(p_NEWDATE,'DD/MM/YYYY') AND ts_seacctid = v_seacctid;

    IF V_COUNT = 0 THEN

            INSERT INTO TS_SEMAST_HIST(HISTDATE , TS_SEACCTID,  AFACCTNO,  SYMBOL,  OPNDATE,  CLSDATE,
                     LASTDATE,  STATUS,  LISTEDQTTY,  TRADEQTTY,
                     RESTRICTEDQTTY,  MORTAGEQTTY,  MORTAGEVALUE,  BLOCKEDQTTY,
                     ODBLOCKQTTY,  SECUREDQTTY,  WITHDRAWQTTY,  TRANSFERQTTY,
                     CAQTTY,  NETTINGQTTY,  LISTINGQTTY,  RELISTINGQTTY,
                     KEEPINGQTTY,  COSTPRICE,  COSTDATE,  PRODUCTID,  RATE,
                     DELETED,  CREATED_BY,  CREATED_DATE,  MODIFILED_BY,
                     MODIFILED_DATE,  MORTAGEDATE,  MORTAGECONTRACT,
                     BANKACCOUNT,  BANKNAMEMORGAGE ,CH_PRODUCT_DATE ,
                     MORTAGEQTTY_WAITING ,MORTAGEVALUE_WAITING, MORTAGE_INTEREST, SALEID,
                     REF_SALEID, EXORDERID,  BUYDATE, BUYBB,CATA_ID , BB_COSTPRICE , BB_PRODUCTNEW_ID,
                     PRO_EXPDATE,  PRO_AMOUNT_TMP, PRO_RIGHT_AMOUNT_TMP, PRO_TAXAMOUNT )
                SELECT to_date(p_NEWDATE,'DD/MM/YYYY'), TS_SEACCTID,  AFACCTNO,  SYMBOL,  OPNDATE,  CLSDATE,
                     LASTDATE,  STATUS,  LISTEDQTTY,  TRADEQTTY,
                     RESTRICTEDQTTY,  MORTAGEQTTY,  MORTAGEVALUE,  BLOCKEDQTTY,
                     ODBLOCKQTTY,  SECUREDQTTY,  WITHDRAWQTTY,  TRANSFERQTTY,
                     CAQTTY,  NETTINGQTTY,  LISTINGQTTY,  RELISTINGQTTY,
                     KEEPINGQTTY,  COSTPRICE,  COSTDATE,  PRODUCTID,  RATE,
                     DELETED,  CREATED_BY,  CREATED_DATE,  MODIFILED_BY,
                     MODIFILED_DATE,  MORTAGEDATE,  MORTAGECONTRACT,
                     BANKACCOUNT,  BANKNAMEMORGAGE ,CH_PRODUCT_DATE ,
                     MORTAGEQTTY_WAITING ,MORTAGEVALUE_WAITING, MORTAGE_INTEREST, SALEID,
                     REF_SALEID, EXORDERID,  BUYDATE, BUYBB ,CATA_ID , BB_COSTPRICE , BB_PRODUCTNEW_ID,
                     PRO_EXPDATE,  PRO_AMOUNT_TMP, PRO_RIGHT_AMOUNT_TMP, PRO_TAXAMOUNT
                FROM TS_SEMAST A
                where A.ts_seacctid = v_seacctid;
    END IF;

    COMMIT;

EXCEPTION
    WHEN OTHERS  THEN
      rollback;
      return;
END;
/
