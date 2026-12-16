CREATE OR REPLACE PROCEDURE                             test003 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   AFACCTNO      IN       VARCHAR2

)
IS

-- ---------   ------  -------------------------------------------
   V_STROPTION          VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID            VARCHAR2 (40);
   v_code               VARCHAR2(6);
-- DECLARE PROGRAM VARIABLES AS SHOWN ABOVE
BEGIN
   -- GET REPORT'S PARAMETERS
   /* SELECT * FROM cfmast a WHERE a.CIFNO IN ('8236008','3242132','250792');

SELECT * FROM AFMAST a WHERE    a.CIFNO IN ('8236008','3242132','250792');

SELECT * FROM cimast a WHERE    a.AFACCTID IN ('34452','34472','34532');*/

OPEN PV_REFCURSOR  FOR
 SELECT af.CIFNO, af.AFACCTNO, a.TRADEAMT FROM cimast a INNER JOIN afmast af ON a.AFACCTID = af.afacctid
  WHERE    a.AFACCTID IN ('34452','34472','34532');


 EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;
/
