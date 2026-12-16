CREATE OR REPLACE FORCE VIEW "V_DAY_TASK_INQ" AS
SELECT "TEN_THQ","MA_THQ","LOAI_THQ","MA_CK","MA_CK_LQ","NGAY_DKCC","NGAY_THUC_HIEN","STATUS","DELETED","SETTLEMENT_DATE","LOAI_NHAC_NHO" FROM (

select a1.CANAME as TEN_THQ, to_char(a1.CAID) AS MA_THQ, a1.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS = '02' AND (SELECT COUNT(*) FROM CATRAN CA WHERE CA.TLTXCD = 3301 AND CA.CAID = A1.CAID AND to_char(CA.modified_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')) > 0  AND DELETED = 0 THEN 'Capture new event'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a1 

UNION ALL 

select a2.CANAME as TEN_THQ, to_char(a2.CAID) AS MA_THQ, a2.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a2 

UNION ALL 

select a3.CANAME as TEN_THQ, to_char(a3.CAID) AS MA_THQ, a3.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a3 
UNION ALL 

select a4.CANAME as TEN_THQ, to_char(a4.CAID) AS MA_THQ, a4.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a4 
UNION ALL 

select a5.CANAME as TEN_THQ, to_char(a5.CAID) AS MA_THQ, a5.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2 and ca.caid = a5.caid) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a5 
UNION ALL 

select a6.CANAME as TEN_THQ, to_char(a6.CAID) AS MA_THQ, a6.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2 and ca.caid = a6.caid) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a6
UNION ALL 

select a7.CANAME as TEN_THQ, to_char(a7.CAID) AS MA_THQ, a7.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a7 
UNION ALL 

select a8.CANAME as TEN_THQ, to_char(a8.CAID) AS MA_THQ, a8.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a8 
UNION ALL 

select a9.CANAME as TEN_THQ, to_char(a9.CAID) AS MA_THQ, a9.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a9 
UNION ALL 

select a10.CANAME as TEN_THQ, to_char(a10.CAID) AS MA_THQ, a10.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a10 
UNION ALL 

select a11.CANAME as TEN_THQ, to_char(a11.CAID) AS MA_THQ, a11.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a11 
UNION ALL 

select a12.CANAME as TEN_THQ, to_char(a12.CAID) AS MA_THQ, a12.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a12 
UNION ALL 

select a13.CANAME as TEN_THQ, to_char(a13.CAID) AS MA_THQ, a13.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a13 
UNION ALL 

select a14.CANAME as TEN_THQ, to_char(a14.CAID) AS MA_THQ, a14.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a14 
UNION ALL 

select a15.CANAME as TEN_THQ, to_char(a15.CAID) AS MA_THQ, a15.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    /*
    WHEN STATUS = '02' and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14')AND func_next_business_day(REPORTDATE) = F_BUSDATE AND DELETED = 0  THEN 'Record date + 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND to_char(func_minus_date(ACTIONDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07') and catype in ('01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12', '13', '14') AND DELETED = 0  AND  to_char(actiondate, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') THEN 'Payment date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) = 0  AND DELETED = 0  THEN 'Follow up 1st trading date'
    WHEN STATUS in ('08', '10') and catype in ('02', '03', '06', '07', '08') and (select count(*) from catran ca where ca.tltxcd = 3355 AND CA.STATUS = 2) > 0 AND  to_char(settlement_date, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN '1st trading date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND  to_char(func_minus_date(ACTIONDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0  THEN 'Instruction deadline-5'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-5' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 5), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy')  AND DELETED = 0 THEN 'Instruction deadline-5'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('10', '11') AND to_char( func_minus_date(ACTIONDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(REGDUEDATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2' 
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('08') AND  to_char(func_minus_date(TRFTODATE, 2), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Instruction deadline-2'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(func_minus_date(PAYMENTDUEDATE, 1), 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date - 1'
    WHEN STATUS in ('03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(PAYMENTDUEDATE, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Debit date'
    WHEN STATUS in ('02', '03', '04', '05', '06', '07', '08', '09', '10', '11') AND CATYPE IN ('06', '07') AND  to_char(DEADLINE_SUBMISSION, 'dd/mm/yyyy') = to_char(f_busdate, 'dd/mm/yyyy') AND DELETED = 0 THEN 'Meeting date'
    
    */
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE'

) a15 

UNION ALL 

select a16.CANAME as TEN_THQ, to_char(a16.CAID) AS MA_THQ, a16.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS = '00'  AND (SELECT COUNT(*) FROM CATRAN CA WHERE CA.TLTXCD = 3301 AND CA.CAID = A16.CAID ) > 0  AND DELETED = 0 THEN 'Capture new event'
   
   
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
INNER JOIN appro_master A On CA.caid = a.KEYID_VALUE 
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE' AND A.KEYNAME = 'CAID' AND A.STATUS = 'A'
) a16

UNION ALL 

select a17.CANAME as TEN_THQ, to_char(a17.CAID) AS MA_THQ, a17.VN_CDCONTENT as LOAI_THQ, SYMBOL AS MA_CK, RE_SYMBOL AS MA_CK_LQ, 
REPORTDATE AS NGAY_DKCC, ACTIONDATE AS NGAY_THUC_HIEN,  STATUS,  DELETED,
settlement_date,
CASE 
    WHEN STATUS = '00'  AND (SELECT COUNT(*) FROM CATRAN CA WHERE CA.TLTXCD = 3301 AND CA.CAID = A17.CAID ) > 0  AND DELETED = 0 THEN 'Capture new event'
   
   
    
    END AS LOAI_NHAC_NHO

 from (

SELECT /*CAT.TLTXCD, CAT.STATUS AS CAT_STATUS, CAT.MODIFIED_DATE,*/ CA.STATUS, CA.CAID, CA.CANAME, SEC.SYMBOL, RE_SEC.SYMBOL AS RE_SYMBOL, CA.reportdate, 
AL.VN_CDCONTENT, CA.ACTIONDATE, CA.settlement_date, ca.catype, CA.DELETED, CA.TRFTODATE, CA.REGDUEDATE, CA.PAYMENTDUEDATE, CA.DEADLINE_SUBMISSION FROM CAMAST CA 
LEFT JOIN SECURITIES SEC ON CA.SECID = SEC.SECID 
LEFT JOIN SECURITIES RE_SEC ON CA.refsecid = RE_SEC.SECID
LEFT JOIN ALLCODE AL ON CA.catype = AL.CDVAL
INNER JOIN appro_master_hist A On CA.caid = a.KEYID_VALUE 
--LEFT JOIN CATRAN CAT ON CAT.CAID = CA.CAID
WHERE AL.CDTYPE = 'CAMAST'
         AND AL.CDNAME = 'CATYPE' AND A.KEYNAME = 'CAID' AND A.STATUS = 'A'
) a17



) A WHERE A.LOAI_NHAC_NHO IS NOT NULL


-- End of DDL Script for View VPB_DSB_OWNER.V_DAY_TASK_INQ
;
