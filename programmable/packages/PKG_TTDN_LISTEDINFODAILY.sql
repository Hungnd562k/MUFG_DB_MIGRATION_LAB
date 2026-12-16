CREATE OR REPLACE PACKAGE                             pkg_ttdn_listedinfodaily
  IS
    type tcursor is ref cursor;
    --1.Insert
    PROCEDURE proc_insert
    (
         p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
         p_organcode IN ttdn_listedinfodaily.organcode % TYPE,
         p_tradingdate IN ttdn_listedinfodaily.tradingdate % TYPE,
         p_outstandingshare IN ttdn_listedinfodaily.outstandingshare % TYPE,
         p_freefloat IN ttdn_listedinfodaily.freefloat % TYPE,
         p_freefloatrate IN ttdn_listedinfodaily.freefloatrate % TYPE,
         p_issueshare IN ttdn_listedinfodaily.issueshare % TYPE,
         p_treasuryshare IN ttdn_listedinfodaily.treasuryshare % TYPE,
         p_exchangeoutstandingshare IN ttdn_listedinfodaily.exchangeoutstandingshare % TYPE,
         p_eoshareadjusted IN ttdn_listedinfodaily.eoshareadjusted % TYPE,
         p_exchangemarketcap IN ttdn_listedinfodaily.exchangemarketcap % TYPE,
         p_exchangemarketcapweight IN ttdn_listedinfodaily.exchangemarketcapweight % TYPE,
         p_status IN ttdn_listedinfodaily.status % TYPE,
         p_createdate IN ttdn_listedinfodaily.createdate % TYPE,
         p_updatedate IN ttdn_listedinfodaily.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --1.End

    --2.Update

    PROCEDURE proc_update
    (
         p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
         p_organcode IN ttdn_listedinfodaily.organcode % TYPE,
         p_tradingdate IN ttdn_listedinfodaily.tradingdate % TYPE,
         p_outstandingshare IN ttdn_listedinfodaily.outstandingshare % TYPE,
         p_freefloat IN ttdn_listedinfodaily.freefloat % TYPE,
         p_freefloatrate IN ttdn_listedinfodaily.freefloatrate % TYPE,
         p_issueshare IN ttdn_listedinfodaily.issueshare % TYPE,
         p_treasuryshare IN ttdn_listedinfodaily.treasuryshare % TYPE,
         p_exchangeoutstandingshare IN ttdn_listedinfodaily.exchangeoutstandingshare % TYPE,
         p_eoshareadjusted IN ttdn_listedinfodaily.eoshareadjusted % TYPE,
         p_exchangemarketcap IN ttdn_listedinfodaily.exchangemarketcap % TYPE,
         p_exchangemarketcapweight IN ttdn_listedinfodaily.exchangemarketcapweight % TYPE,
         p_status IN ttdn_listedinfodaily.status % TYPE,
         p_createdate IN ttdn_listedinfodaily.createdate % TYPE,
         p_updatedate IN ttdn_listedinfodaily.updatedate % TYPE,
         P_RESULT OUT NUMBER
    );
    --2.end


    --3.GetAll
    PROCEDURE proc_getall
    (
         p_cursor out tcursor
    );

    --4.get by id

    PROCEDURE proc_getbyid
    (
         p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
         p_cursor out tcursor
    );
    --4.end

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_listedinfodaily
IS
    PROCEDURE Proc_Insert
    (
        p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
        p_organcode IN ttdn_listedinfodaily.organcode % TYPE,
        p_tradingdate IN ttdn_listedinfodaily.tradingdate % TYPE,
        p_outstandingshare IN ttdn_listedinfodaily.outstandingshare % TYPE,
        p_freefloat IN ttdn_listedinfodaily.freefloat % TYPE,
        p_freefloatrate IN ttdn_listedinfodaily.freefloatrate % TYPE,
        p_issueshare IN ttdn_listedinfodaily.issueshare % TYPE,
        p_treasuryshare IN ttdn_listedinfodaily.treasuryshare % TYPE,
        p_exchangeoutstandingshare IN ttdn_listedinfodaily.exchangeoutstandingshare % TYPE,
        p_eoshareadjusted IN ttdn_listedinfodaily.eoshareadjusted % TYPE,
        p_exchangemarketcap IN ttdn_listedinfodaily.exchangemarketcap % TYPE,
        p_exchangemarketcapweight IN ttdn_listedinfodaily.exchangemarketcapweight % TYPE,
        p_status IN ttdn_listedinfodaily.status % TYPE,
        p_createdate IN ttdn_listedinfodaily.createdate % TYPE,
        p_updatedate IN ttdn_listedinfodaily.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_LISTEDINFODAILY.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_listedinfodaily A WHERE A.recordid= p_recordid;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_listedinfodaily
            (
                recordid, organcode, tradingdate, outstandingshare, freefloat, freefloatrate, issueshare, treasuryshare, exchangeoutstandingshare, eoshareadjusted, exchangemarketcap, exchangemarketcapweight, status, createdate, updatedate, CREATED_DATE
            )
            VALUES
            (
                p_recordid, p_organcode, p_tradingdate, p_outstandingshare, p_freefloat, p_freefloatrate, p_issueshare, p_treasuryshare, p_exchangeoutstandingshare, p_eoshareadjusted, p_exchangemarketcap, p_exchangemarketcapweight, p_status, p_createdate, p_updatedate, V_SYSDATE

            );
         ELSE
            UPDATE ttdn_listedinfodaily SET
                recordid = p_recordid,
                organcode = p_organcode,
                tradingdate = p_tradingdate,
                outstandingshare = p_outstandingshare,
                freefloat = p_freefloat,
                freefloatrate = p_freefloatrate,
                issueshare = p_issueshare,
                treasuryshare = p_treasuryshare,
                exchangeoutstandingshare = p_exchangeoutstandingshare,
                eoshareadjusted = p_eoshareadjusted,
                exchangemarketcap = p_exchangemarketcap,
                exchangemarketcapweight = p_exchangemarketcapweight,
                status = p_status,
                createdate = p_createdate,
                updatedate = p_updatedate,
                MODIFIED_DATE = V_SYSDATE
            WHERE recordid = p_recordid;

        END IF;

    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



    PROCEDURE proc_update
    (
        p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
        p_organcode IN ttdn_listedinfodaily.organcode % TYPE,
        p_tradingdate IN ttdn_listedinfodaily.tradingdate % TYPE,
        p_outstandingshare IN ttdn_listedinfodaily.outstandingshare % TYPE,
        p_freefloat IN ttdn_listedinfodaily.freefloat % TYPE,
        p_freefloatrate IN ttdn_listedinfodaily.freefloatrate % TYPE,
        p_issueshare IN ttdn_listedinfodaily.issueshare % TYPE,
        p_treasuryshare IN ttdn_listedinfodaily.treasuryshare % TYPE,
        p_exchangeoutstandingshare IN ttdn_listedinfodaily.exchangeoutstandingshare % TYPE,
        p_eoshareadjusted IN ttdn_listedinfodaily.eoshareadjusted % TYPE,
        p_exchangemarketcap IN ttdn_listedinfodaily.exchangemarketcap % TYPE,
        p_exchangemarketcapweight IN ttdn_listedinfodaily.exchangemarketcapweight % TYPE,
        p_status IN ttdn_listedinfodaily.status % TYPE,
        p_createdate IN ttdn_listedinfodaily.createdate % TYPE,
        p_updatedate IN ttdn_listedinfodaily.updatedate % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        UPDATE ttdn_listedinfodaily SET
            recordid = p_recordid,
            organcode = p_organcode,
            tradingdate = p_tradingdate,
            outstandingshare = p_outstandingshare,
            freefloat = p_freefloat,
            freefloatrate = p_freefloatrate,
            issueshare = p_issueshare,
            treasuryshare = p_treasuryshare,
            exchangeoutstandingshare = p_exchangeoutstandingshare,
            eoshareadjusted = p_eoshareadjusted,
            exchangemarketcap = p_exchangemarketcap,
            exchangemarketcapweight = p_exchangemarketcapweight,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            MODIFIED_DATE = V_SYSDATE
        WHERE recordid = p_recordid;


    COMMIT;
    EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from ttdn_listedinfodaily;
    END;


    PROCEDURE proc_getbyid
    (
        p_recordid IN ttdn_listedinfodaily.recordid % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_LISTEDINFODAILY WHERE recordid = p_recordid;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
