CREATE OR REPLACE PROCEDURE REPORT_PAYAMOUNT
   (
   PV_REFCURSOR OUT PKG_REPORT.REF_CURSOR,
   OPT IN VARCHAR2,
   BRID IN VARCHAR2,
   P_TXDATE IN VARCHAR2,
   P_AFACCTNO IN VARCHAR2
   )
   IS

BEGIN
pkg_log.LOGMSG('report_payamount_' || P_TXDATE || '_' || P_AFACCTNO);
 OPEN PV_REFCURSOR FOR SELECT ROWNUM AS STT, B.* FROM (  SELECT A.*
FROM (
    SELECT

        O.TXDATE,
        O.AFACCTNO,
        F.FIRMNAME,
        F.DEPOCODE,
        O.SYMBOL,
        O.EXECQTTY,
        O.ORDERPRICE,
        O.EXECAMT,
        O.FEEAMT,
        (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT AS TOTAL,
        NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0) AS HOLDAMT,
        C.TRADEAMT + (SUM(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0)) OVER (
            PARTITION BY O.TXDATE, O.AFACCTNO
           ORDER BY
                NVL(AF.NPFID, 0) DESC,
                NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                O.EXECAMT ASC,
                F.DEPOCODE ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) - (SUM((O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT) OVER (
            PARTITION BY O.TXDATE,O.AFACCTNO
            ORDER BY
                NVL(AF.NPFID, 0) DESC,
                NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                O.EXECAMT ASC,
                F.DEPOCODE ASC
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) As shoftamt
    FROM
        ODMAST O
        INNER JOIN AFMAST A ON O.afacctno = A.afacctno
        INNER JOIN cimast C ON C.AFACCTID = O.afacctid
        INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
        INNER JOIN firms F ON F.FIRMID = O.FIRMID
        INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
    WHERE
        o.deleted = 0
        AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'
        AND (SELECT COUNT(*) FROM AFMAST AF  WHERE AF.REFAFACCTID = A.afacctid AND DELETED = 0 ) = 0
        AND o.status = 2
        AND O.ODTYPE = 'B'
         AND O.reforderid is null
         and S.TYPE in ('001','002','003','004')
        AND O.txdate IN (
      SELECT CLDRDATE
      FROM (
          SELECT  MAX(CLDRDATE)  AS CLDRDATE
          FROM calendars
          WHERE CLDRTYPE = '01'
            AND BUSDAY = 'Y'
            AND DELETED = 0
            AND CLDRDATE < TO_DATE(P_TXDATE, 'DD/MM/YYYY')
      )
      WHERE ROWNUM <= 1
  )

        AND O.afacctno LIKE '%' || P_AFACCTNO || '%'
    ORDER BY
         -- Sắp xếp theo NPFID trước
        NVL(AF.NPFID, 0) DESC,

        -- Nếu không có NPFID, sắp xếp theo HOLDAMT (HOLDAMOUNTT0 + HOLDAMOUNTT1)
        NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,

        SHOFTAMT DESC,
        -- Cuối cùng sắp xếp theo giá trị lệnh (EXECAMT)
        O.EXECAMT ASC


) A
ORDER BY
      A.AFACCTNO ASC,
      A.SHOFTAMT DESC) B;

 EXCEPTION WHEN
    OTHERS THEN
       PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
END; -- Procedure
/
