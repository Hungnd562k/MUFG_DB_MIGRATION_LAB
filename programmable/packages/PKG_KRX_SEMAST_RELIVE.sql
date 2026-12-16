CREATE OR REPLACE PACKAGE               pkg_krx_semast_relive
  IS TYPE TCURSOR IS REF CURSOR;
PROCEDURE pro_insert
     (
        p_vsdid In krx_semast_relive.vsdid%TYPE,
        P_VSDREFNUM IN krx_semast_relive.VSDREFNUM%TYPE,
        P_VSDREFNUM504 IN krx_semast_relive.VSDREFNUM504%TYPE,
        p_isin In krx_semast_relivefld.isin%TYPE,
        p_custodycd In krx_semast_relive.custodycd%TYPE,
        p_QTTY In krx_semast_relivefld.QTTY%TYPE,
        p_destination In krx_semast_relivefld.destination%Type,
        p_RETURN OUT NUMBER);
PROCEDURE proc_GetTransInfo(
    p_txnum IN VARCHAR2,
    p_cursor OUT TCURSOR
);
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_semast_relive
IS
   PROCEDURE PRO_INSERT
    (
        P_VSDID IN krx_semast_relive.VSDID%TYPE,
        P_VSDREFNUM IN krx_semast_relive.VSDREFNUM%TYPE,
        P_VSDREFNUM504 IN krx_semast_relive.VSDREFNUM504%TYPE,
        P_ISIN IN krx_semast_relivefld.ISIN%TYPE,
        P_CUSTODYCD IN krx_semast_relive.CUSTODYCD%TYPE,
        P_QTTY IN krx_semast_relivefld.QTTY%TYPE,
        P_DESTINATION IN krx_semast_relivefld.DESTINATION%TYPE,
        P_RETURN OUT NUMBER
    )
    IS
        V_AUTO_ID NUMBER DEFAULT 0;
        V_CODDEID varchar2(200);
        V_CUSTID varchar2(200);
        V_COUNT NUMBER DEFAULT 0;
        V_ACC varchar2(200);
        V_CUSTODYID NUMBER;
        V_LEV NUMBER;
        V_LEVPERN NUMBER;
        V_VSDREFNUM504 varchar2(200);
        V_AUTO_ID_FLD NUMBER;

        f_currdate2 varchar2(50);
        V_SECID varchar2(50);
        V_AFACCTID varchar2(50);
        V_SEACCTID varchar2(50);
        V_SETRANID varchar2(50);
        V_SETRANTXNUMID varchar2(50);
        V_TXDESC varchar2(100);
        V_BRID varchar2(10);
        V_AUTOID_542 varchar2(20);
        V_AUTOID_505 varchar2(20);

        V_REFID_CUSTODY varchar2(20);

        V_DETAIL varchar2(5);
        V_AUTOID_KRX_RELIVE varchar2(20);
        V_QUANTITY varchar2(20);
       BEGIN
       P_RETURN := -1;
       --CHECK CONDITION

       --
       -- Insert SEQ_KRX_SEMAST_RELIVE

     select count(*) INTO V_count from krx_semast_relive a where a.vsdid = P_VSDID and rownum = 1;
       if V_count = 0 then
            select count(*) into v_count from krx_semast_relive a START WITH a.repoid =  P_VSDREFNUM504 CONNECT BY PRIOR a.vsdrefnum504 = a.repoid  ORDER BY LEVEL DESC;

            If v_count > 0 then
                select count(*)  INTO V_LEV from krx_semast_relive a START WITH a.repoid =  P_VSDREFNUM504 CONNECT BY PRIOR a.vsdrefnum504 = a.repoid  ORDER BY LEVEL DESC;

                SELECT a.REFID_CUSTODY INTO V_REFID_CUSTODY FROM krx_semast_relive a START WITH a.repoid = P_VSDREFNUM504 CONNECT BY PRIOR a.repoid = a.vsdrefnum504
                GROUP BY REFID_CUSTODY;
                V_LEV := V_LEV + 1;
            ELSIF(v_count = 0) THEN
                V_LEV := 1;
                SELECT REFID INTO V_REFID_CUSTODY FROM krx_semast_custody WHERE vsdrefnum = P_VSDREFNUM504 GROUP BY REFID;
             End if;
            -- check xemm đã gửi 542 chưa
            /*select count(0) INTO V_COUNT from krx_stplogin krx_542
            INNER JOIN krx_stplogin krx_505 on krx_542.VSDREFNUM = krx_505.fld41
            INNER JOIN krx_semast_custody krx on krx_505.fld42 = krx.VSDID
            where krx_542.vsdrefnum = P_VSDID and krx_542.mtcode = '542PARE' AND
            krx_542.fld15 = krx_505.fld42 AND krx_542.txstatus = 1 and krx.KRX_STATUS = 2;*/

            /*if (V_COUNT > 0) THEN*/

                  -- inser vào bảng 1 gdich tran

              select count(*) INTO v_count from afmast  where AFACCTNO like '%'||P_CUSTODYCD ||'%' and AFLEVEL = 2 and deleted = 0;
                IF v_count > 0 then
                    V_DETAIL := 'Y';
                end if;

                SELECT SETRAN_SEQ.NEXTVAL INTO V_SETRANID FROM DUAL;
               SELECT SETRAN_TXNUM_SEQ.NEXTVAL INTO V_SETRANTXNUMID FROM DUAL;
                SELECT VN_TXDESC INTO V_TXDESC FROM TLTX WHERE TLTXCD = '2352';
               SELECT BRID INTO V_BRID FROM CFMAST WHERE CIFNO = (SELECT CIFNO FROM AFMAST WHERE AFACCTNO = P_CUSTODYCD AND DELETED = 0);

               SELECT SECID INTO V_SECID FROM SECURITIES WHERE ISINCODE = P_ISIN;
               SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = P_CUSTODYCD  AND DELETED = 0;
               select SEACCTID INTO V_SEACCTID from semast s where s.AFACCTID = V_AFACCTID and s.secid = V_SECID;
               select count(*) INTO v_count from afmast  where AFACCTNO like '%'||P_CUSTODYCD ||'%' and AFLEVEL = 2 and deleted = 0;


               INSERT INTO SETRAN(TRANID,TXDATE,TXNUM,TLTXCD,BUSDATE,STATUS,BRID,TLID,AFACCTID,OVRSTS,
                                SEACCTID,CO_SEACCTID, SECID,SYMBOL,TXTYPE,QUANTITY,RESTRICTEDQTTY,VOTINGREFQTTY,DIVIDENDREFQTTY,
                                RETURNREFQTTY,OTHERREFQTTY,AMOUNT,COSTPRICE,FEEAMT,FIRMID,AFACCTNO,CO_AFACCTID,CO_AFACCTNO,CO_AFACCTNAME,
                                DETAIL,REFTRANID,TXDESC,DELETED,CREATED_BY,CREATED_DATE, PCODRE, SIDRE,NOI_NHAN_PHONG_TOA)
                            VALUES (V_SETRANID,TO_DATE(F_BUSDATE,'DD/MM/RRRR'),V_SETRANTXNUMID,'2352',TO_DATE(F_BUSDATE,'DD/MM/RRRR'),1,V_BRID,'6',V_AFACCTID,0,'',
                            '','','','',0,0,0,0,0,0,0,0,0,NULL,P_CUSTODYCD,NULL,NULL,
                            NULL,V_DETAIL,V_AUTO_ID,V_TXDESC,0,'',TO_DATE(F_BUSDATE,'DD/MM/RRRR'), NULL, NULL,NULL);

               -- inser vào bảng krx_semast_relive
               SELECT SEQ_KRX_SEMAST_RELIVE.NEXTVAL INTO V_AUTO_ID FROM DUAL;
                SELECT f_busdate into f_currdate2 from dual;

                -- lấy ra reftran của bảng krx_semast_custody

                 --select count(*) INTO V_count from krx_semast_relive a START WITH parent_id IS NULL CONNECT BY PRIOR a.vsdrefnum504 = a.repoid
                INSERT INTO krx_semast_relive (AUTOID,VSDID,VSDREFNUM,CUSTODYCD,VSDREFNUM504,REPOID, LEV, TXDATE,REFID,REFID_CUSTODY)
                VALUES(V_AUTO_ID,P_VSDID,P_VSDREFNUM,P_CUSTODYCD,P_VSDREFNUM504,'', V_LEV, f_currdate2,V_SETRANID,V_REFID_CUSTODY);

           /* END IF;*/

       else
            select a.autoid, a.lev INTO V_AUTO_ID, V_LEV from krx_semast_relive a where a.vsdid = P_VSDID;
       end if;

       -- Insert KRX_SEMAST_RELIVEFLD
       -- Lay CUSTODYID ra
       If V_LEV = 1 Then
            PKG_LOG.LOGMSG('  duongvv check lv1 P_VSDREFNUM504 - ' || P_VSDREFNUM504 || '-P_ISIN- '|| P_ISIN || '-P_DESTINATION-'|| P_DESTINATION) ;
           select count(*) into v_count from krx_semast_custody a where UPPER(a.vsdrefnum) = UPPER(P_VSDREFNUM504) and UPPER(a.isin) = UPPER(P_ISIN) and UPPER(a.destination) = UPPER(P_DESTINATION);
           If v_count > 0 Then
                select a.autoid into V_CUSTODYID from krx_semast_custody a where UPPER(a.vsdrefnum) = UPPER(P_VSDREFNUM504) and UPPER(a.isin) = UPPER(P_ISIN) and UPPER(a.destination) = UPPER(P_DESTINATION);
           End if;
       Elsif V_LEV > 1 then
                    PKG_LOG.LOGMSG('  duongvv check lv2 P_VSDREFNUM504 - ' || P_VSDREFNUM504 || '-P_ISIN- '|| P_ISIN || '-P_DESTINATION-'|| P_DESTINATION) ;

           select count(*) into v_count from ( select * from krx_semast_relive a START WITH a.repoid =  P_VSDREFNUM504 CONNECT BY PRIOR a.vsdrefnum504 = a.repoid  ORDER BY LEVEL DESC) a
           join krx_semast_custody se on UPPER(se.vsdrefnum) = UPPER(a.vsdrefnum504) and UPPER(se.isin) = UPPER(P_ISIN) and UPPER(se.destination) = UPPER(P_DESTINATION)
           where a.lev = 1  ;
           If v_count = 1 Then
                select se.autoid into V_CUSTODYID from ( select * from krx_semast_relive a START WITH a.repoid =  P_VSDREFNUM504 CONNECT BY PRIOR a.vsdrefnum504 = a.repoid  ORDER BY LEVEL DESC) a
                join krx_semast_custody se on UPPER(se.vsdrefnum) = UPPER(a.vsdrefnum504) and UPPER(se.isin) = UPPER(P_ISIN) and UPPER(se.destination) = UPPER(P_DESTINATION)
                where a.lev = 1  ;
           End if;
       End If;



        SELECT SECID INTO V_SECID FROM SECURITIES WHERE ISINCODE = P_ISIN;
               SELECT AFACCTID INTO V_AFACCTID FROM AFMAST WHERE AFACCTNO = P_CUSTODYCD  AND DELETED = 0;
               select SEACCTID INTO V_SEACCTID from semast s where s.AFACCTID = V_AFACCTID and s.secid = V_SECID;

       SELECT SEQ_KRX_SEMAST_RELIVEFLD.NEXTVAL INTO V_AUTO_ID_FLD FROM DUAL;
       INSERT INTO krx_semast_relivefld (AUTOID, RELIVEID,ISIN,QTTY,DESTINATION,KRX_STATUS,CUSTODYID,SEACCTID)
       VALUES(V_AUTO_ID_FLD,V_AUTO_ID,P_ISIN,P_QTTY,P_DESTINATION,1,V_CUSTODYID,V_SEACCTID);

        -- UPDATE KRX_STPLOGIN (MT542)

               /*SELECT AUTOID INTO V_AUTOID_542 FROM krx_stplogin where VSDREFNUM = P_VSDID AND MTCODE = '542PARE';
               UPDATE krx_stplogin SET TXSTATUS = 2 WHERE AUTOID = V_AUTOID_542;*/

                /*SELECT AUTOID INTO V_AUTOID_505 FROM krx_stplogin where FLD41 = P_VSDID AND MTCODE = '505';
               UPDATE krx_stplogin SET TXSTATUS = 2 WHERE AUTOID = V_AUTOID_505;*/

                -- update quantity cho setran
                /*PKG_LOG.LOGMSG('duongvv check dk ');*/

               /*SELECT AUTOID INTO V_AUTOID_KRX_RELIVE FROM krx_semast_relive where VSDID = P_VSDID;
               select sum(QTTY) INTO V_QUANTITY from krx_semast_relivefld s where s.reliveid = V_AUTOID_KRX_RELIVE;
               UPDATE SETRAN SET QUANTITY = V_QUANTITY WHERE TLTXCD = 2352 AND TRANID = V_SETRANID;*/

       P_RETURN := V_AUTO_ID;
        COMMIT;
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
