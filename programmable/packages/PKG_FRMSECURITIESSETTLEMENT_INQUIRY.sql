CREATE OR REPLACE PACKAGE pkg_frmsecuritiessettlement_inquiry
  IS
  -- Hungnd: Sửa thêm cột ở màn thanh toán
  -- Version: 04.20250908.01
    PROCEDURE Proc_OnQuery(
        p_SettleType IN VARCHAR2,
        p_Stockcode IN VARCHAR2,
        p_date IN VARCHAR2,
        p_branch_id IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_frmsecuritiessettlement_inquiry
IS
    PROCEDURE Proc_OnQuery(
        p_SettleType IN VARCHAR2,
        p_Stockcode IN VARCHAR2,
        p_date IN VARCHAR2,
        p_branch_id IN VARCHAR2,
        p_cursor OUT pkg_common.TCURSOR
    )
    IS
        v_strSql VARCHAR2(2000);
        v_SettleType VARCHAR2(20);
    BEGIN
        pkg_log.logmsg('pkg_frmSecuritiesSettlement_inquiry.Proc_OnQuery.p_SettleType: ' || p_SettleType ||
                        ', p_Stockcode: ' || p_Stockcode ||
                        ', p_branch_id: ' || p_branch_id ||
                        ', p_date: ' || p_date);

        IF (p_SettleType = 'RM') THEN
            v_SettleType := 'RM';
        ELSIF(p_SettleType = 'RS')  THEN
            v_SettleType := 'RS';
        ELSIF(p_SettleType = 'SM')  THEN
            v_SettleType := 'SM';
        ELSIF(p_SettleType = 'SS')  THEN
            v_SettleType := 'SS';
        ELSIF(p_SettleType = 'ALL_TYPE')  THEN
            v_SettleType := 'RM|RS|SM|SS';
        END IF;


        IF p_Stockcode = 'ALL_TYPE' THEN -- KO CHECK GÌ CẢ
            OPEN p_cursor FOR
            SELECT DISTINCT a.*, NVL(od.holdamountt0, 0) AS holdamountt0, NVL(od.holdamountt1, 0) as holdamountt1, f.npfid, NVL(od.CTCKPAY,'NOE') AS CTCK_PAY
            FROM (
                 SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, AFMAST AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 2) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 UNION ALL
                 SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, (
                    SELECT * FROM afmast af WHERE af.aflevel = 1 AND af.afacctid NOT IN (SELECT DISTINCT af.refafacctid FROM afmast af WHERE af.aflevel = 2 AND af.refafacctid IS NOT NULL)
                 ) AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1
                 WHERE 0=0
                AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 1) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
            ) a
            LEFT JOIN odmast od ON a.orgorderid = od.orderid
            LEFT JOIN af_firms f ON od.firmid = f.firmid AND od.afacctid = f.afacctid
            WHERE 1 = 1;
        ELSIF p_Stockcode = 'FM' then
            OPEN p_cursor FOR
            SELECT DISTINCT a.*, NVL(od.holdamountt0, 0) AS holdamountt0, NVL(od.holdamountt1, 0) as holdamountt1, f.npfid, NVL(od.CTCKPAY,'NOE') AS CTCK_PAY
            FROM (
                 SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, AFMAST AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 2) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (001,002,003,004,041,042,101,111,112,121,122,131,132,141,142)
                AND MK.market_code  <> 'TPCP_CB'
                UNION ALL
                SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, (
                    SELECT * FROM afmast af WHERE af.aflevel = 1 AND af.afacctid NOT IN (SELECT DISTINCT af.refafacctid FROM afmast af WHERE af.aflevel = 2 AND af.refafacctid IS NOT NULL)
                 ) AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 1) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (001,002,003,004,041,042,101,111,112,121,122,131,132,141,142)
                AND MK.market_code  <> 'TPCP_CB'
             ) a
                LEFT JOIN odmast od ON a.orgorderid = od.orderid
                LEFT JOIN af_firms f ON od.firmid = f.firmid AND od.afacctid = f.afacctid
                WHERE 1 = 1;
        ELSIF p_Stockcode = 'FS' THEN
        OPEN p_cursor FOR
            SELECT DISTINCT a.*, NVL(od.holdamountt0, 0) AS holdamountt0, NVL(od.holdamountt1, 0) as holdamountt1, f.npfid, NVL(od.CTCKPAY,'NOE') AS CTCK_PAY
            FROM (
                 SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, AFMAST AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 2) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (011,012,013,014,021,022)
                AND MK.market_code  <> 'TPCP_CB'
                UNION ALL
                SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, (
                    SELECT * FROM afmast af WHERE af.aflevel = 1 AND af.afacctid NOT IN (SELECT DISTINCT af.refafacctid FROM afmast af WHERE af.aflevel = 2 AND af.refafacctid IS NOT NULL)
                 ) AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 1) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (011,012,013,014,021,022)
                AND MK.market_code  <> 'TPCP_CB'
             ) a
            LEFT JOIN odmast od ON a.orgorderid = od.orderid
            LEFT JOIN af_firms f ON od.firmid = f.firmid AND od.afacctid = f.afacctid
            WHERE 1 = 1;
        ELSIF p_Stockcode = 'FSR' THEN
        OPEN p_cursor FOR
            SELECT DISTINCT a.*, NVL(od.holdamountt0, 0) AS holdamountt0, NVL(od.holdamountt1, 0) as holdamountt1, f.npfid, NVL(od.CTCKPAY,'NOE') AS CTCK_PAY
            FROM (
                 SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, AFMAST AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 2) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (031,032,033,034,035)
                AND MK.market_code  <> 'TPCP_CB'
                UNION ALL
                SELECT S.*, S.SETTLETYPE||':'||A.VN_CDCONTENT TYPETEXT, A1.VN_CDCONTENT NORD_TEXT,(CASE WHEN AF.AFLEVEL = 1 THEN C.FULLNAME ELSE C1.CFNAME END)  FULLNAME,
                 DECODE(S.SETTLETYPE,'SM',CI.BANKACCOUNT,'RM', CI.BANKACCOUNT, '') BANKACCOUNT,  (CASE WHEN S.SETTLETYPE ='SM' OR S.SETTLETYPE ='RS' THEN (S.AMOUNT + S.TAX + S.TFEE + S.RFEE) ELSE (S.AMOUNT - S.TAX - S.TFEE - S.RFEE) END) AS REALAMOUNT,
                 NVL(SE.INDIVIDUAL_BONDS, 'N') AS INDIVIDUAL_BONDS
                 FROM STSCHD S, ALLCODE A, ALLCODE A1, (
                    SELECT * FROM afmast af WHERE af.aflevel = 1 AND af.afacctid NOT IN (SELECT DISTINCT af.refafacctid FROM afmast af WHERE af.aflevel = 2 AND af.refafacctid IS NOT NULL)
                 ) AF, CFMAST C, CIMAST CI, SECURITIES SE, CFMASTDTL C1,markets MK
                 WHERE 0=0
                 AND ( (NVL(SE.INDIVIDUAL_BONDS,'N') = 'Y' and AF.AFLEVEL = 1) or NVL(SE.INDIVIDUAL_BONDS,'N') = 'N')
                 AND S.DELETED = 0 AND A.CDTYPE='STSCHD'
                 AND A.CDNAME ='SETTYPE' AND A1.CDTYPE='ODMAST' AND A1.CDNAME ='NORD' AND S.AFACCTID= AF.AFACCTID AND AF.CIFNO = C.CIFNO
                 AND S.CIACCTID = CI.CIACCTID AND AF.CFDTLID = C1.CFDTLID(+)  AND S.SECID = SE.SECID AND S.SETTLETYPE = A.CDVAL (+) AND S.NORD = A1.CDVAL (+)
                 AND S.STATUS ='N' AND INSTR(v_SettleType, S.SETTLETYPE) > 0 AND TO_CHAR(S.SETTLEDATE,'DD/MM/YYYY') = p_date  AND C.BRID = p_branch_id
                 -- THEM DK của p_Stockcode
                AND MK.market_id = SE.marketid AND SE.TYPE in (031,032,033,034,035)
                AND MK.market_code  <> 'TPCP_CB'
             ) a
            LEFT JOIN odmast od ON a.orgorderid = od.orderid
            LEFT JOIN af_firms f ON od.firmid = f.firmid AND od.afacctid = f.afacctid
            WHERE 1 = 1;
        END IF;
        EXCEPTION
        WHEN OTHERS THEN
            -- Xử lý ngoại lệ nếu có lỗi
            DBMS_OUTPUT.PUT_LINE('pkg_frmSecuritiesSettlement_inquiry.Proc_OnQuery: ' || SQLERRM);
              PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            RAISE;  -- Ném lại lỗi nếu cần

    END Proc_OnQuery;
END pkg_frmSecuritiesSettlement_inquiry;
/
