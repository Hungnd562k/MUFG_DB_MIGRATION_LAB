CREATE OR REPLACE PACKAGE                             pkg_completed_otc
  IS

-- HUY HOAN TAT MUA OTC

   PROCEDURE PRC_REJECT_COMPLETED_OTC
     (
         P_TRANID IN number,
         P_USER IN VARCHAR,
         P_RETURN  OUT VARCHAR
     );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_completed_otc
IS


   PROCEDURE PRC_REJECT_COMPLETED_OTC
    (
        P_TRANID IN number,
        P_USER IN VARCHAR,
         P_RETURN  OUT VARCHAR
    )
   IS
     V_SEACCTID NUMBER;
     V_QUANTITY NUMBER;
   BEGIN
       SELECT SEACCTID , NVL(QUANTITY, 0) INTO V_SEACCTID,V_QUANTITY FROM SETRAN WHERE TRANID = P_TRANID AND DELETED = 0 AND STATUS = 2;


       /*UPDATE SEMAST M SET M.RECEIVINGQTTY =  NVL(M.RECEIVINGQTTY,0)  - V_QUANTITY,M.MODIFIED_BY = P_USER , M.MODIFIED_DATE = f_busdate WHERE M.SEACCTID = V_SEACCTID AND M.DELETED = 0;*/



       INSERT INTO SETRAN a (a.tranid, a.txdate, a.txnum, a.tltxcd, a.busdate, a.status,
       a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
       a.offid, a.ovrrqs, a.ibt, a.afacctid, a.co_afacctid, a.seacctid,
       a.co_seacctid, a.secid, a.symbol, a.txtype, a.quantity,
       a.restrictedqtty, a.votingrefqtty, a.dividendrefqtty,
       a.returnrefqtty, a.otherrefqtty, a.amount, a.costprice, a.feeamt,
       a.firmid, a.afacctno, a.co_afacctno, a.co_afacctname, a.detail,
       a.reftranid, a.txdesc, a.deleted, a.created_by, a.created_date,
       a.modified_by, a.modified_date, a.noi_nhan_phong_toa,
       a.datecontract, a.connectvsd, a.vsdlocation, a.ctck_request,
       a.broker_request, a.phone_broker, a.code_store, a.up_depository,
       a.dow_depository, a.total_amount, a.contract, a.cashaccount,
       a.taxpayer, a.qtty_dow, a.tax_amount, a.collateral_manager,
       a.mortgage_recipient, a.purchase_warehouse)

       SELECT setran_seq.NEXTVAL, a.txdate, setran_txnum_seq.NEXTVAL, '3307', a.busdate, 1,
       a.ovrsts, a.brid, a.brid2, a.tlid, a.chkgrpid, a.chkid, a.rskid,
       a.offid, a.ovrrqs, a.ibt, a.afacctid, a.co_afacctid, a.seacctid,
       a.co_seacctid, a.secid, a.symbol, a.txtype, a.quantity,
       a.restrictedqtty, a.votingrefqtty, a.dividendrefqtty,
       a.returnrefqtty, a.otherrefqtty, a.amount, a.costprice, a.feeamt,
       a.firmid, a.afacctno, a.co_afacctno, a.co_afacctname, a.detail,
       P_TRANID, 'Hủy Giao Dịch Mua Chứng Khoán OTC', a.deleted, a.created_by, f_busdate,
       a.modified_by, f_busdate, a.noi_nhan_phong_toa,
       a.datecontract, a.connectvsd, a.vsdlocation, a.ctck_request,
       a.broker_request, a.phone_broker, a.code_store, a.up_depository,
       a.dow_depository, a.total_amount, a.contract, a.cashaccount,
       a.taxpayer, a.qtty_dow, a.tax_amount, a.collateral_manager,
       a.mortgage_recipient, a.purchase_warehouse FROM SETRAN a WHERE TRANID = P_TRANID AND DELETED = 0 AND STATUS = 2;

       UPDATE SETRAN SET STATUS = '5' WHERE TRANID = P_TRANID AND DELETED = 0 AND STATUS = 2;

       P_RETURN := '0';
   EXCEPTION

   WHEN OTHERS
   THEN
    P_RETURN := '-1';
      PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
      RAISE;
    END;


END;
/
