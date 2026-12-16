CREATE OR REPLACE PROCEDURE               cf0031_5 (
   PV_REFCURSOR   OUT   PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
    BRID IN VARCHAR2,
   P_OTHERISSUER_ID           IN       VARCHAR2,
   P_VALUE_DATE            IN       varchar2
)
IS
--
-- BAO CAO Don xin dang ky ma so giao dich chung khoan
-- Handx   22/09/2011  CREATED
--
   V_STROPTION        VARCHAR2 (50);         -- A: ALL; B: BRANCH; S: SUB-BRANCH
   V_STRBRID          VARCHAR2 (40);
   V_VALUE_DATE         DATE;
   V_VALUE_DATE_1     DATE;
   V_COUNT             NUMBER := 0;
   V_DATE               DATE := f_busdate;
BEGIN

    PKG_LOG.LOGMSG('CF0031_5');
    PKG_LOG.LOGMSG('P_OTHERISSUER_ID: ' || P_OTHERISSUER_ID);
    PKG_LOG.LOGMSG('P_VALUE_DATE: .' || P_VALUE_DATE || '.');
    --V_VALUE_DATE_1 := TO_CHAR((TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY') - 1), 'DD/MM/YYYY');
    V_VALUE_DATE  := TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY');
    V_VALUE_DATE_1 := TO_DATE(P_VALUE_DATE, 'DD/MM/YYYY') - 1;
   PKG_LOG.LOGMSG('V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
   PKG_LOG.LOGMSG('V_VALUE_DATE = ' || V_VALUE_DATE);
   BEGIN
    WHILE TRUE LOOP
        SELECT COUNT(0) INTO V_COUNT FROM calendars A;
        IF V_COUNT > 0 THEN
            SELECT COUNT(0) INTO V_COUNT FROM calendars a WHERE a.busday = 'Y' AND  a.CLDRTYPE = '01' AND a.cldrdate
             = V_VALUE_DATE_1;
            PKG_LOG.LOGMSG('SELECT COUNT(0) INTO V_COUNT FROM calendars a WHERE a.busday = ' || 'Y' || ' AND  a.CLDRTYPE = ' || '01' || ' AND TO_DATE(a.cldrdate, ' || 'DD/MM/YYYY' || ')
             =' || V_VALUE_DATE_1 );
             PKG_LOG.LOGMSG('V_COUNT: ' || V_COUNT);
            IF V_COUNT > 0 THEN
                PKG_LOG.LOGMSG('V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
                EXIT;
            ELSE
                V_VALUE_DATE_1 := V_VALUE_DATE_1 - 1;
                PKG_LOG.LOGMSG('V_COUNT = 0, V_VALUE_DATE_1 = ' || V_VALUE_DATE_1);
            END IF;
        ELSE
            PKG_LOG.LOGMSG('BẢNG CALENDAR TRẮNG DATA');
            EXIT;
        END IF;
    END LOOP;
   END;

   -- GET REPORT'S PARAMETERS
      -- END OF GETTING REPORT'S PARAMETERS
   -- GET REPORT'S DATA
  -- IF (I_AFACCTID <> 'ALL')
  -- THEN

      OPEN PV_REFCURSOR
       FOR
                SELECT P_VALUE_DATE AS VALUE_DATE, to_char(V_VALUE_DATE_1, 'dd/mm/yyyy') AS VALUE_DATE_1 FROM DUAL;

 EXCEPTION
   WHEN OTHERS
   THEN
      RAISE;
END;
/
