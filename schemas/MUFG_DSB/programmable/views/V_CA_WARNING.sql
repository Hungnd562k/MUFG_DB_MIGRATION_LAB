CREATE OR REPLACE FORCE VIEW "V_CA_WARNING" AS
SELECT "CAID","CACODE","CATYPE","CANAME","SECID","REFSECID","REPORTDATE","ROFROMDATE","ROTODATE","ACTIONDATE","RIGHTRATE",
"RTOCRATE","RTOSRATE","RETAIL","EXPRICE","ROUNDTYPE","ROUNDUORD","ROPRICE","TRANSFER","TRFFROMDATE","TRFTODATE","EXSYMBOL","ROPARVALUE",
"REGDUEDATE","LASTDATE","IORP","INTRATE","INTCOUPONS","TAXCOLLECT","TAXRATE","STATUS","NOTES","BRNAME", TXT_DESCRTION, TXT_DESCRTION_EN FROM 
(SELECT   C.CAID, C.CACODE, A.VN_CDCONTENT CATYPE, C.CANAME, S.SYMBOL SECID,
         DECODE (C.REFSECID, 0, '', S1.SYMBOL) REFSECID, C.REPORTDATE,
         C.ROFROMDATE, C.ROTODATE, C.ACTIONDATE, C.RIGHTRATE, C.RTOCRATE,
         C.RTOSRATE, C.RETAIL, C.EXPRICE, C.ROUNDTYPE, C.ROUNDUORD, C.ROPRICE,
         C.TRANSFER, C.TRFFROMDATE, C.TRFTODATE, C.EXSYMBOL, C.ROPARVALUE,
         C.REGDUEDATE, C.LASTDATE, C.IORP, C.INTRATE, C.INTCOUPONS,
         C.TAXCOLLECT, C.TAXRATE, A1.vn_cdcontent STATUS, C.NOTES, BR.BRNAME,
         CASE WHEN  (C.STATUS = '02' AND (SELECT MAX(CLDRDATE) FROM calendars WHERE CLDRDATE <= SYS.BUSDATE AND BUSDAY = 'Y') = C.REPORTDATE) THEN 
         'Den han chot danh sach NDT so huu chung khoan tai ngay dang ky cuoi cung'
         WHEN (C.CATYPE IN ('01','02','03','06','07','08','09','10','11','12','13','14','15','16','17','18','19','20') AND (C.STATUS IN ('03') AND SYS.BUSDATE = C.ACTIONDATE)) THEN
         'Den han phan bo chung khoan, tien'
         WHEN (C.STATUS IN ('08','10') AND C.CATYPE IN ('02','03','06','07','08','09','12','13','14','15','16','17','18','19','20') AND SYS.BUSDATE >= C.ACTIONDATE) THEN
         'Den han chuyen trang thai chung khoan THQ'
         WHEN (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND SYS.BUSDATE >  C.REPORTDATE  
          AND  TO_DATE(SYS.BUSDATE,'DD/MM/YYYY') <= C.REGDUEDATE) THEN 
          'Den ngay dang ky mua(quyen mua)'           
          WHEN  (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND  (SYS.BUSDATE + 1) = C.TRFTODATE) THEN
          'Den han chuyen nhuong quyen'
          WHEN  (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND (SYS.BUSDATE + 1) = C.REGDUEDATE) THEN
          'Ngay het han dang ky mua(quyen mua)'
          when (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y'  AND  (SYS.BUSDATE + 1) = C.LASTDATE) THEN 
           'Den han chot danh sach dang ky mua(quyen mua)'
         END AS TXT_DESCRTION,
          CASE WHEN  (C.STATUS = '02' AND (SELECT MAX(CLDRDATE) FROM calendars WHERE CLDRDATE < SYS.BUSDATE AND BUSDAY = 'Y') = C.REPORTDATE) THEN 
         'Den han chot danh sach NDT so huu chung khoan tai ngay dang ky cuoi cung'
         WHEN (C.CATYPE IN ('01','02','03','06','07','08','12','13','14','15','16','17','18','19','20') AND (C.STATUS IN ('03') AND SYS.BUSDATE = C.ACTIONDATE)) THEN
         'Den han phan bo chung khoan, tien'
         WHEN (C.STATUS IN ('08','10') AND C.CATYPE IN ('02','03','06','07','08','12','13','14','15','16','17','18','19','20') AND SYS.BUSDATE >= C.ACTIONDATE) THEN
         'Den han chuyen trang thai chung khoan THQ'
         WHEN (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND SYS.BUSDATE >  C.REPORTDATE  
          AND  TO_DATE(SYS.BUSDATE,'DD/MM/YYYY') <= C.REGDUEDATE) THEN 
          'Den ngay dang ky mua(quyen mua)'  
          WHEN  (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND  (SYS.BUSDATE + 1) = C.TRFTODATE) THEN
          'Den hen chuyen nhuong quyen'
          WHEN  (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND (SYS.BUSDATE + 1) = C.REGDUEDATE) THEN
          'Ngay het han dang ky mua(quyen mua)'
          when (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y'  AND  (SYS.BUSDATE + 1) = C.LASTDATE) THEN 
           'Den han chot danh sach dang ky mua(quyen mua)'
         END AS TXT_DESCRTION_EN
  FROM   CAMAST C, ALLCODE A, ALLCODE A1, SECURITIES S,
         (SELECT   TO_DATE (PARAMVALUE, 'DD/MM/YYYY') BUSDATE
            FROM   SYSPARAMS
           WHERE   PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE') SYS,
         (SELECT   CAID, BRID
            FROM   CATRAN
           WHERE   TLTXCD = '3301' AND DELETED = 0) T, BRGRP BR,
         SECURITIES S1
 WHERE       C.DELETED = 0
         AND A.CDTYPE = 'CAMAST'
         AND A.CDNAME = 'CATYPE'
         AND C.CATYPE = A.CDVAL
         AND A1.CDTYPE = 'CAMAST'
         AND C.REFSECID = S1.SECID(+)
         AND A1.CDNAME = 'STATUS'
         AND C.STATUS = A1.CDVAL
         AND S.SECID = C.SECID
         --AND C.STATUS <> '08'
         --AND C.STATUS <> '11'
         AND T.BRID = BR.BRID
         AND T.CAID = C.CAID
         
         AND ( 
              (C.STATUS = '02' AND (SELECT MAX(CLDRDATE) FROM calendars WHERE CLDRDATE <= SYS.BUSDATE AND BUSDAY = 'Y') = C.REPORTDATE)
         
              OR (C.CATYPE IN ('01','02','03','06','07','08','12','13','14','15','16','17','18','19','20') AND (C.STATUS IN ('03') AND  SYS.BUSDATE = C.ACTIONDATE))
              
              OR (C.STATUS IN ('08','10') AND C.CATYPE IN ('02','03','06','07','08','12','13','14','15','16','17','18','19','20') AND  SYS.BUSDATE >= C.ACTIONDATE)
              
              OR (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND   SYS.BUSDATE >  C.REPORTDATE  
               AND  TO_DATE(SYS.BUSDATE,'DD/MM/YYYY') <= C.REGDUEDATE)
              
              OR (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND  ( SYS.BUSDATE + 1) = C.TRFTODATE)
              
              OR (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y' AND C.STATUS IN('03') AND ( SYS.BUSDATE + 1) = C.REGDUEDATE)
              
              OR (C.CATYPE IN ('06','07') AND C.TRANSFER = 'Y'  AND  ( SYS.BUSDATE + 1) = C.LASTDATE)
             )
            ) T WHERE 0=0 AND  0=0  ORDER BY REPORTDATE
;
