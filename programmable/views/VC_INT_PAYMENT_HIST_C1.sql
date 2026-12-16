CREATE OR REPLACE FORCE VIEW "VC_INT_PAYMENT_HIST_C1" AS
SELECT 
    SYMBOL,
    AFACCTID,
    TRADEQTTY, 
    BLOCKEDQTTY, 
    TOTAL_QTT,
    BOND_SONGAYTINHLAI,
    --tinh l?i TP c?ng d?n = SL * M.GIA * LAI * SO.NGAY( KHO?NG NGAY CO CUNG S? DU )
    ROUND
        (
                TOTAL_QTT 
                * PARVALUE
                * STATEDCOUPON / 100
                / BOND_SONGAYTINHLAI
                , 6
        ) AS INT_VALUE,
    --end: tinh l?i TP c?ng d?n
    HISTDATE
    --,
    --LAG(AL.HISTDATE, 1) OVER (PARTITION BY AL.AFACCTID, AL.SYMBOL ORDER BY AL.AFACCTID ASC, AL.SYMBOL ASC, AL.HISTDATE DESC) AS NEXTDATE,
    --NVL( LAG(AL.HISTDATE, 1) OVER (PARTITION BY AL.AFACCTID, AL.SYMBOL ORDER BY AL.AFACCTID ASC, AL.SYMBOL ASC, AL.HISTDATE DESC), AL.HISTDATE) - AL.HISTDATE AS SONGAY
    
FROM (            
            --s? du hi?n t?i SEMAST
            SELECT 
                SEC.SYMBOL, 
                TO_DATE(BUS.PARAMVALUE, 'DD/MM/YYYY') AS HISTDATE,  
                SE.AFACCTID, SE.TRADEQTTY,  
                SE.BLOCKEDQTTY,   
                SE.TRADEQTTY +  SE.BLOCKEDQTTY AS TOTAL_QTT,
                DECODE(NVL(SEC.BOND_SONGAYTINHLAI,1), 0, 1, SEC.BOND_SONGAYTINHLAI) AS BOND_SONGAYTINHLAI,
                NVL(SEC.PARVALUE, 0)  AS PARVALUE,
                SEC.STATEDCOUPON
            FROM 
              (SELECT PARAMVALUE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE') BUS,
              SEMAST SE INNER JOIN SECURITIES SEC ON SE.SECID = SEC.SECID
            WHERE 
              SE.DELETED = 0 AND SEC.DELETED = 0
              AND SEC.TYPE IN ('011','012','013','014', '021','022', '031','032','033','034', '035' )
            --end: s? du hi?n t?i SEMAST
            
            --l?ch s? bi?n d?ng s? du SEMAST_HIST 
            UNION ALL
            SELECT 
                SEC.SYMBOL, 
                SE.HISTDATE, 
                SE.AFACCTID, 
                SE.TRADEQTTY,  
                SE.BLOCKEDQTTY, 
                SE.TRADEQTTY +  SE.BLOCKEDQTTY AS TOTAL_QTT,
                DECODE(NVL(SEC.BOND_SONGAYTINHLAI,1), 0, 1, SEC.BOND_SONGAYTINHLAI) AS BOND_SONGAYTINHLAI,
                NVL(SEC.PARVALUE, 0) AS PARVALUE,
                SEC.STATEDCOUPON
            FROM SEMAST_HIST SE INNER JOIN SECURITIES SEC ON SE.SECID = SEC.SECID
            WHERE 
                SE.DELETED = 0 AND SEC.DELETED = 0
                AND SEC.TYPE IN ('011','012','013','014', '021','022', '031','032','033','034', '035' )
            --end: l?ch s? bi?n d?ng s? du SEMAST_HIST                   
     )AL
ORDER BY AL.AFACCTID ASC, AL.SYMBOL ASC, AL.HISTDATE DESC
;
