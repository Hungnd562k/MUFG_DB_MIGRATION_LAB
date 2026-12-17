CREATE OR REPLACE PACKAGE                             pkg_command_customer_import
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below


   PROCEDURE PRC_IMP_COMMAND_CUSTOMER
     (
       P_BROKERCODE IN VARCHAR2,
       P_TRANSTYPE IN VARCHAR2,
       P_FUND_CODE IN VARCHAR2,
       P_SECID IN VARCHAR2,
       P_TRAND_DATE IN VARCHAR2,
       P_SETTLE_DATE IN VARCHAR2,
       P_QUANTITY IN NUMBER,
       P_PRICE IN VARCHAR2,
       P_GROSS_AMOUNT IN VARCHAR2,
       P_COMMISSION_FEE IN VARCHAR2,
       P_TAX_OTHER_FEE IN VARCHAR2,
       P_NET_AMOUNT IN VARCHAR2,
       P_TICKER_CODE IN VARCHAR2,
       P_ISIN_CODE IN VARCHAR2,
       P_DESCRIPTION IN VARCHAR,
       P_CCY IN VARCHAR2,
       /*P_STATUS IN VARCHAR2,*/
       /*P_DELETED IN VARCHAR2 DEFAULT 0,*/
       /*P_CREATED_DATE IN DATE,*/
       /*P_MODIFIED_BY IN VARCHAR2,*/
       /*P_MODIFIED_DATE IN DATE DEFAULT DEFAULT_VALUE,*/
       P_CLIENT_TYPE IN VARCHAR2,
       P_IMPORTID IN NUMBER,
       P_CREATED_BY IN VARCHAR2,


       P_RESULT OUT VARCHAR2);

       PROCEDURE PRC_APRV_IMP_COMMAND
     (
       P_ID IN NUMBER,
       P_MODIFIED_BY IN VARCHAR2,
       P_RESULT OUT VARCHAR2);

   PROCEDURE PRC_REJECT_COMMAND
     (
       P_ID IN NUMBER,
       P_MODIFIED_BY IN VARCHAR2,
       P_RESULT OUT VARCHAR2);

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_command_customer_import
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE PRC_IMP_COMMAND_CUSTOMER
     (
       P_BROKERCODE IN VARCHAR2,
       P_TRANSTYPE IN VARCHAR2,
       P_FUND_CODE IN VARCHAR2,
       P_SECID IN VARCHAR2,
       P_TRAND_DATE IN VARCHAR2,
       P_SETTLE_DATE IN varchar2,
       P_QUANTITY IN NUMBER,
       P_PRICE IN VARCHAR2,
       P_GROSS_AMOUNT IN VARCHAR2,
       P_COMMISSION_FEE IN VARCHAR2,
       P_TAX_OTHER_FEE IN VARCHAR2,
       P_NET_AMOUNT IN VARCHAR2,
       P_TICKER_CODE IN VARCHAR2,
       P_ISIN_CODE IN VARCHAR2,
       P_DESCRIPTION IN VARCHAR,
       P_CCY IN VARCHAR2,
       /*P_STATUS IN VARCHAR2,
       P_DELETED IN VARCHAR2 DEFAULT 0,*/
       /*P_CREATED_DATE IN DATE,*/
       /*P_MODIFIED_BY IN VARCHAR2,*/
       /*P_MODIFIED_DATE IN DATE DEFAULT DEFAULT_VALUE,*/
       P_CLIENT_TYPE IN VARCHAR2,
       P_IMPORTID IN NUMBER,
       P_CREATED_BY IN VARCHAR2,


       P_RESULT OUT VARCHAR2)
    IS
   BEGIN
   PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER 0:'|| P_DESCRIPTION);
       INSERT INTO command_customer(id, broker_code, trans_type, fund_code, secid,
       trand_date, settle_date, quantity, price, gross_amount,
       commission_fee, tax_other_fee, net_amount, ticker_code,
       isin_code, description, ccy, status, deleted,
       created_by, created_date, modified_by, modified_date,
       client_type, importid)
       VALUES (seq_cmd_customer.nextval, P_BROKERCODE, P_TRANSTYPE, P_FUND_CODE, P_SECID,
       TO_DATE(P_TRAND_DATE,'dd/MM/yyyy'), TO_DATE(P_SETTLE_DATE, 'dd/MM/yyyy'), P_QUANTITY, P_PRICE, P_GROSS_AMOUNT,
       P_COMMISSION_FEE, P_TAX_OTHER_FEE, P_NET_AMOUNT, P_TICKER_CODE,
       P_ISIN_CODE, P_DESCRIPTION, P_CCY, 'N', '0',
       P_CREATED_BY, SYSDATE, P_CREATED_BY, SYSDATE, P_CLIENT_TYPE, P_IMPORTID);
       P_RESULT := '0';
       PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER 1:');
      EXCEPTION WHEN OTHERS THEN
      PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER : Exception');
        P_RESULT := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
   END;


   PROCEDURE PRC_APRV_IMP_COMMAND
 (
   P_ID IN NUMBER,
   P_MODIFIED_BY IN VARCHAR2,
   P_RESULT OUT VARCHAR2)
   is

   BEGIN
       UPDATE command_customer C
       SET C.status = 'A',
           C.modified_by = P_MODIFIED_BY,
           C.modified_date = sysdate
       WHERE C.ID = P_ID;
       P_RESULT := '0';

       EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PRC_IMP_COMMAND_CUSTOMER : Exception');
        P_RESULT := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
   END;

   PROCEDURE PRC_REJECT_COMMAND
     (
       P_ID IN NUMBER,
       P_MODIFIED_BY IN VARCHAR2,
       P_RESULT OUT VARCHAR2)
   is
   BEGIN
       UPDATE command_customer C
       SET C.status = 'R',
           C.modified_by = P_MODIFIED_BY,
           C.modified_date = sysdate
       WHERE C.ID = P_ID;
       P_RESULT := '0';

       EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG('PRC_REJECT_COMMAND : Exception');
        P_RESULT := '-1';
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
   END;

   -- Enter further code below as specified in the Package spec.
END;
/
