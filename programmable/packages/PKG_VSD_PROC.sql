CREATE OR REPLACE PACKAGE pkg_vsd_proc
  IS
  -- Version: 04.1125.01
  -- Modified by : Hungnd
  -- Moodified date: 25.11.2025
  -- Purpose: Bàn giao lại script bị misss


   -- HUNGTD THEM
   C_BID_NAM_KY VARCHAR2(10) DEFAULT 'VN0010404';
   C_BID_HA_THANH VARCHAR2(10) DEFAULT 'VN0010404';
   --STP04
   C_CHAR_BREAKLINE CHAR(1) DEFAULT  chr(10) ;
   -- Quangnv them.
     TYPE se_cursor IS REF Cursor;
   PROCEDURE proc_openorclose
     (  v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
        V_LNGERROR out varchar2);

        PROCEDURE proc_openorclose_tprl
     (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
        v_ITYP IN VARCHAR2,
         v_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,
        V_LNGERROR out varchar2   );

       PROCEDURE proc_openorclose_tprl_reject
     (  v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
           v_ITYP IN VARCHAR2,
         v_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,
        V_LNGERROR out varchar2);

PROCEDURE proc_edit_tprl
    (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
 /*       v_ITYP IN VARCHAR2,
         v_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,*/
        V_LNGERROR out varchar2
         );

   PROCEDURE proc_AccountTransfer
     (  v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strClose IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_strIdIssue IN VARCHAR2,
        v_strREFBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_National IN VARCHAR2,
        V_LNGERROR out varchar2);


   PROCEDURE proc_DepositSecurities
     (  v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_strIdIssue IN VARCHAR2,
        v_strREFBICCODE IN VARCHAR2,
        v_dtDOB IN Date,
        v_strPOB IN VARCHAR2,
        v_strNATIONAL IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER := 0,
        v_strBICCODE IN VARCHAR2,
        v_strPDELIVER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_MA_DOT_PHAT_HANH IN VARCHAR2,
        V_VSD_LOCATION IN VARCHAR2,
        V_LNGERROR out varchar2);


    PROCEDURE proc_WithdrawSecurities
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strBICCODE IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        v_madotphathanh IN VARCHAR2,--2024108 hungtd them rut cung cho nhap ma dot phat hanh
        V_LNGERROR out varchar2);


     PROCEDURE proc_SecuritiesTransfer
     (  v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        P_TXTYPE IN VARCHAR2,
        P_MARKET_CODE IN VARCHAR2,
        P_REFTXNUMPEND IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        );

     PROCEDURE proc_RightTransfer
     (  v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN DATE,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strReftxnumTHQ IN VARCHAR2,
        v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        dtIDdate IN DATE,
        V_LNGERROR out varchar2);

      PROCEDURE proc_SecuritiesMortgage
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strMORTGAGE IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        v_strSECTYPE IN VARCHAR2,
        v_strORDERID IN VARCHAR2,
        v_dtCREATEDATE IN DATE,
        V_VSD_LOCATION IN VARCHAR2,
        V_LNGERROR out varchar2);


     PROCEDURE proc_BuyingRegister
     (  v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strSECTYPE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_dcSecform IN NUMBER,
        v_strReftxnumTHQ IN VARCHAR2,
        V_LNGERROR out varchar2);

     PROCEDURE proc_SecBalance
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strReftxnum IN VARCHAR2,
        v_strRptid IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_dtTrandate IN Date,
        v_strTxdesc IN VARCHAR2,
        v_strVsdtxnum IN VARCHAR2,
        V_LNGERROR out varchar2);

    PROCEDURE proc_ActionDistribution
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strReftxnum IN VARCHAR2,
        v_strRptid IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_dtTrandate IN Date,
        v_strTxdesc IN VARCHAR2,
        v_strVsdtxnum IN VARCHAR2,
        V_LNGERROR out varchar2);

    PROCEDURE proc_TradeResult
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strVsdtxnum IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_strTxdesc IN VARCHAR2,
        V_LNGERROR out varchar2);

    PROCEDURE proc_GetReport
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_dtBusDate IN Date,
        v_dtTrandateFrom IN Date,
        v_dtTrandateTo IN Date,
        v_strReportName IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFromSicode IN VARCHAR2,
        v_strToSicode IN VARCHAR2,
        v_strCaCode IN VARCHAR2,
        v_strTxnum IN VARCHAR2,
        v_strMiCode IN VARCHAR2,
        v_strPeriod IN VARCHAR2,
        v_strFromMicode IN VARCHAR2,
        v_strToMicode IN VARCHAR2,
        v_strTxdesc IN VARCHAR2,
        V_LNGERROR out varchar2);

         PROCEDURE PROC_XAC_NHAN_PHAN_BO_QUYEN
        (
            P_MTCODE IN VARCHAR2,
            P_TRAN_ID IN VARCHAR2,

            P_TLID IN VARCHAR2,
            P_BUSDATE IN DATE,
            P_TRANSDATE IN DATE, -- NGAY GIAO DICH
            P_TRANSTIME IN VARCHAR2,-- THOI GIAN GIAO DICH
            P_ORGTRANSNUM IN VARCHAR2, --So giao dich Core
            P_REFTXNUM IN VARCHAR2, -- MA DOT CHOT SO DU,
            P_RPTID IN VARCHAR2, -- MA BAO CAO SO DU,
            P_BRID IN VARCHAR2, --Ma san giao dich,
            P_FILENAME IN VARCHAR2, -- TEN FILE
            P_TRANDATE IN DATE, -- NGAY GIAO DICH
            P_TXDESC IN VARCHAR2,
            P_VSDTXNUM IN VARCHAR2,--SHL truoc do cua VSD
            V_LNGERROR OUT VARCHAR2
        );


    PROCEDURE pro_insert_rptvsd
     (  v_mabc In rptvsd.mabc%TYPE,
        v_noidung In rptvsd.noidung%TYPE,
        v_tenfile In rptvsd.tenfile%TYPE,
        v_createdby In rptvsd.createdby%TYPE,
        v_createddate In rptvsd.createddate%Type,
        v_mack In rptvsd.mack%TYPE,
        v_sochungtu In rptvsd.sochungtu%TYPE,
        v_requestid In rptvsd.requestid%TYPE,
        v_san_gd IN rptvsd.san_gd%TYPE,
        v_intError Out VARCHAR2,
        p_is_tprl IN VARCHAR2 DEFAULT 'N'
         );

     -- HUNGTD GUI DIEN XAC NHAN SO DU CHUNG KHOAN
     PROCEDURE PROC_XAC_NHAN_SO_DU_CK
     (
      P_MTCODE IN VARCHAR2,
      P_TRANID IN NUMBER,
      P_TXDATE IN VARCHAR2,
      P_REFNUMID IN VARCHAR2,
      P_BRID IN VARCHAR2,
      P_FILE_NAME IN VARCHAR2,
      P_TRANDATE IN VARCHAR2,
      P_TRANSTIME IN VARCHAR2,
      P_ORGTRANSNUM IN VARCHAR2,
      P_RETURN OUT NUMBER,
      P_BUSDATE IN VARCHAR2,
      P_REPORT_ID IN VARCHAR2
      --V_INTERROR Out VARCHAR2
     );

      PROCEDURE PROC_XAC_NHAN_KQGD
     (
       V_MTCODE IN VARCHAR2,
      V_TRANID IN VARCHAR2,
      V_BUSDATE IN VARCHAR2,
      V_BRID IN VARCHAR2,
      V_TRANDATE IN VARCHAR2,
      V_VSDTXNUM In VARCHAR2,
      V_FILE_NAME IN VARCHAR2,
      V_TXDESC IN VARCHAR2,
       V_MASAN IN VARCHAR2,
      V_RETURN OUT NUMBER
      --V_INTERROR Out VARCHAR2
     );


 PROCEDURE PROC_XAC_NHAN_KQGD_TPRL
     (

     V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN VARCHAR2,
      V_RETURN OUT NUMBER
     --  V_INTERROR Out VARCHAR2
     );

     PROCEDURE PROC_XAC_NHAN_KQGD_TPRL_CANCEL
     (


     V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN DATE,
      V_RETURN OUT NUMBER
     --  V_INTERROR Out VARCHAR2
     );
  -- Doi chieu so du luu k?

    PROCEDURE PROC_COMPARE_SEVSD
     (
        v_result OUT se_cursor,
       v_ma_sanGD IN VARCHAR2,
       V_TXDATE IN VARCHAR
     );

     PROCEDURE PROC_COMPARE_SEVSD_DE065
     (
       v_result OUT se_cursor,
       v_ma_sanGD IN VARCHAR2,
       V_TXDATE IN VARCHAR
     );
     -- Doi chieu so du luu ky DE065
     PROCEDURE PROC_COMPARE_SEVSD_KRX
     (
       v_result OUT se_cursor,
       v_ngaygd IN VARCHAR2
     );
  PROCEDURE PROC_INSERT_COMPARE_SEVSD
     (
       V_ACCTNO IN VARCHAR2,
       V_SYMBOL IN VARCHAR2,
      V_TYPE_ACCTNO IN VARCHAR2,
      V_QUANTITY IN VARCHAR2,
      V_NAME_ACCTNO IN VARCHAR2,
      V_MARKET_VSD IN VARCHAR,
      V_RETURN OUT NUMBER
     );

     PROCEDURE PROC_INSERT_COMPARE_SEVSD_KRX
     (
       V_ACCTNO IN VARCHAR2,
       V_ISINCODE IN VARCHAR2,
      V_TYPE_ACCTNO IN VARCHAR2,
      V_QUANTITY IN VARCHAR2,
      V_NAME_ACCTNO IN VARCHAR2,
      V_RETURN OUT NUMBER
     );

--STP04

   PROCEDURE proc_convert_bond
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strSECTYPE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strRefSymbol IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_dcAmount IN NUMBER,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        v_strReftxnumTHQ IN VARCHAR2,
        v_vsdlocation IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        );



    --stp04: tat toan 1 phan
   PROCEDURE proc_tattoan1phan
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        P_TXTYPE IN VARCHAR2,
        P_MARKET_CODE IN VARCHAR2,
        P_REFTXNUMPEND IN VARCHAR2,
        V_LNGERROR out varchar2);

   --stp04: CAP MA NDTNN
      PROCEDURE proc_CAPMANDTNN
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_dtBusDate IN Date,
        v_transtype IN VARCHAR2,
        V_VSD_LOCATION IN VARCHAR2,
        v_content01 IN VARCHAR2,
        v_content02 IN VARCHAR2,
        v_content03 IN VARCHAR2,
        v_content04 IN VARCHAR2,
        v_content05 IN VARCHAR2,
        v_content06 IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        );

    PROCEDURE proc_FUND_BOND_VSD_SENDDING
    (
        v_ID IN VARCHAR2,
        v_TRADINGDATE IN VARCHAR2,
        v_SETTLEDATE IN VARCHAR2,
        V_ACC_AMOUNT_NEW IN VARCHAR2,
        v_QTTY_BOND_PAYMENT_NEW IN VARCHAR2,
        v_SUM_AMOUNT_NEW IN VARCHAR2,
        v_TXDESC IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        );

    PROCEDURE PROC_kqtt_cf_ttgdck
    (   v_strdtpNTT IN VARCHAR2,
        v_strdtpNGD IN VARCHAR2,
        v_strLoai IN VARCHAR2,
        v_strTingTrang IN VARCHAR2,
        v_strTXDESC IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_TXNUM IN VARCHAR2,
        V_RETURN out VARCHAR2
        );

    PROCEDURE PROC_HUY_kqtt_cf_ttgdck
    (   v_strStplogoutID IN VARCHAR2,
        v_txnum IN VARCHAR2,
        v_reson IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_RETURN out VARCHAR2
        );
PROCEDURE PROC_kqtt_rs_stock
    (   v_strdtpNTT IN VARCHAR2,
        v_strdtpNGD IN VARCHAR2,
        v_strdtpNPB IN VARCHAR2,
        v_strtmNPB IN VARCHAR2,
        v_strLoai IN VARCHAR2,
        v_strQity_NDT IN NUMBER,
        v_strQity_NDT_SLCK IN NUMBER,
        v_strQity IN NUMBER,
        v_strTXDESC IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_TXNUM IN VARCHAR2,
        V_RETURN out VARCHAR2
        );
        PROCEDURE PROC_HUY_kqtt_rs_stock
    (   v_strStplogoutID IN VARCHAR2,
        v_txnum IN VARCHAR2,
        v_reson IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_RETURN out VARCHAR2
        );

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_vsd_proc
IS

   PROCEDURE proc_openorclose
    (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20); -- HUNGTD THEM
   BEGIN
        V_NEW_NATIONAL := v_National;
       IF LENGTH(v_National) = 3 THEN
         V_NEW_NATIONAL := SUBSTR(v_National, 1,2);
       END IF;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_OpenOrClose = 'O') THEN
            v_MTCODE := 'MT598O';
       ELSE
            v_MTCODE := 'MT598C';
       END IF;

       INSERT INTO STPLOGOUT (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                   FLD01, FLD02,FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                   FLD09, FLD10, FLD11, FLD12, FLD13, FLD14, FLD15, MTCODE, FLD20)
              VALUES(v_AutoID, v_TranID, to_char(dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_BRID, v_TLID, '1',
                    v_MTCODE, to_char(dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, V_Afacctno, v_Afname, v_IDTYPE, v_IDNo,
                    to_char(dtIDdate, 'DD-MON-YYYY'), v_IdIssue, v_Email, v_Phone, v_Address, v_City, v_Desc, v_MTCODE, V_NEW_NATIONAL);
       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   PROCEDURE proc_openorclose_tprl
    (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
        v_ITYP IN VARCHAR2,
         v_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,
        V_LNGERROR out varchar2
         )
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20); -- HUNGTD THEM
   BEGIN
        V_NEW_NATIONAL := v_National;
       IF LENGTH(v_National) = 3 THEN
         V_NEW_NATIONAL := SUBSTR(v_National, 1,2);
       END IF;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       v_MTCODE := 'MT598O_TPRL';
        pkg_log.logmsg('HIEUDT'|| v_IDNo );

        if (v_REGI = 'PINV') then
            INSERT INTO STPLOGOUT (AUTOID,MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,FLD01,FLD02,FLD03,FLD04, FLD05,
                       FLD06,FLD12,FLD14,FLD18,FLD19,
                       FLD21, FLD22,FLD23, FLD24, FLD25, FLD29,FLD35,FLD36,FLD37,FLD38, FLD41, FLD42, FLD43, FLD44)
                  VALUES(v_AutoID,v_MTCODE, v_TranID, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_BRID, v_TLID, '1',v_MTCODE, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'),v_AutoID,V_Afacctno,
                         v_Afname,v_ITYP ,v_National,v_Phone,v_Email,
                        v_Address,  v_IDTYPE, v_IDNo,dtIDdate,v_Afname,v_IdIssue,v_Afacctno,v_REGI,v_START_DATE,V_END_DATE,v_TRADING_CODE,V_TYPE,V_INFO,V_FTYPE);
           V_LNGERROR := '0';
        else
            INSERT INTO STPLOGOUT (AUTOID,MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,FLD01,FLD02,FLD03,FLD04, FLD05,
                       FLD06,FLD12,FLD14,FLD18,FLD19,
                       FLD21, FLD22,FLD23, FLD24, FLD25, FLD29,FLD35,FLD36,FLD37,FLD38, FLD41, FLD42, FLD43, FLD44)
                  VALUES(v_AutoID,v_MTCODE, v_TranID, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_BRID, v_TLID, '1',v_MTCODE, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'),v_AutoID,V_Afacctno,
                         v_Afname,0 ,v_National,v_Phone,v_Email,
                        v_Address,  v_IDTYPE, v_IDNo,dtIDdate,v_Afname,v_IdIssue,v_Afacctno,'','','',v_TRADING_CODE,V_TYPE,V_INFO,V_FTYPE);
           V_LNGERROR := '0';
        end if;


   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


    PROCEDURE proc_openorclose_tprl_reject
    (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,

        v_ITYP IN VARCHAR2,
         v_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20); -- HUNGTD THEM
   BEGIN
        V_NEW_NATIONAL := v_National;
       IF LENGTH(v_National) = 3 THEN
         V_NEW_NATIONAL := SUBSTR(v_National, 1,2);
       END IF;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

      v_MTCODE := 'MT598C_TPRL';

        INSERT INTO STPLOGOUT (AUTOID,MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,FLD01,FLD02,FLD03,FLD04, FLD05,
                       FLD06,FLD13,FLD14,FLD18,FLD19,
                       FLD21, FLD22,FLD23, FLD24, FLD25, FLD29,FLD35,FLD37,FLD38, FLD41, FLD42, FLD43, FLD44,FLD45,FLD46)
                  VALUES(v_AutoID,v_MTCODE, v_TranID, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_BRID, v_TLID, '1',v_MTCODE, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'),v_AutoID,V_Afacctno,
                         v_Afname,v_ITYP ,v_National,v_Phone,v_Email,
                        v_Address,  v_IDTYPE, v_IDNo,dtIDdate,v_Afname,v_IdIssue,v_Afacctno,v_START_DATE,V_END_DATE,v_TRADING_CODE,V_TYPE,V_INFO,V_FTYPE,v_IdIssue,v_REGI);
           V_LNGERROR := '0';
       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   PROCEDURE proc_AccountTransfer
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strClose IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_strIdIssue IN VARCHAR2,
        v_strREFBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_National IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20); -- HUNGTD THEM
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;
         V_NEW_NATIONAL := v_National;
       IF LENGTH(v_National) = 3 THEN
         V_NEW_NATIONAL := SUBSTR(v_National, 1,2);
       END IF;
       IF (v_strClose = 'Y') THEN
            v_MTCODE := 'MT598TB';
       ELSE
            v_MTCODE := 'MT598TW';
       END IF;

       INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                   FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                   FLD09, FLD10, FLD15, FLD16, FLD17, MTCODE, FLD20)
              VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strAfname, v_strIDTYPE, v_strIDNo,
                    to_char(v_dtIDdate, 'DD-MON-YYYY'), v_strIdIssue, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, V_MTCODE, V_NEW_NATIONAL);
       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   -- Dieu chinh thong tin tai khoan gd tprl
   PROCEDURE proc_edit_tprl
    (   v_BRID IN VARCHAR2,
        v_TLID IN VARCHAR2,
        v_TranID IN VARCHAR2,
        v_Afacctno IN VARCHAR2,
        v_OpenOrClose IN VARCHAR2,
        dtBusDate IN DATE,
        v_Afname IN VARCHAR2,
        v_IDTYPE IN VARCHAR2,
        v_IDNo IN VARCHAR2,
        dtIDdate IN DATE,
        v_IdIssue IN VARCHAR2,
        v_Email IN VARCHAR2,
        v_Phone IN VARCHAR2,
        v_Address IN VARCHAR2,
        v_City IN VARCHAR2,
        v_Desc IN VARCHAR2,
        v_National IN VARCHAR2,
   /*     v_ITYP IN VARCHAR2,
        V_REGI IN VARCHAR2,
        v_START_DATE IN VARCHAR2,
        V_END_DATE IN VARCHAR2,
        v_TRADING_CODE IN VARCHAR2,
        V_TYPE IN VARCHAR2,
        V_INFO IN VARCHAR2,
        V_FTYPE IN VARCHAR2,*/
        V_LNGERROR out varchar2
         )
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20);
      v_ITYP  VARCHAR2 (20);
        V_REGI  VARCHAR2(20);
        v_START_DATE  VARCHAR2(20);
        V_END_DATE  VARCHAR2(20);
        v_TRADING_CODE  VARCHAR2(20);
        V_TYPE  VARCHAR2(20) ;
        V_INFO  VARCHAR2(20);
        V_FTYPE  VARCHAR2(20);
   BEGIN
        V_NEW_NATIONAL := v_National;
       IF LENGTH(v_National) = 3 THEN
         V_NEW_NATIONAL := SUBSTR(v_National, 1,2);
       END IF;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

        FOR V IN (SELECT * FROM cfchange WHERE TRANID = V_TRANID)
        LOOP
            IF (V.ROWCHG = 'INFO_TPRL' ) THEN
                V_INFO :=   V.NEWVAL ;
            elsif (V.ROWCHG = 'START_DATE_TPRL') THEN
                v_START_DATE := V.NEWVAL  ;
            elsif (V.ROWCHG = 'END_DATE_TPRL') THEN
                V_END_DATE := V.NEWVAL ;
            elsif (V.ROWCHG = 'REGI_TPRL') THEN
                v_REGI := V.NEWVAL ;
            elsif (V.ROWCHG = 'FTYPE_TPRL') THEN
                V_FTYPE := V.NEWVAL ;
            elsif (V.ROWCHG = 'ITYP_TPRL') THEN
                v_ITYP := V.NEWVAL ;
            END IF;

             /*UPDATE AFMAST A SET A.STATUS = 2,A.INDIVIDUAL_BOND_TRADING = 'N', A.MODIFIED_DATE = SYSDATE WHERE AFACCTID = V_AFACCTID;*/
        --SINH GIAO DICH HOAN TAT DONG TAI KHOAN

        End LOOP;
       v_MTCODE := 'MT598M_TPRL';

            INSERT INTO STPLOGOUT (AUTOID,MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,FLD01,FLD02,FLD03,FLD04, FLD05,
                        FLD06,FLD07,FLD08,FLD09,FLD10,FLD11,FLD12,FLD13,FLD14)
                  VALUES(v_AutoID,v_MTCODE, v_TranID, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_BRID, v_TLID, '1',v_MTCODE, to_char(f_busdate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'),v_AutoID,V_Afacctno,
                         v_Afacctno,v_Afacctno ,V_INFO,v_REGI,v_START_DATE,V_END_DATE,v_Afname,V_FTYPE,v_ITYP);

        V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


   PROCEDURE proc_DepositSecurities
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_strIdIssue IN VARCHAR2,
        v_strREFBICCODE IN VARCHAR2,
        v_dtDOB IN Date,
        v_strPOB IN VARCHAR2,
        v_strNATIONAL IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER := 0,
        v_strBICCODE IN VARCHAR2,
        v_strPDELIVER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_MA_DOT_PHAT_HANH IN VARCHAR2,
        V_VSD_LOCATION IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NEW_NATIONAL VARCHAR2(20) DEFAULT '';
   BEGIN
   V_NEW_NATIONAL := v_strNATIONAL; -- HUNGTD THEM
   IF LENGTH(v_strNATIONAL) = 3 THEN
     V_NEW_NATIONAL := SUBSTR(v_strNATIONAL, 1, 2);
   END IF;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT540CA';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                   FLD01, FLD02, FLD03, FLD04, FLD05,
                   FLD06, FLD07, FLD08, FLD09, FLD10,
                   FLD15, FLD16, FLD18, FLD19, FLD20, FLD21, FLD23, FLD24,
                   FLD26, FLD27, FLD28, FLD29, FLD34, MTCODE, FLD41)
              VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno,
                    v_strAfname, v_strIDTYPE, v_strIDNo, to_char(v_dtIDdate, 'DD-MON-YYYY'), v_strIdIssue,
                   v_strDesc, v_strREFBICCODE, to_char(v_dtDOB, 'DD-MON-YYYY'), v_strPOB, V_NEW_NATIONAL, v_strSYMBOL, v_strSECKIND, v_strSECTYPE,
                   v_dcQTTY, v_strBICCODE, v_strPDELIVER, v_strRefTranID, v_dcSecform, v_MTCODE, V_VSD_LOCATION);
       ELSE
            v_MTCODE := 'MT540NE';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                   FLD01, FLD02, FLD03, FLD04, FLD05,
                   FLD06, FLD07, FLD08, FLD09, FLD10,
                   FLD15, FLD16, FLD18, FLD19, FLD20, FLD21, FLD23, FLD24,
                   FLD26, FLD27, FLD28, FLD34, FLD35, MTCODE, FLD41)
              VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno,
                    v_strAfname, v_strIDTYPE, v_strIDNo, to_char(v_dtIDdate, 'DD-MON-YYYY'), v_strIdIssue,
                   v_strDesc, v_strREFBICCODE, to_char(v_dtDOB, 'DD-MON-YYYY'), v_strPOB, V_NEW_NATIONAL, v_strSYMBOL, v_strSECKIND, v_strSECTYPE,
                   v_dcQTTY, v_strBICCODE, v_strPDELIVER, v_dcSecform, V_MA_DOT_PHAT_HANH, v_MTCODE, V_VSD_LOCATION);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


     PROCEDURE proc_WithdrawSecurities
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strBICCODE IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        v_madotphathanh IN VARCHAR2,--2024108 hungtd them rut cung cho nhap ma dot phat hanh
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT542WSCA';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD21,
                                    FLD23, FLD24, FLD26, FLD27, FLD29, FLD34, MTCODE, FLD41)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                   v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strSYMBOL,
                   v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strRefTranID, v_dcSecform, v_MTCODE, V_VSD_LOCATION);
       ELSE
            v_MTCODE := 'MT542WSNE';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD21,
                                    FLD23, FLD24, FLD26, FLD27, FLD34, MTCODE, FLD41, FLD35)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                   v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strSYMBOL,
                   v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_dcSecform, v_MTCODE, V_VSD_LOCATION, v_madotphathanh);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   PROCEDURE proc_SecuritiesTransfer
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        P_TXTYPE IN VARCHAR2,
        P_MARKET_CODE IN VARCHAR2,
        P_REFTXNUMPEND IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;
  --insert into wlog values(' vao  proc_SecuritiesTransfer tranid - v_strCancel - v_MTCODE '  ||  v_strTranID || v_strCancel || v_MTCODE) ; commit;
       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT542STCA';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD17, FLD21,
                                    FLD23, FLD24, FLD26, FLD27, FLD29, FLD30, FLD32, FLD34, MTCODE, FLD41, FLD42, FLD43, FLD44)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, v_strSYMBOL,
                            v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strRefTranID, v_strTYPETRANSFER,
                             v_strBiccodevsd, v_dcSecform, v_MTCODE, V_VSD_LOCATION, P_TXTYPE, P_MARKET_CODE, P_REFTXNUMPEND);
       ELSE
            v_MTCODE := 'MT542STNE';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD17, FLD21,
                                    FLD23, FLD24, FLD26, FLD27, FLD30, FLD32, FLD34, MTCODE, FLD41, FLD42, FLD43, FLD44)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, v_strSYMBOL,
                            v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strTYPETRANSFER,
                            v_strBiccodevsd, v_dcSecform, v_MTCODE, V_VSD_LOCATION, P_TXTYPE, P_MARKET_CODE, P_REFTXNUMPEND);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN


            V_LNGERROR := '-1';
            ROLLBACK;
   END;


   PROCEDURE proc_RightTransfer
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN DATE,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strReftxnumTHQ IN VARCHAR2,
         v_strAfname IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        dtIDdate IN DATE,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT542RTCA';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                     FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD17, FLD21,
                                     FLD23, FLD24,  FLD26, FLD27, FLD29, FLD33, MTCODE,
                                     FLD06, FLD07, FLD08, FLD30, FLD32, FLD34, FLD09)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, v_strSYMBOL,
                            v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strRefTranID, v_strReftxnumTHQ, v_MTCODE,
                            v_strAfname, v_strIDTYPE, v_strIDNo, v_strTYPETRANSFER, v_strBiccodevsd, v_dcSecform, to_char(dtIDdate, 'DD-MON-YYYY'));
       ELSE
            v_MTCODE := 'MT542RTNE';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                     FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD17, FLD21,
                                     FLD23, FLD24,  FLD26, FLD27, FLD33, MTCODE,
                                     FLD06, FLD07, FLD08, FLD30, FLD32, FLD34, FLD09)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, v_strSYMBOL,
                            v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strReftxnumTHQ, v_MTCODE,
                            v_strAfname, v_strIDTYPE, v_strIDNo, v_strTYPETRANSFER, v_strBiccodevsd, v_dcSecform, to_char(dtIDdate, 'DD-MON-YYYY'));
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


    PROCEDURE proc_SecuritiesMortgage
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strMORTGAGE IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        v_strSECTYPE IN VARCHAR2,
        v_strORDERID IN VARCHAR2,
        v_dtCREATEDATE IN DATE,
        V_VSD_LOCATION IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      V_NOI_NHAN_PHONG_TOA VARCHAR2(20);
      V_DATECONTRACT DATE;
      V_OVRRQS VARCHAR2(100);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       -- HUNGTD LAY RA NGAY HOP DONG VA NOI NHAN PHONG TOA CHUNG KHOAN
       BEGIN
         SELECT NOI_NHAN_PHONG_TOA, NVL(DATECONTRACT, v_dtBusDate),  OVRRQS INTO V_NOI_NHAN_PHONG_TOA, V_DATECONTRACT, V_OVRRQS
         FROM SETRAN WHERE TRANID = v_strTranID AND DELETED = 0;
       EXCEPTION
       WHEN OTHERS THEN
        V_NOI_NHAN_PHONG_TOA := '';
        V_DATECONTRACT := v_dtBusDate;
       END;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT524CA';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD21, FLD26, FLD27,
                                    FLD29, FLD31, MTCODE, FLD34, FLD35, FLD36, FLD24, FLD41)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strSYMBOL, v_dcQTTY, v_strBICCODE,
                            v_strRefTranID, v_strMORTGAGE, v_MTCODE, v_dcSecform, v_strORDERID,
                             to_char(v_dtBusDate, 'DD-MON-YYYY'), v_strSECTYPE, V_VSD_LOCATION);
       ELSE

            v_MTCODE := 'MT524NE';
            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD21, FLD26, FLD27,
                                    FLD31, MTCODE, FLD34, FLD35, FLD36, FLD24, FLD37, FLD41)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, V_NOI_NHAN_PHONG_TOA, v_strSYMBOL, v_dcQTTY, v_strBICCODE,
                            v_strMORTGAGE, v_MTCODE, v_dcSecform, V_OVRRQS, V_DATECONTRACT, v_strSECTYPE,
                            v_strRefTranID, V_VSD_LOCATION);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;



   -- HUNGTD: SINH GIAO DICH STPLOGOUT CHO THANG PHAN BO QUYEN NDT
   PROCEDURE PROC_XAC_NHAN_PHAN_BO_QUYEN
    (
        P_MTCODE IN VARCHAR2,
        P_TRAN_ID IN VARCHAR2,
        P_TLID IN VARCHAR2,
        P_BUSDATE IN DATE,
        P_TRANSDATE IN DATE, -- NGAY GIAO DICH
        P_TRANSTIME IN VARCHAR2,-- THOI GIAN GIAO DICH
        P_ORGTRANSNUM IN VARCHAR2, --So giao dich Core
        P_REFTXNUM IN VARCHAR2, -- MA DOT CHOT SO DU,
        P_RPTID IN VARCHAR2, -- MA BAO CAO SO DU,
        P_BRID IN VARCHAR2, --Ma san giao dich,
        P_FILENAME IN VARCHAR2, -- TEN FILE
        P_TRANDATE IN DATE, -- NGAY GIAO DICH
        P_TXDESC IN VARCHAR2,
        P_VSDTXNUM IN VARCHAR2,--SHL truoc do cua VSD
        V_LNGERROR OUT VARCHAR2
    )
    IS

      V_AUTOID VARCHAR2(20);
      V_MT_COTE VARCHAR2(20);
      v_log varchar2(4000);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID   FROM DUAL;

       IF  P_MTCODE = 'MT598B1' THEN
       -- XAC NHAN DSP PHAN BO QUYEN

            INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                     FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,  FLD09, FLD10)
             VALUES(v_AutoID, P_MTCODE, P_TRAN_ID, to_char(P_BUSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), P_BRID, P_TLID, '1',
                            P_MTCODE, P_TRANSDATE, P_TRANSTIME, V_AUTOID, P_REFTXNUM, P_RPTID, P_ORGTRANSNUM, P_FILENAME,
                            P_TRANDATE, P_TXDESC);
       ELSE

           INSERT INTO STPLOGOUT(AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                      FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,  FLD09, FLD10, FLD11)
            VALUES(v_AutoID, P_MTCODE, P_TRAN_ID, to_char(P_BUSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), P_BRID, P_TLID, '1',
                            P_TRANSDATE, P_TRANSTIME, P_TRAN_ID, P_REFTXNUM, P_RPTID, P_ORGTRANSNUM, P_FILENAME,
                            P_TRANDATE, P_TXDESC, P_VSDTXNUM);
       END IF;
       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
              V_LNGERROR := '-1';
              v_log :=  SUBSTR (SQLERRM, 1, 200);
        insert into wlog values('PROC_XAC_NHAN_PHAN_BO_QUYEN ' || v_log || TO_CHAR (SYSDATE, 'DD-MM-YYYY HH24:MI:SS')); commit;
            ROLLBACK;
   END;


   PROCEDURE proc_BuyingRegister
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strSECTYPE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strIDTYPE IN VARCHAR2,
        v_strIDNo IN VARCHAR2,
        v_dtIDdate IN Date,
        v_dcSecform IN NUMBER,
        v_strReftxnumTHQ IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT565CA';
-- LinhPH DAY VAO STATUS = 5
            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD21, FLD24, FLD26,
                                    FLD29, MTCODE, FLD07, FLD08, FLD09, FLD34, FLD33)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '5',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strSYMBOL, v_strSECTYPE, v_dcQTTY,
                            v_strRefTranID, v_MTCODE, v_strIDTYPE, v_strIDNo, to_char(v_dtIDdate, 'DD-MON-YYYY'), v_dcSecform, v_strReftxnumTHQ);
       ELSE
            v_MTCODE := 'MT565NE';
-- hUNGTD DAY VAO STATUS = 5
            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD21, FLD24, FLD26,
                                    MTCODE, FLD07, FLD08, FLD09, FLD34, FLD33)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '5',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strSYMBOL, v_strSECTYPE, v_dcQTTY,
                            v_MTCODE, v_strIDTYPE, v_strIDNo, to_char(v_dtIDdate, 'DD-MON-YYYY'), v_dcSecform, v_strReftxnumTHQ);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


    PROCEDURE proc_SecBalance
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strReftxnum IN VARCHAR2,
        v_strRptid IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_dtTrandate IN Date,
        v_strTxdesc IN VARCHAR2,
        v_strVsdtxnum IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT598A2';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                                    MTCODE, FLD09, FLD10, FLD11)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strReftxnum, v_strRptid, v_Brid, v_strFilename,
                            v_MTCODE, to_char(v_dtTrandate, 'DD-MON-YYYY'), v_strTxdesc, v_strVsdtxnum);
       ELSE
            v_MTCODE := 'MT598A1';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                                    MTCODE, FLD09, FLD10)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strReftxnum, v_strRptid, v_Brid, v_strFilename,
                            v_MTCODE, to_char(v_dtTrandate, 'DD-MON-YYYY'), v_strTxdesc);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            RAISE;
            ROLLBACK;
   END;

   PROCEDURE proc_ActionDistribution
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strReftxnum IN VARCHAR2,
        v_strRptid IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_dtTrandate IN Date,
        v_strTxdesc IN VARCHAR2,
        v_strVsdtxnum IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT598B2';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                                    MTCODE, FLD09, FLD10, FLD11)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strReftxnum, v_strRptid, v_Brid, v_strFilename,
                            v_MTCODE, to_char(v_dtTrandate, 'DD-MON-YYYY'), v_strTxdesc, v_strVsdtxnum);
       ELSE
            v_MTCODE := 'MT598B1';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,
                                    MTCODE, FLD09, FLD10)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strReftxnum, v_strRptid, v_Brid, v_strFilename,
                            v_MTCODE, to_char(v_dtTrandate, 'DD-MON-YYYY'), v_strTxdesc);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

-- DIEN XAC NHAN KET QUA GIAO D?CH KHOP LENH
   PROCEDURE proc_TradeResult
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strVsdtxnum IN VARCHAR2,
        v_strFilename IN VARCHAR2,
        v_strTxdesc IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

       IF (v_strCancel = 'Y') THEN
            v_MTCODE := 'MT598C2';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, MTCODE)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strVsdtxnum, v_strFilename, v_strTxdesc, v_MTCODE);
       ELSE
            v_MTCODE := 'MT598C1';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, MTCODE)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strVsdtxnum, v_strFilename, v_strTxdesc, v_MTCODE);
       END IF;


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   PROCEDURE proc_GetReport
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_dtBusDate IN Date,
        v_dtTrandateFrom IN Date,
        v_dtTrandateTo IN Date,
        v_strReportName IN VARCHAR2,
        v_Brid IN VARCHAR2,
        v_strFromSicode IN VARCHAR2,
        v_strToSicode IN VARCHAR2,
        v_strCaCode IN VARCHAR2,
        v_strTxnum IN VARCHAR2,
        v_strMiCode IN VARCHAR2,
        v_strPeriod IN VARCHAR2,
        v_strFromMicode IN VARCHAR2,
        v_strToMicode IN VARCHAR2,
        v_strTxdesc IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

            v_MTCODE := 'MT598RPT';

            INSERT INTO STPLOGOUT  (AUTOID, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                                    FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, MTCODE,
                                    FLD08, FLD09, FLD10, FLD11, FLD12, FLD13,
                                    FLD14, FLD15, FLD16, FLD17)
                    VALUES(v_AutoID, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                            v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, to_char(v_dtTrandateFrom, 'DD-MON-YYYY'), to_char(v_dtTrandateTo, 'DD-MON-YYYY'), v_strReportName, v_MTCODE,
                            v_Brid, v_strFromSicode, v_strToSicode, v_strCaCode, v_strTxnum, v_strMiCode,
                            v_strPeriod, v_strFromMicode,v_strToMicode, v_strTxdesc);

       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   PROCEDURE pro_insert_rptvsd
     (  v_mabc In rptvsd.mabc%TYPE,
        v_noidung In rptvsd.noidung%TYPE,
        v_tenfile In rptvsd.tenfile%TYPE,
        v_createdby In rptvsd.createdby%TYPE,
        v_createddate In rptvsd.createddate%Type,
        v_mack In rptvsd.mack%TYPE,
        v_sochungtu In rptvsd.sochungtu%TYPE,
        v_requestid In rptvsd.requestid%TYPE,
        v_san_gd IN rptvsd.san_gd%TYPE,
        v_intError Out VARCHAR2,
        p_is_tprl IN VARCHAR2 DEFAULT 'N')
    Is
        v_autoid_rptvsd number;
        hd_count NUMBER;
        v_masan_gd varchar2(50);
        v_masan_DE083 varchar2(50);
        v_count_DE083 number;
        V_BUSDATE DATE;
        v_count_file NUMBER;
        v_is_tprl VARCHAR2(5) DEFAULT 'N';
        v_createddate_DE083 varchar2(20);
        V_DATE_CONVERTED DATE;
    BEGIN
  --  PKG_LOG.LOGMSG('PKG_VSD_PROC.PRO_INSERT_RPTVSD V_MABC: ' || V_MABC || ', V_NOIDUNG: ' || V_NOIDUNG || ' , V_MACK: ' || V_MACK );
        SELECT F_BUSDATE INTO V_BUSDATE FROM DUAL;

          SELECT COUNT(0) INTO v_count_file FROM rptvsd a WHERE UPPER(a.TENFILE) =  UPPER(v_tenfile);

          IF v_count_file > 0 THEN
             v_intError := '0';
             RETURN;
          END IF;

               SELECT rptvsd_seq.NEXTVAL INTO v_autoid_rptvsd FROM DUAL;

                 if INSTR(v_san_gd, 'HNX') <> 0 then
                    v_masan_gd :='0001';
               elsif INSTR(v_san_gd , 'HOSE')<> 0 then
                    v_masan_gd :='0002';
               elsif INSTR(v_san_gd , 'UPCOM') <> 0 then
                    v_masan_gd :='0003';
               elsif INSTR(v_san_gd, 'TPCP_CB') <> 0 then
                    v_masan_gd :='0004';
               elsif INSTR(SUBSTR(v_san_gd,1,8),'TPCP NGO') <> 0 then
                    v_masan_gd :='0005';
               elsif INSTR(v_san_gd, 'DCCNY') <> 0 then
                    v_masan_gd :='0007';
               else
                    v_masan_gd := v_san_gd;
               end if;

        If (v_mabc = 'CS077' OR v_mabc = 'CS070' OR v_mabc = 'BS010') Then
                SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc;
                 IF (hd_count > 0) THEN
                            UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
                            --Update ph?i vi?t tru?c insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,/*TRUNC(v_createddate)*/V_BUSDATE,0,v_requestid,v_masan_gd,v_autoid_rptvsd,SYSDATE, p_is_tprl);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,/*TRUNC(v_createddate)*/V_BUSDATE,0,v_requestid,v_masan_gd,v_autoid_rptvsd,SYSDATE, p_is_tprl);
                         COMMIT;
                 END IF;
        elsif(v_mabc = 'DE083') then
            -- Lấy chuỗi ngày từ tên file để insert vào CREATEDDATE
            v_createddate_DE083 := SUBSTR(v_tenfile, INSTR(v_tenfile, '+') + 1, 8);
            PKG_LOG.LOGMSG('PKG_VSD_PROC.PRO_INSERT_RPTVSD: v_createddate_DE083 = '||v_createddate_DE083);
            -- Cố gắng chuyển sang DATE
            BEGIN
                V_DATE_CONVERTED := TO_DATE(v_createddate_DE083, 'DDMMYYYY');
            EXCEPTION
                WHEN OTHERS THEN
                    -- Nếu lỗi, gán SYSDATE
                    V_DATE_CONVERTED := v_createddate;
            END;

             select count(*) into v_count_DE083 from securities where symbol= v_mack;
                    if(v_count_DE083 > 0 ) then
                        select market_code into v_masan_DE083 from (select market_code from markets where market_id in (select marketid from securities where symbol = v_mack));
                    end if;

                     if INSTR(v_masan_DE083, 'HNX') <> 0 then
                        v_masan_gd :='0001';
                        elsif INSTR(v_masan_DE083 , 'HOSE')<> 0 then
                        v_masan_gd :='0002';
                        elsif INSTR(v_masan_DE083 , 'UPCOM') <> 0 then
                        v_masan_gd :='0003';
                        elsif INSTR(v_masan_DE083, 'TPCP_CB') <> 0 then
                        v_masan_gd :='0004';
                        elsif INSTR(SUBSTR(v_san_gd,1,8),'TPCP NGO') <> 0 then
                        v_masan_gd :='0005';
                        elsif INSTR(v_masan_DE083, 'DCCNY') <> 0 then
                        v_masan_gd :='0007';
                        else
                        v_masan_gd := '0000';
                         end if;

                         --20231114 HUNGTD LAY SAN 0008 CHO TPRL
                     DECLARE
                      V_INDIVIDUAL_BONDS VARCHAR2(20);
                     BEGIN
                          SELECT NVL(INDIVIDUAL_BONDS, 'N') INTO V_INDIVIDUAL_BONDS from securities where symbol = v_mack;
                          IF V_INDIVIDUAL_BONDS = 'Y' THEN
                              v_masan_gd := '0008';
                          END IF;
                         EXCEPTION WHEN OTHERS THEN
                         V_INDIVIDUAL_BONDS := 'N';
                     END;
                     --END   --20231114 HUNGTD LAY SAN 0008 CHO TPRL

            SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc and s.san_gd = v_masan_gd AND createddate = TRUNC(v_createddate) ;
                 IF (hd_count > 0) THEN
                            UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc aND createddate = TRUNC(v_createddate);
                            --Update phai viet truoc insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(V_DATE_CONVERTED),0,v_requestid,v_masan_gd,v_autoid_rptvsd,SYSDATE, p_is_tprl);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(V_DATE_CONVERTED),0,v_requestid,v_masan_gd,v_autoid_rptvsd,SYSDATE, p_is_tprl);
                         COMMIT;
                 END IF;
        else
             If (v_requestid is null) THEN
                INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.mack,rpt.sochungtu,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate),0,v_mack,v_sochungtu,v_autoid_rptvsd,SYSDATE, p_is_tprl);
                         COMMIT;
            ELSE
                SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc;
                 IF (hd_count > 0) THEN
                            UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
                            ---Update phai viet truoc insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate),0,v_requestid,v_autoid_rptvsd,SYSDATE, p_is_tprl);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.deleted,rpt.requestid,rpt.autoid_rptvsd,INSERT_DATE, TPRL)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate),0,v_requestid,v_autoid_rptvsd,SYSDATE, p_is_tprl);
                         COMMIT;
                 END IF;
            END IF;
        end if;

        -- Hungnd: Update rptvsd.tprl để phân biệt tprl hay krx
        v_is_tprl := '';
        SELECT NVL(s.individual_bonds,'N') INTO v_is_tprl FROM securities s WHERE s.symbol = v_mack;
        UPDATE rptvsd a SET a.tprl = v_is_tprl WHERE a.autoid_rptvsd = v_autoid_rptvsd;
        COMMIT;

             v_intError := '0';
        EXCEPTION WHEN OTHERS THEN
            v_intError := '-1';
            PKG_LOG.LOGMSG(' pro_insert_rptvsd:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
            raise;
            ROLLBACK;

    End pro_insert_rptvsd;


     -- HUNGTD GUI DIEN XAC NHAN SO DU CHUNG KHOAN
    PROCEDURE PROC_XAC_NHAN_SO_DU_CK
     (

      P_MTCODE IN VARCHAR2,
      P_TRANID IN NUMBER,
      P_TXDATE IN VARCHAR2,
      P_REFNUMID IN VARCHAR2,
      P_BRID IN VARCHAR2,
      P_FILE_NAME IN VARCHAR2,
      P_TRANDATE IN VARCHAR2,
      P_TRANSTIME IN VARCHAR2,
      P_ORGTRANSNUM IN VARCHAR2,
      P_RETURN OUT NUMBER,
      P_BUSDATE IN VARCHAR2,
      P_REPORT_ID IN VARCHAR2
      --V_INTERROR Out VARCHAR2
     )
     IS
     V_AUTOID NUMBER;
     V_COUNT NUMBER DEFAULT 0;
     BEGIN

SELECT COUNT(*) INTO   V_COUNT FROM STPLOGOUT WHERE MTCODE IN ('MT598A1', 'MT598A2')  AND FLD08 = P_FILE_NAME;

  IF V_COUNT = 0 THEN
        -- ma dot chot so du fld05  dang t?m thoi lay bang  0
     SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;
       INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,   TXSTATUS,
                                     FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07, FLD08,  FLD09)
             VALUES(V_AUTOID, P_MTCODE, P_TRANID, TO_DATE(P_BUSDATE, 'DD/MM/YYYY'), TO_DATE(P_BUSDATE, 'DD/MM/YYYY'),
              TO_CHAR(SYSDATE, 'HH24:mm:ss'), P_BRID   , '1',
                            P_MTCODE,  P_TRANDATE , P_TRANSTIME, V_AUTOID, '0', P_REPORT_ID, P_ORGTRANSNUM, P_FILE_NAME, P_TRANDATE);
            P_RETURN:= 1;
             COMMIT;
       ELSE
          P_RETURN:= -2;
          ROLLBACK;
      END IF;


       EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;
     END;

 -- QUANGNV GUI DIEN XAC NHAN KET QUA GIAO DICH
     PROCEDURE PROC_XAC_NHAN_KQGD
     (
      V_MTCODE IN VARCHAR2,
      V_TRANID IN VARCHAR2,
      V_BUSDATE IN VARCHAR2,
      V_BRID IN VARCHAR2,
      V_TRANDATE IN VARCHAR2,
      V_VSDTXNUM In VARCHAR2,
      V_FILE_NAME IN VARCHAR2,
      V_TXDESC IN VARCHAR2,
      V_MASAN IN VARCHAR2,
      V_RETURN OUT NUMBER
     --  V_INTERROR Out VARCHAR2
     )
     IS
        V_AUTOID NUMBER;
        V_COUNT NUMBER DEFAULT 0;
        V_MABAOCAO VARCHAR2(20);
     BEGIN

        BEGIN
         SELECT MABC INTO V_MABAOCAO FROM RPTVSD WHERE UPPER(TENFILE) = UPPER(V_FILE_NAME) AND DELETED = 0;
         EXCEPTION
         WHEN OTHERS THEN
         V_MABAOCAO := '';
        END;

        SELECT COUNT(*) INTO   V_COUNT FROM STPLOGOUT WHERE MTCODE IN ('MT598C1', 'MT598C2')  AND FLD06 = V_FILE_NAME AND FLD08 = V_MASAN;
        IF(V_COUNT =0 )then

            SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;
            -- TAM THOI KO DUNG V_ORGTRANSNUM (TAG 20c BLOCK LINK)
            /*INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                        FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07)
                VALUES(V_AUTOID, V_MTCODE, V_TRANID, TO_DATE(V_BUSDATE, 'DD/MM/YYYY'),
                         TO_DATE(V_BUSDATE, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), V_BRID   , '1',
                         V_MTCODE,  V_TRANDATE ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') , V_AUTOID, V_VSDTXNUM,
                          V_FILE_NAME,V_TXDESC);
            */
            --v_tranID = autoid of report in RPTVSD
            INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                        FLD01, FLD02, FLD03, FLD04, FLD05, FLD06, FLD07,FLD08, FLD09)
                VALUES(V_AUTOID, V_MTCODE, V_TRANID, TO_DATE(V_BUSDATE, 'DD/MM/YYYY'),
                         TO_DATE(V_BUSDATE, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), V_BRID   , '1',
                         V_MTCODE,  V_TRANDATE ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V_VSDTXNUM,
                          V_FILE_NAME,V_TXDESC,V_MASAN, V_MABAOCAO);

            v_RETURN := 1;
            COMMIT;
        else
            v_RETURN := -4;
            ROLLBACK;
        END IF;
         EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;
     END;

     -- HIEUDT_MT598CR_TPRL GUI DIEN XAC NHAN KET QUA GIAO DICH
     PROCEDURE PROC_XAC_NHAN_KQGD_TPRL
     (

      V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN VARCHAR2,
      V_RETURN OUT NUMBER
     --  V_INTERROR Out VARCHAR2
     )
     IS
        V_AUTOID NUMBER;
        V_COUNT NUMBER DEFAULT 0;
        V_COUNT_SEME NUMBER DEFAULT 0;
        V_MABAOCAO VARCHAR2(20);
        V_SEME VARCHAR2(20);
     BEGIN

       SELECT COUNT(0) INTO V_COUNT FROM stplogin WHERE MTCODE = '518_TPRL'  AND  FLD11 = V_ORDERCMD;

        IF(V_COUNT > 0 )then
            V_COUNT := 0;

            FOR V In (SELECT FLD07  from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09,FLD17)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , TO_DATE(f_busdate, 'DD/MM/YYYY'),
                                 TO_DATE(f_busdate, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_DATE(SYSDATE, 'DD/MM/YYYY') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'CONF','Xác nhận thanh toán TPRL');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('hieudt_' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        else
         V_COUNT := 0;
            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09,FLD17)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , TO_DATE(f_busdate, 'DD/MM/YYYY'),
                                 TO_DATE(f_busdate, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_DATE(SYSDATE, 'DD/MM/YYYY') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'CONF','Xác nhận thanh toán TPRL');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('hieudt_' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'Y' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        END IF;
         EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;
     END;

     -- HIEUDT_MT598CR_TPRL GUI DIEN XAC NHAN KET QUA GIAO DICH
     PROCEDURE PROC_XAC_NHAN_KQGD_TPRL_CANCEL
     (

    V_TRANID IN VARCHAR2,
      V_ORDERCMD IN VARCHAR2,
      V_TXDATE IN DATE,
      V_RETURN OUT NUMBER
     --  V_INTERROR Out VARCHAR2
     )
     IS
        V_AUTOID NUMBER;
        V_COUNT NUMBER DEFAULT 0;
        V_COUNT_SEME NUMBER DEFAULT 0;
        V_MABAOCAO VARCHAR2(20);
        V_SEME VARCHAR2(20);
     BEGIN

        PKG_LOG.LOGMSG(' HIEUDT1_' ||V_TXDATE);
        SELECT COUNT(0) INTO V_COUNT FROM stplogin WHERE MTCODE = '518_TPRL'  AND  FLD11 = V_ORDERCMD;
        IF(V_COUNT > 0 )then
            V_COUNT := 0;

            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;
                    PKG_LOG.LOGMSG(' HIEUDT ');
                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09,FLD17)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , TO_DATE(f_busdate, 'DD/MM/YYYY'),
                                 TO_DATE(f_busdate, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_DATE(SYSDATE, 'DD/MM/YYYY') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'REJT','Từ chối xác nhận thanh toán TPRL');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('hieudt_' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        else
         V_COUNT := 0;
            FOR V In (SELECT FLD07 from stplogin where autoid in (SELECT AUTOID FROM ( select max(TO_NUMBER(autoid)) AS AUTOID,FLD16 from stplogin where FLD11 = V_ORDERCMD AND  MTCODE = '518_TPRL' GROUP BY FLD16 )))
            loop
                SELECT COUNT(0) INTO V_COUNT_SEME FROM stplogout WHERE MTCODE = 'MT598CR_TPRL' AND FLD07 = V.FLD07;
                if (V_COUNT_SEME = 0 ) then
                    SELECT STPLOGOUT_SEQ.NEXTVAL INTO V_AUTOID  FROM DUAL;

                    INSERT INTO STPLOGOUT  (AUTOID, MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID,TXSTATUS,
                                FLD01, FLD02, FLD03, FLD04, FLD07, FLD08, FLD09,FLD17)
                    VALUES(V_AUTOID, 'MT598CR_TPRL', V_TRANID , TO_DATE(f_busdate, 'DD/MM/YYYY'),
                                 TO_DATE(f_busdate, 'DD/MM/YYYY'), TO_CHAR(SYSDATE, 'HH24:mm:ss'), ''   , '1',
                                 'MT598CR_TPRL',  TO_DATE(SYSDATE, 'DD/MM/YYYY') ,  TO_CHAR(SYSDATE, 'HH24:mm:ss') ,V_AUTOID , V.FLD07,
                                  V_ORDERCMD,'REJT','Từ chối xác nhận thanh toán TPRL');
                     SELECT COUNT(0) INTO V_COUNT FROM ODMAST WHERE   ORDERCMD = V_ORDERCMD;
                     PKG_LOG.LOGMSG ('hieudt_' || V_COUNT);
                    if (V_COUNT > 0) then
                        UPDATE ODMAST SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    else
                        UPDATE odmast_hist SET COMPARED_TPRL = 'R',SEND_VSD_TPRL = '' WHERE ORDERCMD = V_ORDERCMD;
                    end if;
                    v_RETURN := 1;
                end if;
            END LOOp;
             v_RETURN := 1;
            COMMIT;
        END IF;
         EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;
     END;


     PROCEDURE PROC_COMPARE_SEVSD
     (
        v_result OUT se_cursor,
       v_ma_sanGD IN VARCHAR2,
       V_TXDATE IN VARCHAR
     )
     is
        V_SanGD VARCHAR(20 CHAR);
     BEGIN
     PKG_LOG.LOGMSG('PROC_COMPARE_SEVSD:' || v_ma_sanGD);

      if (v_ma_sanGD = '0000') then
          V_SanGD := 'ALL';
        else
          V_SanGD := v_ma_sanGD;
        end if;
        --Thuc hien xoa bang SEVSD
        DELETE FROM SEVSD;
        --Insert all SEMAST
        -- INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                     --CTT_DSB, HCCN_DSB) SELECT AFACCTNO,SYMBOL,AFNAME,GD,CGD,CC,CTT,HCCN
          --FROM view_compare_vsd_new ;
        --Insert SEMAST where  v_ma_sanGD
           INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                     CTT_DSB, HCCN_DSB, MARKET_DSB) SELECT AFACCTNO,SYMBOL,AFNAME,GD,CGD,CC,CTT,HCCN,MARKET_DSB from
           (SELECT distinct v.AFACCTNO,v.SYMBOL,v.AFNAME,v.GD,v.CGD,v.CC,v.CTT,v.HCCN, v.MARKET_DSB
                FROM (
                  select AFACCTID AFACCTNO,
       FULLNAME AFNAME,
       SECID SYMBOL,
       (  NVL (TRADEQTTY, 0)
        + NVL (VOTINGREFQTTY, 0)
        + NVL (DIVIDENDREFQTTY, 0)
        + NVL (RETURNREFQTTY, 0)
        + NVL (OTHERREFQTTY, 0)
        + NVL (BLOCKEDQTTY, 0)
        + NVL (ODBLOCKQTTY, 0)
        + NVL (WITHDRAWQTTY, 0)
        + NVL (TRANSFERQTTY, 0))
          GD,

          (NVL (LISTINGQTTY, 0)
        + NVL (RELISTINGQTTY, 0))
          CGD,

          (NVL (MORTAGEQTTY, 0)) CC,

           (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

           (NVL (RESTRICTEDQTTY, 0)) HCCN,
           MARKET_CODE MARKET_DSB
from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID", "MARKET_CODE"
  FROM (SELECT *
          FROM (SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID,
                       M.MARKET_CODE
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       markets M,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0
                               AND CM.DELETED = 0
                               --AF.AFLEVEL = 1
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.aflevel = 1
                       AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID(+) = CA.SECID
                            AND S.AFACCTID(+) = CA.AFACCTID)
                       AND M.MARKET_ID = SE.MARKETID
                       AND NVL(se.individual_bonds,'N') = 'Y'
                UNION ALL
                SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID,
                       M.MARKET_CODE
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       markets M,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0

                               AND CM.DELETED = 0
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.AFLEVEL = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                      AND NVL(se.individual_bonds,'N') = 'Y'
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID = CA.SECID(+)
                            AND S.AFACCTID = CA.AFACCTID(+))
                             AND M.MARKET_ID = SE.MARKETID
           )
         WHERE   TRADEQTTY
               + RESTRICTEDQTTY
               + VOTINGREFQTTY
               + DIVIDENDREFQTTY
               + RETURNREFQTTY
               + OTHERREFQTTY
               + MORTAGEQTTY
               + BLOCKEDQTTY
               + SECUREDQTTY
               + WITHDRAWQTTY
               + TRANSFERQTTY
               + NETTINGQTTY
               + CAQTTY
               + LISTINGQTTY
               + RELISTINGQTTY
               + RECEIVINGQTTY
               + KEEPINGQTTY
               + ASSETVALUE
               + CUSTODYQTTY
               + ODBLOCKQTTY <> 0) T
 WHERE 0 = 0 AND T.HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
)
                ) v
                left join  (
                SELECT

               CASE WHEN  t.INDIVIDUAL_BONDS = 'Y' THEN '0008'
                 WHEN m.market_code   = 'HNX' then '0001'
                 WHEN m.market_code = 'HOSE' then '0002'
                 WHEN m.market_code = 'UPCOM' then '0003'
                 WHEN m.market_code ='TPCP_CB' then '0004'
                 WHEN m.market_code = 'DCCNY' then '0007'
                  WHEN m.market_code ='TPRL' then '0008'
                else m.market_code  end as masan ,t.* from  (select marketid,symbol,  NVL( securities.INDIVIDUAL_BONDS,'N') INDIVIDUAL_BONDS from securities  where symbol in (
                  SELECT SYMBOL FROM (
                    select AFACCTID AFACCTNO,
       FULLNAME AFNAME,
       SECID SYMBOL,
       (  NVL (TRADEQTTY, 0)
        + NVL (VOTINGREFQTTY, 0)
        + NVL (DIVIDENDREFQTTY, 0)
        + NVL (RETURNREFQTTY, 0)
        + NVL (OTHERREFQTTY, 0)
        + NVL (BLOCKEDQTTY, 0)
        + NVL (ODBLOCKQTTY, 0)
        + NVL (WITHDRAWQTTY, 0)
        + NVL (TRANSFERQTTY, 0))
          GD,

          (NVL (LISTINGQTTY, 0)
        + NVL (RELISTINGQTTY, 0))
          CGD,

          (NVL (MORTAGEQTTY, 0)) CC,

           (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

           (NVL (RESTRICTEDQTTY, 0)) HCCN
from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID"
  FROM (SELECT *
          FROM (SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0
                               AND CM.DELETED = 0
                               --AF.AFLEVEL = 1
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.aflevel = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                      AND NVL(se.individual_bonds,'N') = 'Y'
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID(+) = CA.SECID
                            AND S.AFACCTID(+) = CA.AFACCTID)
                UNION ALL
                SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0

                               AND CM.DELETED = 0
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.AFLEVEL = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                      AND NVL(se.individual_bonds,'N') = 'Y'
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID = CA.SECID(+)
                            AND S.AFACCTID = CA.AFACCTID(+))

           )
         WHERE   TRADEQTTY
               + RESTRICTEDQTTY
               + VOTINGREFQTTY
               + DIVIDENDREFQTTY
               + RETURNREFQTTY
               + OTHERREFQTTY
               + MORTAGEQTTY
               + BLOCKEDQTTY
               + SECUREDQTTY
               + WITHDRAWQTTY
               + TRANSFERQTTY
               + NETTINGQTTY
               + CAQTTY
               + LISTINGQTTY
               + RELISTINGQTTY
               + RECEIVINGQTTY
               + KEEPINGQTTY
               + ASSETVALUE
               + CUSTODYQTTY
               + ODBLOCKQTTY <> 0) T
 WHERE 0 = 0 AND T.HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
)
                  )
                  )) t
                 left join markets m on t.marketid = m.market_id) b on v.SYMBOL = b.SYMBOL where b.masan like (Case V_SanGD when 'ALL' THEN '%%' ELSE V_SanGD END )  )
    UNION ALL -- Hungnd update lấy thêm hist
    SELECT AFACCTNO,SYMBOL,AFNAME,GD,CGD,CC,CTT,HCCN,MARKET_DSB from
               (SELECT distinct v.AFACCTNO,v.SYMBOL,v.AFNAME,v.GD,v.CGD,v.CC,v.CTT,v.HCCN, v.MARKET_DSB
                    FROM (
                      select AFACCTID AFACCTNO,
           FULLNAME AFNAME,
           SECID SYMBOL,
           (  NVL (TRADEQTTY, 0)
            + NVL (VOTINGREFQTTY, 0)
            + NVL (DIVIDENDREFQTTY, 0)
            + NVL (RETURNREFQTTY, 0)
            + NVL (OTHERREFQTTY, 0)
            + NVL (BLOCKEDQTTY, 0)
            + NVL (ODBLOCKQTTY, 0)
            + NVL (WITHDRAWQTTY, 0)
            + NVL (TRANSFERQTTY, 0))
              GD,

              (NVL (LISTINGQTTY, 0)
            + NVL (RELISTINGQTTY, 0))
              CGD,

              (NVL (MORTAGEQTTY, 0)) CC,

               (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

               (NVL (RESTRICTEDQTTY, 0)) HCCN,
               MARKET_CODE MARKET_DSB
    from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID", "MARKET_CODE"
      FROM (SELECT *
              FROM (SELECT S.HISTDATE,
                           AF.AFACCTNO AFACCTID,
                           AF.AFNAME FULLNAME,
                           C.BRID,
                           SE.SYMBOL SECID,
                           SE.NAME SECNAME,
                           A.VN_CDCONTENT STATUS,
                           S.TRADEQTTY,
                           S.RESTRICTEDQTTY,
                           S.VOTINGREFQTTY,
                           S.DIVIDENDREFQTTY,
                           S.RETURNREFQTTY,
                           S.OTHERREFQTTY,
                           S.MORTAGEQTTY,
                           S.BLOCKEDQTTY,
                           S.ODBLOCKQTTY,
                           S.SECUREDQTTY,
                           S.WITHDRAWQTTY,
                           S.DEPOSITQTTY,
                           S.TRANSFERQTTY,
                           NVL (CA.QTTY, 0) CAQTTY,
                           S.LISTINGQTTY,
                           S.RELISTINGQTTY,
                           S.NETTINGQTTY,
                           S.RECEIVINGQTTY,
                           S.LOANQTTY,
                           S.CUSTODYQTTY,
                           S.KEEPINGQTTY,
                           S.ASSETVALUE,
                           S.COSTPRICE,
                           S.SEACCTID,
                           M.MARKET_CODE
                      FROM SEMAST_HIST S,
                           ALLCODE A,
                           AFMAST AF,
                           SECURITIES SE,
                           markets M,
                           CFMAST C,
                           (SELECT SUM (CA.QUANTITY) QTTY,
                                   CA.AFACCTID,
                                   (CASE
                                       WHEN CM.CATYPE IN ('07', '08')
                                       THEN
                                          CM.REFSECID
                                       ELSE
                                          CM.SECID
                                    END)
                                      SECID,
                                   CA.TLTXCD
                              FROM CATRAN CA, CAMAST CM
                             WHERE     CA.CAID = CM.CAID
                                   AND CA.DELETED = 0
                                   AND CM.DELETED = 0
                                   --AF.AFLEVEL = 1
                                   AND CA.AFACCTID IS NOT NULL
                                   AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                        OR (CM.STATUS = '09'
                                            AND CM.CAID NOT IN
                                                     (SELECT CAID
                                                        FROM CATRAN
                                                       WHERE     TLTXCD = '3301'
                                                             AND DELETED = 0
                                                             AND STATUS = 4)))
                                   AND ( (CM.CATYPE IN ('02', '03', '05')
                                          AND CA.TLTXCD = '3311')
                                        OR (CM.CATYPE IN ('06', '07')
                                            AND CA.TLTXCD = '3331')
                                        OR (CM.CATYPE IN ('08')
                                            AND CA.TLTXCD = '3343'))
                            GROUP BY CA.AFACCTID,
                                     CM.CATYPE,
                                     CA.TLTXCD,
                                     CM.SECID,
                                     CM.REFSECID) CA
                     WHERE     S.DELETED = 0
                           AND C.CIFNO = AF.CIFNO
                           AND A.CDTYPE = 'AFMAST'
                           AND A.CDNAME = 'STATUS'
                           AND AF.STATUS = A.CDVAL
                           AND AF.aflevel = 1
                          AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                          AND NVL(se.individual_bonds,'N') = 'Y'
                           AND S.AFACCTID = AF.AFACCTID
                           AND S.SECID = SE.SECID
                           AND (S.SECID(+) = CA.SECID
                                AND S.AFACCTID(+) = CA.AFACCTID)
                           AND M.MARKET_ID = SE.MARKETID
                    UNION ALL
                    SELECT S.HISTDATE,
                           AF.AFACCTNO AFACCTID,
                           AF.AFNAME FULLNAME,
                           C.BRID,
                           SE.SYMBOL SECID,
                           SE.NAME SECNAME,
                           A.VN_CDCONTENT STATUS,
                           S.TRADEQTTY,
                           S.RESTRICTEDQTTY,
                           S.VOTINGREFQTTY,
                           S.DIVIDENDREFQTTY,
                           S.RETURNREFQTTY,
                           S.OTHERREFQTTY,
                           S.MORTAGEQTTY,
                           S.BLOCKEDQTTY,
                           S.ODBLOCKQTTY,
                           S.SECUREDQTTY,
                           S.WITHDRAWQTTY,
                           S.DEPOSITQTTY,
                           S.TRANSFERQTTY,
                           NVL (CA.QTTY, 0) CAQTTY,
                           S.LISTINGQTTY,
                           S.RELISTINGQTTY,
                           S.NETTINGQTTY,
                           S.RECEIVINGQTTY,
                           S.LOANQTTY,
                           S.CUSTODYQTTY,
                           S.KEEPINGQTTY,
                           S.ASSETVALUE,
                           S.COSTPRICE,
                           S.SEACCTID,
                           M.MARKET_CODE
                      FROM SEMAST_HIST S,
                           ALLCODE A,
                           AFMAST AF,
                           SECURITIES SE,
                           markets M,
                           CFMAST C,
                           (SELECT SUM (CA.QUANTITY) QTTY,
                                   CA.AFACCTID,
                                   (CASE
                                       WHEN CM.CATYPE IN ('07', '08')
                                       THEN
                                          CM.REFSECID
                                       ELSE
                                          CM.SECID
                                    END)
                                      SECID,
                                   CA.TLTXCD
                              FROM CATRAN CA, CAMAST CM
                             WHERE     CA.CAID = CM.CAID
                                   AND CA.DELETED = 0

                                   AND CM.DELETED = 0
                                   AND CA.AFACCTID IS NOT NULL
                                   AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                        OR (CM.STATUS = '09'
                                            AND CM.CAID NOT IN
                                                     (SELECT CAID
                                                        FROM CATRAN
                                                       WHERE     TLTXCD = '3301'
                                                             AND DELETED = 0
                                                             AND STATUS = 4)))
                                   AND ( (CM.CATYPE IN ('02', '03', '05')
                                          AND CA.TLTXCD = '3311')
                                        OR (CM.CATYPE IN ('06', '07')
                                            AND CA.TLTXCD = '3331')
                                        OR (CM.CATYPE IN ('08')
                                            AND CA.TLTXCD = '3343'))
                            GROUP BY CA.AFACCTID,
                                     CM.CATYPE,
                                     CA.TLTXCD,
                                     CM.SECID,
                                     CM.REFSECID) CA
                     WHERE     S.DELETED = 0
                           AND C.CIFNO = AF.CIFNO
                           AND A.CDTYPE = 'AFMAST'
                           AND A.CDNAME = 'STATUS'
                           AND AF.STATUS = A.CDVAL
                           AND AF.AFLEVEL = 1
                          AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                          AND NVL(se.individual_bonds,'N') = 'Y'
                           AND S.AFACCTID = AF.AFACCTID
                           AND S.SECID = SE.SECID
                           AND (S.SECID = CA.SECID(+)
                                AND S.AFACCTID = CA.AFACCTID(+))
                                 AND M.MARKET_ID = SE.MARKETID
               )
             WHERE   TRADEQTTY
                   + RESTRICTEDQTTY
                   + VOTINGREFQTTY
                   + DIVIDENDREFQTTY
                   + RETURNREFQTTY
                   + OTHERREFQTTY
                   + MORTAGEQTTY
                   + BLOCKEDQTTY
                   + SECUREDQTTY
                   + WITHDRAWQTTY
                   + TRANSFERQTTY
                   + NETTINGQTTY
                   + CAQTTY
                   + LISTINGQTTY
                   + RELISTINGQTTY
                   + RECEIVINGQTTY
                   + KEEPINGQTTY
                   + ASSETVALUE
                   + CUSTODYQTTY
                   + ODBLOCKQTTY <> 0) T
     WHERE 0 = 0 AND HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
    )
                    ) v
                    left join  (
                    SELECT

                   CASE WHEN  t.INDIVIDUAL_BONDS = 'Y' THEN '0008'
                     WHEN m.market_code   = 'HNX' then '0001'
                     WHEN m.market_code = 'HOSE' then '0002'
                     WHEN m.market_code = 'UPCOM' then '0003'
                     WHEN m.market_code ='TPRLTPCP_CB' then '0004'
                     WHEN m.market_code = 'DCCNY' then '0007'
                      WHEN m.market_code ='' then '0008'
                    else m.market_code  end as masan ,t.* from  (select marketid,symbol,  NVL( securities.INDIVIDUAL_BONDS,'N') INDIVIDUAL_BONDS from securities  where symbol in (
                      SELECT SYMBOL FROM (
                        select AFACCTID AFACCTNO,
           FULLNAME AFNAME,
           SECID SYMBOL,
           (  NVL (TRADEQTTY, 0)
            + NVL (VOTINGREFQTTY, 0)
            + NVL (DIVIDENDREFQTTY, 0)
            + NVL (RETURNREFQTTY, 0)
            + NVL (OTHERREFQTTY, 0)
            + NVL (BLOCKEDQTTY, 0)
            + NVL (ODBLOCKQTTY, 0)
            + NVL (WITHDRAWQTTY, 0)
            + NVL (TRANSFERQTTY, 0))
              GD,

              (NVL (LISTINGQTTY, 0)
            + NVL (RELISTINGQTTY, 0))
              CGD,

              (NVL (MORTAGEQTTY, 0)) CC,

               (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

               (NVL (RESTRICTEDQTTY, 0)) HCCN
    from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID"
      FROM (SELECT *
              FROM (SELECT S.HISTDATE,
                           AF.AFACCTNO AFACCTID,
                           AF.AFNAME FULLNAME,
                           C.BRID,
                           SE.SYMBOL SECID,
                           SE.NAME SECNAME,
                           A.VN_CDCONTENT STATUS,
                           S.TRADEQTTY,
                           S.RESTRICTEDQTTY,
                           S.VOTINGREFQTTY,
                           S.DIVIDENDREFQTTY,
                           S.RETURNREFQTTY,
                           S.OTHERREFQTTY,
                           S.MORTAGEQTTY,
                           S.BLOCKEDQTTY,
                           S.ODBLOCKQTTY,
                           S.SECUREDQTTY,
                           S.WITHDRAWQTTY,
                           S.DEPOSITQTTY,
                           S.TRANSFERQTTY,
                           NVL (CA.QTTY, 0) CAQTTY,
                           S.LISTINGQTTY,
                           S.RELISTINGQTTY,
                           S.NETTINGQTTY,
                           S.RECEIVINGQTTY,
                           S.LOANQTTY,
                           S.CUSTODYQTTY,
                           S.KEEPINGQTTY,
                           S.ASSETVALUE,
                           S.COSTPRICE,
                           S.SEACCTID
                      FROM SEMAST_HIST S,
                           ALLCODE A,
                           AFMAST AF,
                           SECURITIES SE,
                           CFMAST C,
                           (SELECT SUM (CA.QUANTITY) QTTY,
                                   CA.AFACCTID,
                                   (CASE
                                       WHEN CM.CATYPE IN ('07', '08')
                                       THEN
                                          CM.REFSECID
                                       ELSE
                                          CM.SECID
                                    END)
                                      SECID,
                                   CA.TLTXCD
                              FROM CATRAN CA, CAMAST CM
                             WHERE     CA.CAID = CM.CAID
                                   AND CA.DELETED = 0
                                   AND CM.DELETED = 0
                                   --AF.AFLEVEL = 1
                                   AND CA.AFACCTID IS NOT NULL
                                   AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                        OR (CM.STATUS = '09'
                                            AND CM.CAID NOT IN
                                                     (SELECT CAID
                                                        FROM CATRAN
                                                       WHERE     TLTXCD = '3301'
                                                             AND DELETED = 0
                                                             AND STATUS = 4)))
                                   AND ( (CM.CATYPE IN ('02', '03', '05')
                                          AND CA.TLTXCD = '3311')
                                        OR (CM.CATYPE IN ('06', '07')
                                            AND CA.TLTXCD = '3331')
                                        OR (CM.CATYPE IN ('08')
                                            AND CA.TLTXCD = '3343'))
                            GROUP BY CA.AFACCTID,
                                     CM.CATYPE,
                                     CA.TLTXCD,
                                     CM.SECID,
                                     CM.REFSECID) CA
                     WHERE     S.DELETED = 0
                           AND C.CIFNO = AF.CIFNO
                           AND A.CDTYPE = 'AFMAST'
                           AND A.CDNAME = 'STATUS'
                           AND AF.STATUS = A.CDVAL
                           AND AF.aflevel = 1
                          AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                          AND NVL(se.individual_bonds,'N') = 'Y'
                           AND S.AFACCTID = AF.AFACCTID
                           AND S.SECID = SE.SECID
                           AND (S.SECID(+) = CA.SECID
                                AND S.AFACCTID(+) = CA.AFACCTID)
                    UNION ALL
                    SELECT S.HISTDATE,
                           AF.AFACCTNO AFACCTID,
                           AF.AFNAME FULLNAME,
                           C.BRID,
                           SE.SYMBOL SECID,
                           SE.NAME SECNAME,
                           A.VN_CDCONTENT STATUS,
                           S.TRADEQTTY,
                           S.RESTRICTEDQTTY,
                           S.VOTINGREFQTTY,
                           S.DIVIDENDREFQTTY,
                           S.RETURNREFQTTY,
                           S.OTHERREFQTTY,
                           S.MORTAGEQTTY,
                           S.BLOCKEDQTTY,
                           S.ODBLOCKQTTY,
                           S.SECUREDQTTY,
                           S.WITHDRAWQTTY,
                           S.DEPOSITQTTY,
                           S.TRANSFERQTTY,
                           NVL (CA.QTTY, 0) CAQTTY,
                           S.LISTINGQTTY,
                           S.RELISTINGQTTY,
                           S.NETTINGQTTY,
                           S.RECEIVINGQTTY,
                           S.LOANQTTY,
                           S.CUSTODYQTTY,
                           S.KEEPINGQTTY,
                           S.ASSETVALUE,
                           S.COSTPRICE,
                           S.SEACCTID
                      FROM SEMAST_HIST S,
                           ALLCODE A,
                           AFMAST AF,
                           SECURITIES SE,
                           CFMAST C,
                           (SELECT SUM (CA.QUANTITY) QTTY,
                                   CA.AFACCTID,
                                   (CASE
                                       WHEN CM.CATYPE IN ('07', '08')
                                       THEN
                                          CM.REFSECID
                                       ELSE
                                          CM.SECID
                                    END)
                                      SECID,
                                   CA.TLTXCD
                              FROM CATRAN CA, CAMAST CM
                             WHERE     CA.CAID = CM.CAID
                                   AND CA.DELETED = 0

                                   AND CM.DELETED = 0
                                   AND CA.AFACCTID IS NOT NULL
                                   AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                        OR (CM.STATUS = '09'
                                            AND CM.CAID NOT IN
                                                     (SELECT CAID
                                                        FROM CATRAN
                                                       WHERE     TLTXCD = '3301'
                                                             AND DELETED = 0
                                                             AND STATUS = 4)))
                                   AND ( (CM.CATYPE IN ('02', '03', '05')
                                          AND CA.TLTXCD = '3311')
                                        OR (CM.CATYPE IN ('06', '07')
                                            AND CA.TLTXCD = '3331')
                                        OR (CM.CATYPE IN ('08')
                                            AND CA.TLTXCD = '3343'))
                            GROUP BY CA.AFACCTID,
                                     CM.CATYPE,
                                     CA.TLTXCD,
                                     CM.SECID,
                                     CM.REFSECID) CA
                     WHERE     S.DELETED = 0
                           AND C.CIFNO = AF.CIFNO
                           AND A.CDTYPE = 'AFMAST'
                           AND A.CDNAME = 'STATUS'
                           AND AF.STATUS = A.CDVAL
                           AND AF.AFLEVEL = 1
                          AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                          AND NVL(se.individual_bonds,'N') = 'Y'
                           AND S.AFACCTID = AF.AFACCTID
                           AND S.SECID = SE.SECID
                           AND (S.SECID = CA.SECID(+)
                                AND S.AFACCTID = CA.AFACCTID(+))

               )
             WHERE   TRADEQTTY
                   + RESTRICTEDQTTY
                   + VOTINGREFQTTY
                   + DIVIDENDREFQTTY
                   + RETURNREFQTTY
                   + OTHERREFQTTY
                   + MORTAGEQTTY
                   + BLOCKEDQTTY
                   + SECUREDQTTY
                   + WITHDRAWQTTY
                   + TRANSFERQTTY
                   + NETTINGQTTY
                   + CAQTTY
                   + LISTINGQTTY
                   + RELISTINGQTTY
                   + RECEIVINGQTTY
                   + KEEPINGQTTY
                   + ASSETVALUE
                   + CUSTODYQTTY
                   + ODBLOCKQTTY <> 0) T
     WHERE 0 = 0 AND T.HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
    )
                      )
                      )) t
                     left join markets m on t.marketid = m.market_id) b on v.SYMBOL = b.SYMBOL where b.masan like (Case V_SanGD when 'ALL' THEN '%%' ELSE V_SanGD END )  );

        pkg_log.LOGMSG('V_SanGD_' || V_SanGD);
        -- Lay du lieu tu bao cao DE083
        OPEN v_result for
        SELECT ROWNUM,T.* from (SELECT * FROM RPTVSD A
                WHERE MABC = 'DE083' AND DELETED = 0 AND SAN_GD like (Case V_SanGD when 'ALL' THEN '%%' ELSE V_SanGD END ) AND  CREATEDDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') AND TPRL = 'Y' ORDER BY CREATEDDATE DESC) T ;

    COMMIT;
        EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;

     end ;


     PROCEDURE PROC_COMPARE_SEVSD_DE065
     (
       v_result OUT se_cursor,
       v_ma_sanGD IN VARCHAR2,
       V_TXDATE IN VARCHAR
     )
     is
        V_SanGD VARCHAR(20 CHAR);
     BEGIN
     PKG_LOG.LOGMSG('PROC_COMPARE_SEVSD:' || v_ma_sanGD);

      if (v_ma_sanGD = '0000') then
          V_SanGD := 'ALL';
        else
          V_SanGD := v_ma_sanGD;
        end if;
        --Thuc hien xoa bang SEVSD
        DELETE FROM SEVSD;
        --Insert all SEMAST
        -- INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                     --CTT_DSB, HCCN_DSB) SELECT AFACCTNO,SYMBOL,AFNAME,GD,CGD,CC,CTT,HCCN
          --FROM view_compare_vsd_new ;
        --Insert SEMAST where  v_ma_sanGD
           INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                     CTT_DSB, HCCN_DSB, MARKET_DSB) SELECT AFACCTNO,SYMBOL,AFNAME,GD,CGD,CC,CTT,HCCN,MARKET_DSB from
           (SELECT distinct v.AFACCTNO,v.SYMBOL,v.AFNAME,v.GD,v.CGD,v.CC,v.CTT,v.HCCN, v.MARKET_DSB
                FROM (
                  select AFACCTID AFACCTNO,
       FULLNAME AFNAME,
       SECID SYMBOL,
       (  NVL (TRADEQTTY, 0)
        + NVL (VOTINGREFQTTY, 0)
        + NVL (DIVIDENDREFQTTY, 0)
        + NVL (RETURNREFQTTY, 0)
        + NVL (OTHERREFQTTY, 0)
        + NVL (BLOCKEDQTTY, 0)
        + NVL (ODBLOCKQTTY, 0)
        + NVL (WITHDRAWQTTY, 0)
        + NVL (TRANSFERQTTY, 0))
          GD,

          (NVL (LISTINGQTTY, 0)
        + NVL (RELISTINGQTTY, 0))
          CGD,

          (NVL (MORTAGEQTTY, 0)) CC,

           (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

           (NVL (RESTRICTEDQTTY, 0)) HCCN,
           MARKET_CODE MARKET_DSB
from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID", "MARKET_CODE"
  FROM (SELECT *
          FROM (SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID,
                       M.MARKET_CODE
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       markets M,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0
                               AND CM.DELETED = 0
                               --AF.AFLEVEL = 1
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.aflevel = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID(+) = CA.SECID
                            AND S.AFACCTID(+) = CA.AFACCTID)
                       AND M.MARKET_ID = SE.MARKETID
                UNION ALL
                SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID,
                       M.MARKET_CODE
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       markets M,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0

                               AND CM.DELETED = 0
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.AFLEVEL = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID = CA.SECID(+)
                            AND S.AFACCTID = CA.AFACCTID(+))
                             AND M.MARKET_ID = SE.MARKETID
           )
         WHERE   TRADEQTTY
               + RESTRICTEDQTTY
               + VOTINGREFQTTY
               + DIVIDENDREFQTTY
               + RETURNREFQTTY
               + OTHERREFQTTY
               + MORTAGEQTTY
               + BLOCKEDQTTY
               + SECUREDQTTY
               + WITHDRAWQTTY
               + TRANSFERQTTY
               + NETTINGQTTY
               + CAQTTY
               + LISTINGQTTY
               + RELISTINGQTTY
               + RECEIVINGQTTY
               + KEEPINGQTTY
               + ASSETVALUE
               + CUSTODYQTTY
               + ODBLOCKQTTY <> 0) T
 WHERE 0 = 0 AND T.HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
)
                ) v
                left join  (
                SELECT

               CASE WHEN  t.INDIVIDUAL_BONDS = 'Y' THEN '0008'
                 WHEN m.market_code   = 'HNX' then '0001'
                 WHEN m.market_code = 'HOSE' then '0002'
                 WHEN m.market_code = 'UPCOM' then '0003'
                 WHEN m.market_code ='TPCP_CB' then '0004'
                 WHEN m.market_code = 'DCCNY' then '0007'
                  WHEN m.market_code ='TPRL' then '0008'
                else m.market_code  end as masan ,t.* from  (select marketid,symbol,  NVL( securities.INDIVIDUAL_BONDS,'N') INDIVIDUAL_BONDS from securities  where symbol in (
                  SELECT SYMBOL FROM (
                    select AFACCTID AFACCTNO,
       FULLNAME AFNAME,
       SECID SYMBOL,
       (  NVL (TRADEQTTY, 0)
        + NVL (VOTINGREFQTTY, 0)
        + NVL (DIVIDENDREFQTTY, 0)
        + NVL (RETURNREFQTTY, 0)
        + NVL (OTHERREFQTTY, 0)
        + NVL (BLOCKEDQTTY, 0)
        + NVL (ODBLOCKQTTY, 0)
        + NVL (WITHDRAWQTTY, 0)
        + NVL (TRANSFERQTTY, 0))
          GD,

          (NVL (LISTINGQTTY, 0)
        + NVL (RELISTINGQTTY, 0))
          CGD,

          (NVL (MORTAGEQTTY, 0)) CC,

           (NVL (NETTINGQTTY, 0) + NVL (SECUREDQTTY, 0)) CTT,

           (NVL (RESTRICTEDQTTY, 0)) HCCN
from (SELECT "HISTDATE","AFACCTID","FULLNAME","BRID","SECID","SECNAME","STATUS","TRADEQTTY","RESTRICTEDQTTY","VOTINGREFQTTY","DIVIDENDREFQTTY","RETURNREFQTTY","OTHERREFQTTY","MORTAGEQTTY","BLOCKEDQTTY","ODBLOCKQTTY","SECUREDQTTY","WITHDRAWQTTY","DEPOSITQTTY","TRANSFERQTTY","CAQTTY","LISTINGQTTY","RELISTINGQTTY","NETTINGQTTY","RECEIVINGQTTY","LOANQTTY","CUSTODYQTTY","KEEPINGQTTY","ASSETVALUE","COSTPRICE","SEACCTID"
  FROM (SELECT *
          FROM (SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0
                               AND CM.DELETED = 0
                               --AF.AFLEVEL = 1
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.aflevel = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID(+) = CA.SECID
                            AND S.AFACCTID(+) = CA.AFACCTID)
                UNION ALL
                SELECT TO_DATE (SY.PARAMVALUE, 'DD/MM/YYYY') HISTDATE,
                       AF.AFACCTNO AFACCTID,
                       AF.AFNAME FULLNAME,
                       C.BRID,
                       SE.SYMBOL SECID,
                       SE.NAME SECNAME,
                       A.VN_CDCONTENT STATUS,
                       S.TRADEQTTY,
                       S.RESTRICTEDQTTY,
                       S.VOTINGREFQTTY,
                       S.DIVIDENDREFQTTY,
                       S.RETURNREFQTTY,
                       S.OTHERREFQTTY,
                       S.MORTAGEQTTY,
                       S.BLOCKEDQTTY,
                       S.ODBLOCKQTTY,
                       S.SECUREDQTTY,
                       S.WITHDRAWQTTY,
                       S.DEPOSITQTTY,
                       S.TRANSFERQTTY,
                       NVL (CA.QTTY, 0) CAQTTY,
                       S.LISTINGQTTY,
                       S.RELISTINGQTTY,
                       S.NETTINGQTTY,
                       S.RECEIVINGQTTY,
                       S.LOANQTTY,
                       S.CUSTODYQTTY,
                       S.KEEPINGQTTY,
                       S.ASSETVALUE,
                       S.COSTPRICE,
                       S.SEACCTID
                  FROM SYSPARAMS SY,
                       SEMAST S,
                       ALLCODE A,
                       AFMAST AF,
                       SECURITIES SE,
                       CFMAST C,
                       (SELECT SUM (CA.QUANTITY) QTTY,
                               CA.AFACCTID,
                               (CASE
                                   WHEN CM.CATYPE IN ('07', '08')
                                   THEN
                                      CM.REFSECID
                                   ELSE
                                      CM.SECID
                                END)
                                  SECID,
                               CA.TLTXCD
                          FROM CATRAN CA, CAMAST CM
                         WHERE     CA.CAID = CM.CAID
                               AND CA.DELETED = 0

                               AND CM.DELETED = 0
                               AND CA.AFACCTID IS NOT NULL
                               AND (CM.STATUS NOT IN ('08', '10', '11', '09')
                                    OR (CM.STATUS = '09'
                                        AND CM.CAID NOT IN
                                                 (SELECT CAID
                                                    FROM CATRAN
                                                   WHERE     TLTXCD = '3301'
                                                         AND DELETED = 0
                                                         AND STATUS = 4)))
                               AND ( (CM.CATYPE IN ('02', '03', '05')
                                      AND CA.TLTXCD = '3311')
                                    OR (CM.CATYPE IN ('06', '07')
                                        AND CA.TLTXCD = '3331')
                                    OR (CM.CATYPE IN ('08')
                                        AND CA.TLTXCD = '3343'))
                        GROUP BY CA.AFACCTID,
                                 CM.CATYPE,
                                 CA.TLTXCD,
                                 CM.SECID,
                                 CM.REFSECID) CA
                 WHERE     S.DELETED = 0
                       AND C.CIFNO = AF.CIFNO
                       AND A.CDTYPE = 'AFMAST'
                       AND A.CDNAME = 'STATUS'
                       AND AF.STATUS = A.CDVAL
                       AND AF.AFLEVEL = 1
                      AND SE.type in ('001','002','011', '012','013','041','033','021','031')
                       AND S.AFACCTID = AF.AFACCTID
                       AND S.SECID = SE.SECID
                       AND SY.PARAMGRP = 'SYSTEM'
                       AND SY.PARAMNAME = 'BUSDATE'
                       AND (S.SECID = CA.SECID(+)
                            AND S.AFACCTID = CA.AFACCTID(+))

           )
         WHERE   TRADEQTTY
               + RESTRICTEDQTTY
               + VOTINGREFQTTY
               + DIVIDENDREFQTTY
               + RETURNREFQTTY
               + OTHERREFQTTY
               + MORTAGEQTTY
               + BLOCKEDQTTY
               + SECUREDQTTY
               + WITHDRAWQTTY
               + TRANSFERQTTY
               + NETTINGQTTY
               + CAQTTY
               + LISTINGQTTY
               + RELISTINGQTTY
               + RECEIVINGQTTY
               + KEEPINGQTTY
               + ASSETVALUE
               + CUSTODYQTTY
               + ODBLOCKQTTY <> 0) T
             WHERE 0 = 0 AND T.HISTDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') /*( select to_date(paramvalue,'DD/MM/YYYY')  from sysparams where paramname  = 'BUSDATE' )*/
            )
                  )
                  )) t
                 left join markets m on t.marketid = m.market_id) b on v.SYMBOL = b.SYMBOL where b.masan like (Case V_SanGD when 'ALL' THEN '%%' ELSE V_SanGD END )  );

        pkg_log.LOGMSG('V_SanGD_' || V_SanGD|| ', V_TXDATE = '||V_TXDATE);
        -- Lay du lieu tu bao cao DE065
        OPEN v_result for
        SELECT ROWNUM,T.* from (SELECT * FROM RPTVSD A
                WHERE MABC = 'DE065' AND DELETED = 0 AND SAN_GD like (Case V_SanGD when 'ALL' THEN '%%' ELSE V_SanGD END ) AND  CREATEDDATE = TO_DATE(V_TXDATE,'DD/MM/YYYY') ORDER BY CREATEDDATE DESC) T ;

    COMMIT;
        EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;

     end ;


  PROCEDURE PROC_INSERT_COMPARE_SEVSD
     (
       V_ACCTNO IN VARCHAR2,
       V_SYMBOL IN VARCHAR2,
      V_TYPE_ACCTNO IN VARCHAR2,
      V_QUANTITY IN VARCHAR2,
      V_NAME_ACCTNO IN VARCHAR2,
      V_MARKET_VSD IN VARCHAR,
      V_RETURN OUT NUMBER
     )IS
        V_COUNT number;
        V_LENGTH NUMBER;
        V_MARKET_CODE VARCHAR(20 CHAR);
     BEGIN

        pkg_log.LOGMSG('PROC_INSERT_COMPARE_SEVSD:V_MARKET_VSD_' || V_MARKET_VSD||', V_SYMBOL = '||V_SYMBOL);
        SELECT COUNT(1) INTO V_COUNT FROM SEVSD WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;

        SELECT MARKET_CODE INTO V_MARKET_CODE FROM securities S INNER JOIN markets M ON S.marketid = M.MARKET_ID WHERE S.SYMBOL = V_SYMBOL;
        SELECT LENGTH(V_TYPE_ACCTNO) INTO V_LENGTH FROM DUAL;
        IF(V_COUNT <= 0)THEN
            INSERT INTO SEVSD (ACCTNO, SYMBOL, AFNAME) VALUES( V_ACCTNO, V_SYMBOL,V_NAME_ACCTNO);
        END IF;

        IF SUBSTR(V_TYPE_ACCTNO,1,3) = '121' THEN
            UPDATE SEVSD SET GD_VSD = V_QUANTITY, MARKET_VSD = V_MARKET_VSD, MARKET_DSB = V_MARKET_CODE WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;
        ELSIF SUBSTR(V_TYPE_ACCTNO,1,3) ='127' THEN
            UPDATE SEVSD SET CGD_VSD = V_QUANTITY , MARKET_VSD = V_MARKET_VSD , MARKET_DSB = V_MARKET_CODE WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;
        ELSIF SUBSTR(V_TYPE_ACCTNO,1,3)='123' THEN
            UPDATE SEVSD SET CC_VSD = V_QUANTITY , MARKET_VSD = V_MARKET_VSD , MARKET_DSB = V_MARKET_CODE WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;
        ELSIF SUBSTR(V_TYPE_ACCTNO,1,3) = '125' THEN
            UPDATE SEVSD SET CTT_VSD = V_QUANTITY , MARKET_VSD = V_MARKET_VSD , MARKET_DSB = V_MARKET_CODE WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;
        ELSE
            UPDATE SEVSD  SET HCCN_VSD = V_QUANTITY , MARKET_VSD = V_MARKET_VSD, MARKET_DSB = V_MARKET_CODE WHERE ACCTNO = V_ACCTNO AND SYMBOL = V_SYMBOL;
        END IF;

        V_RETURN := 0;
        COMMIT;
     EXCEPTION WHEN OTHERS THEN
       RAISE;
       v_RETURN := -1;
       ROLLBACK;
     END;

     PROCEDURE PROC_COMPARE_SEVSD_KRX
     (
        v_result OUT se_cursor,
       v_ngaygd IN VARCHAR2
     )
     is
     BEGIN

        --Thuc hien xoa bang SEVSD
        DELETE SEVSD;
        IF TO_DATE(v_ngaygd, 'DD/MM/YYYY') = f_busdate THEN
            pkg_log.logmsg('@@@ Ngày hệ thống');
            INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                 CTT_DSB, HCCN_DSB,HCCN_PAUSE_DSB,TG_DSB,TOTAL_DSB, rightqtty_dsb, pending_cancel_balance_dsb)
            SELECT v.AFACCTNO,v.SYMBOL,v.AFNAME,v.GD,v.CGD,v.CC,v.CTT,v.HCCN,v.HCCN_PAUSE,v.TG,v.TOTAL_DSB, v.rightqtty, v.pending_cancel_balance
            FROM v_sevsd_currdate v;
        ELSIF TO_DATE(v_ngaygd, 'DD/MM/YYYY') < f_busdate THEN
            pkg_log.logmsg('@@@ Ngày quá khứ');
            INSERT INTO  SEVSD (ACCTNO, SYMBOL, AFNAME, GD_DSB, CGD_DSB, CC_DSB,
                 CTT_DSB, HCCN_DSB,HCCN_PAUSE_DSB,TG_DSB,TOTAL_DSB, rightqtty_dsb, pending_cancel_balance_dsb)
            SELECT v.AFACCTNO,v.SYMBOL,v.AFNAME,v.GD,v.CGD,v.CC,v.CTT,v.HCCN,v.HCCN_PAUSE,v.TG,v.TOTAL_DSB, v.rightqtty, v.pending_cancel_balance
            FROM v_sevsd_histdate v WHERE v.histdate = TO_DATE(v_ngaygd, 'DD/MM/YYYY');
        END IF;

        -- Lay du lieu tu bao cao DE065
        OPEN v_result for
        SELECT ROWNUM,T.* from (SELECT * FROM RPTVSD A
                WHERE MABC = 'DE065' AND DELETED = 0 AND
                TRUNC(CREATEDDATE) =  TO_DATE(v_ngaygd, 'DD/MM/YYYY')
                AND NVL(A.TPRL, 'N') = 'N'
                ORDER BY CREATEDDATE, AUTOID_RPTVSD DESC) T where ROWNUM = 1;

        EXCEPTION WHEN OTHERS THEN
       RAISE;
       ROLLBACK;

     end ;

     PROCEDURE PROC_INSERT_COMPARE_SEVSD_KRX
     (
       V_ACCTNO IN VARCHAR2,
       V_ISINCODE IN VARCHAR2,
      V_TYPE_ACCTNO IN VARCHAR2,
      V_QUANTITY IN VARCHAR2,
      V_NAME_ACCTNO IN VARCHAR2,
      V_RETURN OUT NUMBER
     )IS
        V_COUNT number;
        V_LENGTH NUMBER;
        V_SYMBOL VARCHAR2(20);
        V_CHECKPTA VARCHAR2(1);

        V_ACCTNO_NEW VARCHAR2(20);
        V_QUANTITY_NUMBER NUMBER;

        V_CHECK_ISINRIGHT VARCHAR2(10) DEFAULT 'N';
        V_SECID NUMBER;
        V_RIGHTQTTY NUMBER;
        V_AFACCTID NUMBER;
        V_PENDING_CANCEL_BALANCE NUMBER;
     BEGIN
        pkg_log.logmsg('DEBUG PARAM: V_ACCTNO: ' || V_ACCTNO || ', V_ISINCODE: ' || V_ISINCODE || ', V_TYPE_ACCTNO: ' || V_TYPE_ACCTNO || ', V_QUANTITY: ' || V_QUANTITY || ', V_NAME_ACCTNO: ' || V_NAME_ACCTNO);
       --20250409 HUNGTD CONVERT PHAN NGHIN
       V_QUANTITY_NUMBER := TO_NUMBER(REPLACE(REPLACE(V_QUANTITY, '.',''), ',','.'));
        SELECT COUNT(1) INTO V_COUNT FROM securities s WHERE s.isincode = V_ISINCODE AND s.deleted = 0;
        IF v_count <> 0 THEN
            SELECT SYMBOL INTO V_SYMBOL FROM  SECURITIES WHERE ISINCODE = V_ISINCODE AND DELETED = 0;
        END IF;
        SELECT CASE WHEN V_ACCTNO LIKE '%-PTA' THEN 'Y' ELSE 'N' END INTO V_CHECKPTA FROM DUAL;
        IF V_CHECKPTA = 'Y' THEN
            V_ACCTNO_NEW := REPLACE(V_ACCTNO, '-PTA', '');
            SELECT COUNT(1) INTO V_COUNT FROM camast ca WHERE ca.isinright = V_ISINCODE AND ca.deleted = 0;
            -- hỏi linh gái lại isinright có được phép trùng trong camast không
            IF v_count = 1 THEN
                V_CHECK_ISINRIGHT := 'Y';
                SELECT ca.secid INTO v_secid FROM camast ca WHERE ca.isinright = V_ISINCODE AND ca.deleted = 0;
                SELECT s.symbol INTO V_SYMBOL FROM securities s WHERE s.secid = v_secid AND s.deleted = 0;
                SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = V_ACCTNO_NEW AND DELETED = 0;
                SELECT NVL(CR.RIGHTQTTY,0) INTO V_RIGHTQTTY FROM camast ca Left JOIN caright cr  ON ca.caid = cr.caid  WHERE ca.isinright = V_ISINCODE AND ca.deleted = 0 AND cr.afacctno = V_ACCTNO_NEW;
                SELECT NVL(PENDING_CANCEL_BALANCE,0) INTO V_PENDING_CANCEL_BALANCE  FROM SEMAST S WHERE S.secid = v_secid AND S.afacctid = V_AFACCTID;
            END IF;
        ELSE
            V_ACCTNO_NEW := V_ACCTNO;
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SEVSD WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        SELECT LENGTH(V_TYPE_ACCTNO) INTO V_LENGTH FROM DUAL;
        IF(V_COUNT <= 0)THEN
            INSERT INTO SEVSD (ACCTNO, SYMBOL, AFNAME) VALUES( V_ACCTNO_NEW, V_SYMBOL,V_NAME_ACCTNO);
        END IF;



        IF V_CHECKPTA = 'N' AND V_TYPE_ACCTNO = 'Available' THEN
            UPDATE SEVSD SET GD_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF V_CHECKPTA = 'Y' AND V_TYPE_ACCTNO = 'Available' AND V_CHECK_ISINRIGHT = 'N' THEN
            UPDATE SEVSD SET CGD_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF V_CHECKPTA = 'N' AND V_TYPE_ACCTNO = 'Trading halt' THEN
            UPDATE SEVSD SET HCCN_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF V_CHECKPTA = 'Y' AND V_TYPE_ACCTNO = 'Trading halt' AND V_CHECK_ISINRIGHT = 'N' THEN
            UPDATE SEVSD SET HCCN_PAUSE_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF  V_TYPE_ACCTNO = 'Pledged' THEN
            UPDATE SEVSD SET CC_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF  V_TYPE_ACCTNO = 'On hold' THEN
            UPDATE SEVSD SET TG_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF  V_TYPE_ACCTNO = 'Blocked' THEN
            UPDATE SEVSD SET CTT_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        -- LinhPTT bảo rem lại
        /*ELSIF  V_TYPE_ACCTNO = 'Pending Corporate Action Delivery' THEN
            UPDATE SEVSD SET CCNQ_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;*/
        ELSIF V_CHECKPTA = 'Y' AND V_CHECK_ISINRIGHT = 'Y' THEN
            UPDATE SEVSD SET RIGHTQTTY_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        ELSIF V_CHECKPTA = 'Y' AND V_TYPE_ACCTNO = 'Pending Corporate Action' THEN
            UPDATE SEVSD SET PENDING_CANCEL_BALANCE_VSD = V_QUANTITY_NUMBER WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;
        END IF;


        -- Tính tổng các trường VSD (GD_VSD,CGD_VSD,CC_VSD,HCCN_VSD)
        UPDATE SEVSD  SET TOTAL_VSD =  GD_VSD + CGD_VSD + CC_VSD + CTT_VSD + HCCN_VSD + HCCN_PAUSE_VSD + TG_VSD + RIGHTQTTY_VSD + PENDING_CANCEL_BALANCE_VSD + V_RIGHTQTTY + V_PENDING_CANCEL_BALANCE WHERE ACCTNO = V_ACCTNO_NEW AND SYMBOL = V_SYMBOL;

         V_RETURN := 0;
        COMMIT;
     EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
       RAISE;
       v_RETURN := -1;
       ROLLBACK;
     END;


--STP04: dang ky chuyen doi trai phieu
   PROCEDURE proc_convert_bond
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strSECTYPE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strRefSymbol IN VARCHAR2,
        v_dcQTTY IN NUMBER,
        v_dcAmount IN NUMBER,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_dcSecform IN NUMBER,
        v_strReftxnumTHQ IN VARCHAR2,
        v_vsdlocation IN VARCHAR2,
        V_LNGERROR out varchar2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;
            v_MTCODE := 'MT565NEA1';
        -- hUNGTD DAY VAO STATUS = 1
            INSERT INTO STPLOGOUT  (AUTOID,   TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD21, FLD24, FLD26,
               MTCODE,    FLD34, FLD33, fld41, fld42, fld43)
          VALUES(v_AutoID,  v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '5',
                v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno,
                 v_strDesc, v_strSYMBOL,  v_strSECTYPE, v_dcQTTY,
              v_MTCODE,   v_dcSecform, v_strReftxnumTHQ, v_vsdlocation, v_strRefSymbol, v_dcAmount);


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;


   --stp04: tat toan 1 phan
   PROCEDURE proc_tattoan1phan
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_strAfacctno IN VARCHAR2,
        v_strCancel IN VARCHAR2,
        v_dtBusDate IN Date,
        v_strREFBICCODE IN VARCHAR2,
        v_strSYMBOL IN VARCHAR2,
        v_strSECKIND IN VARCHAR2,
        v_strSECTYPE IN VARCHAR2,
        v_dcQTTY IN Decimal,
        v_strBICCODE IN VARCHAR2,
        v_strREFACCOUNTNO IN VARCHAR2,
        v_strTYPETRANSFER IN VARCHAR2,
        v_strDesc IN VARCHAR2,
        v_strRefTranID IN VARCHAR2,
        v_strBiccodevsd IN VARCHAR2,
        v_dcSecform IN NUMBER,
        V_VSD_LOCATION IN VARCHAR2,
        P_TXTYPE IN VARCHAR2,
        P_MARKET_CODE IN VARCHAR2,
        P_REFTXNUMPEND IN VARCHAR2,
        V_LNGERROR out VARCHAR2)
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

            v_MTCODE := 'MT542TT1PH';

       INSERT INTO STPLOGOUT  (AUTOID,  TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                            FLD01, FLD02, FLD03, FLD04, FLD05, FLD15, FLD16, FLD17, FLD21,
                            FLD23, FLD24, FLD26, FLD27, FLD30, FLD32, FLD34, MTCODE, FLD41, FLD42, FLD43, FLD44)
            VALUES(v_AutoID,  v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID, v_strAfacctno, v_strDesc, v_strREFBICCODE, v_strREFACCOUNTNO, v_strSYMBOL,
                    v_strSECKIND, v_strSECTYPE, v_dcQTTY, v_strBICCODE, v_strTYPETRANSFER,
                    v_strBiccodevsd, v_dcSecform, v_MTCODE, V_VSD_LOCATION, P_TXTYPE, P_MARKET_CODE, P_REFTXNUMPEND);


       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN


            V_LNGERROR := '-1';
            ROLLBACK;
   END;



   --stp04: CAP MA NDTNN
   PROCEDURE proc_CAPMANDTNN
    (   v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strTranID IN VARCHAR2,
        v_dtBusDate IN Date,
        v_transtype IN VARCHAR2,
        V_VSD_LOCATION IN VARCHAR2,
        v_content01 IN VARCHAR2,
        v_content02 IN VARCHAR2,
        v_content03 IN VARCHAR2,
        v_content04 IN VARCHAR2,
        v_content05 IN VARCHAR2,
        v_content06 IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
   BEGIN
    PKG_LOG.LOGMSG('v_transtype:'||1);COMMIT;
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

            v_MTCODE := 'MT598NDTNN';

       INSERT INTO STPLOGOUT  (AUTOID,  MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                            FLD01, FLD02, FLD03, FLD04, FLD05, FLD41,  FLD45, FLD46, FLD47, FLD48, FLD49, FLD50)
            VALUES(v_AutoID, v_MTCODE, v_strTranID, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, to_char(v_dtBusDate, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_AutoID,
                    v_transtype,  V_VSD_LOCATION, v_content01, v_content02, v_content03, v_content04, v_content05, v_content06
                     );

       V_LNGERROR := '0';

   EXCEPTION
      WHEN OTHERS THEN


            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   --MT598PBT_TPRL_VSD: Gửi thông báo phân bổ tiền/TPRL lên VSD
   PROCEDURE proc_FUND_BOND_VSD_SENDDING
    (
        v_ID IN VARCHAR2,
        v_TRADINGDATE IN VARCHAR2,
        v_SETTLEDATE IN VARCHAR2,
        V_ACC_AMOUNT_NEW IN VARCHAR2,
        v_QTTY_BOND_PAYMENT_NEW IN VARCHAR2,
        v_SUM_AMOUNT_NEW IN VARCHAR2,
        v_TXDESC IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        V_LNGERROR out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      v_AutoID VARCHAR2(20);
      v_MTCODE VARCHAR2(20);
      v_dtBusDate VARCHAR2(20);

   BEGIN
    PKG_LOG.LOGMSG('v_transtype:'||1);/*COMMIT;*/
       SELECT STPLOGOUT_SEQ.NEXTVAL INTO v_AutoID
             FROM DUAL;

            v_MTCODE := 'MT598PBT_TPRL';

       SELECT F_BUSDATE INTO v_dtBusDate FROM DUAL;

       /*PKG_LOG.LOGMSG(' CUR_MT598PBT_TPRL_VSD_1' ||  ' v_ID = ' || v_ID || ' v_TRADINGDATE = ' || v_TRADINGDATE || ' v_SETTLEDATE = ' || v_SETTLEDATE ||
       ' V_ACC_AMOUNT_NEW = ' || V_ACC_AMOUNT_NEW || ' v_QTTY_BOND_PAYMENT_NEW = ' || v_QTTY_BOND_PAYMENT_NEW || ' v_SUM_AMOUNT_NEW = ' || v_SUM_AMOUNT_NEW ||
       ' v_TXDESC = ' || v_TXDESC || ' v_strBRID = ' || v_strBRID || ' v_strTLID = ' || v_strTLID);*/

       INSERT INTO STPLOGOUT  (AUTOID,  MTCODE, TXNUM, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
                            FLD01, FLD02, FLD04, FLD06, FLD07, FLD08, FLD09,  FLD10, FLD11, FLD13)
            VALUES(v_AutoID, v_MTCODE, v_ID, F_BUSDATE, to_char(SYSDATE, 'DD-MON-YYYY'), to_char(SYSDATE, 'HH24:mm:ss'), v_strBRID, v_strTLID, '1',
                    v_MTCODE, F_BUSDATE, v_AutoID, v_TRADINGDATE, v_SETTLEDATE, V_ACC_AMOUNT_NEW, v_QTTY_BOND_PAYMENT_NEW, v_SUM_AMOUNT_NEW, v_TXDESC, 'CONF'
                     );

       V_LNGERROR := '0';

       UPDATE MT598PBT_TPRL_VSD A SET A.STATUS = '2' WHERE A.status = '1' AND A.ID = v_ID AND A.DELETED = 0;

   EXCEPTION
      WHEN OTHERS THEN
            V_LNGERROR := '-1';
            ROLLBACK;
   END;

   -- xly điện Xác nhận kết quả TTGDCK (MT598/907,MT598/911)
   PROCEDURE PROC_kqtt_cf_ttgdck
    (   v_strdtpNTT IN VARCHAR2,
        v_strdtpNGD IN VARCHAR2,
        v_strLoai IN VARCHAR2,
        v_strTingTrang IN VARCHAR2,
        v_strTXDESC IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_TXNUM IN VARCHAR2,
        V_RETURN out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      V_AUTOID VARCHAR2(20);
      V_MOTA VARCHAR2(500);
      V_SRPO VARCHAR(500);
      V_FMDATE_NTT VARCHAR2(20);
      V_FMDATE_NGD VARCHAR2(20);
      V_MTCODE VARCHAR2(15);
   BEGIN
        SELECT to_char(TO_DATE(v_strdtpNTT, 'DD/MM/YYYY'), 'YYYYMMDD') INTO V_FMDATE_NTT FROM dual;
        SELECT to_char(TO_DATE(v_strdtpNGD, 'DD/MM/YYYY'), 'YYYYMMDD') INTO V_FMDATE_NGD FROM dual;

        IF v_strTXDESC IS NULL OR v_strTXDESC = '' THEN
            V_SRPO := V_FMDATE_NGD || '/' || V_FMDATE_NTT || '/' ||  v_strTingTrang ;
        ELSE
            V_SRPO := V_FMDATE_NGD || '/' || V_FMDATE_NTT || '/' ||  v_strTingTrang || '/' || v_strTXDESC ;
        END IF;
        IF v_strLoai = 'T' THEN --  Thông báo xác nhận đủ/không đủ tiền thanh toán giao dịch chứng khoán
            V_MTCODE := 'MT598/907';
            V_MOTA := 'Thông báo xác nhận đủ/không đủ tiền thanh toán giao dịch chứng khoán';
        ELSIF v_strLoai = 'GDCK' THEN -- Thông báo đảm bảo/ không đảm bảo khả năng thanh toán giao dịch chứng khoán của NĐTNPR
            V_MTCODE := 'MT598/911';
            V_MOTA := 'Thông báo đảm bảo/ không đảm bảo khả năng thanh toán giao dịch chứng khoán của NĐTNPR';
        END IF;
        SELECT SEQ_KRX_STPLOGOUT.NEXTVAL INTO V_AUTOID FROM dual;
        INSERT INTO krx_stplogout (AUTOID,TXNUM,MTCODE,BUSDATE,TXDATE,
                                    TXTIME,BRID,TLID,TXSTATUS,FLD01,FLD02,FLD03,
                                    FLD04,FLD06,FLD15)
        VALUES(V_AUTOID,V_TXNUM,V_MTCODE,to_char(TO_DATE(v_strdtpNTT, 'DD/MM/YYYY'), 'DD-Mon-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'),
                    TO_CHAR(SYSDATE, 'HH24:MM:SS'),v_strBRID,v_strTLID,1,V_MTCODE,to_char(TO_DATE(f_busdate, 'DD-MON-RRRR'), 'YYYYMMDD'),to_char(SYSDATE, 'HH24:MI:SS'),
                    V_AUTOID,V_SRPO,V_MOTA);
       V_RETURN := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_RETURN := '-1';
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            ROLLBACK;
   END;

   -- xly huỷ điện Xác nhận kết quả TTGDCK (MT598/908,MT598/911)
   PROCEDURE PROC_HUY_kqtt_cf_ttgdck
    (   v_strStplogoutID IN VARCHAR2, --autoid dien 907,911
        v_txnum IN VARCHAR2,
        v_reson IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_RETURN out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      V_AUTOID VARCHAR2(20);
      V_MOTA VARCHAR2(500);
      V_SRPO VARCHAR(500);
      V_FMDATE_NTT VARCHAR2(20);
      V_FMDATE_NGD VARCHAR2(20);
      V_COUNT NUMBER := 0;
      V_TYPE VARCHAR2(10);
      V_MTCODE VARCHAR2(10);

   BEGIN
        SELECT COUNT(0) INTO V_COUNT FROM krx_stplogout s,krx_vsdkqtt_cf_ttgdck krx
        WHERE s.AUTOID = v_strStplogoutID AND krx.id = v_txnum AND s.mtcode IN ('MT598/907','MT598/911');
        IF(V_COUNT = 1) THEN

            SELECT krx.TYPE INTO V_TYPE FROM krx_stplogout s,krx_vsdkqtt_cf_ttgdck krx
            WHERE s.AUTOID = v_strStplogoutID AND krx.id = v_txnum AND s.mtcode IN ('MT598/907','MT598/911');

            IF V_TYPE = 'T' THEN --  Thông báo xác nhận đủ/không đủ tiền thanh toán giao dịch chứng khoán
                V_MTCODE := 'MT598/908';
                V_MOTA := 'Huỷ thông báo xác nhận đủ/không đủ tiền thanh toán giao dịch chứng khoán';
            ELSIF V_TYPE = 'GDCK' THEN -- Thông báo đảm bảo/ không đảm bảo khả năng thanh toán giao dịch chứng khoán của NĐTNPR
                V_MTCODE := 'MT598/912';
                V_MOTA := 'Huỷ thông báo đảm bảo/ không đảm bảo khả năng thanh toán giao dịch chứng khoán của NĐTNPR';
            END IF;
            SELECT SEQ_KRX_STPLOGOUT.NEXTVAL INTO V_AUTOID FROM dual;
            INSERT INTO krx_stplogout (AUTOID,TXNUM,MTCODE,BUSDATE,TXDATE,
                                        TXTIME,BRID,TLID,TXSTATUS,FLD01,FLD02,FLD03,
                                        FLD04,FLD06,FLD07,FLD08,FLD15)
            VALUES(V_AUTOID,V_AUTOID,V_MTCODE,TO_CHAR(f_busdate, 'DD-Mon-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'),
                        TO_CHAR(SYSDATE, 'HH24:MM:SS'),v_strBRID,v_strTLID,1,V_MTCODE,to_char(f_busdate, 'YYYYMMYY'),to_char(SYSDATE, 'HH24:MI:SS'),
                        V_AUTOID,v_strStplogoutID,'REJT',v_reson,V_MOTA);

            -- UPDATE ĐIỆN HUỶ VÀO krx_vsdkqtt_cf_ttgdck
            UPDATE krx_vsdkqtt_cf_ttgdck SET REF_VSDKQTT_CF_TTGDCK = V_AUTOID, RESON = v_reson WHERE ID = v_txnum;
           V_RETURN := '0';
           COMMIT;
        END IF;

   EXCEPTION
      WHEN OTHERS THEN
            V_RETURN := '-1';
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            ROLLBACK;
   END;

    -- xly Xác nhận kết quả phân bổ tiền/CK cho NĐT (MT598/909)
   PROCEDURE PROC_kqtt_rs_stock
    (   v_strdtpNTT IN VARCHAR2,
        v_strdtpNGD IN VARCHAR2,
        v_strdtpNPB IN VARCHAR2,
        v_strtmNPB IN VARCHAR2,
        v_strLoai IN VARCHAR2,
        v_strQity_NDT IN NUMBER,
        v_strQity_NDT_SLCK IN NUMBER,
        v_strQity IN NUMBER,
        v_strTXDESC IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_TXNUM IN VARCHAR2,
        V_RETURN out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      V_AUTOID VARCHAR2(20);
      V_MOTA VARCHAR2(500);
      V_SRPO VARCHAR(500);
      V_FMDATE_NTT VARCHAR2(20);
      V_FMDATE_NGD VARCHAR2(20);
      V_FMDATE_NPB VARCHAR2(20);
   BEGIN
        SELECT to_char(TO_DATE(v_strdtpNTT, 'DD/MM/YYYY'), 'YYYYMMDD') INTO V_FMDATE_NTT FROM dual;
        SELECT to_char(TO_DATE(v_strdtpNGD, 'DD/MM/YYYY'), 'YYYYMMDD') INTO V_FMDATE_NGD FROM dual;
        SELECT to_char(TO_DATE(v_strdtpNPB, 'DD/MM/YYYY'), 'YYYYMMDD') INTO V_FMDATE_NPB FROM dual;
        V_MOTA := 'Xác nhận kết quả phân bổ tiền và CK';
        IF v_strTXDESC IS NULL OR v_strTXDESC = '' THEN
            V_SRPO := V_FMDATE_NGD || '/' || V_FMDATE_NTT || '/' || V_FMDATE_NPB || '/' || v_strtmNPB || '/' || v_strLoai || '/' ||  v_strQity_NDT || '/' ||  v_strQity_NDT_SLCK
            || '/' ||  v_strQity;
        ELSE
            V_SRPO := V_FMDATE_NGD || '/' || V_FMDATE_NTT || '/' || V_FMDATE_NPB || '/' || v_strtmNPB || '/' || v_strLoai || '/' ||  v_strQity_NDT || '/' ||  v_strQity_NDT_SLCK
            || '/' ||  v_strQity || '/' ||  v_strTXDESC;
        END IF;

        SELECT SEQ_KRX_STPLOGOUT.NEXTVAL INTO V_AUTOID FROM dual;

        INSERT INTO krx_stplogout (AUTOID,TXNUM,MTCODE,BUSDATE,TXDATE,
                                    TXTIME,BRID,TLID,TXSTATUS,FLD01,FLD02,FLD03,
                                    FLD04,FLD06,FLD07,FLD15)
        VALUES(V_AUTOID,V_TXNUM,'MT598/909',to_char(TO_DATE(v_strdtpNTT, 'DD/MM/YYYY'), 'DD-Mon-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'),
                    TO_CHAR(SYSDATE, 'HH24:MM:SS'),v_strBRID,v_strTLID,1,'MT598/909',to_char(TO_DATE(v_strdtpNGD, 'DD/MM/YYYY'), 'YYYYMMDD'),to_char(SYSDATE, 'HH24:MI:SS'),
                    V_AUTOID,V_SRPO,to_char(TO_DATE(v_strdtpNTT, 'DD/MM/YYYY'), 'YYYYMMDD'),V_MOTA);


       V_RETURN := '0';

   EXCEPTION
      WHEN OTHERS THEN
            V_RETURN := '-1';
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            ROLLBACK;
   END;

   -- xly huỷ Xác nhận kết quả phân bổ tiền/CK cho NĐT (MT598/910)
   PROCEDURE PROC_HUY_kqtt_rs_stock
    (   v_strStplogoutID IN VARCHAR2, --autoid điện 909
        v_txnum IN VARCHAR2,
        v_reson IN VARCHAR2,
        v_strTLID IN VARCHAR2,
        v_strBRID IN VARCHAR2,
        V_RETURN out VARCHAR2
        )
    IS
      -- Enter the procedure variables here. As shown below
      V_AUTOID VARCHAR2(20);
      V_MOTA VARCHAR2(500);
      V_SRPO VARCHAR(500);
      V_FMDATE_NTT VARCHAR2(20);
      V_FMDATE_NGD VARCHAR2(20);
      V_COUNT NUMBER := 0;
   BEGIN

        V_MOTA := 'Huỷ xác nhận kết quả phân bổ tiền và CK';


        SELECT SEQ_KRX_STPLOGOUT.NEXTVAL INTO V_AUTOID FROM dual;

        INSERT INTO krx_stplogout (AUTOID,TXNUM,MTCODE,BUSDATE,TXDATE,
                                    TXTIME,BRID,TLID,TXSTATUS,FLD01,FLD02,FLD03,
                                    FLD04,FLD06,FLD07,FLD08,FLD15)
        VALUES(V_AUTOID,V_AUTOID,'MT598/910',TO_CHAR(f_busdate, 'DD-Mon-YYYY'), to_char(SYSDATE, 'DD-MON-YYYY'),
                    TO_CHAR(SYSDATE, 'HH24:MM:SS'),v_strBRID,v_strTLID,1,'MT598/910',to_char(f_busdate, 'YYYYMMYY'),to_char(SYSDATE, 'HH24:MI:SS'),
                    V_AUTOID,v_strStplogoutID,'REJT',v_reson,V_MOTA);

        -- UPDATE ĐIỆN HUỶ VÀO krx_vsdkqtt_rs_stock
        UPDATE krx_vsdkqtt_rs_stock SET REF_VSDKQTT_RS_STOCK = V_AUTOID, RESON = v_reson WHERE ID = v_txnum;

       V_RETURN := '0';
   EXCEPTION
      WHEN OTHERS THEN
            V_RETURN := '-1';
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            ROLLBACK;
   END;


END;
/
