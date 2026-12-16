CREATE OR REPLACE PACKAGE pkg_citran_revert_cancel
IS
 PROCEDURE CITRAN_REVERT_EXECUTE
(
 P_STRTXNUM IN NUMBER,
 P_STRTLTXCD IN VARCHAR2,
 P_TLID IN NUMBER,
 P_RETURN IN  OUT NUMBER,
 P_RETURN_ERROR    IN OUT VARCHAR2
);

PROCEDURE PROC_CHECK_VALIDATE_BEFORE_ACTION
(
 P_TLTXCD IN VARCHAR2,
 P_TRANID IN VARCHAR2,
 P_RETURN IN OUT NUMBER,
 P_RETURN_ERROR IN OUT VARCHAR2
);
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_citran_revert_cancel
IS

   PROCEDURE CITRAN_REVERT_EXECUTE
(
 P_STRTXNUM IN NUMBER,
 P_STRTLTXCD IN VARCHAR2,
 P_TLID IN NUMBER,
 P_RETURN IN  OUT NUMBER,
 P_RETURN_ERROR    IN OUT VARCHAR2
)
IS
V_COUNT NUMBER;
V_TRANID NUMBER default 0 ;
V_CRETED_DATE DATE;
V_TXDATE DATE;
V_AFACCTNO VARCHAR2(20);
V_STSCHDID NUMBER;
V_TLTXCD VARCHAR2(10);
V_TBNAME VARCHAR2(50);
V_CHAR01 VARCHAR2(10);
V_SQL VARCHAR2(500);
V_CIACCTID NUMBER;
V_TRADEAMT NUMBER;
V_TRADEQTTY NUMBER;

 BEGIN
P_RETURN := 0;
--  P_AUTH_USER : 1 MAKER, 2 CHECKER, 3 ALL
       SELECT COUNT(0) INTO V_COUNT FROM citran_revert A  WHERE A.TRANID = P_STRTXNUM AND A.DELETED = 0 AND A.STATUS = 'N';
       IF V_COUNT != 0 THEN
         P_RETURN := -1;
         P_RETURN_ERROR :=  UNISTR('Giao d\1ECBch \0111\00E3 t\1ED3n t\1EA1i !. Vui l\00F2ng ki\1EC3m tra l\1EA1i');
         RETURN;
     END IF;

    PKG_CITRAN_REVERT_CANCEL.PROC_CHECK_VALIDATE_BEFORE_ACTION(P_STRTLTXCD, P_STRTXNUM, P_RETURN, P_RETURN_ERROR);
       IF P_RETURN <> 0 THEN
         RETURN;
       END IF;



     --Cancel nhận chứng khoán mua RS
     IF P_STRTLTXCD = '4502' then

        V_TRANID := seq_citran_revert_seq.NEXTVAL;
        -- Lấy ra tên của tltxcd trong tltx
        SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
        -- lấy dữ liệu trong bảng STSCHD
        SELECT B.TXDATE ,B.AFACCTNO, B.settletype INTO V_TXDATE,V_AFACCTNO,V_CHAR01 FROM
        (
            SELECT  a.TXDATE,a.AFACCTNO,a.settletype
            FROM STSCHD a where a.SETTLETYPE = 'RS' and a.status = 'C' and a.deleted = 0 and a.stschdid = P_STRTXNUM
            union all
            SELECT  b.TXDATE,b.AFACCTNO,b.settletype
            FROM stschd_hist b where b.SETTLETYPE = 'RS' and b.status = 'C' and b.deleted = 0 and b.stschdid = P_STRTXNUM
        ) B;

        INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
        VALUES (V_TRANID,P_STRTXNUM,'STSCHD',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2299',V_TXDATE,V_CHAR01,SYSDATE);

     END IF;
     --Cancel Chuyển tiền mua chứng khoán SM
     IF P_STRTLTXCD = '4500' then
        V_TRANID := seq_citran_revert_seq.NEXTVAL;
        -- Lấy ra tên của tltxcd trong tltx
        SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
        -- lấy dữ liệu trong bảng STSCHD
        SELECT  a.TXDATE,a.AFACCTNO,a.settletype INTO V_TXDATE, V_AFACCTNO,V_CHAR01
        FROM STSCHD a where a.SETTLETYPE = 'SM' and a.status = 'C' and a.deleted = 0 and a.stschdid = P_STRTXNUM;
         INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
        VALUES (V_TRANID,P_STRTXNUM,'STSCHD',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'4455',V_TXDATE,V_CHAR01,SYSDATE);
     END IF;
     --Cancel nhận tiền bán chứng khoán RM
     IF P_STRTLTXCD = '4501' then

        V_TRANID := seq_citran_revert_seq.NEXTVAL;
        -- Lấy ra tên của tltxcd trong tltx
        SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
        -- lấy dữ liệu trong bảng STSCHD
        SELECT  a.TXDATE,a.AFACCTNO,a.settletype INTO V_TXDATE, V_AFACCTNO,V_CHAR01
        FROM STSCHD a where a.SETTLETYPE = 'RM' and a.status = 'C' and a.deleted = 0 and a.stschdid = P_STRTXNUM;
         INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
        VALUES (V_TRANID,P_STRTXNUM,'STSCHD',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'4456',V_TXDATE,V_CHAR01,SYSDATE);
     END IF;
     --Cancel chuyển chứng khoán bán SS
     IF P_STRTLTXCD = '4503' then
        V_TRANID := seq_citran_revert_seq.NEXTVAL;
        -- Lấy ra tên của tltxcd trong tltx
        SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
        -- lấy dữ liệu trong bảng STSCHD
        SELECT B.TXDATE ,B.AFACCTNO, B.settletype INTO V_TXDATE,V_AFACCTNO,V_CHAR01 FROM
        (
            SELECT  a.TXDATE,a.AFACCTNO,a.settletype
            FROM STSCHD a where a.SETTLETYPE = 'SS' and a.status = 'C' and a.deleted = 0 and a.stschdid = P_STRTXNUM
            union all
            SELECT  b.TXDATE,b.AFACCTNO,b.settletype
            FROM stschd_hist b where b.SETTLETYPE = 'SS' and b.status = 'C' and b.deleted = 0 and b.stschdid = P_STRTXNUM
        ) B;
        INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
        VALUES (V_TRANID,P_STRTXNUM,'STSCHD',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2298',V_TXDATE,V_CHAR01,SYSDATE);

     END IF;

     -- Cancel giao dịch nhập xuất chứng khoán OTC (2291,2295)
     IF P_STRTLTXCD in ('4507','4508') THEN

        if P_STRTLTXCD = '4507' THEN



            V_TRANID := seq_citran_revert_seq.NEXTVAL;
            -- Lấy ra tên của tltxcd trong tltx
            SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
            -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT  TXDATE,  AFACCTNO , tranid
                FROM setran s where s.TLTXCD = 2291  and s.deleted = 0 and s.status = 2
                union all
                SELECT   TXDATE,  AFACCTNO, tranid
                FROM setrana a where a.TLTXCD = 2291  and a.deleted = 0 and a.status = 2
            ) T WHERE T.tranid = P_STRTXNUM;

            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2291',V_TXDATE,'2291',SYSDATE);
        else
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
            -- Lấy ra tên của tltxcd trong tltx
            SELECT VN_TXDESC INTO V_TBNAME FROM tltx WHERE  TLTXCD = P_STRTLTXCD;
            -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT  TXDATE,  AFACCTNO , tranid
                FROM setran s where s.TLTXCD = 2295  and s.deleted = 0 and s.status = 2
                union all
                SELECT   TXDATE,  AFACCTNO, tranid
                FROM setrana a where a.TLTXCD = 2295  and a.deleted = 0 and a.status = 2
            ) T WHERE T.tranid = P_STRTXNUM;

            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2295',V_TXDATE,'2295',SYSDATE);
        end if;
     END IF;
      -- Cancel giao dịch tăng giảm chứng khoán OTC (3304,3306,2294)
       IF P_STRTLTXCD in ('4504','4505','4506') then

        if P_STRTLTXCD = '4504' then

            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD
            SELECT T.TXDATE,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 3304 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 3304  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;

            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'3304',V_TXDATE,'3304',SYSDATE);
        elsif P_STRTLTXCD = '4505' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 3306 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 3306  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'3306',V_TXDATE,'3306',SYSDATE);
        else
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2294 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2294  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2294',V_TXDATE,'2294',SYSDATE);
        end if;
     END IF;


     -- Cancel giao dịch tăng giảm chứng khoán NY (2205,2227,2228,2213,2226,2223)
       IF P_STRTLTXCD in ('4509','4510','4511','4512','4513','4514') then

        if P_STRTLTXCD = '4509' then

            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD
            SELECT T.TXDATE,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2205 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2205  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;

            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2205',V_TXDATE,'2205',SYSDATE);
        elsif P_STRTLTXCD = '4510' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2227 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2227  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2227',V_TXDATE,'2227',SYSDATE);
        elsif P_STRTLTXCD = '4511' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2228 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2228  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2228',V_TXDATE,'2228',SYSDATE);
        elsif P_STRTLTXCD = '4512' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2213 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2213  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2213',V_TXDATE,'2213',SYSDATE);
        elsif P_STRTLTXCD = '4513' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2226 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2226  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2226',V_TXDATE,'2226',SYSDATE);
        elsif P_STRTLTXCD = '4514' then
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE ,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2223 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2223  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2223',V_TXDATE,'2223',SYSDATE);
        else
            V_TRANID := seq_citran_revert_seq.NEXTVAL;
              -- lấy dữ liệu trong bảng STSCHD

            SELECT T.TXDATE,T.AFACCTNO  INTO V_TXDATE,V_AFACCTNO  FROM (
            SELECT   TXDATE,AFACCTNO, tranid
            FROM setran s  where s.TLTXCD = 2294 and s.deleted = 0 and s.status = 2
                union all
            SELECT   TXDATE,  AFACCTNO,tranid
            FROM setrana a   where a.TLTXCD = 2294  and a.deleted = 0 and a.status = 2
            ) T  WHERE T.tranid = P_STRTXNUM;
            INSERT INTO citran_revert(ID,TRANID,TABLENAME,TLTXCD,STATUS,DELETED,CREATED_BY,AFACCTNO,TLTXCD_REF,TXDATE,CHAR01,CREATED_DATE)
            VALUES (V_TRANID,P_STRTXNUM,'SETRAN',P_STRTLTXCD,'N','0',P_TLID,V_AFACCTNO,'2294',V_TXDATE,'2294',SYSDATE);
        end if;
     END IF;

   COMMIT;
 EXCEPTION
 WHEN OTHERS THEN
  P_RETURN := -1;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

END;


PROCEDURE PROC_CHECK_VALIDATE_BEFORE_ACTION
(
 P_TLTXCD IN VARCHAR2,
 P_TRANID IN VARCHAR2,
 P_RETURN IN OUT NUMBER,
 P_RETURN_ERROR IN OUT VARCHAR2
)

IS
V_SEACCTID NUMBER;
V_COUNT NUMBER;
V_QTTY NUMBER;
V_TXTYPE VARCHAR2(10);
V_RESTRICTEDQTTY NUMBER;
BEGIN
P_RETURN := 0;

SELECT COUNT(0) INTO V_COUNT FROM SETRAN A WHERE A.TRANID = P_TRANID;
IF V_COUNT > 0 THEN
  SELECT SEACCTID, NVL(A.QUANTITY,0), A.TXTYPE, NVL(RESTRICTEDQTTY,0)  INTO V_SEACCTID, V_QTTY, V_TXTYPE, V_RESTRICTEDQTTY FROM SETRAN A WHERE A.TRANID = P_TRANID;
ELSE
    SELECT COUNT(0) INTO V_COUNT FROM SETRANA A WHERE A.TRANID = P_TRANID;
   IF V_COUNT > 0 THEN
         SELECT SEACCTID,  NVL(A.QUANTITY,0), A.TXTYPE,  NVL(RESTRICTEDQTTY,0)  INTO V_SEACCTID, V_QTTY, V_TXTYPE, V_RESTRICTEDQTTY FROM SETRANA A WHERE A.TRANID = P_TRANID;
     END IF;
END IF;


  FOR VC IN ( SELECT A.* FROM SEMAST A WHERE A.SEACCTID = V_SEACCTID)
  LOOP

        IF P_TLTXCD IN  ('4507', '4502') AND VC.TRADEQTTY < V_QTTY  THEN
            P_RETURN := -1;
            P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
            RETURN;
        ELSIF  P_TLTXCD IN  ('4508', '4504') AND VC.OTHERQTTY < V_QTTY THEN
            P_RETURN := -1;
            P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
            RETURN;
        ELSIF  P_TLTXCD IN  ('4506' ) AND V_TXTYPE IN  ( '10', '12','13','14', '15', '17' )  AND VC.TRADEQTTY < V_QTTY THEN
            P_RETURN := -1;
            P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
            RETURN;
        ELSIF  P_TLTXCD IN  ('4509', '4510', '4511')   THEN
          IF   V_TXTYPE = '13' AND   VC.TRADEQTTY < V_QTTY THEN
            P_RETURN := -1;
            P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
            RETURN;
          ELSIF   V_TXTYPE = '13' AND   VC.RESTRICTEDQTTY < V_RESTRICTEDQTTY THEN
             P_RETURN := -1;
             P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
             RETURN;

           ELSIF   V_TXTYPE  = '12' AND VC.LISTINGQTTY < V_QTTY THEN
             P_RETURN := -1;
             P_RETURN_ERROR := UNISTR('Kh\00F4ng \0111\1EE7 s\1ED1 d\01B0 \0111\1EC3 th\1EF1c hi\1EC7n giao d\1ECBch');
             RETURN;
          END IF;

        END IF;
  END LOOP;





EXCEPTION
 WHEN OTHERS THEN
  P_RETURN := -1;
    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;



END;

END;
/
