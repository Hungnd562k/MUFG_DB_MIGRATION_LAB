CREATE OR REPLACE PACKAGE                             pkg_validadate_check_fee
  IS
--
-- To modify this template, edit file PKGSPEC.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter package declarations as shown below

PROCEDURE PKG_CHECK_DUMPLICATE (
      P_ICCFID   IN VARCHAR2,
      P_LISTICRULECD IN  VARCHAR2 ,-- 'ID1','ID2'
      P_RETURN   OUT NUMBER );

END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_validadate_check_fee
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
--
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE PKG_CHECK_DUMPLICATE (
      P_ICCFID   IN VARCHAR2,
      P_LISTICRULECD IN  VARCHAR2 ,-- 'ID1','ID2'
      P_RETURN   OUT NUMBER )
   IS
    V_COUNT NUMBER :=0 ;
    V_COUNT_002 NUMBER :=0 ;
    V_COUNT_004 NUMBER :=0 ;
    V_COUNT_007 NUMBER :=0 ;
    V_COUNT_890 NUMBER :=0 ;
    V_LISTRULE VARCHAR2(4000);
    V_SQL_CHECK   VARCHAR2(2000);
   BEGIN

     P_RETURN:=0;
     V_LISTRULE :='%%' ;

     IF(LENGTH(P_LISTICRULECD)>0) THEN
        V_LISTRULE:=SUBSTR(P_LISTICRULECD,0,LENGTH(P_LISTICRULECD)-1);
     END IF;

     --1.KIEM TRA DL TRUOC KHI ADD VAO ICCFMAP
        V_SQL_CHECK := 'SELECT SUM(CASE WHEN  ICCFTYPE =''001'' THEN 1 ELSE 0 END) NUM001 ,
                SUM(CASE WHEN  ICCFTYPE =''002'' THEN 1 ELSE 0 END) NUM002 ,
                SUM(CASE WHEN  ICCFTYPE =''004'' THEN 1 ELSE 0 END) NUM004 ,
                SUM(CASE WHEN  ICCFTYPE =''007'' THEN 1 ELSE 0 END) NUM007 ,
                SUM(CASE WHEN  ICCFTYPE =''890'' THEN 1 ELSE 0 END) NUM890 FROM (
                SELECT   R.ICCFTYPE ,ICRULECD    FROM ICCFRULES R WHERE R.ICCFTYPE IN (''001'',''002'',''004'',''007'',''890'')
                AND R.ICRULECD IN ('|| V_LISTRULE || ') AND R.DELETED = 0  GROUP BY R.ICRULECD, R.ICCFTYPE  )'  ;

       PKG_LOG.LOGMSG(' sql:' ||V_SQL_CHECK);

      EXECUTE  IMMEDIATE  V_SQL_CHECK INTO  V_COUNT ,V_COUNT_002,V_COUNT_004,V_COUNT_007,V_COUNT_890 ;

      --PKG_LOG.LOGMSG(' V_COUNT:' ||V_COUNT ||'|V_LISTRULE:'||V_LISTRULE);
      --TRUNG DL KO CHO PHEP THEM
      IF(V_COUNT >1 OR V_COUNT_002 >1 OR V_COUNT_004>1  OR V_COUNT_007>1 OR  V_COUNT_890>1) THEN
        P_RETURN :=-99;
      END IF;

   EXCEPTION WHEN OTHERS THEN
      PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
      P_RETURN:=-1 ;
      RAISE ;
   END;

   -- Enter further code below as specified in the Package spec.
END;
/
