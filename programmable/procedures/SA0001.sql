CREATE OR REPLACE PROCEDURE                             sa0001 (
   PV_REFCURSOR   IN OUT   PKG_REPORT.REF_CURSOR,
   OPT            IN       VARCHAR2,
   BRID           IN       VARCHAR2,
   FROM_DATE      IN       VARCHAR2,
   TO_DATE        IN       VARCHAR2,
   TELLERID       IN       VARCHAR2,
   MODCODE        IN       VARCHAR2
)
IS

-- ---------   ------  -------------------------------------------
   V_STROPTION          VARCHAR2 (50);          -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID            VARCHAR2 (40);
   v_ccycd               VARCHAR2(6);
   V_STRAFACCTNO        VARCHAR2(20);
-- DECLARE PROGRAM VARIABLES AS SHOWN ABOVE
BEGIN
   -- GET REPORT'S PARAMETERS
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;


OPEN PV_REFCURSOR
       FOR
    SELECT 'TIEN GUI' MODCODE,T.VN_TXDESC,C.txnum, A.cifno, A.AFACCTNO,A.afname,C.created_by,C.modified_by, DECODE(C.status,1,'CHO DUYET',2,'DA DUYET') STATUS_TEXT,
    TO_DATE (FROM_DATE,'DD/MM/YYYY') F_DATE, TO_DATE (TO_DATE,'DD/MM/YYYY') T_DATE, tl.tlfullname
    FROM CITRAN C, AFMAST A, TLTX T,TLPROFILES tl
    WHERE C.deleted = 0 AND A.deleted = 0 AND C.tltxcd = T.tltxcd AND T.modcode = 'CI' AND tl.tlname = c.created_by
    AND C.afacctid = A.afacctid
    AND ( C.txdate  >= TO_DATE (FROM_DATE,'DD/MM/YYYY') AND C.txdate <= TO_DATE (TO_DATE,'DD/MM/YYYY'))
    UNION ALL
    SELECT 'TIEN GUI' MODCODE,T.VN_TXDESC,C.txnum, A.cifno, A.AFACCTNO,A.afname,C.created_by,C.modified_by, DECODE(C.status,1,'CHO DUYET',2,'DA DUYET') STATUS_TEXT ,
    TO_DATE (FROM_DATE,'DD/MM/YYYY') F_DATE, TO_DATE (TO_DATE,'DD/MM/YYYY') T_DATE,tl.tlfullname
    FROM CITRANA C, AFMAST A, TLTX T, TLPROFILES TL
    WHERE C.deleted = 0 AND A.deleted = 0 AND C.tltxcd = T.tltxcd AND T.modcode = 'CI' AND tl.tlname = c.created_by
    AND C.afacctid = A.afacctid
    AND ( C.txdate  >= TO_DATE (FROM_DATE,'DD/MM/YYYY') AND C.txdate <= TO_DATE (TO_DATE,'DD/MM/YYYY'));

 EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;
/
