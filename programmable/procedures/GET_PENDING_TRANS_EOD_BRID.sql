CREATE OR REPLACE PROCEDURE GET_PENDING_TRANS_EOD_BRID
   (PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    P_BRID IN VARCHAR2)
   IS
-- ---------   ------  -------------------------------------------
-- Purpose: l?y danh sach cac giao d?ch ch?a x? ly khi k?t thuc ngay lam vi?c chi nhanh--
-- MODIFICATION HISTORY
-- Person      21.03.2020   Comments created
-- ---------   ------  -------------------------------------------
    V_BRID VARCHAR2(50 CHAR);
    V_BUSDATE DATE := F_BUSDATE;
BEGIN
V_BRID := P_BRID;
    OPEN PV_REFCURSOR FOR
    SELECT * FROM (
         --1. Con giao dịch phan h? l?u ky ch?a d??c duy?t



            SELECT
                'THANH TOAN TPCP' AS PHANHE,
                '[BANKACCT: ' || A.BANKACCOUNTNO || ']  [SYMBOL: ' || A.SYMBOL || '] [AMOUNT: ' || A.AMOUNT || ']' AS DESCRIPTION,
                T.TLNAME AS TLNAME,
                '' AS BRID
            FROM TPCP_THUCHIENHTHANHTOAN A LEFT JOIN TLPROFILES T ON A.CREATED_BY = T.TLID WHERE A.STATUS = 1 AND NVL(A.DELETED, 0) = 0 AND NVL(A.DELETED, 0) = 0 AND  NVL(T.DELETED, 0) = 0



            /*--4. Giao d?ch phan h? khach hang
            UNION ALL
            SELECT
                'PHAN HE KHACH HANG' AS PHANHE,
                '[' || A.TXDESC ||
                    CASE A.TLTXCD
                         WHEN '1103' THEN ' CIFNO: ' || A.CIFNO
                         WHEN '1104' THEN ' ACCT: ' || AF.AFACCTNO
                         WHEN '1105' THEN ' ACCT: ' || AF.AFACCTNO
                         WHEN '1106' THEN ' ACCT: ' || AF.AFACCTNO
                         WHEN '1109' THEN '] [NAME: ' || CD.CFNAME || '] [IDCARDNO: ' || CD.IDCARDNO || '] [CFDTLID: ' || A.CFDTLID
                         ELSE ''
                     END
                     || ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                A.BRID AS BRID
            FROM CFTRAN A LEFT JOIN AFMAST AF ON A.AFACCTID = AF.AFACCTID LEFT JOIN CFMASTDTL CD ON A.CFDTLID = CD.CFDTLID
            WHERE NVL(A.DELETED, 0) = 0  AND NVL(CD.DELETED, 0) = 0 AND NVL(AF.DELETED, 0) = 0
               AND A.STATUS IN (1, 9) AND A.BRID = V_BRID*/

            --5. Phan h? l?u ky
            UNION ALL
            SELECT
                'PHAN HE LUU KY' AS PHANHE,
                '[' || A.TXDESC || '] [ACCT: ' || A.AFACCTNO || '] [SYMBOL: ' || A.SYMBOL || ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                A.BRID AS BRID
            FROM SETRAN A WHERE NVL(DELETED, 0) = 0 AND (STATUS IN (1,9) OR OVRSTS <> 0) AND BRID = V_BRID AND (A.FROM_TYPE IS NULL OR A.FROM_TYPE NOT IN ('WEB'))

            --6. Phan h? ti?n
            UNION ALL
            SELECT
                'PHAN HE TIEN' AS PHANHE,
                '[' || A.TXDESC || '] [ACCT: ' || A.AFACCTNO || '] [AMOUNT: ' || A.AMOUNT || ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                A.BRID AS BRID
            FROM CITRAN A WHERE NVL(DELETED, 0) = 0 AND STATUS IN (1, 9) AND TLTXCD NOT IN ('4490','4491','4441') AND BRID = V_BRID AND (A.FROM_TYPE IS NULL OR A.FROM_TYPE NOT IN ('WEB'))

            --===============CHECK_CATRAN_PENDING
            --7. Th?c hi?n quy?n
            UNION ALL
            SELECT
                'THUC HIEN QUYEN' AS PHANHE,
                A.TXDESC AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                A.BRID AS BRID
            FROM CATRAN A WHERE NVL(DELETED, 0) = 0 AND STATUS IN (1,9) AND TLTXCD NOT IN ('3311') AND BRID = V_BRID

            --8. Th?c hi?n quy?n - Phan b? quy?n 3311
            UNION ALL
            SELECT
                'THUC HIEN QUYEN >> PHAN BO QUYEN' AS PHANHE,
                A.TXDESC || '          '|| A.SYMBOL AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                A.BRID AS BRID
            FROM CATRAN A WHERE DELETED = 0 AND STATUS IN (1) AND BRID = V_BRID AND TLTXCD IN ('3311')
                AND CAID IN (SELECT CAID FROM CATRAN WHERE TLTXCD = '3301' AND DELETED = 0 AND STATUS = 2 AND BRID = V_BRID)

            --=========================end CHECK_CATRAN_PENDING

            --10. camast
            UNION ALL
            SELECT
                'THUC HIEN QUYEN' AS PHANHE,
                A.CANAME || ' [SYMBOL: ' || S.SYMBOL || ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
                TL.BRID AS BRID
            FROM CAMAST A LEFT JOIN SECURITIES S ON A.SECID = S.SECID, TLPROFILES TL WHERE A.CREATED_BY = TL.TLNAME AND A.STATUS = '01' AND NVL(A.DELETED, 0) = 0 --AND TL.BRID = '{1}

            --11. Cac giao d?ch thanh toan STSCHD
            UNION ALL
            SELECT
                'THANH TOAN STSCHD' AS PHANHE,
                '[ACCT: ' || A.AFACCTNO || '] [SYMBOL: ' || A.SYMBOL || '] [AMT: ' || A.AMOUNT || '] [QUANTITY: ' || A.QUANTITY || ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
               '' AS BRID
            FROM (SELECT ST.* FROM STSCHD ST, AFMAST AF, CFMAST CF  WHERE  ST.AFACCTNO = AF.AFACCTNO AND AF.CIFNO = CF.CIFNO AND ST.STATUS IN ( 'P' , 'N')
            AND NVL(ST.DELETED,0) = 0 AND CF.BRID = V_BRID AND ST.SETTLEDATE = V_BUSDATE) A

            --12. Kiem tra con ton tai giao dich phi XLHS k
            UNION ALL
             SELECT
                'GIAO DICH PHI XLHS' AS PHANHE,
                '[' || A.TXDESC || '] [ACCT: ' || A.AFACCTNO || '][FEEAMT: ' || A.FEEAMT ||  ']' AS DESCRIPTION,
                A.CREATED_BY AS TLNAME,
               A.BRID AS BRID
            FROM FEETRAN A WHERE A.DELETED = 0 AND A.STATUS = 6 AND A.TLTXCD = '6804'

            --13. K?T THUC PHIEN :  Ki?m tra con l?nh ch? ho?c ch?a hoan thanh hay khong?
             UNION ALL
             SELECT
                'LENH' AS PHANHE,
                '[ACCT: ' || A.AFACCTNO || ']' AS DESCRIPTION,
                '' AS TLNAME,
               C.BRID AS BRID
            FROM OOD O, AFMAST A, CFMAST C
            WHERE O.AFACCTNO = A.AFACCTNO AND A.CIFNO = C.CIFNO AND O.OODSTATUS IN (1,6) AND nvl(O.DELETED, 0) = 0 AND C.BRID = V_BRID

            UNION ALL
             SELECT
                'LENH' AS PHANHE,
                '[ACCT: ' || A.AFACCTNO || ']' AS DESCRIPTION,
                '' AS TLNAME,
               C.BRID AS BRID
            FROM OODDTL O, AFMAST A, CFMAST C
            WHERE O.AFACCTNO = A.AFACCTNO AND A.CIFNO = C.CIFNO AND O.OODSTATUS IN (1,6) AND nvl(O.DELETED, 0) = 0 AND C.BRID = V_BRID

          UNION ALL
          SELECT
                'PHI-> THU PHI PHAT SINH' AS PHANHE,
                '[ACCT: ' || A.AFACCTNO || ']' AS DESCRIPTION,
                '' AS TLNAME,
               '' AS BRID
            FROM FEETRAN_EXT  A
            WHERE  A.STATUS = 'N' AND DELETED = 0

            UNION ALL

            SELECT 'TIEN-> REVERT GIAO DICH' AS PHANHE,
              '[ACCT: ' || A.afacctno || ']' AS DESCRIPTION,
               '' AS TLNAME,
               '' AS BRID
             FROM citran_revert A WHERE A.status = 'N' AND A.deleted = 0

               UNION ALL
             SELECT 'GD VA THANH TOAN-> THANH TOAN ->DUYET GD BIDV/VCB' AS PHANHE,
              '[BIDV/VCB PAYMENT]' AS DESCRIPTION,
               '' AS TLNAME,
               '' AS BRID
             FROM OD_PAYMENT_EXTERNAL A WHERE A.status = '1' AND A.deleted = 0

             UNION ALL

              SELECT 'PHAN HE TIEN-> DUYET GD NOP RUT TIEN SANG NHTT' AS PHANHE,
              '[NOP RUT VCB]' AS DESCRIPTION,
               '' AS TLNAME,
               '' AS BRID
             FROM NOP_RUT_NHTT_VCB  a WHERE a.DELETED = 0 AND a.STATUS = 'N'



    )AL ORDER BY AL.PHANHE, AL.TLNAME, AL.BRID;


EXCEPTION
    WHEN OTHERS THEN RAISE;
END;
-- Procedure;
/
