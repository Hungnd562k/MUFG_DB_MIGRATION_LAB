CREATE OR REPLACE PACKAGE pkg_krx_send_rptvsd
  IS
  -- Modified by: Hungnd
  -- Modified date: 10.06.2025
  -- Purpose: update ghi chú vào krx_stplogout.txdesc
  PROCEDURE PROC_CREATE_RPT
  (
   P_RPTCODE IN VARCHAR2,
   P_TLID IN VARCHAR2,
   P_BRID IN VARCHAR2,
   P_TXDESC IN VARCHAR2,
   P_VAL01 IN VARCHAR2 DEFAULT '',
   P_VAL02 IN VARCHAR2 DEFAULT '',
   P_VAL03 IN VARCHAR2 DEFAULT '',
   P_VAL04 IN VARCHAR2 DEFAULT '',
   P_VAL05 IN VARCHAR2 DEFAULT '',
   P_VAL06 IN VARCHAR2 DEFAULT '',
   P_VAL07 IN VARCHAR2 DEFAULT '',
   P_VAL08 IN VARCHAR2 DEFAULT '',
   P_VAL09 IN VARCHAR2 DEFAULT '',
   P_RETURN OUT NUMBER
    );

  FUNCTION FUNC_FILL_RPT_VALUE
  (
   P_VALUE IN VARCHAR2
  )
  RETURN VARCHAR2 ;
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_send_rptvsd
IS


   PROCEDURE PROC_CREATE_RPT
  (
   P_RPTCODE IN VARCHAR2,
   P_TLID IN VARCHAR2,
   P_BRID IN VARCHAR2,
   P_TXDESC IN VARCHAR2,
   P_VAL01 IN VARCHAR2 DEFAULT '',
   P_VAL02 IN VARCHAR2 DEFAULT '',
   P_VAL03 IN VARCHAR2 DEFAULT '',
   P_VAL04 IN VARCHAR2 DEFAULT '',
   P_VAL05 IN VARCHAR2 DEFAULT '',
   P_VAL06 IN VARCHAR2 DEFAULT '',
   P_VAL07 IN VARCHAR2 DEFAULT '',
   P_VAL08 IN VARCHAR2 DEFAULT '',
   P_VAL09 IN VARCHAR2 DEFAULT '',
   P_RETURN OUT NUMBER
  )
  IS
  V_CRRDATE DATE := TRUNC(SYSDATE);
  V_TXTIME VARCHAR2(20) := TO_CHAR(SYSDATE, 'HH24:MM:SS');
  V_TXTIME_SHORT VARCHAR2(20) := TO_CHAR(SYSDATE, 'HH24:MM:SS');
  V_MTCODE VARCHAR2(10) := 'MT595RPT';
  V_PAR01 VARCHAR2(500);
  V_PAR02 VARCHAR2(500);
  V_PAR03 VARCHAR2(500);
  V_PAR04 VARCHAR2(500);
  V_PAR05 VARCHAR2(500);
  BEGIN
     P_RETURN := 0;

     IF P_RPTCODE IN ('CS093') THEN
       V_MTCODE := 'MT598RPT';
     END IF;

     IF P_RPTCODE = 'CA001' THEN
       -- par1: Thông tin quyền gồm:
        --CA number, mã isin, mã loại CA (CATP)
        --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA009' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA014' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA031' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA029' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CR001' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA091' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'CA083' THEN
         -- par1: Thông tin quyền gồm:
         --CA number, mã isin, mã loại CA (CATP)
         --par2: Biccode thành viên
         V_PAR01 := P_VAL01 || ',' || P_VAL02 ||',' || P_VAL03;
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'DE164' THEN
         -- par1: Thông tin quyền gồm:
         --CA number
         --par2: Biccode thành viên
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'DE013' THEN
         -- par1: Thông tin quyền gồm:
         -- Đến ngày
         --par2: Biccode thành viên
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'DE042' THEN
         --par1:Từ ngày :
         --par2:đến ngày
         --par3:Biccode thành viên
         --par4:Mã isin
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'DE043' THEN
         --par1:Member code
         --par2:ISIN code
         --par4:Từ ngày
         --par5:Đến ngày
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'DE065' THEN
         -- par1: Ngày
         -- par2: Member code
         -- par3: ISIN code
         -- par4: Investor code
         -- par5: Member code
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
         V_PAR05 := FUNC_FILL_RPT_VALUE(P_VAL05);
     ELSIF P_RPTCODE = 'DE074' THEN
        -- par1: Member code
        -- par2: ISIN code
        -- par3: Đến ngày
        -- par3: từ ngày
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'DE086' THEN
         --par1:Member code
         --par2:ISIN code
         --par3: Member code
         --par4:Đến ngày
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
         V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
     ELSIF P_RPTCODE = 'RG041' THEN
         --par1:Member code:
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
     ELSIF P_RPTCODE = 'DE914' THEN
         --par2:Biccode
         --par1:Đến ngày
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'RO_031' THEN
         --par1:Participantcode
         --par2:issue code
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'RO_035' THEN
         --par1:Participantcode
         --par2:Auction code
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'RO_037' THEN
         --par1:Participantcode
         --par2:Auction code
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'RO_547' THEN
         --par1:Participantcode
         --par2:Date
         --par3:Identify of issue
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
         V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
     ELSIF P_RPTCODE = 'RO_548' THEN
         --par1:Issuecode
         --par2:Swap date
         V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
     ELSIF P_RPTCODE = 'CS093' THEN
         --par1:INQUIRY_BAL
         --par2:date
         V_PAR01 := 'INQUIRY_BAL';
         V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL01);
    ELSIF P_RPTCODE = 'CR001' THEN
        -- par1: VSDCAID
        -- par2: ISIN
        -- par3: CATTYPE
        --par4: Member Code
        V_PAR01 := FUNC_FILL_RPT_VALUE(P_VAL01);
        V_PAR02 := FUNC_FILL_RPT_VALUE(P_VAL02);
        V_PAR03 := FUNC_FILL_RPT_VALUE(P_VAL03);
        V_PAR04 := FUNC_FILL_RPT_VALUE(P_VAL04);
    END IF;

     INSERT INTO KRX_STPLOGOUT(AUTOID, TXNUM, MTCODE, BUSDATE, TXDATE, TXTIME, BRID, TLID, TXSTATUS,
     FLD03, FLD04, FLD05,
     FLD06, FLD07, FLD08, FLD09, FLD10, FLD15,
     FLD01, FLD02, txdesc)
     VALUES (
     SEQ_KRX_STPLOGOUT.NEXTVAL, SEQ_KRX_STPLOGOUT.NEXTVAL, V_MTCODE, V_CRRDATE, V_CRRDATE, V_TXTIME, P_BRID, P_TLID, 1,
     V_TXTIME_SHORT, SEQ_KRX_STPLOGOUT.NEXTVAL, P_RPTCODE,
     V_PAR01, V_PAR02, V_PAR03, V_PAR04, V_PAR05,  P_TXDESC,
     V_MTCODE, V_CRRDATE, P_TXDESC
     );

    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(' PKG_DEPLOYMENT_SYSPARAM.PROC_DEPLOY :' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
     P_RETURN := -1;
    RAISE;
  END;

  FUNCTION FUNC_FILL_RPT_VALUE
  (
   P_VALUE IN VARCHAR2
  )
  RETURN VARCHAR2
  IS
    v_datevalue DATE;
  BEGIN
     IF P_VALUE IS NULL THEN
        RETURN  'NULL';
     END IF;
     IF LENGTH(P_VALUE) = 0 THEN
        RETURN  'NULL';
     END IF;

     BEGIN
        v_datevalue := TO_DATE(P_VALUE, 'dd/MM/RRRR');
        RETURN TO_CHAR(v_datevalue, 'RRRRMMdd');
     EXCEPTION WHEN OTHERS THEN
        RETURN P_VALUE;
     END;

     RETURN P_VALUE;

     EXCEPTION
     WHEN OTHERS THEN
        RETURN P_VALUE;
  END;

END;
/
