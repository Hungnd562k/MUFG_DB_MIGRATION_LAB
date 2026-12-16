CREATE OR REPLACE FUNCTION               func_get_lai_coupon
  (
   V_TS_SEACCTID IN NUMBER ,
   V_EXEQTTY IN NUMBER
  )
  RETURN  NUMBER IS
   V_BUYDATE DATE;
   V_SETTLEDATE DATE;
   V_COUNT NUMBER := 0;
   V_INTEREST_AMOUNT NUMBER := 0;
   V_TIENTHQTAMTINH NUMBER := 0;
   V_CA_TAX_AMT NUMBER := 0;
   V_NUM_TMP NUMBER := 0;
   V_CATAX_RATE NUMBER  := 0;
   V_SYMBOL VARCHAR2(50);
   --
  -- 10160 22155

v_caid number := 0;
BEGIN



   SELECT TO_NUMBER( NVL(PARAMVALUE,0)) INTO  V_CATAX_RATE FROM SYSPARAMS   WHERE  PARAMGRP = 'OTCBOND' AND PARAMNAME = 'INTEREST_TAX';


 SELECT A.symbol, A.buydate, A.pro_expdate
 INTO V_SYMBOL, V_BUYDATE, V_SETTLEDATE

  FROM ts_semast A WHERE A.ts_seacctid = V_TS_SEACCTID;


    SELECT COUNT(0) INTO V_COUNT FROM V_TS_INTEREST_CAMAST_SEARCH A WHERE A.SYMBOL = V_SYMBOL
                 AND  TRUNC(A.REPORTDATE) >= V_BUYDATE
                 AND   TRUNC(A.REPORTDATE) <= V_SETTLEDATE
                  AND A.DELETED = 0 and a.caid <> v_caid;
              IF  V_COUNT > 0 THEN
              dbms_output.put_line('V_COUNT:' ||V_COUNT);
                SELECT  SUM(INTEREST_AMOUNT) INTO  V_INTEREST_AMOUNT FROM V_TS_INTEREST_CAMAST_SEARCH A WHERE A.SYMBOL = V_SYMBOL
                       AND     TRUNC(A.REPORTDATE) >= V_BUYDATE
                        AND   TRUNC(A.REPORTDATE) <= V_SETTLEDATE
                      AND A.DELETED = 0 and a.caid <> v_caid;


                    SELECT COUNT(0) INTO V_COUNT FROM V_TS_INTEREST_CAMAST_SEARCH A WHERE  A.SYMBOL = V_SYMBOL
                     AND A.REPORTDATE = V_BUYDATE and a.caid <> v_caid;
                     IF V_COUNT > 0 THEN

                             SELECT  SUM(INTEREST_AMOUNT) INTO  V_INTEREST_AMOUNT FROM V_TS_INTEREST_CAMAST_SEARCH A WHERE A.SYMBOL = V_SYMBOL
                              AND A.DELETED = 0
                              AND  TRUNC(A.REPORTDATE) >  V_BUYDATE
                              AND   TRUNC(A.REPORTDATE) <= V_SETTLEDATE and a.caid <> v_caid;

                              -- C?NG THEM V?I S? TI?N L?I NH?N D??C ? CAC K? CH?T T?I NAY MUA N?U KH NH?N DC TH?C
                               SELECT  SUM(INTEREST_AMOUNT) INTO  V_NUM_TMP FROM V_TS_INTEREST_CAMAST_SEARCH A
                               INNER JOIN TS_SEMAST_INTERES_CA B ON A.CAID = B.CAID
                               WHERE A.SYMBOL = V_SYMBOL AND B.TS_SEACCTID = V_TS_SEACCTID
                               AND A.DELETED = 0
                               AND  TRUNC(A.REPORTDATE) = V_BUYDATE
                               AND   TRUNC(A.REPORTDATE) <= V_SETTLEDATE and a.caid <> v_caid;

                              V_INTEREST_AMOUNT := NVL(V_INTEREST_AMOUNT,0) + NVL(V_NUM_TMP, 0);

                     END IF;


                    -- TIEN NHAN DUOC THQ = SO TIEN LAI 1 TRAI PHIEU * SO LUONG SO HUU
                      V_TIENTHQTAMTINH := V_INTEREST_AMOUNT;
                      V_CA_TAX_AMT :=  V_TIENTHQTAMTINH * V_CATAX_RATE / 100  ;
                      V_TIENTHQTAMTINH := V_TIENTHQTAMTINH - V_CA_TAX_AMT;
                      V_TIENTHQTAMTINH := V_TIENTHQTAMTINH * V_EXEQTTY;


              END IF;

    RETURN V_TIENTHQTAMTINH ;
EXCEPTION
   WHEN OTHERS  THEN
       RETURN 0 ;
END;
/
