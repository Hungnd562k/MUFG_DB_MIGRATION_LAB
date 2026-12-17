CREATE OR REPLACE PACKAGE               pkg_krx_semast_custody
  IS TYPE TCURSOR IS REF CURSOR;
PROCEDURE pro_insert
     (  p_vsdid In krx_semast_custody.vsdid%TYPE,

        p_vsdrefnum In krx_semast_custody.vsdrefnum%TYPE,
        p_isin In krx_semast_custody.isin%TYPE,
        p_custodycd In krx_semast_custody.custodycd%TYPE,
        p_QTTY In krx_semast_custody.QTTY%TYPE,
        p_destination In krx_semast_custody.destination%Type,
        p_RETURN OUT NUMBER);

PROCEDURE proc_GetTransInfo(
    p_txnum IN VARCHAR2,
    p_cursor OUT TCURSOR
);

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_semast_custody
IS
   PROCEDURE PRO_INSERT
    (
        P_VSDID IN KRX_SEMAST_CUSTODY.VSDID%TYPE,
        P_VSDREFNUM IN KRX_SEMAST_CUSTODY.VSDREFNUM%TYPE,
        P_ISIN IN KRX_SEMAST_CUSTODY.ISIN%TYPE,
        P_CUSTODYCD IN KRX_SEMAST_CUSTODY.CUSTODYCD%TYPE,
        P_QTTY IN KRX_SEMAST_CUSTODY.QTTY%TYPE,
        P_DESTINATION IN KRX_SEMAST_CUSTODY.DESTINATION%TYPE,
        P_RETURN OUT NUMBER
    )
    IS
        V_AUTO_ID NUMBER DEFAULT 0;
        V_CODDEID varchar2(200);
        V_CUSTID varchar2(200);
        V_COUNT NUMBER DEFAULT 0;
        V_ACC varchar2(200);
        V_BUSDATE Date;

        V_TXDESC varchar2(200);
        V_SECID varchar2(20);
        V_SYMBOL varchar2(20);
        V_BRID varchar2(20);
        V_AFACCTID varchar2(20);
        V_AUTOID_504 varchar2(30);
        V_SETRANID varchar2(20);
        V_SETRANTXNUMID varchar2(20);

        V_REFID VARCHAR(20);
        V_SEACCTID VARCHAR(20);
        V_QUANTITY NUMBER;
        V_DETAIL VARCHAR(5) := 'N';
        V_TLID VARCHAR(20);

       BEGIN
       P_RETURN := -1;
       --CHECK CONDITION
       SELECT COUNT(*) INTO V_COUNT FROM securities A WHERE UPPER(A.isincode) = UPPER(P_ISIN) AND A.DELETED = 0;
       IF V_COUNT <> 1 THEN
       RETURN;
       END IF;

       SELECT COUNT(*) INTO V_COUNT FROM afmast A WHERE UPPER(A.afacctno) = UPPER(P_CUSTODYCD) AND A.DELETED = 0;
       IF V_COUNT <> 1 THEN
       RETURN;
       END IF;


       /*SELECT COUNT(0) INTO V_COUNT FROM  KRX_STPLOGIN KRX WHERE KRX.VSDREFNUM = P_VSDID AND KRX.MTCODE = '540NOTI' AND KRX.TXSTATUS = 1;
       IF(V_COUNT = 1) then*/
           -- sinh dlieu vào trong bảng KRX_SEMAST_CUSTODY
           SELECT  TO_DATE(PARAMVALUE ,'DD/MM/RRRR')  INTO V_BUSDATE FROM sysparams   WHERE    PARAMNAME = 'BUSDATE'  AND ROWNUM =1 ;
           SELECT SEQ_KRX_SEMAST_CUSTODY.NEXTVAL INTO V_AUTO_ID FROM DUAL;
           SELECT SECID INTO V_SECID FROM SECURITIES WHERE ISINCODE = P_ISIN;
           SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = P_CUSTODYCD  AND DELETED = 0;
           select SEACCTID INTO V_SEACCTID from semast s where s.AFACCTID = V_AFACCTID and s.secid = V_SECID;
           INSERT INTO KRX_SEMAST_CUSTODY (AUTOID,ACCTNO,VSDID,ISIN,CUSTODYCD,QTTY,DESTINATION,KRX_STATUS, VSDREFNUM, TXDATE,SEACCTID)
           VALUES(V_AUTO_ID,V_ACC,P_VSDID,P_ISIN,P_CUSTODYCD,P_QTTY,P_DESTINATION,1, P_VSDREFNUM,  V_BUSDATE,V_SEACCTID);
           COMMIT;

           SELECT COUNT(0) INTO V_COUNT FROM KRX_SEMAST_CUSTODY WHERE VSDID = P_VSDID;
             -- xly nếu 1 mã isin thì xly insert setran, nếu nhiều hơn thì ko làm gì cả vì khi sinh setran trường CHAR01 = P_VSDID của bảng KRX_SEMAST_CUSTODY
           IF (V_COUNT = 1) THEN -- thêm 1 mã
                 -- sinh giao dịch vào trong bảng SETRAN
                 select count(*) INTO v_count from afmast  where AFACCTNO like '%'||P_CUSTODYCD ||'%' and AFLEVEL = 2 and deleted = 0;
                IF v_count > 0 then
                    V_DETAIL := 'Y';
                end if;

                SELECT MAX(REFID) INTO V_REFID FROM KRX_SEMAST_CUSTODY WHERE VSDID = P_VSDID;
               SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;


               SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;
               /*select AUTOID INTO V_AUTOID_504 from krx_stplogin s where s.vsdrefnum = P_VSDREFNUM;*/
               SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2250';
               SELECT TLID into V_TLID FROM tlprofiles where deleted = 0 ORDER BY DBMS_RANDOM.VALUE FETCH FIRST 1 ROWS ONLY;
/*               SELECT SECID,SYMBOL INTO V_SECID,V_SYMBOL FROM SECURITIES WHERE ISINCODE = P_ISIN;
*/               SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = P_CUSTODYCD AND DELETED = 0);
                INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA,CHAR01)
                            VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2250',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,V_TLID,V_AFACCTID,0,'',
                            '','','','',0,0,0,0,0,0,0,0,0,NULL,P_CUSTODYCD,NULL,NULL,
                            NULL,V_DETAIL,V_AUTO_ID,V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL,P_VSDID);
               UPDATE KRX_SEMAST_CUSTODY SET REFID = V_SETRANID WHERE VSDID = P_VSDID AND KRX_STATUS = 1;
               SELECT SUM(QTTY) INTO V_QUANTITY FROM krx_semast_custody where VSDID = P_VSDID
                 GROUP BY VSDID;
               UPDATE SETRAN SET QUANTITY = V_QUANTITY WHERE TLTXCD = 2250 AND TRANID = V_SETRANID;
                commit;
            ELSIF(V_COUNT > 1) then
                SELECT MAX(REFID) INTO V_REFID FROM KRX_SEMAST_CUSTODY WHERE VSDID = P_VSDID;
                UPDATE KRX_SEMAST_CUSTODY SET REFID = V_REFID WHERE AUTOID = V_AUTO_ID;
                 SELECT SUM(QTTY) INTO V_QUANTITY FROM krx_semast_custody where VSDID = P_VSDID
                 GROUP BY VSDID;
                 UPDATE SETRAN SET QUANTITY = V_QUANTITY WHERE TLTXCD = 2250 AND TRANID = V_REFID;

           END IF;
           -- update krx_stplogin 540;
           UPDATE krx_stplogin set TXSTATUS = 2 WHERE VSDREFNUM = P_VSDID AND MTCODE = '540NOTI';
           COMMIT;
         /*END IF;*/

       P_RETURN := V_AUTO_ID;

        EXCEPTION WHEN OTHERS THEN
            P_RETURN := -1;
            ROLLBACK;
            PKG_LOG.LOGMSG('VHT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            COMMIT;

   END PRO_INSERT;

   PROCEDURE proc_GetTransInfo(
    p_txnum IN VARCHAR2,
    p_cursor OUT TCURSOR
)
    IS
    BEGIN
        OPEN p_cursor FOR
        SELECT * FROM krx_stplogin WHERE txnum=p_txnum;

    EXCEPTION WHEN OTHERS THEN RAISE;
END;

END;
/
