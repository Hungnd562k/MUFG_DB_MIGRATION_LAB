CREATE OR REPLACE PACKAGE                             pkg_ts_gl_tran_tax
  IS
 PROCEDURE PKG_TS_GL_TRAN_TAX_INSERT(
        P_ORGTRANSNUM       IN VARCHAR2 ,
        P_GLTRAN_DATE       IN DATE     ,
        P_GLTRAN_CODE       IN VARCHAR2 ,
        P_GLTRAN_TYPE       IN VARCHAR2 ,
        P_D_BANKACCTNO      IN VARCHAR2 ,
        P_C_BANKACCTNO      IN VARCHAR2 ,
        P_M_BANKACCTNO      IN VARCHAR2 ,
        P_TOTAL_AMOUNT      IN NUMBER   ,
        P_TOTAL_FEE         IN NUMBER   ,
        P_TOTAL_TAX         IN NUMBER   ,
        P_DESCRIPT          IN VARCHAR2 ,
        P_CHAR01            IN VARCHAR2 ,
        P_CHAR02            IN VARCHAR2 ,
        P_CHAR03            IN VARCHAR2 ,
        P_NUM01             IN NUMBER   ,
        P_NUM02             IN NUMBER   ,
        P_NUM03             IN NUMBER   ,
        P_RETURN            OUT NUMBER
    );


END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_ts_gl_tran_tax
IS

    PROCEDURE PKG_TS_GL_TRAN_TAX_INSERT
    (
        P_ORGTRANSNUM       IN VARCHAR2 ,
        P_GLTRAN_DATE       IN DATE     ,
        P_GLTRAN_CODE       IN VARCHAR2 ,
        P_GLTRAN_TYPE       IN VARCHAR2 ,
        P_D_BANKACCTNO      IN VARCHAR2 ,
        P_C_BANKACCTNO      IN VARCHAR2 ,
        P_M_BANKACCTNO      IN VARCHAR2 ,
        P_TOTAL_AMOUNT      IN NUMBER   ,
        P_TOTAL_FEE         IN NUMBER   ,
        P_TOTAL_TAX         IN NUMBER   ,
        P_DESCRIPT          IN VARCHAR2 ,
        P_CHAR01            IN VARCHAR2 ,
        P_CHAR02            IN VARCHAR2 ,
        P_CHAR03            IN VARCHAR2 ,
        P_NUM01             IN NUMBER   ,
        P_NUM02             IN NUMBER   ,
        P_NUM03             IN NUMBER   ,
        P_RETURN            OUT NUMBER
    )
    IS
        V_TABLE_NAME  VARCHAR2(50) ;
        V_TRANID      NUMBER DEFAULT  0;
    BEGIN
        P_RETURN:=0;
        --OTC_TAX_     |=> lay du lieu tu  TS_SETRAN   union all ts_setran_hist
        --IOD_TAX_S_   |=> lay tu lieu bang ts_iod union all ts_iod_hist thue co phieu thuong
        --IOD_PAY_TAX_ |=> lay tu lieu bang ts_iod union all ts_iod_hist thue ban
        V_TABLE_NAME:='';
        IF P_ORGTRANSNUM IS NOT NULL THEN
            IF(INSTR(P_ORGTRANSNUM,'OTC_TAX_')>0) THEN
                    V_TABLE_NAME :='TS_SETRAN, TS_SETRAN_HIST';
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('OTC_TAX_') +1 ,  LENGTH(P_ORGTRANSNUM) -  LENGTH('OTC_TAX_')  )  INTO V_TRANID   FROM DUAL ;
            ELSIF (INSTR(P_ORGTRANSNUM,'OTC_TAX_ESOP_')>0) THEN
                    V_TABLE_NAME :='TS_SETRAN, TS_SETRAN_HIST';
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('OTC_TAX_ESOP_') +1 ,  LENGTH(P_ORGTRANSNUM) -  LENGTH('OTC_TAX_ESOP_')  )  INTO V_TRANID   FROM DUAL ;

            ELSIF ( INSTR(P_ORGTRANSNUM,'IOD_TAX_S_')>0  ) THEN
                    V_TABLE_NAME :='TS_IOD, TS_IOD_HIST' ;
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('IOD_TAX_S_') +1 ,  LENGTH(P_ORGTRANSNUM) -  LENGTH('IOD_TAX_S_')  )  INTO V_TRANID   FROM DUAL ;

            ELSIF ( INSTR(P_ORGTRANSNUM,'IOD_PAY_TAX_')>0  ) THEN
                     V_TABLE_NAME :='TS_IOD, TS_IOD_HIST' ;
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('IOD_PAY_TAX_') +1 ,  LENGTH(P_ORGTRANSNUM) -  LENGTH('IOD_PAY_TAX_')  )  INTO V_TRANID   FROM DUAL ;

            ELSIF ( INSTR(P_ORGTRANSNUM,'PRODUCT-PAYMENT-TAX')>0  ) THEN
                     V_TABLE_NAME :='TS_SETRAN, TS_SETRAN_HIST' ;
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('PRODUCT-PAYMENT-TAX') +1 , LENGTH( P_ORGTRANSNUM) -  LENGTH('PRODUCT-PAYMENT-TAX')  )  INTO V_TRANID   FROM DUAL ;
            ELSIF ( INSTR(P_ORGTRANSNUM,'PRODUCT-PAYMENT-')>0  ) THEN
                   V_TABLE_NAME :='TS_SETRAN, TS_SETRAN_HIST' ;
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('PRODUCT-PAYMENT-') +1 , LENGTH( P_ORGTRANSNUM) -  LENGTH('PRODUCT-PAYMENT-')  )  INTO V_TRANID   FROM DUAL ;
            ELSIF ( INSTR(P_ORGTRANSNUM,'PRODUCT-PAYMENT-FEE-')>0  ) THEN
                    V_TABLE_NAME :='TS_SETRAN, TS_SETRAN_HIST' ;
                SELECT    SUBSTR(P_ORGTRANSNUM ,  LENGTH('PRODUCT-PAYMENT-FEE-') +1 , LENGTH( P_ORGTRANSNUM) -  LENGTH('PRODUCT-PAYMENT-FEE-')  )  INTO V_TRANID   FROM DUAL ;
            ELSE
                 PKG_TLLOGBANK_OUT_PARSE_TRANID.PARSE_TYPE1(P_ORGTRANSNUM, V_TRANID, V_TABLE_NAME);
            END IF;

            IF(V_TABLE_NAME IS NOT NULL ) THEN
                INSERT INTO  TS_GL_TRAN_TAX (
                    ID,  GLTRAN_DATE,  GLTRAN_CODE,  GLTRAN_TYPE,  TABLENAME,
                    D_BANKACCTNO,  C_BANKACCTNO,  M_BANKACCTNO,  TOTAL_AMOUNT,
                    TOTAL_FEE,  TOTAL_TAX,  DESCRIPT,  CHAR01,  CHAR02,
                    CHAR03,  NUM01,  NUM02,  NUM03 , TRANID )
                VALUES (SEQ_TS_GL_TRAN_TAX.NEXTVAL , P_GLTRAN_DATE ,P_GLTRAN_CODE ,P_GLTRAN_TYPE,V_TABLE_NAME ,
                P_D_BANKACCTNO,P_C_BANKACCTNO,P_M_BANKACCTNO,P_TOTAL_AMOUNT,
                P_TOTAL_FEE ,P_TOTAL_TAX,P_DESCRIPT,
                P_CHAR01,P_CHAR02,P_CHAR03,P_NUM01,P_NUM02,P_NUM03 , V_TRANID );
            END IF;
        END IF;

    EXCEPTION WHEN OTHERS THEN
        P_RETURN :=-1 ;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

    END ;

   -- ENTER FURTHER CODE BELOW AS SPECIFIED IN THE PACKAGE SPEC.
END;
/
