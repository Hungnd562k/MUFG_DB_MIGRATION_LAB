CREATE OR REPLACE PACKAGE                             pkg_ts_securies_search
  IS
  PROCEDURE PROC_SEC_VIEW
    (
     P_IS_VIEW_APPROVE IN NUMBER,
     P_SECID IN NUMBER,
     P_CUR_SEC OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_SEC_FILE OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_CAMAST OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_EXPIRE OUT PKG_COMMON.TCURSOR,
     P_CUR_SEC_EVENTS OUT PKG_COMMON.TCURSOR,
     P_CUR_SEC_CASHFLOW OUT PKG_COMMON.TCURSOR,
     P_CUR_PRODUCT_IN  OUT PKG_COMMON.TCURSOR,
     P_CUR_PRODUCT_NOTIN  OUT PKG_COMMON.TCURSOR,
     P_CUR_FEE_IN  OUT PKG_COMMON.TCURSOR,
     P_CUR_FEE_NOTIN  OUT  PKG_COMMON.TCURSOR
    );



END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ts_securies_search
IS

    PROCEDURE PROC_SEC_VIEW
    (
     P_IS_VIEW_APPROVE IN NUMBER,
     P_SECID IN NUMBER,
     P_CUR_SEC OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_SEC_FILE OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_CAMAST OUT PKG_COMMON.TCURSOR,
     P_CUR_TS_EXPIRE OUT PKG_COMMON.TCURSOR,
     P_CUR_SEC_EVENTS OUT PKG_COMMON.TCURSOR,
     P_CUR_SEC_CASHFLOW OUT PKG_COMMON.TCURSOR,
     P_CUR_PRODUCT_IN  OUT PKG_COMMON.TCURSOR,
     P_CUR_PRODUCT_NOTIN  OUT PKG_COMMON.TCURSOR,
     P_CUR_FEE_IN  OUT PKG_COMMON.TCURSOR,
     P_CUR_FEE_NOTIN  OUT  PKG_COMMON.TCURSOR
    )
    IS
    C_MODE_GET NUMBER DEFAULT 0;
    V_COUNT NUMBER;
    V_SYMBOL VARCHAR2(50);
    V_STATUS VARCHAR2(10);
    BEGIN
        pkg_log.logmsg('P_SECID: ' || P_SECID);
       SELECT SYMBOL, STATUS INTO V_SYMBOL, V_STATUS FROM SECURITIES A WHERE A.SECID = P_SECID AND DELETED = 0;

        SELECT COUNT(0) INTO V_COUNT FROM SECURITIES_TRANS A WHERE A.STATUS = 'N' AND A.SECID = P_SECID AND DELETED = 0;

        IF V_COUNT > 0 THEN
        -- NEU CO BAN GHI CHO DUYET
          IF P_IS_VIEW_APPROVE <> 0 THEN
             C_MODE_GET := 1;
          END IF;
        END IF;
        IF C_MODE_GET  = 0 THEN
           IF V_STATUS = 'J' THEN
             -- NEU BAN GHI BI TU CHOI
              -- LAY BAN GHI DA DUYET
                          OPEN P_CUR_SEC FOR SELECT A.*  , '' AS STOCKTYPE,
                      ISS.SHORTNAME,  ISS.SHORTNAME, ISS.ISSUERNAME
                     FROM SECURITIES_TRANS A   LEFT JOIN ISSUERS ISS ON A.ISSUERID = ISS.ISSUERID AND ISS.DELETED = 0
                     WHERE  A.SECID =  P_SECID AND A.DELETED = 0
                    AND A.STATUS = 'J';

                    OPEN P_CUR_TS_CAMAST FOR

                    SELECT  A.TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                            A.CLOSEDATE,   A.ACTIONDATE, A.EXPIRE_DATE,
                            A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                            A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                            A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                            A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                            A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                            A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,  A.XDAYEXPIREDATE,
                             A.X_DAYCLOSEDATE, A.FLAG,  0 AS ISADDNEW,
                     A1.VN_CDCONTENT AS CATYPE_NAME,
                      FROMDATE, TODATE, IS_CALC_PRICE, PERCENT_OR_QTT, QUANTITY
                      FROM TS_CAMAST_TRANS A
                    LEFT JOIN ALLCODE A1 ON A1.CDTYPE = 'OT' AND A1.CDNAME = 'CATYPE'
                                          AND A.CATYPE = A1.CDVAL
                                     WHERE
                                      A.CA_SECID  = P_SECID  AND DELETED = 0
                                   AND A.CATYPE <> 'F'    AND A.STATUS IN ( 'N' , 'E')
                                    -- KHONG LAY LEN NHUNG BAN GHI BI XOA
                                    AND A.TSCAID NOT IN (
                                        SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                                     AND  FLAG IN ( 'D'  )
                                        )

                   UNION
                   SELECT 0 AS TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                            A.CLOSEDATE,  A.ACTIONDATE, A.EXPIRE_DATE,
                            A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                            A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                            A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                            A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                            A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                            A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,  A.XDAYEXPIREDATE,
                              A.X_DAYCLOSEDATE, 'A' AS  FLAG,  0 AS ISADDNEW,
                     A1.VN_CDCONTENT AS CATYPE_NAME,
                      FROMDATE, TODATE, IS_CALC_PRICE, PERCENT_OR_QTT, QUANTITY
                      FROM TS_CAMAST   A
                    LEFT JOIN ALLCODE A1 ON A1.CDTYPE = 'OT' AND A1.CDNAME = 'CATYPE'
                                          AND A.CATYPE = A1.CDVAL
                                     WHERE
                                      A.CA_SECID  = P_SECID  AND DELETED = 0
                                   AND A.CATYPE <> 'F'    AND A.STATUS IN ( 'A')
                                    -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                                    AND A.TSCAID NOT IN (
                                        SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                                     AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                        )

                                    ;

                    OPEN P_CUR_TS_EXPIRE FOR SELECT
                             A.TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                            A.CLOSEDATE,  A.ACTIONDATE, A.EXPIRE_DATE,
                            A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                            A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                            A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                            A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                            A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                            A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,
                              A.X_DAYCLOSEDATE, A.FLAG,  0 AS ISADDNEW
                     FROM TS_CAMAST_TRANS A WHERE  A.CA_SECID  = P_SECID
                                                  AND DELETED = 0 AND A.CATYPE = 'F' AND A.STATUS IN  ( 'N' , 'E')
                                                               -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                                                                AND A.TSCAID NOT IN (
                                                                     SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                                     AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                                                    )


                   UNION
                   SELECT 0 AS TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                            A.CLOSEDATE,  A.ACTIONDATE, A.EXPIRE_DATE,
                            A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                            A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                            A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                            A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                            A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                            A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,
                              A.X_DAYCLOSEDATE, 'A' AS  FLAG,  0 AS ISADDNEW
                            FROM TS_CAMAST   A WHERE A.CA_SECID  = P_SECID  AND DELETED = 0 AND A.CATYPE = 'F'
                            AND A.STATUS IN ( 'A')
                                    -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                             AND A.TSCAID NOT IN (
                                        SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                                     AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                        )

                                                                  ;


                    OPEN P_CUR_TS_SEC_FILE FOR SELECT A.ID, A.FILEID, A.SECID, A.FILEPATH, A.FILETYPE, A.FILESIZE,
                                                         A.DELETED, A.CREATE_BY, A.FILENAME, A.STATUS, A.ACTION,  0 AS ISADDNEW, 0 AS TRANID  FROM SECURITES_FILE_BC_TRANS A
                                                        WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                        AND A.STATUS IN ( 'N' , 'E')  AND A.FILEID NOT IN (
                                                        SELECT FILEID FROM  SECURITES_FILE_BC_TRANS WHERE SECID = P_SECID  AND NVL(DELETED,0) = 0
                                                       AND ACTION IN ( 'D'  )
                                                     )
                     UNION
                       SELECT  A.ID, A.FILEID, A.SECID, A.FILEPATH, A.FILETYPE, A.FILESIZE,
                                                         A.DELETED, A.CREATE_BY, A.FILENAME, A.STATUS,'A'  ACTION,
                               0 AS ISADDNEW , 0 AS TRANID FROM SECURITES_FILE_BC  A   WHERE DELETED = 0 AND A.SECID = P_SECID
                               AND A.STATUS IN ( 'A') AND A.FILEID NOT IN
                               (
                                  SELECT FILEID FROM  SECURITES_FILE_BC_TRANS WHERE SECID = P_SECID  AND NVL(DELETED,0) = 0
                                  AND  ACTION IN ( 'D', 'E'  ) AND STATUS = 'N'
                               ) ;

                    OPEN P_CUR_SEC_EVENTS FOR SELECT A.*, 'A' AS ACTION, 0 AS ISADDNEW  FROM TS_SECURITES_EVENTS_TRAN A WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0 AND STATUS IN ( 'N' ) ;
                    OPEN P_CUR_SEC_CASHFLOW FOR SELECT A.*, V_SYMBOL AS SYMBOL, 'A' AS ACTION, 0 AS ISADDNEW, 1 AS PROCESS_STATUS   FROM TS_SECURITES_CASHFLOW_TRAN A
                    WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0 AND STATUS IN ( 'N' )
                    ORDER BY A.FLOW_ID ASC;

           ELSE
            -- LAY BAN GHI DA DUYET
            OPEN P_CUR_SEC FOR SELECT A.*, 'A'  AS ACTION, '' AS STOCKTYPE, 0 AS ISADDNEW,0 AS TRANID,
            ISS.SHORTNAME,  ISS.SHORTNAME, ISS.ISSUERNAME
             FROM SECURITIES A
            LEFT JOIN ISSUERS ISS ON A.ISSUERID = ISS.ISSUERID AND ISS.DELETED = 0
             WHERE UPPER(A.SECID) = UPPER(P_SECID) AND A.DELETED = 0;
            OPEN P_CUR_TS_CAMAST FOR SELECT A.*, 'A' AS FLAG, 0 AS ISADDNEW,0 AS TRANID,
            A1.VN_CDCONTENT AS CATYPE_NAME
            FROM TS_CAMAST A LEFT JOIN ALLCODE A1 ON A1.CDTYPE = 'OT' AND A1.CDNAME = 'CATYPE'
            AND A.CATYPE = A1.CDVAL
             WHERE  A.CA_SECID  = P_SECID  AND DELETED = 0 AND A.CATYPE <> 'F';
            OPEN P_CUR_TS_EXPIRE FOR SELECT A.*, 'A' AS FLAG, 0 AS ISADDNEW,0 AS TRANID, '' AS CATYPE_NAME FROM TS_CAMAST A WHERE  A.CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0 AND A.CATYPE = 'F';

            OPEN P_CUR_TS_SEC_FILE FOR SELECT A.*, 'A' AS ACTION, 0 AS ISADDNEW,0 AS TRANID FROM SECURITES_FILE_BC A WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0;

            OPEN P_CUR_SEC_EVENTS FOR SELECT A.*, 'A' AS ACTION, 0 AS ISADDNEW  FROM TS_SECURITES_EVENTS_TEMPLATE A WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0 ;
            OPEN P_CUR_SEC_CASHFLOW FOR SELECT A.*,  V_SYMBOL AS SYMBOL, 'A' AS ACTION, 0 AS ISADDNEW, 1 AS PROCESS_STATUS
                      FROM TS_SECURITES_CASHFLOW A WHERE  A.SECID  = P_SECID  AND DELETED = 0
                         ORDER BY A.FLOW_ID ASC;
           END IF;


        ELSE
            -- LAY CHO DUYET
            OPEN P_CUR_SEC FOR SELECT A.*  , '' AS STOCKTYPE,
              ISS.SHORTNAME,  ISS.SHORTNAME, ISS.ISSUERNAME
             FROM SECURITIES_TRANS A   LEFT JOIN ISSUERS ISS ON A.ISSUERID = ISS.ISSUERID AND ISS.DELETED = 0
             WHERE  A.SECID =  P_SECID AND A.DELETED = 0
            AND A.STATUS = 'N';

            OPEN P_CUR_TS_CAMAST FOR

            SELECT  A.TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                    A.CLOSEDATE,   A.ACTIONDATE, A.EXPIRE_DATE,
                    A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                    A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                    A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                    A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                    A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                    A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,  A.XDAYEXPIREDATE,
                      A.X_DAYCLOSEDATE, A.FLAG,  0 AS ISADDNEW,
             A1.VN_CDCONTENT AS CATYPE_NAME,
              FROMDATE, TODATE, IS_CALC_PRICE, PERCENT_OR_QTT, QUANTITY
              FROM TS_CAMAST_TRANS A
            LEFT JOIN ALLCODE A1 ON A1.CDTYPE = 'OT' AND A1.CDNAME = 'CATYPE'
                                  AND A.CATYPE = A1.CDVAL
                             WHERE
                              A.CA_SECID  = P_SECID  AND DELETED = 0
                           AND A.CATYPE <> 'F'    AND A.STATUS IN ( 'N' , 'E')
                            -- KHONG LAY LEN NHUNG BAN GHI BI XOA
                            AND A.TSCAID NOT IN (
                                SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                             AND  FLAG IN ( 'D'  )
                                )

           UNION
           SELECT 0 AS TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                    A.CLOSEDATE,   A.ACTIONDATE, A.EXPIRE_DATE,
                    A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                    A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, A.PRICE,
                    A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                    A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                    A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                    A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,  A.XDAYEXPIREDATE,
                      A.X_DAYCLOSEDATE, 'A' AS  FLAG,  0 AS ISADDNEW,
             A1.VN_CDCONTENT AS CATYPE_NAME,
              FROMDATE, TODATE, IS_CALC_PRICE, PERCENT_OR_QTT, QUANTITY
              FROM TS_CAMAST   A
            LEFT JOIN ALLCODE A1 ON A1.CDTYPE = 'OT' AND A1.CDNAME = 'CATYPE'
                                  AND A.CATYPE = A1.CDVAL
                             WHERE
                              A.CA_SECID  = P_SECID  AND DELETED = 0
                           AND A.CATYPE <> 'F'    AND A.STATUS IN ( 'A')
                            -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                            AND A.TSCAID NOT IN (
                                SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                             AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                )

                            ;

            OPEN P_CUR_TS_EXPIRE FOR SELECT
                     A.TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                    A.CLOSEDATE,   A.ACTIONDATE, A.EXPIRE_DATE,
                    A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                    A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, TO_NUMBER(PRICE) PRICE,
                    A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                    A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                    A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                    A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,
                     A.X_DAYCLOSEDATE, A.FLAG,  0 AS ISADDNEW
             FROM TS_CAMAST_TRANS A WHERE  A.CA_SECID  = P_SECID
                                          AND DELETED = 0 AND A.CATYPE = 'F' AND A.STATUS IN  ( 'N' , 'E')
                                                       -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                                                        AND A.TSCAID NOT IN (
                                                             SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                             AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                                            )


           UNION
           SELECT 0 AS TRANID,  A.TSCAID, A.NAME, A.CATYPE, A.OWNERTYPE, A.SYMBOL, A.REPORTDATE,
                    A.CLOSEDATE,  A.ACTIONDATE, A.EXPIRE_DATE,
                    A.RATE, A.CALTYPE, A.RTOSRATE, A.ROUNDTYPE, A.TAX, A.DESCRIPTION,
                    A.STATUS, A.DELETED, A.CA_SECID, A.REVOK_QTTY, TO_NUMBER(PRICE) PRICE,
                    A.INTERESTTYPE_CASE, A.PRICE_ORIGINAL, A.ACCRUED_INTEREST,
                    A.YIELD, A.RATE_RANGE, A.CREATEBY, A.CREATEDATE, A.MODIFIEDBY,
                    A.MODIFIEDDATE, A.APPROVEBY, A.APPROVEDATE, A.REJECTBY,
                    A.REJECTDATE, A.PRE_RATE, A.X_DAYREPORTDATE,
                     A.X_DAYCLOSEDATE, 'A' AS  FLAG,  0 AS ISADDNEW
                    FROM TS_CAMAST   A WHERE A.CA_SECID  = P_SECID  AND DELETED = 0 AND A.CATYPE = 'F'
                    AND A.STATUS IN ( 'A')
                            -- KHONG LAY LEN NHUNG BAN GHI TRONG TRANS
                     AND A.TSCAID NOT IN (
                                SELECT TSCAID FROM TS_CAMAST_TRANS  WHERE  CA_SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                             AND  FLAG IN ( 'D', 'E'  ) AND STATUS = 'N'
                                )

                                                          ;


            OPEN P_CUR_TS_SEC_FILE FOR SELECT    0 AS TRANID, A.ID, A.FILEID, A.SECID, A.FILEPATH, A.FILETYPE, A.FILESIZE,
                                                 A.DELETED, A.CREATE_BY, A.FILENAME, A.STATUS, A.ACTION,  0 AS ISADDNEW  FROM SECURITES_FILE_BC_TRANS A
                                                WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0
                                                AND A.STATUS IN ( 'N' , 'E')  AND A.FILEID NOT IN (
                                                SELECT FILEID FROM  SECURITES_FILE_BC_TRANS WHERE SECID = P_SECID  AND NVL(DELETED,0) = 0
                                               AND ACTION IN ( 'D'  )
                                             )
             UNION
               SELECT  0 AS TRANID, A.ID, A.FILEID, A.SECID, A.FILEPATH, A.FILETYPE, A.FILESIZE,
                                                 A.DELETED, A.CREATE_BY, A.FILENAME, A.STATUS,'A'  ACTION,
                       0 AS ISADDNEW  FROM SECURITES_FILE_BC  A   WHERE DELETED = 0 AND A.SECID = P_SECID
                       AND A.STATUS IN ( 'A') AND A.FILEID NOT IN
                       (
                          SELECT FILEID FROM  SECURITES_FILE_BC_TRANS WHERE SECID = P_SECID  AND NVL(DELETED,0) = 0
                          AND  ACTION IN ( 'D', 'E'  ) AND STATUS = 'N'
                       ) ;

            OPEN P_CUR_SEC_EVENTS FOR SELECT A.*, 'A' AS ACTION, 0 AS ISADDNEW  FROM TS_SECURITES_EVENTS_TRAN A WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0 AND STATUS IN ( 'N' ) ;
            OPEN P_CUR_SEC_CASHFLOW FOR SELECT A.*, V_SYMBOL AS SYMBOL, 'A' AS ACTION, 0 AS ISADDNEW, 1 AS PROCESS_STATUS   FROM TS_SECURITES_CASHFLOW_TRAN A
            WHERE  A.SECID  = P_SECID  AND NVL(DELETED,0) = 0 AND STATUS IN ( 'N' )
            ORDER BY A.FLOW_ID ASC;


        END IF;

         PKG_TS_SECURIES_MANAGE.PROC_GET_PRODUCT_AND_FEE(P_SECID, C_MODE_GET, P_CUR_PRODUCT_IN, P_CUR_PRODUCT_NOTIN, P_CUR_FEE_IN, P_CUR_FEE_NOTIN);
    EXCEPTION
        WHEN OTHERS THEN
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        RAISE;
    END;


END;
/
