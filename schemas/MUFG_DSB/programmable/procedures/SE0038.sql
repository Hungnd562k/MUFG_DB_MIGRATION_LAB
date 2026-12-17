CREATE OR REPLACE PROCEDURE                             se0038 (PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
OPT IN VARCHAR2, BRID IN VARCHAR2, I_DATE IN VARCHAR2, CIF IN VARCHAR2,
AFACCTNO IN VARCHAR2)
IS
    V_STROPTION      VARCHAR2 (50);
    -- A: ALL; B: BRANCH; S: SUB-BRANCH
    V_STRBRID        VARCHAR2 (40);
    V_STRIDATE       VARCHAR2 (10);
    V_STRAFACCTNO    VARCHAR (20);
    V_STRCIF         VARCHAR (20);

BEGIN
    V_STROPTION := OPT;

    IF (V_STROPTION <> 'A') OR (BRID <> 'ALL')
    THEN
        V_STRBRID := BRID;
    ELSE
        V_STRBRID := '%%';
    END IF;

    IF (AFACCTNO <> 'ALL')
    THEN
        V_STRAFACCTNO := AFACCTNO;
    END IF;

    V_STRCIF := CIF;

    IF AFACCTNO <> 'ALL'
    THEN
        OPEN PV_REFCURSOR FOR
              SELECT   CF.CIFNO, CF.FULLNAME,
/*ADVICE(42): Elements in the SELECT list (either columns or expressions)
                  are not qualified by a table/view name [403] */
                         (CASE WHEN (CF.CIFTYPE IN ('003','006'))  THEN
  CASE WHEN AF.DORF='F' THEN CF.TRADINGCODE ELSE CF.IDCARDNO END
  ELSE
  ( CASE WHEN (CF.CIFTYPE ='007') THEN AF.TRADINGCODE
  ELSE
  CASE WHEN CF.DORF='F' THEN CF.TRADINGCODE ELSE CF.IDCARDNO END
  END)
  END)  IDCARDNO, AF.AFNAME, AF.AFACCTNO, M.MARKET_CODE,
                          S.SYMBOL, SE.TRADEQTTY, SE.RESTRICTEDQTTY, SE.LISTINGQTTY,
                          SE.RELISTINGQTTY, SE.NETTINGQTTY, SE.RECEIVINGQTTY,
                          SE.MORTAGEQTTY, SE.DEPOSITQTTY, SE.BLOCKEDQTTY,
                          SE.WITHDRAWQTTY, SE.TRANSFERQTTY, SE.CAQTTY, I_DATE IDATE
                 FROM   CFMAST CF, AFMAST AF, SEMAST SE, SECURITIES S, MARKETS M
                WHERE       CF.CIFNO = AF.CIFNO
                          AND SE.AFACCTID = AF.AFACCTID
                          AND SE.SECID = S.SECID
                          AND S.MARKETID = M.MARKET_ID
                          AND AF.AFLEVEL = 1
                          AND ( SE.TRADEQTTY
/*ADVICE(60): Complex expression not fully parenthesized [404] */
                                 + SE.RESTRICTEDQTTY
                                 + SE.LISTINGQTTY
                                 + SE.RELISTINGQTTY
                                 + SE.NETTINGQTTY
                                 + SE.MORTAGEQTTY
                                 + SE.BLOCKEDQTTY
                                 + SE.WITHDRAWQTTY
                                 + SE.TRANSFERQTTY
                                 +  SE.RECEIVINGQTTY
                                 + SE.CAQTTY <> 0)
                          AND (CASE
                                     WHEN SE.MODIFIED_DATE IS NULL THEN SE.CREATED_DATE
                                     ELSE SE.MODIFIED_DATE
                                 END) <= TO_DATE (I_DATE, 'DD/MM/YYYY')
                          AND AF.AFACCTNO LIKE V_STRAFACCTNO
                          AND AF.CIFNO = V_STRCIF
                          AND CF.BRID LIKE V_STRBRID
            ORDER BY   AF.AFACCTNO;
/*ADVICE(78): This item has not been declared, or it refers to a label [131] */
    ELSE
        OPEN PV_REFCURSOR FOR
              SELECT   CF.CIFNO, CF.FULLNAME,
/*ADVICE(82): Elements in the SELECT list (either columns or expressions)
                  are not qualified by a table/view name [403] */
                          (CASE WHEN (CF.CIFTYPE IN ('003','006'))  THEN
  CASE WHEN AF.DORF='F' THEN CF.TRADINGCODE ELSE CF.IDCARDNO END
  ELSE
  ( CASE WHEN (CF.CIFTYPE ='007') THEN AF.TRADINGCODE
  ELSE
  CASE WHEN CF.DORF='F' THEN CF.TRADINGCODE ELSE CF.IDCARDNO END
  END)
  END)  IDCARDNO, AF.AFNAME, AF.AFACCTNO, M.MARKET_CODE,
                          S.SYMBOL, SE.TRADEQTTY, SE.RESTRICTEDQTTY, SE.LISTINGQTTY,
                          SE.RELISTINGQTTY, SE.NETTINGQTTY, SE.RECEIVINGQTTY,
                          SE.MORTAGEQTTY, SE.DEPOSITQTTY, SE.BLOCKEDQTTY,
                          SE.WITHDRAWQTTY, SE.TRANSFERQTTY, SE.CAQTTY, I_DATE IDATE
                 FROM   CFMAST CF, AFMAST AF, SEMAST SE, SECURITIES S, MARKETS M
                WHERE       CF.CIFNO = AF.CIFNO
                          AND SE.AFACCTID = AF.AFACCTID
                          AND SE.SECID = S.SECID
                          AND S.MARKETID = M.MARKET_ID
                          AND AF.AFLEVEL = 1
                          AND ( SE.TRADEQTTY
                                 + SE.RESTRICTEDQTTY
                                 + SE.LISTINGQTTY
                                 + SE.RELISTINGQTTY
                                 + SE.NETTINGQTTY
                                 + SE.MORTAGEQTTY
                                 + SE.BLOCKEDQTTY
                                 + SE.WITHDRAWQTTY
                                 + SE.TRANSFERQTTY
                                    + SE.RECEIVINGQTTY
                                 + SE.CAQTTY <> 0)
                          AND (CASE
                                     WHEN SE.MODIFIED_DATE IS NULL THEN SE.CREATED_DATE
                                     ELSE SE.MODIFIED_DATE
                                 END) <= TO_DATE (I_DATE, 'DD/MM/YYYY')
                          AND AF.CIFNO = V_STRCIF
                          AND CF.BRID LIKE V_STRBRID
            ORDER BY   SYMBOL;

    END IF;
EXCEPTION
    WHEN OTHERS
    THEN
      RAISE;
END;
/
