CREATE OR REPLACE FORCE VIEW "V_DATA_INIT_VSDNOTICE_KRX" AS
SELECT  VSDREFNUM , MTCODE , TXDATE , TXTIME , MACK ,
  CASE
    WHEN TYPEMTCODE = '564' THEN 'Thong bao THQ' 
    WHEN TYPEMTCODE = '508' THEN 'Thong bao thay doi loai CK' 
    WHEN TYPEMTCODE = '544' THEN 'Thong bao nhan chuyen nhuong tu ngoai vao' 
    WHEN TYPEMTCODE = '598ISSU' THEN 'Thong bao phat hanh them' 
    WHEN TYPEMTCODE = '598DLST' THEN 'Thong bao CK huy niem yet'
    WHEN TYPEMTCODE = '598CAPT' THEN 'Thong bao ma dot phat hanh tang von'
    WHEN TYPEMTCODE = '598ISIN' THEN 'Thong bao ma chung khoan dang ky moi'
    WHEN TYPEMTCODE = '598CHAN' THEN 'Thong bao ma chung khoan chuyen san'   
    WHEN TYPEMTCODE = '598_007' THEN 'Thông báo thanh toán chứng khoán T+1 và T+2 nhận từ VSD' 
    WHEN TYPEMTCODE = '598_008' THEN 'Thông báo thanh toán chứng khoán T+1 và T+2 nhận từ VSD' 
    ELSE TYPEMTCODE 
   END AS TYPEMTCODE
  , 
  CASE 
    WHEN GHICHU = 'MEET' THEN 'Thong bao dai hoi co dong thuong nien' 
    WHEN GHICHU = 'XMET' THEN 'Thong bao dai hoi co dong bat thuong'
    WHEN GHICHU = 'DVCA' THEN 'Chia co tuc bang tien mat'
    WHEN GHICHU = 'DVSE' THEN 'Chia co tuc bang co phieu'
    WHEN GHICHU = 'RHTS' THEN 'Quyen mua chung khoan'
    WHEN GHICHU = 'CONV' THEN 'Hoan doi trai phieu thanh co phieu'
    WHEN GHICHU = 'REDM' THEN 'Thanh toan von goc trai phieu'
    WHEN GHICHU = 'INTR' THEN 'Thanh toan lai trai phieu'
    WHEN GHICHU = 'PRII' THEN 'Thanh toan von goc + lai trai phieu'
    WHEN GHICHU = 'BONU' THEN 'Thuong co phieu'
    WHEN GHICHU = 'OTHR' THEN 'Hoan doi trai phieu sang co phieu khac'
    ELSE GHICHU
  END AS GHICHU, TO_CHAR(AUTOID) AUTOID
  
FROM (
    ---------------------
    -- BATCH 1: STPLOGIN
    --------------------- 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08 MACK,S.MTCODE TYPEMTCODE, S.FLD06 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '564' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        'STK nh?n: ' || S.FLD08 || 'STK g?i: ' || S.FLD15 || '; KL:  ' || S.FLD07 ||  '; Loai CK:   ' ||   
            CASE 
                WHEN S.FLD11 = 'PEND/1' THEN 'Cho giao dich/ TDCN' 
                WHEN S.FLD11 = 'PEND/2' THEN 'Cho giao dich/ HCCN'   
                WHEN  S.FLD11 = 'NORM/1' THEN 'Giao dich/ TDCN' 
                WHEN  S.FLD11 = 'NORM/2' THEN 'Giao dich/ HCCN' 
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '544' 
    UNION ALL
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08,S.MTCODE TYPEMTCODE, 
             CASE 
                WHEN S.FLD05 = 'NEWM' THEN 'Thông báo đợt thực hiện quyền mới' 
                WHEN S.FLD05 = 'REPL' THEN 'Thông báo điều chỉnh đợt thực hiện quyền'   
                WHEN  S.FLD05 = 'CANC' THEN 'Thông báo hủy đợt thực hiện quyền' 
                WHEN  S.FLD05 = 'REPE' THEN 'Thông báo số dư không đủ' 
                WHEN  S.FLD05 = 'RMDR' THEN 'Thông báo  nhắc nhở đợt thực hiện quyền' 
                WHEN  S.FLD05 = 'ADDB' THEN 'Thông báo  bổ xung đợt thực hiện quyền' 
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '564RIGHT' 
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        CASE 
            WHEN S.FLD06 = 'ADDI' THEN 'Phat hanh bo sung' 
            WHEN S.FLD06 = 'NEWI' THEN 'Phat hanh lan dau' 
        END  || ' CK: ' || S.FLD05 || '; Ngay GD: ' || S.FLD04 || '; KL: ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598ISSU' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE, 
        'Ten: ' || S.FLD06 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598DLST'  
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08,S.MTCODE TYPEMTCODE,
        'STK: ' || S.FLD06 || ' - Ma CK: ' || S.FLD08 || ' - SL: ' || S.FLD07 || 
            CASE 
                WHEN S.FLD12 = 'AVAI' AND S.FLD13 = 'RSTR' THEN ' Chuyenn CK tu TDCN sang HCCN' 
                WHEN S.FLD12 = 'RSTR' AND S.FLD13 = 'AVAI' THEN ' Chuyen CK tu HCCN sang TDCN'
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '508'
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        CASE 
            WHEN S.FLD06 = 'ADDI' THEN 'Phat hanh bo sung' 
            WHEN S.FLD06 = 'NEWI' THEN 'Phat hanh lan dau' 
        END  || ' CK: ' || S.FLD05 || '; Ngay GD: ' || S.FLD04 || '; KL: ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598CAPT' 
    
    UNION ALL
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08 MACK,S.MTCODE TYPEMTCODE,'Thông báo giải tỏa, phong tỏa' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '542NOTI' 
     
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE, 
        'Ten: ' || FLD06 || '; N?i niem y?t: ' || 
            CASE 
                WHEN S.FLD05 = 'HSTC' THEN 'HNX' 
                WHEN S.FLD05 = 'XHNX' THEN 'UPCOM' 
                WHEN S.FLD05 = 'OTCO' THEN 'OTC'
                WHEN S.FLD05 = 'BOND' THEN 'BOND' 
                WHEN S.FLD05 = 'BUSD' THEN 'USDBOND' 
                WHEN S.FLD05 = 'BTNP' THEN 'BOND_TP'
                ELSE S.FLD05
            END || '; N?i qu?n ly:' ||  S.FLD08 || '; Ty le room: ' || S.FLD07 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598ISIN'  
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE,
        'N?i niem y?t m?i: ' || 
            CASE 
                WHEN S.FLD05 = 'HSTC' THEN 'HNX' 
                WHEN S.FLD05 = 'XHNX' THEN 'UPCOM' 
                WHEN S.FLD05 = 'OTCO' THEN 'OTC'
                WHEN S.FLD05 = 'BOND' THEN 'BOND' 
                WHEN S.FLD05 = 'BUSD' THEN 'USDBOND' 
                WHEN S.FLD05 = 'BTNP' THEN 'BOND_TP'
                ELSE S.FLD05
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598CHAN' 
    
    UNION ALL 
    SELECT 
        S.FLD05 VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE,'Thông báo chốt ds phân bổ đợt thực hiện quyền' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598/564' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD60,S.MTCODE TYPEMTCODE,'Thông báo xác nhận giao dịch' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '586' 
    
     UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD60,S.MTCODE TYPEMTCODE,'[' ||  S.FLD09 || '] ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598_007' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD10,S.MTCODE TYPEMTCODE,'[' ||  S.FLD09 || '] ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598_008' 
    
    UNION ALL
    SELECT
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE,S.FLD07 || '_' || 'Chuyển trạng thái chờ GD sang GD' AS GHICHU, S.AUTOID
    FROM krx_stplogin s
    WHERE s.fld03 = 'NOTICE' AND s.mtcode = '996'
    
    UNION ALL
    SELECT
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE, 'Báo cáo đối chiếu SID' AS GHICHU, S.AUTOID
    FROM krx_stplogin s
    WHERE s.fld03 = 'NOTICE' AND s.mtcode = '998'
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,
        S.FLD90,S.MTCODE TYPEMTCODE,S.FLD91, S.AUTOID
    FROM KRX_STPLOGIN S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE NOT IN ('564','564RIGHT', '508', '544', '598ISSU', '598DLST', '598CAPT', '598ISIN', '598CHAN','598/564','586','598_007','598_008','996','998')
    
    ---------------------
    -- BATCH 2: STPLOGINHIST
    ---------------------
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08 MACK,S.MTCODE TYPEMTCODE, S.FLD06 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '564' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        'STK nh?n: ' || S.FLD08 || 'STK g?i: ' || S.FLD15 || '; KL:  ' || S.FLD07 ||  '; Lo?i CK:   ' ||   
            CASE 
                WHEN S.FLD11 = 'PEND/1' THEN 'Cho giao dich/ TDCN' 
                WHEN S.FLD11 = 'PEND/2' THEN 'Cho giao dich/ HCCN'   
                WHEN  S.FLD11 = 'NORM/1' THEN 'Giao dich/ TDCN' 
                WHEN  S.FLD11 = 'NORM/2' THEN 'Giao dich/ HCCN' 
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '544' 
    UNION ALL
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08,S.MTCODE TYPEMTCODE, 
             CASE 
                WHEN S.FLD05 = 'NEWM' THEN 'Thông báo đợt thực hiện quyền mới' 
                WHEN S.FLD05 = 'REPL' THEN 'Thông báo điều chỉnh đợt thực hiện quyền'   
                WHEN  S.FLD05 = 'CANC' THEN 'Thông báo hủy đợt thực hiện quyền' 
                WHEN  S.FLD05 = 'REPE' THEN 'Thông báo số dư không đủ' 
                WHEN  S.FLD05 = 'RMDR' THEN 'Thông báo  nhắc nhở đợt thực hiện quyền' 
                WHEN  S.FLD05 = 'ADDB' THEN 'Thông báo  bổ xung đợt thực hiện quyền' 
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '564RIGHT' 
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        CASE 
            WHEN S.FLD06 = 'ADDI' THEN 'Phat hanh bo sung' 
            WHEN S.FLD06 = 'NEWI' THEN 'Phat hanh lan dau' 
        END  || ' CK: ' || S.FLD05 || '; Ngay GD: ' || S.FLD04 || '; KL: ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598ISSU' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE, 
        'Ten: ' || S.FLD06 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598DLST'  
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08,S.MTCODE TYPEMTCODE,
        'STK: ' || S.FLD06 || ' - M? CK: ' || S.FLD08 || ' - SL: ' || S.FLD07 || 
            CASE 
                WHEN S.FLD12 = 'AVAI' AND S.FLD13 = 'RSTR' THEN ' Chuyen CK tu TDCN sang HCCN' 
                WHEN S.FLD12 = 'RSTR' AND S.FLD13 = 'AVAI' THEN ' Chuyen CK tu HCCN sang TDCN'
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '508'
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD05,S.MTCODE TYPEMTCODE, 
        CASE 
            WHEN S.FLD06 = 'ADDI' THEN 'Phat hanh bo sung' 
            WHEN S.FLD06 = 'NEWI' THEN 'Phat hanh lan dau' 
        END  || ' CK: ' || S.FLD05 || '; Ngay GD: ' || S.FLD04 || '; KL: ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598CAPT' 
     
    UNION ALL
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD08 MACK,S.MTCODE TYPEMTCODE,'Thông báo giải tỏa, phong tỏa' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE = '542NOTI' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE, 
        'Ten: ' || FLD06 || '; N?i niem y?t: ' || 
            CASE 
                WHEN S.FLD05 = 'HSTC' THEN 'HNX' 
                WHEN S.FLD05 = 'XHNX' THEN 'UPCOM' 
                WHEN S.FLD05 = 'OTCO' THEN 'OTC'
                WHEN S.FLD05 = 'BOND' THEN 'BOND' 
                WHEN S.FLD05 = 'BUSD' THEN 'USDBOND' 
                WHEN S.FLD05 = 'BTNP' THEN 'BOND_TP'
                ELSE S.FLD05
            END || '; Noi quan ly:' ||  'LOCA//VN/01' || '; Ti le room: ' || 'RATE//100' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598ISIN'  
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD04,S.MTCODE TYPEMTCODE,
        'N?i niem y?t m?i: ' || 
            CASE 
                WHEN S.FLD05 = 'HSTC' THEN 'HNX' 
                WHEN S.FLD05 = 'XHNX' THEN 'UPCOM' 
                WHEN S.FLD05 = 'OTCO' THEN 'OTC'
                WHEN S.FLD05 = 'BOND' THEN 'BOND' 
                WHEN S.FLD05 = 'BUSD' THEN 'USDBOND' 
                WHEN S.FLD05 = 'BTNP' THEN 'BOND_TP'
                ELSE S.FLD05
            END AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598CHAN' 
    UNION ALL 
    SELECT 
        S.FLD05 VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE,'Thông báo chốt ds phân bổ đợt thực hiện quyền' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598/564' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD60,S.MTCODE TYPEMTCODE,'Thông báo xác nhận giao dịch' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '586' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD60,S.MTCODE TYPEMTCODE,'[' ||  S.FLD09 || '] ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598_007' 
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD10,S.MTCODE TYPEMTCODE,'[' ||  S.FLD09 || '] ' || S.FLD08 AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598_008' 
    
    UNION ALL
    SELECT
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE,S.FLD07 || '_' || 'Chuyển trạng thái chờ GD sang GD' AS GHICHU, S.AUTOID
    FROM KRX_STPLOGINHIST s
    WHERE s.fld03 = 'NOTICE' AND s.mtcode = '996'
    
    UNION ALL
    SELECT
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME, 
        S.FLD06,S.MTCODE TYPEMTCODE, 'Báo cáo đối chiếu SID' AS GHICHU, S.AUTOID
    FROM krx_stploginhist s
    WHERE s.fld03 = 'NOTICE' AND s.mtcode = '998'
    
    UNION ALL 
    SELECT 
        S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,
        S.FLD90,S.MTCODE TYPEMTCODE,S.FLD91, S.AUTOID
    FROM KRX_STPLOGINHIST S 
    WHERE S.FLD03 ='NOTICE' AND MTCODE NOT IN ('564','564RIGHT', '508', '544', '598ISSU', '598DLST', '598CAPT', '598ISIN', '598CHAN','598/564','586','598_007','598_008','996','998')
)
;
