CREATE OR REPLACE PROCEDURE                             od0005 (
    PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR, OPT IN VARCHAR2, BRID IN VARCHAR2, I_DATE IN

VARCHAR2, CLEARDAY IN NUMBER)
IS
    V_STROPTION    VARCHAR2 (50);
    -- A: ALL; B: BRANCH; S: SUB-BRANCH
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

SELECT   A.TXDATE, SUM (A.A_RECEIVE_AMT) A_RECEIVE_AMT,
         SUM (A.A_SEND_AMT) A_SEND_AMT, SUM (A.D_RECEIVE_AMT) D_RECEIVE_AMT,
         SUM (A.D_SEND_AMT) D_SEND_AMT, SUM (A.F_RECEIVE_AMT) F_RECEIVE_AMT,
         SUM (A.F_SEND_AMT) F_SEND_AMT, SD.CLDRDATE
    FROM (SELECT   TXDATE, NVL (SUM (R_AMOUNT), 0) A_RECEIVE_AMT,
                   NVL (SUM (S_AMOUNT), 0) A_SEND_AMT, 0 D_RECEIVE_AMT,
                   0 D_SEND_AMT, 0 F_RECEIVE_AMT, 0 F_SEND_AMT
              FROM (SELECT   ST.TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) = 'A'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) = 'A'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) = 'A'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) = 'A'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    )
          GROUP BY TXDATE
          UNION ALL
          SELECT   TXDATE, 0 A_RECEIVE_AMT, 0 A_SEND_AMT,
                   NVL (SUM (R_AMOUNT), 0) D_RECEIVE_AMT,
                   NVL (SUM (S_AMOUNT), 0) D_SEND_AMT, 0 F_RECEIVE_AMT,
                   0 F_SEND_AMT
              FROM (SELECT   ST.TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'D'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'D'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE

                    UNION ALL
                    SELECT   ST.TXDATE TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'D'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'D'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE

                    )
          GROUP BY TXDATE
          UNION ALL
          SELECT   TXDATE, 0 A_RECEIVE_AMT, 0 A_SEND_AMT, 0 D_RECEIVE_AMT,
                   0 D_SEND_AMT, NVL (SUM (R_AMOUNT), 0) F_RECEIVE_AMT,
                   NVL (SUM (S_AMOUNT), 0) F_SEND_AMT
              FROM (SELECT   ST.TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'F'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'F'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.NORD = 'N'
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE

                    UNION ALL

                    SELECT   ST.TXDATE TXDATE, SUM (ST.AMOUNT) S_AMOUNT, 0 R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'F'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'SM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    UNION ALL
                    SELECT   ST.TXDATE TXDATE, 0 S_AMOUNT, SUM (ST.AMOUNT) R_AMOUNT
                        FROM STSCHD_HIST ST,
                             AFMAST A,
                             CFMAST C,
                             SECURITIES S,
                             MARKETS M
                       WHERE ST.DELETED = 0
                         AND ST.AFACCTID = A.AFACCTID
                         AND ST.SECID = S.SECID
                         AND A.CIFNO = C.CIFNO
                         AND S.MARKETID = M.MARKET_ID
                         AND SUBSTR (A.AFACCTNO, 4, 1) <> 'A'
                         AND A.DORF = 'F'
                         AND ST.TXDATE = TO_DATE (I_DATE, 'DD/MM/YYYY')
                         AND UPPER (M.MARKET_CODE) IN ('UPCOM')
                         AND ST.SETTLETYPE = 'RM'
                         AND LENGTH (A.AFACCTNO) = 10
                         AND ST.CLEARDAY = V_STRCLEARDAY
                         AND C.BRID LIKE V_STRBRID
                         AND (S.INDIVIDUAL_BONDS <> 'Y' OR S.INDIVIDUAL_BONDS IS NULL)
                    GROUP BY ST.TXDATE
                    )
          GROUP BY TXDATE) A,
         (SELECT TO_DATE (I_DATE, 'DD/MM/YYYY') TXDATE, CLDRDATE
            FROM (SELECT ROWNUM DAY, CLDRDATE
                    FROM (SELECT   *
                              FROM CALENDARS
                             WHERE CLDRTYPE = '01'
                               AND CLDRDATE > TO_DATE (I_DATE, 'DD/MM/YYYY')
                               AND HOLIDAY = 'N'
                          ORDER BY CLDRDATE) CLDR)
           WHERE DAY = V_STRCLEARDAY) SD
   WHERE A.TXDATE = SD.TXDATE
GROUP BY A.TXDATE, SD.CLDRDATE;

EXCEPTION
   WHEN OTHERS
   THEN
      RETURN;
END;




-- End of DDL Script for Procedure VPB_DSB_OWNER.OD0005
/
