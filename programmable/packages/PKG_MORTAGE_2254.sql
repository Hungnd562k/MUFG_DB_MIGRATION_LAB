CREATE OR REPLACE PACKAGE                                 pkg_mortage_2254
  IS
PROCEDURE PRC_GETSETRANDETAIL
    (
        P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE PRC_GETSETRANDETAIL_4_EDIT
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE PRC_GETSETRAN_4_EDIT
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );
    PROCEDURE PRC_GETSETRANDETAIL_4_APPROVE
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE PRC_GETSETRANDETAIL_4_VIEW
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );

    PROCEDURE PRC_CHECK_PENDING_TRANSACTION
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    );
END;
/

CREATE OR REPLACE PACKAGE BODY                                 pkg_mortage_2254
IS



   PROCEDURE PRC_GETSETRANDETAIL
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
BEGIN

     OPEN  P_CURSOR FOR

        SELECT A.*, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = P_TRANID
            ) A
        LEFT JOIN
            (
                SELECT NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, RELATE_ID FROM
                (
                    SELECT
                        SUM(CASE WHEN A1.STATUS NOT IN (2, 3, 4) THEN A1.QUANTITY END) AS PENDING_QTTY,
                        SUM(CASE WHEN A1.STATUS in (2,3) THEN A1.QUANTITY END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID
                    FROM
                        SETRAN_DETAIL A1
                    WHERE
                        A1.TLTXCD = '2254'
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL
                )
            ) B ON A.TRANID = B.RELATE_ID;

     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_GETSETRANDETAIL TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

PROCEDURE PRC_GETSETRANDETAIL_4_VIEW
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
    V_AFACCTNO VARCHAR2(20);
    V_AFNAME VARCHAR2(100);
BEGIN

     OPEN  P_CURSOR FOR

        /*SELECT A.*, NVL(B.RELEASE_QTTY, 0) RELEASE_QTTY, B.* FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = (

                SELECT DISTINCT(SETRAN_TRANID) FROM SETRAN_DETAIL A WHERE A.TRANID IN (

                SELECT RELATE_ID FROM SETRAN_DETAIL A WHERE A.setran_tranid = P_TRANID
                )

                )
            ) A
            LEFT JOIN
            (
                SELECT RELATE_ID, QUANTITY AS RELEASE_QTTY FROM SETRAN_DETAIL
                WHERE SETRAN_TRANID = P_TRANID
            ) B ON A.TRANID = B.RELATE_ID;*/


             SELECT A.AFACCTNO, A.AFNAME INTO V_AFACCTNO, V_AFNAME FROM AFMAST A WHERE A.AFACCTID = (SELECT A.AFACCTID FROM SETRAN A WHERE A.TRANID = P_TRANID);

     OPEN  P_CURSOR FOR
     -- màn view 20240222
            /*SELECT A.quantity - B.CURRENT_QTTY - B.USED_QTTY - B.PENDING_QTTY AS CAN_RELEASE_QTTY, A.*, B.* FROM SETRAN_DETAIL A
            LEFT JOIN
            (SELECT
                A.RELATE_ID,
                A.SYMBOL,
                NVL(A.PENDING_QTTY, 0) AS PENDING_QTTY,
                NVL(A.CURRENT_QTTY, 0) AS CURRENT_QTTY,
                NVL(A.USED_QTTY, 0) AS USED_QTTY--,
                --NVL(A.DONE_QTTY, 0) AS DONE_QTTY,
                --(NVL(A.CURRENT_QTTY, 0) - NVL(A.USED_QTTY, 0)) AS CAN_RELEASE_QTTY
            FROM (
                SELECT
                    D.RELATE_ID,
                    D.SYMBOL,
                    SUM(CASE WHEN D.STATUS = 1 THEN NVL(D.QUANTITY, 0) ELSE 0 END) AS CURRENT_QTTY,
                    SUM(CASE WHEN D.STATUS = 11 THEN NVL(D.QUANTITY, 0) ELSE 0 END) AS PENDING_QTTY,
                    SUM(CASE WHEN D.STATUS IN (2, 3) THEN NVL(D.QUANTITY, 0) ELSE 0 END) AS USED_QTTY
                    --SUM(CASE WHEN D.STATUS = 3 THEN NVL(D.QUANTITY, 0) ELSE 0 END) AS DONE_QTTY
                FROM
                    SETRAN_DETAIL D
                WHERE
                    D.reftranid = P_TRANID  -- Điều kiện lọc theo TRANID đã truyền vào
                    AND D.STATUS <> 4
                GROUP BY
                    D.RELATE_ID,
                    D.SYMBOL
            ) A )B
            ON A.TRANID = B.RELATE_ID
            WHERE A.setran_tranid = P_TRANID;*/

            -- màn view 20240223
            SELECT A.quantity - NVL(CURRENT_QTTY, 0) - NVL(USED_QTTY, 0) - NVL(PENDING_QTTY, 0) AS CAN_RELEASE_QTTY,
            A.*, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, NVL(CURRENT_QTTY, 0) CURRENT_QTTY FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = P_TRANID
            ) A
        LEFT JOIN
            (
                SELECT NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, NVL(CURRENT_QTTY, 0) CURRENT_QTTY, RELATE_ID FROM
                (
                    SELECT
                        SUM(CASE WHEN A1.STATUS = 1 THEN A1.QUANTITY END) AS CURRENT_QTTY,
                        SUM(CASE WHEN A1.STATUS = 11 THEN A1.QUANTITY END) AS PENDING_QTTY,
                        SUM(CASE WHEN A1.STATUS in (2,3) THEN A1.QUANTITY END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID
                    FROM
                        SETRAN_DETAIL A1
                    WHERE
                        A1.TLTXCD = '2254'
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL
                )
            ) B ON A.TRANID = B.RELATE_ID;

            /* SELECT A.*, NVL(B.PENDING_QTTY, 0) PENDING_QTTY, NVL(B.USED_QTTY, 0) USED_QTTY, NVL(CURRENT_QTTY, 0) CURRENT_QTTY,
CASE WHEN B.EDIT_TRANID IS NULL THEN 0 ELSE EDIT_TRANID END AS EDIT_TRANID FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = P_TRANID
            ) A
        LEFT JOIN
            (
                SELECT TRANID AS EDIT_TRANID, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, CURRENT_QTTY, RELATE_ID FROM
                (
                    SELECT * FROM (
                    SELECT
                        SUM(CASE WHEN A1.STATUS = 11 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS PENDING_QTTY,--C.COUNT,
                        SUM(CASE WHEN A1.STATUS IN (1, 11) THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS CURRENT_QTTY,
                        SUM(CASE WHEN A1.STATUS IN (2, 3) THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID--, A1.TRANID

                        --C.COUNT,B.AUTOID,A1.*
                    FROM
                        SETRAN_DETAIL A1
                        left join krx_stplogout B
                        ON A1.setran_tranid = B.TXNUM
                        /*left join release_mortage c
                        on C.AUTOID_MT542 = B.AUTOID
                    WHERE
                       A1.TLTXCD = '2254' AND A1.DELETED = 0 AND A1.STATUS <> 4 AND (B.MTCODE = 'MT542ACQNE' OR B.MTCODE IS NULL)
                       AND A1.REFTRANID = P_TRANID
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL--, A1.TRANID, C.COUNT
                        ) --C WHERE C.COUNT IS NULL
                )
            ) B ON A.TRANID = B.RELATE_ID;*/


     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_GETSETRANDETAIL TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

PROCEDURE PRC_GETSETRANDETAIL_4_EDIT
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
    V_AFACCTNO VARCHAR2(20);
    V_AFNAME VARCHAR2(100);
BEGIN

    SELECT A.AFACCTNO, A.AFNAME INTO V_AFACCTNO, V_AFNAME FROM AFMAST A WHERE A.AFACCTID = (SELECT A.AFACCTID FROM SETRAN A WHERE A.TRANID = P_TRANID);

     OPEN  P_CURSOR FOR

        SELECT V_AFACCTNO AS AFACCTNO, V_AFNAME AS AFNAME, A.SECID, A.RELATE_ID, A.symbol, A.quantity, SUM(NVL(B.PENDING_QTTY, 0)) PENDING_QTTY, SUM(NVL(B.USED_QTTY, 0)) USED_QTTY, SUM(NVL(CURRENT_QTTY, 0)) CURRENT_QTTY,
        /*CASE WHEN B.EDIT_TRANID IS NULL THEN 0 ELSE EDIT_TRANID END AS*/ MAX(NVL(EDIT_TRANID, 0)) EDIT_TRANID FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = P_TRANID
            ) A
        LEFT JOIN
            (
                SELECT /*COUNT,*/ TRANID AS EDIT_TRANID, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, CURRENT_QTTY, RELATE_ID FROM
                (
                    SELECT * FROM (
                    SELECT
                        SUM(CASE WHEN A1.STATUS = 11 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS PENDING_QTTY, /*C.COUNT,*/
                        SUM(CASE WHEN A1.STATUS = 1 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS CURRENT_QTTY,
                        SUM(CASE WHEN A1.STATUS IN (2,3) THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID, A1.TRANID

                        --C.COUNT,B.AUTOID,A1.*
                    FROM
                        SETRAN_DETAIL A1
                        left join krx_stplogout B
                        ON A1.setran_tranid = B.TXNUM
                        left join release_mortage c
                        on C.AUTOID_MT542 = B.AUTOID
                    WHERE
                       A1.TLTXCD = '2254' AND A1.DELETED = 0 AND A1.STATUS <> 4 AND (B.MTCODE = 'MT542ACQNE' OR B.MTCODE IS NULL)
                       AND A1.REFTRANID = P_TRANID
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL, A1.TRANID/*, C.COUNT*/
                        ) C --WHERE C.COUNT IS NULL
                )
            ) B ON A.TRANID = B.RELATE_ID
            GROUP BY A.SECID, A.RELATE_ID, A.SYMBOL, A.quantity;

     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_GETSETRANDETAIL_4_EDIT TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

PROCEDURE PRC_GETSETRAN_4_EDIT
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
BEGIN

     OPEN  P_CURSOR FOR

        SELECT * FROM SETRAN A WHERE A.TRANID IN
            (
                SELECT SETRAN_TRANID FROM SETRAN_DETAIL A1
                WHERE A1.TLTXCD = '2254' AND A1.relate_id IN (select TRANID from setran_detail WHERE SETRAN_TRANID = P_TRANID)
            ) ;

     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_GETSETRAN_4_EDIT TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

PROCEDURE PRC_GETSETRANDETAIL_4_APPROVE
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT NUMBER;
    V_AFACCTNO VARCHAR2(20);
    V_AFNAME VARCHAR2(100);

    V_REFTRANID NUMBER;
BEGIN

    SELECT DISTINCT(A.REFTRANID) INTO V_REFTRANID FROM SETRAN_DETAIL A WHERE A.SETRAN_TRANID = P_TRANID;

     OPEN  P_CURSOR FOR

       /*SELECT V_AFACCTNO AS AFACCTNO, V_AFNAME AS AFNAME, A.quantity - NVL(CURRENT_QTTY, 0) - NVL(USED_QTTY, 0) - NVL(PENDING_QTTY, 0) AS CAN_RELEASE_QTTY, A.*, NVL(B.PENDING_QTTY, 0) PENDING_QTTY, NVL(B.USED_QTTY, 0) USED_QTTY, NVL(CURRENT_QTTY, 0) CURRENT_QTTY,
        CASE WHEN B.EDIT_TRANID IS NULL THEN 0 ELSE EDIT_TRANID END AS EDIT_TRANID FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = V_REFTRANID
            ) A
        LEFT JOIN
            (
                SELECT TRANID AS EDIT_TRANID, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, CURRENT_QTTY, RELATE_ID FROM
                (
                    SELECT * FROM (
                    SELECT
                        SUM(CASE WHEN A1.STATUS = 11 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS PENDING_QTTY, C.COUNT,
                        SUM(CASE WHEN A1.STATUS IN 1 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS CURRENT_QTTY,
                        SUM(CASE WHEN A1.STATUS in (2,3) THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID, A1.TRANID

                        --C.COUNT,B.AUTOID,A1.*
                    FROM
                        SETRAN_DETAIL A1
                        left join krx_stplogout B
                        ON A1.setran_tranid = B.TXNUM
                        left join release_mortage c
                        on C.AUTOID_MT542 = B.AUTOID
                    WHERE
                       A1.TLTXCD = '2254' AND A1.DELETED = 0 AND A1.STATUS <> 4 AND (B.MTCODE = 'MT542ACQNE' OR B.MTCODE IS NULL)
                       AND A1.REFTRANID = V_REFTRANID
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL, A1.TRANID, C.COUNT
                        ) --C WHERE C.COUNT IS NULL
                )
            ) B ON A.TRANID = B.RELATE_ID;*/

            SELECT V_AFACCTNO AS AFACCTNO, V_AFNAME AS AFNAME, A.SECID, A.RELATE_ID, A.symbol, A.quantity, SUM(NVL(B.PENDING_QTTY, 0)) PENDING_QTTY, SUM(NVL(B.USED_QTTY, 0)) USED_QTTY, SUM(NVL(CURRENT_QTTY, 0)) CURRENT_QTTY,
        /*CASE WHEN B.EDIT_TRANID IS NULL THEN 0 ELSE EDIT_TRANID END AS*/ MAX(NVL(EDIT_TRANID, 0)) EDIT_TRANID FROM
            (
                select * from setran_detail WHERE SETRAN_TRANID = V_REFTRANID
            ) A
        LEFT JOIN
            (
                SELECT /*COUNT,*/ TRANID AS EDIT_TRANID, NVL(PENDING_QTTY, 0) PENDING_QTTY, NVL(USED_QTTY, 0) USED_QTTY, CURRENT_QTTY, RELATE_ID FROM
                (
                    SELECT * FROM (
                    SELECT
                        SUM(CASE WHEN A1.STATUS = 11 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS PENDING_QTTY, /*C.COUNT,*/
                        SUM(CASE WHEN A1.STATUS = 1 THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS CURRENT_QTTY,
                        SUM(CASE WHEN A1.STATUS IN (2,3) THEN NVL(A1.QUANTITY, 0) ELSE 0 END) AS USED_QTTY,
                        A1.SYMBOL,
                        NVL(A1.RELATE_ID, 0) AS RELATE_ID, A1.TRANID

                        --C.COUNT,B.AUTOID,A1.*
                    FROM
                        SETRAN_DETAIL A1
                        left join krx_stplogout B
                        ON A1.setran_tranid = B.TXNUM
                        left join release_mortage c
                        on C.AUTOID_MT542 = B.AUTOID
                    WHERE
                       A1.TLTXCD = '2254' AND A1.DELETED = 0 AND A1.STATUS <> 4 AND (B.MTCODE = 'MT542ACQNE' OR B.MTCODE IS NULL)
                       AND A1.REFTRANID = V_REFTRANID
                    GROUP BY
                        A1.RELATE_ID, A1.SYMBOL, A1.TRANID/*, C.COUNT*/
                        ) C --WHERE C.COUNT IS NULL
                )
            ) B ON A.TRANID = B.RELATE_ID
            GROUP BY A.SECID, A.RELATE_ID, A.SYMBOL, A.quantity;


     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_GETSETRANDETAIL_4_APPROVE TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

PROCEDURE PRC_CHECK_PENDING_TRANSACTION
    (
      P_TRANID IN NUMBER,
      P_CURSOR OUT PKG_COMMON.TCURSOR
    )
    IS
    V_COUNT_PENDING NUMBER;
    V_COUNT_SEND_VSD NUMBER;
    V_COUNT_2232_DONE NUMBER;
    V_COUNT_PART_RELEASE NUMBER;
BEGIN

    SELECT COUNT(*) INTO V_COUNT_PENDING FROM SETRAN A WHERE A.TLTXCD IN ('2232', '2254') AND A.STATUS = 1 AND A.REFTRANID = P_TRANID;

    SELECT COUNT(*) INTO V_COUNT_SEND_VSD FROM SETRAN A WHERE A.TLTXCD IN ('2232', '2254') AND A.STATUS = 11 AND A.REFTRANID = P_TRANID;

    SELECT COUNT(*) INTO V_COUNT_2232_DONE FROM SETRAN A WHERE A.TLTXCD = '2232' AND A.STATUS IN (2,3) AND A.REFTRANID = P_TRANID;

    SELECT COUNT(*) INTO V_COUNT_PART_RELEASE FROM SETRAN A WHERE A.TLTXCD IN ('2232', '2254') AND A.STATUS IN (2, 3) AND A.REFTRANID = P_TRANID;


     OPEN  P_CURSOR FOR

       SELECT V_COUNT_PENDING AS PENDING, V_COUNT_2232_DONE AS DONE_2232, V_COUNT_SEND_VSD AS SEND_VSD, V_COUNT_PART_RELEASE AS COUNT_PART_RELEASE FROM DUAL;

     RETURN;

EXCEPTION
    WHEN OTHERS THEN

    PKG_LOG.LOGMSG('PRC_CHECK_PENDING_TRANSACTION TRACE:' ||  DBMS_UTILITY.FORMAT_ERROR_BACKTRACE || ' CODE:'    ||SQLCODE) ;
END;

END;
/
