CREATE OR REPLACE FORCE VIEW "VC_INTEREST_PAYMENT_HIST" AS
SELECT SYMBOL, OWNEDCERT, OWNEDQTTY, PARVALUE, VALUE, INC_INTEREST, FINAL_INTEREST, 
ACCT_RECEIVER, EXP_PAYDATE, INTEREST_BTAX, TAX, INTEREST_ATAX FROM 
(
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
  SELECT 
         ----------------------------------------------------------------------
         --1->6: m? tp, m? trai ch?, t?ng s? h?u, m?nh gia, gia tr?, l?i c?ng d?n
         -----------------------------------------------------------------------
             S.SYMBOL,
             NVL(SE.BOND_MATRAICHU,'') AS OWNEDCERT,
             NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) AS OWNEDQTTY,
             S.PARVALUE,
             ( NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) ) * NVL(S.PARVALUE, 0) AS VALUE,          
             SUBV.TOTAL_INT AS INC_INTEREST,
         ----------------------------------------------------------------------
         --7: L?I t?m tinh = l?i c?ng d?n + (s? lu?ng hi?n t?i * m?nh gia * l?i su?t/s? ngay tinh l?i * s? ngay t? hi?n t?i d?n cu?i k?)
         -----------------------------------------------------------------------
             NVL(
                    ROUND(
                      SUBV.TOTAL_INT 
                      +( 
                               ( NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) )
                               * NVL(S.PARVALUE, 0)
                               * S.STATEDCOUPON / 100
                               / DECODE ( NVL(S.BOND_SONGAYTINHLAI, 0), 0 ,1 , S.BOND_SONGAYTINHLAI)
                               * DECODE(   
                                            --s? ngay con l?i d?n h?t k? = tinh kho?ng th?i gian t? ngay phat hanh 
                                            SIGN( S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1) )
                                            , -1
                                            , 0 
                                            , S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1)
                                        )
                       )
                  , 6)--end ROUND
              ,0 ) AS FINAL_INTEREST,
         -----------------------------------------------------------------------
         --8->9: TAI KHO?N TH? HU?NG, NGAY THANH TOAN D? KI?N
         -----------------------------------------------------------------------
             NVL(SE.BOND_TKTHUHUONG, '') AS ACCT_RECEIVER, 
             f_get_busdate(TO_DATE(nvl(S.NGAYTHANHTOANLAI, TO_DATE('01/01/1000', 'dd/MM/yyyy')),'dd/MM/yyyy')) AS EXP_PAYDATE,
         -----------------------------------------------------------------------
         --10: L?I tru?c thu?
         -----------------------------------------------------------------------
            NVL(
                    ROUND(
                      SUBV.TOTAL_INT 
                      +( 
                               ( NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) )
                               * NVL(S.PARVALUE, 0)
                               * S.STATEDCOUPON / 100
                               / DECODE ( NVL(S.BOND_SONGAYTINHLAI, 0), 0 ,1 , S.BOND_SONGAYTINHLAI)
                               * DECODE(   
                                            --s? ngay con l?i d?n h?t k? = tinh kho?ng th?i gian t? ngay phat hanh 
                                            SIGN( S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1) )
                                            , -1
                                            , 0 
                                            , S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1)
                                        )
                       )
                  , 6)--end ROUND
              ,0 ) AS INTEREST_BTAX,
         ----------------------------------------------------------------------
         --11: THU?
         -----------------------------------------------------------------------               
             NVL(
                    ROUND(
                      SUBV.TOTAL_INT 
                      +( 
                               ( NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) )
                               * NVL(S.PARVALUE, 0)
                               * S.STATEDCOUPON / 100
                               / DECODE ( NVL(S.BOND_SONGAYTINHLAI, 0), 0 ,1 , S.BOND_SONGAYTINHLAI)
                               * DECODE(   
                                            --s? ngay con l?i d?n h?t k? = tinh kho?ng th?i gian t? ngay phat hanh 
                                            SIGN( S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1) )
                                            , -1
                                            , 0 
                                            , S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1)
                                        )
                       )
                  , 6)--end ROUND
              ,0 ) * 5/100 AS TAX,
         -----------------------------------------------------------------------
         --12: L?I sau thu?
         -----------------------------------------------------------------------
              NVL(
                    ROUND(
                      SUBV.TOTAL_INT 
                      +( 
                               ( NVL(SE.TRADEQTTY,0) + NVL(SE.BLOCKEDQTTY, 0) )
                               * NVL(S.PARVALUE, 0)
                               * S.STATEDCOUPON / 100
                               / DECODE ( NVL(S.BOND_SONGAYTINHLAI, 0), 0 ,1 , S.BOND_SONGAYTINHLAI)
                               * DECODE(   
                                            --s? ngay con l?i d?n h?t k? = tinh kho?ng th?i gian t? ngay phat hanh 
                                            SIGN( S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1) )
                                            , -1
                                            , 0 
                                            , S.ISSUEDATE + ( NVL(S.TERMS,0) * NVL(S.BOND_SONGAYTINHLAI, 0))  - (TO_DATE(BD.PARAMVALUE, 'dd/MM/yyyy') + 1)
                                        )
                       )
                  , 6)--end ROUND
              ,0 ) * 95/100 AS INTEREST_ATAX
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
  FROM 
      (
          SELECT V.AFACCTID, V.SYMBOL, SUM(NVL(V.INT_VALUE, 0)) AS TOTAL_INT FROM VC_INT_PAYMENT_HIST_C1 V
          GROUP BY V.AFACCTID, V.SYMBOL 
      )SUBV, 
      ( SELECT PARAMVALUE FROM SYSPARAMS WHERE PARAMGRP = 'SYSTEM' AND PARAMNAME = 'BUSDATE') BD,
      SECURITIES S
  INNER JOIN SEMAST SE ON S.SECID = SE.SECID AND SE.DELETED = 0
  INNER JOIN AFMAST AF ON SE.AFACCTID = AF.AFACCTID AND AF.DELETED = 0
  INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO AND CF.DELETED = 0
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
  WHERE S.DELETED = 0
      AND S.TYPE IN ('011','012','013','014', '021','022', '031','032','033','034', '035' )
      AND AF.AFACCTID = SUBV.AFACCTID      
      AND S.SYMBOL = SUBV.SYMBOL
)AL
ORDER BY AL.SYMBOL ASC
--------------------------------------------------------------------------------
-- SELECT A1.vn_cdcontent, A1.cdval FROM  ALLCODE A1 WHERE A1.CDTYPE = 'SECURITIES' AND A1.CDNAME = 'TYPECLD'
--------------------------------------------------------------------------------
;
