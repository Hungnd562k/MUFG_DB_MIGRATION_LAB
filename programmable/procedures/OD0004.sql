CREATE OR REPLACE PROCEDURE                             od0004 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR, OPT IN VARCHAR2, BRID IN VARCHAR2, I_DATE IN

VARCHAR2, CLEARDAY IN NUMBER)
IS
    V_STROPTION    VARCHAR2 (50);
    V_STRBRID      VARCHAR2 (40);
    V_STRIDATE     VARCHAR2 (10);
    V_STRCLEARDAY  NUMBER;
BEGIN
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   V_STRCLEARDAY := CLEARDAY;

   OPEN PV_REFCURSOR FOR

SELECT 'HNX/HOSE' AS MARKETCODE,  a.txdate, SUM (a.a_receive_amt) a_receive_amt,
         SUM (a.a_send_amt) a_send_amt, SUM (a.d_receive_amt) d_receive_amt,
         SUM (a.d_send_amt) d_send_amt, SUM (a.f_receive_amt) f_receive_amt,
         SUM (a.f_send_amt) f_send_amt, sd.cldrdate
    FROM (SELECT   txdate, NVL (SUM (r_amount), 0) a_receive_amt,
                   NVL (SUM (s_amount), 0) a_send_amt, 0 d_receive_amt,
                   0 d_send_amt, 0 f_receive_amt, 0 f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RS'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RS'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SS'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SS'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    )
          GROUP BY txdate
          UNION ALL
          SELECT   txdate, 0 a_receive_amt, 0 a_send_amt,
                   NVL (SUM (r_amount), 0) d_receive_amt,
                   NVL (SUM (s_amount), 0) d_send_amt, 0 f_receive_amt,
                   0 f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    )
          GROUP BY txdate
          UNION ALL
          SELECT   txdate, 0 a_receive_amt, 0 a_send_amt, 0 d_receive_amt,
                   0 d_send_amt, NVL (SUM (r_amount), 0) f_receive_amt,
                   NVL (SUM (s_amount), 0) f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_HIST st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.TXDATE = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('HNX', 'HOSE')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.TXDATE
                    )
          GROUP BY txdate) a,
         (SELECT TO_DATE (i_date, 'DD/MM/YYYY') txdate, cldrdate
            FROM (SELECT ROWNUM DAY, cldrdate
                    FROM (SELECT   *
                              FROM calendars
                             WHERE cldrtype = '01'
                               AND cldrdate > TO_DATE (i_date, 'DD/MM/YYYY')
                               AND holiday = 'N'
                          ORDER BY cldrdate) cldr)
           WHERE DAY = v_strclearday) sd
   WHERE a.txdate = sd.txdate
GROUP BY a.txdate, sd.cldrdate
---HUNGTD LAY UPCOM TU OD005

UNION ALL

SELECT  'UPCOM' AS MARKETCODE,  a.txdate, SUM (a.a_receive_amt) a_receive_amt,
         SUM (a.a_send_amt) a_send_amt, SUM (a.d_receive_amt) d_receive_amt,
         SUM (a.d_send_amt) d_send_amt, SUM (a.f_receive_amt) f_receive_amt,
         SUM (a.f_send_amt) f_send_amt, sd.cldrdate
    FROM (SELECT   txdate, NVL (SUM (r_amount), 0) a_receive_amt,
                   NVL (SUM (s_amount), 0) a_send_amt, 0 d_receive_amt,
                   0 d_send_amt, 0 f_receive_amt, 0 f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    union all
                    SELECT   st.txdate txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) = 'A'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    )
          GROUP BY txdate
          UNION ALL
          SELECT   txdate, 0 a_receive_amt, 0 a_send_amt,
                   NVL (SUM (r_amount), 0) d_receive_amt,
                   NVL (SUM (s_amount), 0) d_send_amt, 0 f_receive_amt,
                   0 f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate

                    union all
                    SELECT   st.txdate txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'D'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate

                    )
          GROUP BY txdate
          UNION ALL
          SELECT   txdate, 0 a_receive_amt, 0 a_send_amt, 0 d_receive_amt,
                   0 d_send_amt, NVL (SUM (r_amount), 0) f_receive_amt,
                   NVL (SUM (s_amount), 0) f_send_amt
              FROM (SELECT   st.txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.nord = 'N'
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate

                    union all

                    SELECT   st.txdate txdate, SUM (st.amount) s_amount, 0 r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'SM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    UNION ALL
                    SELECT   st.txdate txdate, 0 s_amount, SUM (st.amount) r_amount
                        FROM stschd_hist st,
                             afmast a,
                             cfmast c,
                             securities s,
                             markets m
                       WHERE st.deleted = 0
                         AND st.afacctid = a.afacctid
                         AND st.secid = s.secid
                         AND a.cifno = c.cifno
                         AND s.marketid = m.market_id
                         AND SUBSTR (a.afacctno, 4, 1) <> 'A'
                         AND a.dorf = 'F'
                         AND st.txdate = TO_DATE (i_date, 'DD/MM/YYYY')
                         AND UPPER (m.market_code) IN ('UPCOM')
                         AND st.settletype = 'RM'
                         AND LENGTH (a.afacctno) = 10
                         AND st.clearday = v_strclearday
                         AND c.brid LIKE v_strbrid
                         AND (s.INDIVIDUAL_BONDS <> 'Y' OR s.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY st.txdate
                    )
          GROUP BY txdate) a,
         (SELECT TO_DATE (i_date, 'DD/MM/YYYY') txdate, cldrdate
            FROM (SELECT ROWNUM DAY, cldrdate
                    FROM (SELECT   *
                              FROM calendars
                             WHERE cldrtype = '01'
                               AND cldrdate > TO_DATE (i_date, 'DD/MM/YYYY')
                               AND holiday = 'N'
                          ORDER BY cldrdate) cldr)
           WHERE DAY = v_strclearday) sd
   WHERE a.txdate = sd.txdate
GROUP BY a.txdate, sd.cldrdate
ORDER BY MARKETCODE
;

EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;




-- End of DDL Script for Procedure VPB_DSB_OWNER.OD0004
/
