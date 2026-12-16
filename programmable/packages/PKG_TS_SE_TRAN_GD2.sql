CREATE OR REPLACE PACKAGE                             pkg_ts_se_tran_gd2
  IS
    /*==========================================================================
    THAY DOI TRANG THAI CHUNG KHOAN OTC
    ==========================================================================*/
    -- TDCN -> HCCN
    PROCEDURE PKG_FTR_TRANSFER_ADD
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_BRID              IN VARCHAR2   , -- chi nhanh thuc hien GD
            P_TLID              IN NUMBER   , -- TK thuc hien
            P_TRANID            OUT NUMBER ,
            P_RETURN            OUT NUMBER
        );
      PROCEDURE PKG_FTR_TRANSFER_EDIT
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO          IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_TLID              IN NUMBER   , -- TK cap nhat
            P_TRANID            IN NUMBER ,
            P_RETURN            OUT NUMBER
        );
      PROCEDURE PKG_FTR_TRANSFER_APPROVE
        (
            P_CIFNO          IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2,
            P_QUANTITY          IN NUMBER,
            P_TLID              IN NUMBER, -- TK duyet
            P_TRANID            IN NUMBER,
            P_RETURN            OUT NUMBER
        );
    /*========================================================================*/
    -- HCCN --> TDCN
    PROCEDURE PKG_RTF_TRANSFER_ADD
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO          IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_BRID              IN VARCHAR2   , --chi nhanh TK thuc hien GD
            P_TLID              IN NUMBER   , --TK thuc hien
            P_TRANID            OUT NUMBER ,
            P_RETURN            OUT NUMBER
        );

    PROCEDURE PKG_RTF_TRANSFER_EDIT
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO          IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_TLID              IN NUMBER   , -- TK cap nhat
            P_TRANID            IN NUMBER ,
            P_RETURN            OUT NUMBER
        );
     PROCEDURE PKG_RTF_TRANSFER_APPROVE
        (
            P_CIFNO          IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2,
            P_QUANTITY          IN NUMBER,
            P_TLID              IN NUMBER, -- TK duyet
            P_TRANID            IN NUMBER,
            P_RETURN            OUT NUMBER
        );
    /*========================================================================*/
    PROCEDURE PROC_GET_TS_SETRAN_BYID(
        P_TRANID                IN TS_SETRAN.TRANID % TYPE,
        P_CURSOR                OUT PKG_REPORT.REF_CURSOR
     );

    PROCEDURE  PKG_FR_TRANSFER_DELETE(
        P_TRANID            IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_MODIFIED_DATE IN DATE,
        P_RETURN            OUT NUMBER
    );

     PROCEDURE  PKG_FR_TRANSFER_REJECT(
        P_TRANID            IN NUMBER ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_MODIFIED_DATE     IN DATE,
        P_RETURN            OUT NUMBER
    );
END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_se_tran_gd2
IS
    --THAY DOI TRANG THAI CHUNG KHOAN OTC


    /*========================================================================*/
    --them giao dich 9935 td -> hc
    /*========================================================================*/
    PROCEDURE PKG_FTR_TRANSFER_ADD
        (
            P_BUSDATE           DATE, -- ngay hieu luc
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_BRID              IN VARCHAR2   , -- chi nhanh TK thuc hien GD
            P_TLID              IN NUMBER   , -- TK thuc hien
            P_TRANID            OUT NUMBER ,
            P_RETURN            OUT NUMBER
        )
    IS
        V_TRANID            NUMBER;
        V_STATUS            VARCHAR2(1) :='N' ;
        V_TLTXCD            VARCHAR2(4) :='9935';
        V_SEACCTID          NUMBER;
        V_BANKACCOUNT       VARCHAR2(50);
        V_BANKNAME          VARCHAR2(1000) := '';
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_TLNAME            VARCHAR2(20);
        V_AFACCTNO          VARCHAR2(50) := '';
    BEGIN
        P_TRANID := 0 ;
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

       --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH coso huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF ;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID, NVL(BANKACCOUNT, '')
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID , V_BANKACCOUNT
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;

        SELECT NVL(T.TLNAME, 0) INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = P_TLID AND NVL(DELETED, 0) = 0;
        SELECT NVL(SUM(TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0;

        --2: check so du:
        IF(V_BALANCE_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-330012;
            RETURN  ;
        END IF;

        --3: sinh GD vao TS_SETRAN
        V_TRANID:= TS_SEQ_SETRAN.NEXTVAL;
        INSERT INTO TS_SETRAN
            (
                TRANID,  TXDATE,  TXNUM,  TLTXCD,  BUSDATE,  STATUS,
                BRID,  TLID,  APPROVEID,  SEACCTID,  AFACCTNO, RECV_SEACCTID,  RECV_AFACCTNO,  RECV_CIACCTID,  SYMBOL,
                TRADE_QTTY,  TRANSFER_QTTY,  TRANSFER_PRICE,  REST_QTTY, REST_TRANSFER_QTTY,  TRANSFER_TYPE,  FEEAMT,
                BROKERID,  BROKER_FEE,
                TRANS_RATE,  FEE_TRANS,  FEE_DISCOUNT, VAT,  BANKNAME,  BANKACCOUNT,
                MORTGAGE_QTTY ,MORTGAGE_VALUE,
                CHAR01,  CHAR02,  CHAR03, TXDESC,  DELETED,  CREATED_BY,  CREATED_DATE,PRODUCTID,CIFNO
            )
            VALUES
            (
                V_TRANID, P_TXDATE, NULL, V_TLTXCD, P_BUSDATE, V_STATUS,
                P_BRID, P_TLID, NULL, V_SEACCTID, V_AFACCTNO, 0, 0, NULL , P_SYMBOL,
                V_BALANCE_QTTY, P_QUANTITY, 0, V_BALANCE_REST_QTTY, 0, NULL, 0,
                NULL, 0,
                0, 0, 0, 0, V_BANKNAME, V_BANKACCOUNT,
                0, 0 ,
                NULL, NULL, NULL, P_DESC , 0, V_TLNAME, F_BUSDATE, NULL, P_CIFNO
            );

        P_TRANID:=  V_TRANID ;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;

    /*========================================================================*/
    --sua giao dich 9935 td -> hc
    /*========================================================================*/
    PROCEDURE PKG_FTR_TRANSFER_EDIT
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_TLID              IN NUMBER   , -- TK cap nhat
            P_TRANID            IN NUMBER ,
            P_RETURN            OUT NUMBER
        )
    IS
        V_SEACCTID          NUMBER;
        V_BANKACCOUNT       VARCHAR2(50);
        V_BANKNAME          VARCHAR2(1000) := '';
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_STATUS            VARCHAR(1) := 'N';
        V_AFACCTNO          VARCHAR2(50) := '';
    BEGIN
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

        --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH co so huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF ;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID, NVL(BANKACCOUNT, '')
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID , V_BANKACCOUNT
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;

        SELECT NVL(SUM(TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0 AND TRANID <> P_TRANID;

        --2: check so du:
        IF(V_BALANCE_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-330012;
            RETURN  ;
        END IF;

        --3: kiem tra trang thai giao dich xem co hop le khong?
             SELECT COUNT(1)  INTO V_COUNT FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N', 'J' ) AND  NVL(DELETED,0) = 0 ;
             IF(V_COUNT =0) THEN
                P_RETURN:= -11704 ;
                RETURN ;
             END IF;


        --4: update TS_SETRAN
        UPDATE TS_SETRAN SET
                TXDATE = P_TXDATE, BUSDATE = P_BUSDATE, STATUS = V_STATUS,
                SEACCTID = V_SEACCTID,  AFACCTNO = V_AFACCTNO,
                SYMBOL = P_SYMBOL,
                TRADE_QTTY = V_BALANCE_QTTY, REST_QTTY = V_BALANCE_REST_QTTY, TRANSFER_QTTY = P_QUANTITY,
                BANKACCOUNT = V_BANKACCOUNT,
                TXDESC = P_DESC, MODIFIED_BY = P_TLID, MODIFIED_DATE = F_BUSDATE,
                CIFNO = P_CIFNO
        WHERE TRANID = P_TRANID;


    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;


    /*========================================================================*/
    --duyet giao dich 9935 td -> hc
    /*========================================================================*/
    PROCEDURE PKG_FTR_TRANSFER_APPROVE
        (
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2,
            P_QUANTITY          IN NUMBER,
            P_TLID              IN NUMBER, -- TK duyet
            P_TRANID            IN NUMBER,
            P_RETURN            OUT NUMBER
        )
    IS
        V_SEACCTID          NUMBER;
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_AFACCTNO          VARCHAR2(50);
        V_SYMBOL            VARCHAR2(50);
        V_STATUS            VARCHAR2(1) := 'A';
    BEGIN
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

        --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH co so huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF ;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        SELECT NVL(SUM(TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0 AND TRANID <> P_TRANID;

        --2: check so du:
        IF(V_BALANCE_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-330012;
            RETURN  ;
        END IF;

        --3: kiem tra trang thai giao dich xem co hop le khong?
             SELECT COUNT(1) INTO V_COUNT FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N') AND  NVL(DELETED,0) = 0 ;
             IF(V_COUNT =0) THEN
                P_RETURN:= -11704 ;
                RETURN ;
             END IF;

        --4: cap nhat so du TS_SEMAST
        UPDATE TS_SEMAST T SET
            T.TRADEQTTY = T.TRADEQTTY - P_QUANTITY, T.RESTRICTEDQTTY = T.RESTRICTEDQTTY + P_QUANTITY
        WHERE T.TS_SEACCTID = V_SEACCTID;

        --5: update TS_SETRAN
        UPDATE TS_SETRAN SET
                STATUS = V_STATUS, APPROVEID = P_TLID, APPROVEDATE = F_BUSDATE
        WHERE TRANID = P_TRANID;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;



    /*========================================================================*/
    --them giao dich 9936 hc -> td
    /*========================================================================*/
    PROCEDURE PKG_RTF_TRANSFER_ADD
        (
            P_BUSDATE           DATE, -- ngay he thong
            P_TXDATE            DATE, -- ngay GD
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_BRID              IN VARCHAR2   , -- chi nhanh TK thuc hien GD
            P_TLID              IN NUMBER   , -- TK thuc hien
            P_TRANID            OUT NUMBER ,
            P_RETURN            OUT NUMBER
        )
    IS
        V_TRANID            NUMBER;
        V_STATUS            VARCHAR2(1) :='N' ;
        V_TLTXCD            VARCHAR2(4) :='9936';
        V_SEACCTID          NUMBER;
        V_BANKACCOUNT       VARCHAR2(50);
        V_BANKNAME          VARCHAR2(1000) := '';
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_TLNAME            VARCHAR2(20);
        V_AFACCTNO          VARCHAR2(50) := '';
    BEGIN
        P_TRANID := 0 ;
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

       --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH co so huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF ;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID, NVL(BANKACCOUNT, '')
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID , V_BANKACCOUNT
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;

        SELECT NVL(T.TLNAME, 0) INTO V_TLNAME FROM TLPROFILES T WHERE T.TLID = P_TLID AND NVL(DELETED, 0) = 0;
        SELECT NVL(SUM(REST_TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0;

        --2: check so du:
        IF(V_BALANCE_REST_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-1;
            RETURN  ;
        END IF;

        V_TRANID:= TS_SEQ_SETRAN.NEXTVAL;
        --3: sinh GD vao TS_SETRAN
        INSERT INTO TS_SETRAN
            (
                TRANID,  TXDATE,  TXNUM,  TLTXCD,  BUSDATE,  STATUS,
                BRID,  TLID,  APPROVEID,  SEACCTID,  AFACCTNO, RECV_SEACCTID,  RECV_AFACCTNO,  RECV_CIACCTID,  SYMBOL,
                TRADE_QTTY,  TRANSFER_QTTY,  TRANSFER_PRICE,  REST_QTTY, REST_TRANSFER_QTTY,  TRANSFER_TYPE,  FEEAMT,
                BROKERID,  BROKER_FEE,
                TRANS_RATE,  FEE_TRANS,  FEE_DISCOUNT, VAT,  BANKNAME,  BANKACCOUNT,
                MORTGAGE_QTTY ,MORTGAGE_VALUE,
                CHAR01,  CHAR02,  CHAR03, TXDESC,  DELETED,  CREATED_BY,  CREATED_DATE,PRODUCTID,CIFNO
            )
            VALUES
            (
                V_TRANID, P_TXDATE, NULL, V_TLTXCD, P_BUSDATE, V_STATUS,
                P_BRID, P_TLID, NULL, V_SEACCTID, V_AFACCTNO, 0, 0, NULL , P_SYMBOL,
                V_BALANCE_QTTY, 0, 0, V_BALANCE_REST_QTTY, P_QUANTITY, NULL, 0,
                NULL, 0,
                0, 0, 0, 0, V_BANKNAME, V_BANKACCOUNT,
                0, 0 ,
                NULL, NULL, NULL, P_DESC , 0, V_TLNAME, F_BUSDATE, NULL, P_CIFNO
            );

        P_TRANID:=  V_TRANID ;
    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;

    /*========================================================================*/
    --sua giao dich 9936 hc -> td
    /*========================================================================*/
    PROCEDURE PKG_RTF_TRANSFER_EDIT
        (
            P_BUSDATE           DATE, -- ngay h? th?ng
            P_TXDATE            DATE, -- ngay giao d?ch
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2 ,
            P_QUANTITY          IN NUMBER,
            P_DESC              IN VARCHAR2 ,
            P_TLID              IN NUMBER   , -- TK cap nhat
            P_TRANID            IN NUMBER ,
            P_RETURN            OUT NUMBER
        )
    IS
        V_SEACCTID          NUMBER;
        V_BANKACCOUNT       VARCHAR2(50);
        V_BANKNAME          VARCHAR2(1000) := '';
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_STATUS            VARCHAR2(1) := 'N';
        V_AFACCTNO          VARCHAR2(50) := '';
    BEGIN
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

       --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH co so huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID, NVL(BANKACCOUNT, '')
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID , V_BANKACCOUNT
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;

        SELECT NVL(SUM(REST_TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0 AND TRANID <> P_TRANID;

        --2: check so du:
        IF(V_BALANCE_REST_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-330012;
            RETURN  ;
        END IF;

        --3: kiem tra trang thai giao dich xem co hop le khong?
             SELECT COUNT(1)  INTO V_COUNT FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N', 'J' ) AND  NVL(DELETED,0) = 0 ;
             IF(V_COUNT =0) THEN
                P_RETURN:= -11704 ;
                RETURN ;
             END IF;

        --4: update TS_SETRAN
        UPDATE TS_SETRAN SET
                TXDATE = P_TXDATE, BUSDATE = P_BUSDATE, STATUS = V_STATUS,
                SEACCTID = V_SEACCTID,  AFACCTNO = V_AFACCTNO,
                SYMBOL = P_SYMBOL,
                TRADE_QTTY = V_BALANCE_QTTY, REST_QTTY = V_BALANCE_REST_QTTY, REST_TRANSFER_QTTY = P_QUANTITY,
                BANKACCOUNT = V_BANKACCOUNT,
                TXDESC = P_DESC, MODIFIED_BY = P_TLID, MODIFIED_DATE = F_BUSDATE,
                CIFNO = P_CIFNO
        WHERE TRANID = P_TRANID;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;

    /*========================================================================*/
    --duyet gd 9936 hc->td
    /*========================================================================*/
    PROCEDURE PKG_RTF_TRANSFER_APPROVE
        (
            P_CIFNO             IN VARCHAR2,
            P_SYMBOL            IN VARCHAR2,
            P_QUANTITY          IN NUMBER,
            P_TLID              IN NUMBER, -- TK duyet
            P_TRANID            IN NUMBER,
            P_RETURN            OUT NUMBER
        )
    IS
        V_SEACCTID          NUMBER;
        V_BALANCE_QTTY      NUMBER := 0; -- so du TDCN( trade )
        V_BALANCE_REST_QTTY NUMBER := 0; -- so du HCCN
        V_PENDING_QTTY      NUMBER := 0; -- sl cho xu ly
        V_COUNT             NUMBER :=0 ;
        V_AFACCTNO          VARCHAR2(50);
        V_SYMBOL            VARCHAR2(50);
        V_STATUS            VARCHAR2(1) := 'A';
    BEGIN
        P_RETURN := 0;

       --0: check CutOfTimes
       P_RETURN := F_CUT_OF_TIME ;
       IF(P_RETURN < 0)THEN
        RETURN    ;
       END IF;

       --check so cif
        SELECT AFACCTNO INTO V_AFACCTNO FROM AFMAST WHERE CIFNO = TO_NUMBER(P_CIFNO) AND NVL(DELETED, 0) = 0 AND ISINTENAL = 1;
        IF LENGTH( TRIM(V_AFACCTNO) ) = 0 THEN
            P_RETURN:=-770025;
            RETURN  ;
        END IF;

        --1: check KH co so huu CK k
        SELECT COUNT(1) INTO V_COUNT FROM TS_SEMAST  WHERE AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        IF(V_COUNT =0) THEN
            P_RETURN:=-770021;
            RETURN  ;
        END IF ;

        SELECT
            NVL(TRADEQTTY,0), NVL(RESTRICTEDQTTY, 0), TS_SEACCTID
            INTO V_BALANCE_QTTY, V_BALANCE_REST_QTTY, V_SEACCTID
            FROM TS_SEMAST WHERE  AFACCTNO  = V_AFACCTNO  AND SYMBOL  =  P_SYMBOL AND NVL(DELETED, 0) = 0;
        SELECT NVL(SUM(REST_TRANSFER_QTTY), 0) INTO V_PENDING_QTTY FROM TS_SETRAN WHERE STATUS = 'N' AND SEACCTID = V_SEACCTID AND NVL(DELETED, 0) = 0 AND TRANID <> P_TRANID;

        --2: check so du:
        IF(V_BALANCE_REST_QTTY - V_PENDING_QTTY < P_QUANTITY) THEN
            P_RETURN:=-330012;
            RETURN  ;
        END IF;

        --3: kiem tra trang thai giao dich xem co hop le khong?
             SELECT COUNT(1) INTO V_COUNT FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N') AND  NVL(DELETED,0) = 0 ;
             IF(V_COUNT =0) THEN
                P_RETURN:= -11704 ;
                RETURN ;
             END IF;

        --4: cap nhat so du TS_SEMAST
        UPDATE TS_SEMAST T SET
            T.RESTRICTEDQTTY = T.RESTRICTEDQTTY - P_QUANTITY, T.TRADEQTTY = T.TRADEQTTY + P_QUANTITY
        WHERE T.TS_SEACCTID = V_SEACCTID;

        --5: update TS_SETRAN
        UPDATE TS_SETRAN SET
                STATUS = V_STATUS, APPROVEID = P_TLID, APPROVEDATE = F_BUSDATE
        WHERE TRANID = P_TRANID;

    EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:= -1;
        RAISE;
    END ;



    /*========================================================================*/
    --Get info transfer by id
    /*========================================================================*/
    PROCEDURE PROC_GET_TS_SETRAN_BYID(
        P_TRANID                IN TS_SETRAN.TRANID % TYPE,
        P_CURSOR                OUT PKG_REPORT.REF_CURSOR
     )
     IS
     BEGIN
        OPEN P_CURSOR FOR
            SELECT * FROM TS_SETRAN A WHERE A.TRANID = P_TRANID AND NVL(A.DELETED, 0) = 0 AND A.STATUS IN ('N', 'J');
     EXCEPTION WHEN OTHERS THEN
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
     END;

    /*========================================================================*/
    --xoa giao dich 9935 9936
    /*========================================================================*/
    PROCEDURE  PKG_FR_TRANSFER_DELETE(
        P_TRANID            IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_MODIFIED_DATE     IN DATE,
        P_RETURN            OUT NUMBER
    )
    IS
        V_STATUS VARCHAR2(10);
        V_EXISTS NUMBER DEFAULT  0 ;
       BEGIN
            --check CutOfTime
            P_RETURN:= F_CUT_OF_TIME ;
            IF(P_RETURN < 0)THEN
                RETURN;
            END IF;

            --kiem tra trang thai giao dich xem co hop le khong?
            SELECT COUNT(1)  INTO V_EXISTS FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N', 'J' ) AND  NVL(DELETED,0) = 0 ;
                IF(V_EXISTS =0) THEN
                    P_RETURN:= -11704 ;
                RETURN ;
            END IF;

            --cap nhat trang thai giao dich
            UPDATE TS_SETRAN SET DELETED = 1, MODIFIED_BY =  P_TLID, MODIFIED_DATE = P_MODIFIED_DATE
            WHERE  TRANID = P_TRANID;
            P_RETURN:=0 ;


       EXCEPTION WHEN OTHERS THEN
              ROLLBACK;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:= -1;
            RAISE;
       END ;

    /*========================================================================*/
    --tu choi dich 9935 9936
    /*========================================================================*/
    PROCEDURE  PKG_FR_TRANSFER_REJECT(
        P_TRANID            IN NUMBER ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_MODIFIED_DATE     IN DATE, -- 000
        P_RETURN            OUT NUMBER
    )
    IS
        V_STATUS VARCHAR2(1) := 'J';
        V_EXISTS NUMBER DEFAULT  0 ;
       BEGIN
           P_RETURN:= F_CUT_OF_TIME ;
           IF(P_RETURN < 0)THEN
            RETURN    ;
           END IF;

             --kiem tra trang thai giao dich xem co hop le khong?
             SELECT COUNT(1)  INTO V_EXISTS FROM  TS_SETRAN WHERE  TRANID = P_TRANID AND  STATUS IN ('N', 'J' ) AND  NVL(DELETED,0) = 0 ;
             IF(V_EXISTS =0) THEN
                P_RETURN:= -11704 ;
                RETURN ;
             END IF;

            --cap nhat trang thai giao dich
            UPDATE  TS_SETRAN t SET STATUS = V_STATUS, REJECTID =  P_TLID , REJECTDATE = F_BUSDATE
            WHERE  TRANID = P_TRANID;
            P_RETURN:=0 ;

       EXCEPTION WHEN OTHERS THEN
              ROLLBACK;
            PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            P_RETURN:= -1;

            RAISE;
       END ;
END;
/
