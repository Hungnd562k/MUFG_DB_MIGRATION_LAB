CREATE OR REPLACE PACKAGE                             pkg_feecal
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
   
   vEOY VARCHAR2(1);
   vEOM VARCHAR2(1);
   vEOQ VARCHAR2(1);
   vBUSDATE DATE;
   vNEXTDATE DATE;
   
   PROCEDURE FEE_CALCULATE (vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, ERR OUT NUMBER);
 
   PROCEDURE TRANSFER_FEE( vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, vAFACCTID NUMBER, 
            vAFACCTNO VARCHAR2, vSECID NUMBER, vRULETYPE VARCHAR2, vLRATE NUMBER, vFRATE NUMBER, vPRATE NUMBER, vQUANTITY NUMBER, vTRANID NUMBER);
   
   PROCEDURE DEPOSIT_FEE( vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, vAFACCTID NUMBER, 
            vAFACCTNO VARCHAR2, vSECID NUMBER, vRULETYPE VARCHAR2, vLRATE NUMBER, vFRATE NUMBER, vPRATE NUMBER, vQUANTITY NUMBER, vPERIOD VARCHAR2);
            
END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_feecal
IS

   -- HAM GOI VIEC XU LY TINH CAC LOAI FEE
   PROCEDURE FEE_CALCULATE
    (vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, ERR OUT NUMBER)
    IS

    -- Liet ke cac giao dich chuyen khoan
    CURSOR curTranferTran IS
        SELECT ST.AFACCTID, AF.CIFNO, ST.AFACCTNO,  AF.RULETYPE, AF.LRATE, AF.FRATE, AF.PRATE, ST.QUANTITY, ST.TRANID, ST.SECID FROM
        (SELECT * FROM SETRAN S WHERE NVL(S.TXTYPE,' ') <> ' ') ST,
        -- LIET KE CAC TAI KHOAN AP DUNG FEE CHUYEN KHOAN
        (SELECT A.*, F.RULETYPE, F.LRATE, F.FRATE, F.PRATE FROM AFMAST A,
        (SELECT M.*, R.* FROM ICCFMAP M, ICCFTYPE T, ICCFRULES R WHERE M.ICCFID = T.ICCFID AND M.ICRULECD = R.ICRULECD
        AND R.ICCFTYPE='002' AND SYSDATE >= T.EFFECTIVE AND SYSDATE <= T.DUEDATE AND T.STATUS = 'A') F
        WHERE A.ICCFID = F.ICCFID) AF
        WHERE AF.AFACCTID = ST.AFACCTID AND AF.DELETED=0 AND ST.DELETED=0 AND ST.STATUS = '2' AND ST.TLTXCD IN ('2223', '2226')
        AND ST.TRANID NOT IN (SELECT REFTRANID FROM FEETRAN WHERE DELETED = 0);

    CURSOR curSEDeposit IS
        SELECT ST.AFACCTID, AF.AFACCTNO, AF.CIFNO,  AF.RULETYPE, AF.LRATE, AF.FRATE, AF.PRATE, ST.QUANTITY, ST.SECID, AF.PERIOD FROM
        -- LIET KE CAC TAI KHOAN CO SO DU TINH PHI LUU KY
        (SELECT S.AFACCTID, S.STATUS, S.SECID, (NVL(S.TRADEQTTY,0) + NVL(S.MORTAGEQTTY,0) +NVL(S.RESTRICTEDQTTY,0) +NVL(S.BLOCKEDQTTY,0) +NVL(S.SECUREDQTTY,0)
        + NVL(S.WITHDRAWQTTY,0) +NVL(S.TRANSFERQTTY,0)) QUANTITY
         FROM SEMAST S WHERE (NVL(S.TRADEQTTY,0) + NVL(S.MORTAGEQTTY,0) +NVL(S.RESTRICTEDQTTY,0) +NVL(S.BLOCKEDQTTY,0) +NVL(S.SECUREDQTTY,0)
        + NVL(S.WITHDRAWQTTY,0) +NVL(S.TRANSFERQTTY,0)) > 0 AND S.STATUS = 'A') ST,
        -- LIET KE CAC TAI KHOAN AP DUNG FEE LUU KY
        (SELECT A.*, F.RULETYPE, F.LRATE, F.FRATE, F.PRATE, F.PERIOD FROM AFMAST A,
        (SELECT M.*, R.* FROM ICCFMAP M, ICCFTYPE T, ICCFRULES R WHERE M.ICCFID = T.ICCFID AND M.ICRULECD = R.ICRULECD
        AND R.ICCFTYPE='001' AND SYSDATE >= T.EFFECTIVE AND SYSDATE <= T.DUEDATE AND T.STATUS = 'A') F
        WHERE A.ICCFID = F.ICCFID) AF
        WHERE AF.AFACCTID = ST.AFACCTID AND AF.DELETED=0;

   rTransfer curTranferTran%ROWTYPE;
   rDeposit curSEDeposit%ROWTYPE;
   numResult NUMBER;
   strStartTime VARCHAR2(10);
   strStopTime VARCHAR2(10);
   currMonth NUMBER;
   BEGIN

   SET TRANSACTION READ WRITE;
   SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStartTime FROM DUAL;
   -- 0. [COMMON] Lay cac tham so chung
   -- 0.1 Lay xem trang thai cua ngay hien tai
   BEGIN
        vBUSDATE := TO_DATE(vTXDATE,'DD/MM/YYYY');
        SELECT TO_DATE(PARAMVALUE,'DD/MM/YYYY') INTO vBUSDATE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE';
        SELECT EOM, EOY INTO vEOM, vEOY FROM CALENDARS WHERE CLDRDATE = vBUSDATE AND DELETED=0 AND CLDRTYPE='01';
   EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        BEGIN
            vEOM := 'N';
            vEOY := 'N';
            ERR := -101;
        END;
   END;
   vEOQ := 'N';
   currMonth := TO_NUMBER(TO_CHAR(vBUSDATE,'MM'));
   IF  currMonth= 3 OR currMonth= 6 OR currMonth= 9 OR currMonth= 12 THEN
       vEOQ := 'Y';
   END IF;
   dbms_output.put_line(vEOM||vEOQ||vEOY);
   -- 1. [Fee Chuyen khoan] Lay cac giao dich chuyen khoan chua duoc tinh phi.
   -- Goi ham xu ly sinh giao dich FEE.
    dbms_output.put_line('BAT DAU TINH PHI CHUYEN KHOAN');
    FOR rTransfer IN curTranferTran LOOP
        dbms_output.put_line('SINH PHI CHUYEN KHOAN:'||rTransfer.TRANID);
        TRANSFER_FEE( vTXDATE, vBRID, vTLID, vCHKID, rTransfer.AFACCTID, rTransfer.AFACCTNO, rTransfer.SECID,
            rTransfer.RULETYPE, rTransfer.LRATE, rTransfer.FRATE, rTransfer.PRATE, rTransfer.QUANTITY, rTransfer.TRANID);
    END LOOP;
   -- 2. [Fee Luu ky] Lay danh sach cac tai khoan co so du va yeu cau tinh phi Luu ky.
   -- Goi ham xu ly sinh giao dich FEE.
    dbms_output.put_line('BAT DAU TINH PHI CHUYEN KHOAN');
    FOR rDeposit IN curSEDeposit LOOP
        dbms_output.put_line('SINH PHI LUU KY:'||rDeposit.AFACCTNO);
        IF (rDeposit.PERIOD = 'D') OR (rDeposit.PERIOD = 'M' AND vEOM = 'Y') OR (rDeposit.PERIOD = 'Q' AND vEOQ = 'Y') OR (rDeposit.PERIOD = 'Y' AND vEOY = 'Y') THEN
            DEPOSIT_FEE( vTXDATE, vBRID, vTLID, vCHKID, rDeposit.AFACCTID, rDeposit.AFACCTNO, rDeposit.SECID,
                rDeposit.RULETYPE, rDeposit.LRATE, rDeposit.FRATE, rDeposit.PRATE, rDeposit.QUANTITY, rDeposit.PERIOD);
        END IF;
    END LOOP;
   -- 3. [Fee giao dich] Lay danh sach cac giao dich mua/ban doi voi lenh duoc khop.
   -- Goi ham xu ly sinh giao dich FEE.

   -- 4. [Fee xu ly ho so] Lay danh sach cac tai khoan co so du va yeu cau tinh phi Luu ky.
   -- Goi ham xu ly sinh giao dich FEE.
   SELECT TO_CHAR(SYSDATE,'hh:mi:ss') INTO strStopTime FROM DUAL;

   INSERT INTO BATCHSTS (BCHDATE,BCHMDL,BCHSTS,STARTTIME,CMPLTIME)
            VALUES (TO_DATE(vTXDATE,'DD/MM/YYYY'), 'FEECAL', 'C', strStartTime, strStopTime);

   COMMIT;

   EXCEPTION
      WHEN OTHERS THEN
        BEGIN
          dbms_output.put_line('FEE_CALCULATE Error Msg='|| substr(SQLERRM,1,230));
          ROLLBACK;
          RAISE;
        END;
   END;


   -- HAM TINH FEE CHUYEN KHOAN
   PROCEDURE TRANSFER_FEE( vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, vAFACCTID NUMBER,
            vAFACCTNO VARCHAR2, vSECID NUMBER,vRULETYPE VARCHAR2, vLRATE NUMBER, vFRATE NUMBER, vPRATE NUMBER, vQUANTITY NUMBER, vTRANID NUMBER)
   IS
       numFeeAMT NUMBER;
       numSEQ NUMBER;
       numTXNUM NUMBER;
       numFeeRate NUMBER;
       numOMStockLot NUMBER;
       numOMBondLot NUMBER;
       numPTStockLot NUMBER;
       numPTBondLot NUMBER;
       numTradeLot NUMBER;
       strStockType VARCHAR2(2);

   BEGIN

       BEGIN
            dbms_output.put_line('LAY LOT');
            SELECT OM_STOCK_TRADELOT, OM_BOND_TRADELOT, PT_STOCK_TRADELOT, PT_BOND_TRADELOT, S.TYPE TYPE
            INTO numOMStockLot, numOMBondLot, numPTStockLot, numPTBondLot, strStockType
            FROM MARKETS M, SECURITIES S
            WHERE M.market_id = S.marketid AND S.secid = vSECID AND S.deleted =0 AND M.deleted =0;
            dbms_output.put_line('');
       EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            BEGIN
                numOMStockLot :=0;
                numOMBondLot :=0;
                numPTStockLot :=0;
                numPTBondLot :=0;
            END;
       END;


       IF (strStockType = '01') OR (strStockType = '00') THEN
          numTradeLot := numOMStockLot;
       ELSIF (strStockType = '02') OR (strStockType = '03') OR (strStockType = '04')  THEN
           numTradeLot := numOMBondLot;
       ELSE
           numTradeLot := 1;
       END IF;

       IF vRULETYPE ='L' THEN
           numFeeAMT := vLRATE * vQUANTITY/numTradeLot;
           numFeeRate := vLRATE;
       ELSIF vRULETYPE ='F' THEN
           numFeeAMT := vFRATE;
       ELSIF vRULETYPE ='P' THEN
           numFeeRate := vLRATE;
       END IF;

       SELECT FEETRAN_SEQ.NEXTVAL INTO numSEQ FROM DUAL;
       SELECT FEETRAN_TXNUM_SEQ.NEXTVAL INTO numTXNUM FROM DUAL;

       dbms_output.put_line(numFeeAMT||':'||vQUANTITY||':'||':'||vLRATE||':'||numTradeLot);
       INSERT INTO feetran (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,CHKID,OVRSTS,
        ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
        VALUES(numSEQ,TO_DATE(vTXDATE,'DD/MM/YYYY'),numTXNUM,'6801',TO_DATE(vTXDATE,'DD/MM/YYYY'),1,vBRID,vTLID,vCHKID,0,
        '002',vAFACCTID,vQUANTITY,0,numFEEAMT,numFeeRate,vAFACCTNO,vTRANID,vAFACCTNO||'['||vRULETYPE||']:Phi chuyen khoan khong qua san',0,'',SYSDATE);

   EXCEPTION
      WHEN OTHERS THEN
      BEGIN
          dbms_output.put_line('TRANSFER_FEE Error Msg='|| substr(SQLERRM,1,230));
          RAISE;
      END;
   END;

   -- HAM TINH FEE CHUYEN KHOAN
   PROCEDURE DEPOSIT_FEE( vTXDATE VARCHAR2, vBRID VARCHAR2, vTLID NUMBER, vCHKID NUMBER, vAFACCTID NUMBER,
            vAFACCTNO VARCHAR2, vSECID NUMBER,vRULETYPE VARCHAR2, vLRATE NUMBER, vFRATE NUMBER, vPRATE NUMBER, vQUANTITY NUMBER, vPERIOD VARCHAR2)
   IS
       numFeeAMT NUMBER;
       numSEQ NUMBER;
       numTXNUM NUMBER;
       numFeeRate NUMBER;
       numOMStockLot NUMBER;
       numOMBondLot NUMBER;
       numPTStockLot NUMBER;
       numPTBondLot NUMBER;
       numTradeLot NUMBER;
       strStockType VARCHAR2(2);

   BEGIN

       BEGIN
            dbms_output.put_line('LAY LOT');
            SELECT OM_STOCK_TRADELOT, OM_BOND_TRADELOT, PT_STOCK_TRADELOT, PT_BOND_TRADELOT, S.TYPE TYPE
            INTO numOMStockLot, numOMBondLot, numPTStockLot, numPTBondLot, strStockType
            FROM MARKETS M, SECURITIES S
            WHERE M.market_id = S.marketid AND S.secid = vSECID AND S.deleted =0 AND M.deleted =0;
            dbms_output.put_line('');
       EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            BEGIN
                numOMStockLot :=0;
                numOMBondLot :=0;
                numPTStockLot :=0;
                numPTBondLot :=0;
                RAISE;
            END;
       END;

       IF (strStockType = '01') OR (strStockType = '00') THEN
          numTradeLot := numOMStockLot;
       ELSIF (strStockType = '02') OR (strStockType = '03') OR (strStockType = '04')  THEN
           numTradeLot := numOMBondLot;
       ELSE
           numTradeLot := 1;
       END IF;

       IF vRULETYPE ='L' THEN
           numFeeAMT := vLRATE * vQUANTITY/numTradeLot;
           numFeeRate := vLRATE;
       ELSIF vRULETYPE ='F' THEN
           numFeeAMT := vFRATE;
       ELSIF vRULETYPE ='P' THEN
           numFeeRate := vLRATE;
       END IF;

       SELECT FEETRAN_SEQ.NEXTVAL INTO numSEQ FROM DUAL;
       SELECT FEETRAN_TXNUM_SEQ.NEXTVAL INTO numTXNUM FROM DUAL;
       dbms_output.put_line(numFeeAMT||':'||vQUANTITY||':'||':'||vLRATE||':'||numTradeLot);
       INSERT INTO feetran (TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,CHKID,OVRSTS,
        ICCFTYPE,AFACCTID,QUANTITY,AMOUNT,FEEAMT,FEERATE,AFACCTNO,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE)
        VALUES(numSEQ,TO_DATE(vTXDATE,'DD/MM/YYYY'),numTXNUM,'6802',TO_DATE(vTXDATE,'DD/MM/YYYY'),1,vBRID,1,1,0,
        '001',vAFACCTID,vQUANTITY,0,numFEEAMT,numFeeRate,vAFACCTNO,0,vAFACCTNO||'['||vPERIOD||']['||vRULETYPE||']:Phi Luu ky - Luu giu',0,'',SYSDATE);

   EXCEPTION
      WHEN OTHERS THEN
      BEGIN
          dbms_output.put_line('TRANSFER_FEE Error Msg='|| substr(SQLERRM,1,230));
          RAISE;
      END;
   END;


END;
/
