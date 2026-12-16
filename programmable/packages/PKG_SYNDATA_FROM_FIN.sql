CREATE OR REPLACE PACKAGE               pkg_syndata_from_fin
  IS

   PROCEDURE proc_syndata_for_securities;

   PROCEDURE proc_syndata_secinfo;

   PROCEDURE proc_syndata_secinfo_hist;

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_syndata_from_fin
IS
--
-- To modify this template, edit file PKGBODY.TXT in TEMPLATE
-- directory of SQL Navigator
-- pkg_syndata_from_fin.proc_syndata_for_securities
-- Purpose: Briefly explain the functionality of the package body
--
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
   -- Enter procedure, function bodies as shown below

   PROCEDURE proc_syndata_for_securities
    IS
      -- Enter the procedure variables here. As shown below
     CURSOR newSecirities IS
        SELECT * FROM  (
       SELECT organcode,isincode,ticker,organname,outstandingshare,IssueShare,ListingDate,comgroupcode,organshortname , 'UN' STOCK_TYPE,
        0 CKPS
        FROM ttdn_organization
        --2022.09.08 SANGDD THEM THEO Y.C CUA QUE ANH
        UNION ALL

        SELECT  TICKER ORGANCODE, NVL(ISSIN.ISINCODE, TICKER)  ISINCODE , TICKER ,  TICKER ORGANNAME , 0 OUTSTANDINGSHARE , 0  ISSUESHARE ,
        CREATEDATE LISTINGDATE  ,BOARDCODE COMGROUPCODE  ,   TICKER  ORGANSHORTNAME  ,'DE'  STOCK_TYPE,
        A.type CKPS FROM TTDN_STOCK  A

        LEFT JOIN  (
          SELECT MAX(ISINCODE) ISINCODE, SYMBOLCODE FROM TTDN_STOCKINFO GROUP BY SYMBOLCODE
        ) ISSIN ON A.TICKER = ISSIN.SYMBOLCODE

          WHERE  STOCKTYPE = 'FU'
        AND  TRADINGDATE  = (SELECT  MAX(TRADINGDATE) FROM TTDN_STOCK  WHERE  STOCKTYPE = 'FU' AND TICKER = a.TICKER )
        --END 2022.09.08

        --20220912 hungtd lay du lieu chung quyen
         UNION ALL

        SELECT  a.ISSUERORGANCODE ORGANCODE, A.ISINCODE  ISINCODE , a.SYMBOLCODE TICKER ,  a.COVEREDWARRANTNAME ORGANNAME , a.SHAREISSUE OUTSTANDINGSHARE ,
        a.SHAREISSUE  ISSUESHARE ,
        a.LISTINGDATE LISTINGDATE  , B.COMGROUPCODE COMGROUPCODE ,   A.SYMBOLCODE  ORGANSHORTNAME  ,'W'  STOCK_TYPE,
        A.type CKPS FROM TTDN_STOCKINFO  A
        LEFT JOIN TTDN_ORGANIZATION B ON A.ISSUERORGANCODE =  B.ORGANCODE
         WHERE  A.TYPE = '1'

        UNION ALL
          SELECT  TICKER ORGANCODE,  NVL(ISSIN.ISINCODE, TICKER)  ISINCODE , TICKER ,  TICKER ORGANNAME , 0 OUTSTANDINGSHARE , 0  ISSUESHARE ,
        CREATEDATE LISTINGDATE  ,BOARDCODE COMGROUPCODE  ,   TICKER  ORGANSHORTNAME  ,'W'  STOCK_TYPE,
        A.type CKPS FROM TTDN_STOCK  A

         LEFT JOIN  (
          SELECT MAX(ISINCODE) ISINCODE, SYMBOLCODE FROM TTDN_STOCKINFO GROUP BY SYMBOLCODE
        ) ISSIN ON A.TICKER = ISSIN.SYMBOLCODE

         WHERE  STOCKTYPE = 'W'
       AND  TRADINGDATE  = (SELECT  MAX(TRADINGDATE) FROM TTDN_STOCK  WHERE  STOCKTYPE = 'W' AND TICKER = A.TICKER )




         -- end 20220912 hungtd lay du lieu chung quyen
        UNION ALL
        --20230301 them dl tu ttdn_bond_info
         SELECT    a.ORGANCODE,  a.BONDISINCODE ISINCODE , BONDCODE TICKER ,  a.BONDNAME ORGANNAME ,
         a.OUTSTANDINGSHARE OUTSTANDINGSHARE , a.OUTSTANDINGSHARE  ISSUESHARE ,
        a.ISSUEDATE LISTINGDATE  ,a.COMGROUPCODE COMGROUPCODE  ,   ORGANSHORTNAME  , BONDTYPECODE  STOCK_TYPE,
        0 CKPS FROM   ttdn_bond_info a LEFT  join ttdn_organization b on a.organcode = b.organcode
         WHERE  BONDCODE IS NOT NULL



         )
        WHERE ticker NOT IN (SELECT symbol FROM securities);


     V_ISSUERID NUMBER(15);
     V_MARKETID_OTCV_MARKET_CODE NUMBER (15) := 10000;
     V_SECID NUMBER ;
     V_comgroupcode VARCHAR2(20);
     V_STR_MARKET VARCHAR2(20);
     V_MARKETID VARCHAR2 (20);
     V_MARKETID_OTC VARCHAR2 (20);
     --2022.09.07
     V_EXIST   NUMBER :=0;
     V_TYPE    VARCHAR2 (3);
     V_STOCKTYPE    VARCHAR2 (20);
     V_SECTYPE    VARCHAR2 (20);

     V_EXIST_ISS NUMBER :=0;
     V_ISSUER_CKPS_ID NUMBER := '116507';
     V_COUNT NUMBER;
     V_TPCP_CB_MARKET_ID VARCHAR2(10);
     V_PARVALUE NUMBER;
     V_STOCK_OR_BOND VARCHAR2(10);
     V_EXPIREDATE DATE;
     V_VSD_DESPOSIT VARCHAR2(1)  DEFAULT 'Y';
     V_ISNCODE VARCHAR2(50);
     V_BOND_COMGROUPCODE VARCHAR2(50);


   BEGIN

   PKG_LOG.LOGMSG('proc_syndata_for_securities');

      SELECT  MARKET_ID INTO V_TPCP_CB_MARKET_ID FROM MARKETS A WHERE  MARKET_CODE = 'TPCP_CB';


       FOR recSec IN newSecirities LOOP
       V_BOND_COMGROUPCODE := '';

        V_STOCK_OR_BOND := 'S';
            --2022.09.07
            --2022.09.08 SANGDD THEM DK VS CAC CHUNG KHOAN CO SO MOI CO ISSUER CON CK PHAI SINH THI KO CO

            IF( recSec.STOCK_TYPE IN ('UN', 'BOVGB', 'CORPB', 'CVB','GOVB','OTHER', 'MUNIB', 'W' )) THEN

                SELECT COUNT(1) INTO V_EXIST_ISS FROM ISSUERS WHERE  shortname = recSec.organcode ;
                IF (V_EXIST_ISS =0) THEN

                    SELECT ISSUERS_SEQ.NEXTVAL INTO V_ISSUERID FROM DUAL;

                    INSERT INTO ISSUERS A (A.ISSUERID, A.ISSUERNAME, A.SHORTNAME, A.ADDRESS, A.TYPE, A.LOCATION,
                                    A.CREATED_BY, A.CREATED_DATE, a.NOTES, a.DELETED)
                    VALUES (V_ISSUERID, recSec.organname, recSec.organcode, 'FRO FIN', '00', 'N', 'sys', SYSDATE, 'SYNFIN', 0);

                ELSE
                    SELECT MAX( ISSUERID)   INTO V_ISSUERID FROM ISSUERS WHERE  SHORTNAME = RECSEC.ORGANCODE ;
                END IF;


                --lay marketcode ben tttd_stock
                BEGIN

                V_comgroupcode := UPPER( recSec.comgroupcode);
                IF V_comgroupcode = 'VNINDEX' THEN
                  V_STR_MARKET := 'HOSE'; -- TRONG BANG MARKET
                ELSIF  V_comgroupcode = 'HNXINDEX'  THEN
                    V_STR_MARKET := 'HNX'; -- TRONG BANG MARKET
                ELSIF  V_comgroupcode = 'UPCOMINDEX'  THEN
                    V_STR_MARKET := 'UPCOM'; -- TRONG BANG MARKET
                END IF;

                SELECT COUNT(0) INTO V_COUNT  FROM MARKETS  A WHERE A.MARKET_CODE = V_STR_MARKET;
                IF V_COUNT > 0 THEN
                   SELECT A.MARKET_ID INTO V_MARKETID FROM MARKETS  A WHERE A.MARKET_CODE = V_STR_MARKET;
                END IF;



                SELECT A.MARKET_ID INTO V_MARKETID_OTC FROM MARKETS  A WHERE A.MARKET_CODE = 'OTC';

                END ;

            ----2022.09.08 SANGDD THEM DK VS CAC CHUNG KHOAN CO SO MOI CO ISSUER CON CK PHAI S
            END IF;

                V_SECID:= securities_seq.NEXTVAL;

            --2022.09.07 get stocktype insert to securities
            BEGIN
                SELECT COUNT(1) INTO V_EXIST FROM  TTDN_Stock WHERE  ticker = recSec.ticker;
                IF(V_EXIST >0 ) THEN
                    SELECT stocktype  , TYPE    INTO V_STOCKTYPE ,V_TYPE  FROM TTDN_Stock a  WHERE ticker =recSec.ticker
                        AND tradingdate =( SELECT  MAX(tradingdate ) FROM    TTDN_Stock a  WHERE ticker = recSec.ticker );

                    IF(V_STOCKTYPE ='S' AND V_TYPE ='1') THEN
                        V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='ST' AND V_TYPE ='2') THEN
                         V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='W' AND V_TYPE ='4') THEN
                         V_SECTYPE:='141' ;
                    ELSIF (V_STOCKTYPE IN  ( 'U' , 'E') AND V_TYPE in('1', '2','3')) THEN
                         V_SECTYPE:='041' ;
                    ELSIF (V_STOCKTYPE ='MF' AND V_TYPE ='2') THEN
                         V_SECTYPE:='041' ;

                    --chua Ny
                    ELSIF (V_STOCKTYPE ='ST' AND V_TYPE ='3') THEN
                         V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='W' AND V_TYPE ='3') THEN
                         V_SECTYPE:='141' ;
                    ELSIF (V_STOCKTYPE ='FU' ) THEN
                         V_SECTYPE:='052' ;
                    ELSIF ( V_TYPE ='5') THEN
                         V_SECTYPE:='052' ;
                    ELSIF ( V_TYPE ='W') THEN
                        -- CHUNG QUYEN
                       V_SECTYPE:='142' ;
                    END IF;

                    -- KIEM TRA RIENG CHO CHUNG QUYEN

                --trai phieu
                ELSE

                V_STOCK_OR_BOND := 'B';


                    V_VSD_DESPOSIT := 'Y';
                   SELECT COUNT(1) INTO V_EXIST  FROM TTDN_BOND_INFO  WHERE  BONDCODE = RECSEC.TICKER;
                   IF(V_EXIST >0 ) THEN
                  -- PKG_LOG.LOGMSG('VAO BOND RECSEC.TICKER:' || RECSEC.TICKER);

                    SELECT MAX(BONDTYPECODE),  MAX(A.PARVALUE), MAX(A.MATURITYDATE), MAX(A.COMGROUPCODE)
                      INTO V_STOCKTYPE, V_PARVALUE, V_EXPIREDATE, V_BOND_COMGROUPCODE  FROM TTDN_BOND_INFO A  WHERE BONDCODE =RECSEC.TICKER ;
                     IF( V_STOCKTYPE  ='BOVGB') THEN
                        V_SECTYPE:='031';
                     ELSIF( V_STOCKTYPE  ='CORPB'  AND  RECSEC.COMGROUPCODE <> 'OTC') THEN
                       V_SECTYPE:='011';
                     ELSIF( V_STOCKTYPE  ='CORPB'  AND  RECSEC.COMGROUPCODE = 'OTC') THEN
                       V_SECTYPE:='012';
                     ELSIF( V_STOCKTYPE  ='CVB' AND  RECSEC.COMGROUPCODE <> 'OTC') THEN
                       V_SECTYPE:='021';
                     ELSIF( V_STOCKTYPE  ='CVB' AND  RECSEC.COMGROUPCODE = 'OTC') THEN
                       V_SECTYPE:='022';
                     ELSIF( V_STOCKTYPE  ='GOVB') THEN
                       V_SECTYPE:='031';
                     ELSIF( V_STOCKTYPE  ='OTHER') THEN
                       V_SECTYPE:='035';
                     ELSIF( V_STOCKTYPE  ='BILL') THEN
                       V_SECTYPE:='282';
                     ELSIF( V_STOCKTYPE  ='MUNIB') THEN
                       V_SECTYPE:='033';
                     ELSIF ( V_TYPE ='W') THEN
                        -- CHUNG QUYEN
                       V_SECTYPE:='142' ;
                     END IF;

                      IF  RECSEC.COMGROUPCODE = 'OTC' THEN
                        V_VSD_DESPOSIT := 'N';
                      ELSE
                         V_VSD_DESPOSIT := 'Y';
                      END IF;



                   END IF;
                END IF;

            EXCEPTION WHEN OTHERS  THEN
                V_STOCKTYPE:='00';
            END ;
            --end
            --Insert 1 thang securities
            PKG_LOG.LOGMSG('PROC_SYNDATA_FOR_SECURITIES SYMBOL = '|| recSec.ticker);
            SELECT COUNT(0) INTO V_COUNT FROM SECURITIES A WHERE A.SYMBOL = recSec.ticker;



            IF V_COUNT = 0 THEN

                    INSERT INTO SECURITIES A (
                        SECID, SYMBOL, NAME, TYPE, FORM,
                        PARVALUE,
                         ISSUERID ,
                         LISTEDQTTY,
                         MARKETID,
                        TYPEOFBOND, ISSUEDATE, TERMS, NOTES, CREATED_DATE, CCYCD, MONEY,
                        ALLOWT0, ALLOWT1T2, ISINCODE,
                        STATUS, DELETED, FUNDQTTY, ISSUEDQTTY, CIRCULATIONQTTY, STATEDCOUPON, FREQUENCY,
                        EXPIRE_CATYPE, BOND_SONGAYTINHLAI ,CREATEDATE_FIIN  ,CREATEBY_FIIN, depositedvsd,
                        A.EXPIRE_DATE, A.INDIVIDUAL_BONDS
                        )
                        VALUES (
                        V_SECID,  recSec.ticker, recSec.organname, NVL(V_SECTYPE,'001'), 'Q',
                         CASE WHEN V_STOCK_OR_BOND = 'B' THEN V_PARVALUE ELSE
                         CASE WHEN V_STOCKTYPE IN ('S', 'ST', 'U', 'E') THEN
                           10000   ELSE  V_PARVALUE END
                         END,

                        CASE WHEN recSec.CKPS IN (4, 5) THEN V_ISSUER_CKPS_ID ELSE  NVL( V_ISSUERID, 0) END ,

                         recSec.IssueShare,
                         CASE WHEN  V_STOCKTYPE  IN ('BOVGB','GOVB','MUNIB') THEN V_TPCP_CB_MARKET_ID ELSE  NVL( NVL(V_MARKETID, V_MARKETID_OTC) ,0 ) END ,
                          'F'  , recSec.ListingDate,NULL, 'FROM FIN', SYSDATE, '00', 'VND',
                        'N', 'N',recSec.isincode,
                        'A',0,0, recSec.IssueShare, recSec.outstandingshare,0, 0,
                          'A', 0 ,SYSDATE ,'SOURCE FIIN GROUP',  V_VSD_DESPOSIT,
                          V_EXPIREDATE, CASE WHEN  V_BOND_COMGROUPCODE = 'PCBOND' THEN 'Y' ELSE  '' END
                        );


                        -- 2022.07.27 GHI LOG VAO SECURITIES_TRANS
                       BEGIN
                        INSERT INTO SECURITIES_TRANS ( TRANID,
                            SECID, SYMBOL, NAME, TYPE, FORM, PARVALUE,  ISSUERID , LISTEDQTTY, MARKETID,
                            TYPEOFBOND, ISSUEDATE, TERMS, NOTES, CREATED_DATE, CCYCD, MONEY,
                            ALLOWT0, ALLOWT1T2, ISINCODE,
                            STATUS, DELETED, FUNDQTTY, ISSUEDQTTY, CIRCULATIONQTTY, STATEDCOUPON, FREQUENCY,
                            EXPIRE_CATYPE, BOND_SONGAYTINHLAI ,ORGANCODE , LASTDATE,
                             EXPIRE_DATE)
                        VALUES (
                            SEQ_SECURITES_TRANS.NEXTVAL , V_SECID,  RECSEC.TICKER, RECSEC.ORGANNAME, '00', 'Q', 0, NVL( V_ISSUERID, 0), RECSEC.ISSUESHARE,  NVL(NVL(V_MARKETID, V_MARKETID_OTC),0),
                             NULL, RECSEC.LISTINGDATE,NULL, 'DATA FROM FIIN GROUP', SYSDATE, '00', 'VND',
                            'N', 'N',RECSEC.ISINCODE,
                            'N',0,0, RECSEC.ISSUESHARE, RECSEC.OUTSTANDINGSHARE,0, 0, 'A', 0 ,recSec.organcode, SYSDATE,
                              V_EXPIREDATE
                            );
                       EXCEPTION WHEN OTHERS  THEN
                         PKG_LOG.LOGMSG('PROC_SYNDATA_FOR_SECURITIES TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                       END ;
                       -- 2022.07.27

                    COMMIT ;

            END IF;



       END LOOP;



       --UPDATE TU FIIN VE
       FOR P_CUR IN (
        SELECT * FROM V_FIIN_GET_DATA
       )

       LOOP
          V_STOCK_OR_BOND := 'S';
             --2022.09.07 get stocktype insert to securities
            BEGIN
                SELECT COUNT(1) INTO V_EXIST FROM  TTDN_Stock WHERE  ticker = P_CUR.ticker;
                IF(V_EXIST >0 ) THEN
                    SELECT stocktype  , TYPE  INTO V_STOCKTYPE ,V_TYPE   FROM TTDN_Stock a  WHERE ticker =P_CUR.ticker
                        AND tradingdate =( SELECT  MAX(tradingdate ) FROM    TTDN_Stock a  WHERE ticker = P_CUR.ticker );



                    IF(V_STOCKTYPE ='S' AND V_TYPE ='1') THEN
                   -- CO PHIEU, HOSE
                        V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='ST' AND V_TYPE ='2') THEN
                    -- CO PHIEU, HNX (2)
                         V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='W' AND V_TYPE ='4') THEN
                    --CHUNG QUYEN, HOSE
                         V_SECTYPE:='141' ;
                    ELSIF (V_STOCKTYPE IN  ( 'U' , 'E') AND V_TYPE in('1', '2','3')) THEN
                    -- CHUNG CHI QUY, HOSE(1), HNX(2), UPCOM(3)
                         V_SECTYPE:='041' ;
                    ELSIF (V_STOCKTYPE ='MF' AND V_TYPE ='2') THEN
                    -- CHUNG CHI QUY  HNX(2)
                         V_SECTYPE:='041' ;
                    --chua Ny
                    ELSIF (V_STOCKTYPE ='ST' AND V_TYPE ='3') THEN
                    -- CO PHIEU, UPCOM
                         V_SECTYPE:='001' ;
                    ELSIF (V_STOCKTYPE ='W' AND V_TYPE ='3') THEN
                    -- CHUNG QUYEN, UPCOM
                         V_SECTYPE:='141' ;
                    ELSIF (V_STOCKTYPE ='FU' ) THEN
                    -- PHAI SINH
                         V_SECTYPE:='052' ;
                    ELSIF ( V_TYPE ='5') THEN
                    -- PHAI SINH
                         V_SECTYPE:='052' ;
                    END IF;


                     IF P_CUR.TICKER = 'TD2333118' THEN
                      PKG_LOG.LOGMSG('TD2333118 stock: 1 V_SECTYPE :' || V_SECTYPE || ',V_STOCKTYPE:' || V_STOCKTYPE || ' P_CUR.TICKER:' ||  P_CUR.TICKER);
                    END IF;


                --trai phieu
                ELSE

                   V_STOCK_OR_BOND := 'B';

                   SELECT COUNT(0) INTO V_EXIST  FROM TTDN_BOND_INFO  WHERE  BONDCODE = P_CUR.TICKER;
                    IF P_CUR.TICKER = 'TD2333118' THEN
                      PKG_LOG.LOGMSG('TD2333118 stock: 1 V_SECTYPE :' || V_SECTYPE || ',V_STOCKTYPE:' || V_STOCKTYPE || ' P_CUR.TICKER:' ||  P_CUR.TICKER);
                    END IF;
                   IF(V_EXIST >0 ) THEN

                         IF P_CUR.TICKER = 'FUESSVFL' THEN
                          PKG_LOG.LOGMSG('FUESSVFL 333:V_SECTYPE :' || V_SECTYPE || ',V_STOCKTYPE:' || V_STOCKTYPE);
                         END IF;
                         SELECT MAX(BONDTYPECODE),  MAX(A.PARVALUE)  INTO V_STOCKTYPE, V_PARVALUE   FROM TTDN_BOND_INFO A  WHERE BONDCODE = P_CUR.TICKER ;

                         IF( V_STOCKTYPE  ='BOVGB') THEN
                            V_SECTYPE:='031';
                         ELSIF( V_STOCKTYPE  ='CORPB'  AND  P_CUR.COMGROUPCODE <> 'OTC') THEN
                           V_SECTYPE:='011';
                         ELSIF( V_STOCKTYPE  ='CORPB'  AND  P_CUR.COMGROUPCODE = 'OTC') THEN
                           V_SECTYPE:='012';
                         ELSIF( V_STOCKTYPE  ='CVB' AND  P_CUR.COMGROUPCODE <> 'OTC') THEN
                           V_SECTYPE:='021';
                         ELSIF( V_STOCKTYPE  ='CVB' AND  P_CUR.COMGROUPCODE = 'OTC') THEN
                           V_SECTYPE:='022';
                         ELSIF( V_STOCKTYPE  ='GOVB') THEN
                           V_SECTYPE:='031';
                         ELSIF( V_STOCKTYPE  ='OTHER') THEN
                           V_SECTYPE:='035';
                         ELSIF( V_STOCKTYPE  ='BILL') THEN
                           V_SECTYPE:='282';
                         ELSIF( V_STOCKTYPE  ='MUNIB') THEN
                           V_SECTYPE:='033';
                         ELSIF ( V_TYPE ='W') THEN
                            -- CHUNG QUYEN
                           V_SECTYPE:='142' ;
                         END IF;

                          IF  P_CUR.COMGROUPCODE = 'OTC' THEN
                            V_VSD_DESPOSIT := 'N';
                          ELSE
                             V_VSD_DESPOSIT := 'Y';
                          END IF;

                         IF P_CUR.TICKER = 'TD2333118' THEN
                          PKG_LOG.LOGMSG('TD2333118:V_SECTYPE :' || V_SECTYPE || ',V_STOCKTYPE:' || V_STOCKTYPE);
                        END IF;
                   ELSE
                   -- NEU CUNG KHONHG CO O BOND THI CHECK THEM
                          V_STOCK_OR_BOND := 'S';
                          SELECT COUNT(0) INTO V_EXIST  FROM TTDN_STOCKINFO  WHERE  TICKER  = P_CUR.TICKER;

                          IF V_EXIST > 0 THEN
                              SELECT MAX(TYPE), MAX(A.ISSUEPRICE), MAX(A.COMGROUPCODE)
                              INTO V_STOCKTYPE, V_PARVALUE, V_BOND_COMGROUPCODE FROM TTDN_STOCKINFO  A
                                WHERE  TICKER  = P_CUR.TICKER;

                                IF V_STOCKTYPE = 1 THEN
                                -- CHUNG QUYEN
                                   V_SECTYPE:='141' ;
                                ELSE
                                 -- PHAI SINH
                                    V_SECTYPE:='052' ;
                                END IF;
                                 -- PKG_LOG.LOGMSG('CK PHAI SINH: ' ||  P_CUR.TICKER || ',V_SECTYPE:' || V_SECTYPE);

                          END IF;
                   END IF;
                END IF;

            EXCEPTION WHEN OTHERS  THEN
                V_STOCKTYPE:='00';
                 --PKG_LOG.LOGMSG( ' TRACE: P_CUR.TICKER ' || P_CUR.TICKER ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
                  PKG_LOG.LOGMSG(' TRACE:P_CUR.TICKER' || P_CUR.TICKER  ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

            END ;

            --lay marketcode ben tttd_stock
            BEGIN
            --SELECT DISTINCT DECODE(TYPE,1,100005,2,100004,3,100006,100100) INTO V_MARKET_CODE FROM ttdn_stock WHERE ticker = recSec.ticker;

            --LINHPH 20220810 SECURITIES.MARKETID START

            V_comgroupcode := UPPER( P_CUR.comgroupcode);
            V_BOND_COMGROUPCODE := UPPER( P_CUR.comgroupcode);

            IF V_comgroupcode = 'VNINDEX' THEN
              V_STR_MARKET := 'HOSE'; -- TRONG BANG MARKET
            ELSIF  V_comgroupcode = 'HNXINDEX'  THEN
                V_STR_MARKET := 'HNX'; -- TRONG BANG MARKET
            ELSIF  V_comgroupcode = 'UPCOMINDEX'  THEN
                V_STR_MARKET := 'UPCOM'; -- TRONG BANG MARKET
            END IF;

             IF  V_STR_MARKET in (  'HOSE' , 'HNX', 'UPCOM') THEN
                V_VSD_DESPOSIT := 'Y';
              END IF;

             IF P_CUR.TICKER = 'TD2333118' THEN
                      PKG_LOG.LOGMSG('TD2333118 stock: 1 V_SECTYPE :' || V_SECTYPE || ',V_STOCKTYPE:' || V_STOCKTYPE || ' V_STR_MARKET:' ||  V_STR_MARKET);
                    END IF;
            select count(0) into v_count from   MARKETS  A WHERE A.MARKET_CODE = V_STR_MARKET;
            if v_count > 0 then
                SELECT A.MARKET_ID INTO V_MARKETID FROM MARKETS  A WHERE A.MARKET_CODE = V_STR_MARKET;
            end if;

            select count(0) into v_count from   MARKETS  A WHERE A.MARKET_CODE = 'OTC';
              if v_count > 0 then
                     SELECT A.MARKET_ID INTO V_MARKETID_OTC FROM MARKETS  A WHERE A.MARKET_CODE = 'OTC';
              end if;

            --LINHPH 20220810 SECURITIES.MARKETID END

             --EXCEPTION
                --WHEN OTHERS  THEN
                    --V_MARKET_CODE := 100100;
            END ;
            V_SECID:= securities_seq.NEXTVAL ;



            DECLARE
            V_COUNT NUMBER;
            V_ISSUERID_UPDATE NUMBER;
            V_COUNT_ISSUER NUMBER;
            BEGIN

                SELECT max( NVL(A.ISSUERID,0)) INTO V_ISSUERID_UPDATE FROM SECURITIES A WHERE A.SYMBOL =  P_CUR.TICKER AND A.DELETED = 0;
                SELECT COUNT(0) INTO V_COUNT_ISSUER FROM ISSUERS A WHERE A.ISSUERID = V_ISSUERID_UPDATE AND A.DELETED = 0;
                 IF V_ISSUERID_UPDATE = 0 OR V_COUNT_ISSUER = 0 THEN

                            SELECT COUNT(1) INTO V_EXIST_ISS FROM ISSUERS WHERE  shortname = P_CUR.organcode ;--ORGANSHORTNAME
                            IF (V_EXIST_ISS =0) THEN

                                SELECT ISSUERS_SEQ.NEXTVAL INTO V_ISSUERID FROM DUAL;

                                INSERT INTO ISSUERS A (A.ISSUERID, A.ISSUERNAME, A.SHORTNAME, A.ADDRESS, A.TYPE, A.LOCATION,
                                                A.CREATED_BY, A.CREATED_DATE, a.NOTES, a.DELETED)
                                VALUES (V_ISSUERID, P_CUR.organname, P_CUR.organcode, 'FRO FIN', '00', 'N', 'sys', SYSDATE, 'SYNFIN', 0);

                            ELSE
                                SELECT MAX( ISSUERID)   INTO V_ISSUERID_UPDATE FROM ISSUERS WHERE  SHORTNAME = P_CUR.ORGANCODE ;
                            END IF;

                             --End 2022.09.07
                                 UPDATE  SECURITIES A SET A.ISSUERID =   V_ISSUERID_UPDATE
                                   WHERE   SYMBOL = P_CUR.TICKER;
                           END IF;



                   EXCEPTION
                      WHEN OTHERS  THEN
                      PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
              END;


            BEGIN
               IF P_CUR.TICKER = 'TD2328098' THEN
               PKG_LOG.LOGMSG('BOND TD2328098:V_BOND_COMGROUPCODE:' || V_BOND_COMGROUPCODE );
               END IF;
                  UPDATE  SECURITIES A SET DELETED =0 , LASTDATE_FIIN = SYSDATE, LASTBY_FIIN = 'UPDATE FROM FIIN GROUP',NAME = P_CUR.ORGANNAME,
                     --MARKETID = NVL(V_MARKETID, V_MARKETID_OTC),
                      MARKETID = CASE WHEN  V_STOCKTYPE  IN ( 'BOVGB','GOVB','MUNIB') THEN V_TPCP_CB_MARKET_ID ELSE  NVL( NVL(V_MARKETID, V_MARKETID_OTC) ,0 ) END ,
                      CIRCULATIONQTTY  = P_CUR.OUTSTANDINGSHARE ,
                      PARVALUE = CASE WHEN V_STOCK_OR_BOND = 'B' THEN V_PARVALUE ELSE
                                     CASE WHEN V_STOCKTYPE IN ('S', 'ST', 'U', 'E') THEN
                                           10000   ELSE  V_PARVALUE
                                     END
                             END,
                      A.DEPOSITEDVSD =  V_VSD_DESPOSIT,
                      A.ISINCODE = CASE WHEN  P_CUR.ISINCODE IS NOT NULL THEN P_CUR.ISINCODE ELSE  A.ISINCODE END,
                      TYPE = V_SECTYPE,
                      TYPEOFBOND = 'F',
                      A.ccycd = '00',
                      A.INDIVIDUAL_BONDS =  CASE WHEN  V_BOND_COMGROUPCODE = 'PCBOND' THEN 'Y' ELSE  '' END
                       WHERE   SYMBOL = P_CUR.TICKER;
            EXCEPTION
                      WHEN OTHERS  THEN
                      PKG_LOG.LOGMSG(' P_CUR.TICKER: || ' ||  P_CUR.TICKER || ' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

            end;
            --End 2022.09.07

             /*UPDATE  SECURITIES_TRANS  SET DELETED =0 , NAME = P_CUR.ORGANNAME, MARKETID = NVL(V_MARKETID, V_MARKETID_OTC),
             CIRCULATIONQTTY  = P_CUR.OUTSTANDINGSHARE WHERE   SYMBOL = P_CUR.TICKER;*/

            -- UPDATE  ISSUERS  SET DELETED =0, ISSUERNAME = P_CUR.ORGANNAME/*, SHORTNAME = P_CUR.organshortname*/  WHERE SHORTNAME = P_CUR.TICKER;
       END LOOP;


    /*
    20230302 DA XU LY PARVALUE BEN TREN
      FOR P_CUR IN (
       SELECT TTDN_STOCK.PARVALUE ,TTDN_STOCK.TICKER FROM TTDN_STOCK    INNER JOIN securities ON  TTDN_STOCK.TICKER = securities.SYMBOL

       )

       LOOP
             UPDATE  SECURITIES  SET DELETED =0 , PARVALUE = CASE  WHEN NVL( P_CUR.PARVALUE,0) = 0 THEN PARVALUE ELSE  P_CUR.PARVALUE END  WHERE   SYMBOL = P_CUR.TICKER;
       END LOOP;*/




        --20240606_LinhPH_Comment câu lệnh update SECURITIES_INFO vì bên dưới đã update
       /*FOR P_CUR IN (
       SELECT TTDN_STOCK.TICKER,  TTDN_STOCK.ReferencePrice, TTDN_STOCK.ceilingprice, TTDN_STOCK.floorprice, TTDN_STOCK.AveragePrice, TTDN_STOCK.closeprice, TTDN_STOCK.totalvolume, TTDN_STOCK.totalvalue
       FROM TTDN_STOCK    INNER JOIN SECURITIES_INFO ON  TTDN_STOCK.TICKER = SECURITIES_INFO.SYMBOL
       --WHERE ticker   IN (SELECT symbol FROM securities A WHERE  NVL(A.deleted,0) =1 )
       )
       LOOP
             UPDATE  SECURITIES_INFO  SET --CLOSEPRICE = P_CUR.CLOSEPRICE,
            basicprice = P_CUR.ReferencePrice , ceilingprice = P_CUR.ceilingprice, floorprice = P_CUR.floorprice ,
            avgprice =P_CUR.AveragePrice, closeprice = P_CUR.closeprice, totalvolume = P_CUR.totalvolume, totalvalue = P_CUR.totalvalue
          --  ReferencePrice, ceilingprice, floorprice, AveragePrice, closeprice, totalvolume, totalvalue

              WHERE   SYMBOL = P_CUR.TICKER;
       END LOOP;*/
/*
    20230302 DA XU LY PARVALUE BEN TREN
      FOR P_CUR IN (
       SELECT TTDN_BOND_INFO.PARVALUE ,TTDN_BOND_INFO.ORGANCODE FROM TTDN_BOND_INFO    INNER JOIN securities ON  TTDN_BOND_INFO.ORGANCODE = securities.SYMBOL

       )

       LOOP
             UPDATE  SECURITIES  SET DELETED =0 , PARVALUE = CASE  WHEN NVL( P_CUR.PARVALUE,0) = 0 THEN PARVALUE ELSE  P_CUR.PARVALUE END WHERE   SYMBOL = P_CUR.ORGANCODE;
       END LOOP;

*/

        FOR P_CUR IN (
       SELECT organcode,isincode,ticker,organname,outstandingshare,IssueShare,ListingDate,comgroupcode,organshortname
       FROM ttdn_organization INNER JOIN ISSUERS ON  ttdn_organization.ORGANCODE = ISSUERS.SHORTNAME WHERE SHORTNAME <> NULL
       )

       LOOP
             -- UPDATE  ISSUERS  SET DELETED =0, ISSUERNAME = P_CUR.ORGANNAME/*, SHORTNAME = P_CUR.organshortname*/  WHERE SHORTNAME = P_CUR.TICKER;
             --2022.09.07[SANGDD] SUA THEO YC CUA QUE ANH
             UPDATE  ISSUERS  SET DELETED =0, ISSUERNAME = P_CUR.ORGANNAME   WHERE SHORTNAME = P_CUR.ORGANCODE;
       END LOOP;



   EXCEPTION
      WHEN OTHERS  THEN
           ROLLBACK;
         PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
            RAISE;
   END;

   PROCEDURE proc_syndata_secinfo
   IS
        V_SYSDATE DATE;
   BEGIN
   SELECT F_BUSDATE INTO V_SYSDATE FROM DUAL;
       --LinhPH_Xử lý insert dữ liệu từ bảng TTDN_STOCK vào SECURITIES_INFO
       BEGIN
       MERGE INTO securities_info M
       USING (
        SELECT DISTINCT * FROM
            (SELECT DISTINCT s.secid,OrganCode,Ticker AS symbol,TradingDate AS TXDATE,StockType,CeilingPrice,FloorPrice,ReferencePrice AS BASICPRICE,ReferenceDate,
                    OpenPrice,ClosePrice,MatchPrice AS CURRPRICE,PriceChange,PercentPriceChange,HighestPrice,LowestPrice,AveragePrice AS AVGPRICE,
                    MatchVolume,MatchValue,DealVolume,DealValue,TotalMatchVolume,TotalMatchValue,TotalDealVolume,
                    TotalDealValue,TotalVolume,TotalValue,ForeignBuyValueMatched,ForeignBuyVolumeMatched,
                    ForeignSellValueMatched,ForeignSellVolumeMatched,ForeignBuyValueDeal,ForeignBuyVolumeDeal,
                    ForeignSellValueDeal,ForeignSellVolumeDeal,ForeignBuyValueTotal,ForeignBuyVolumeTotal,
                    ForeignSellValueTotal,ForeignSellVolumeTotal,ForeignTotalRoom,ForeignCurrentRoom,a.ParValue,
                    Suspension,Delist,HaltResumeFlag,Split,Benefit,Meeting,Notice,a.IssueDate,INav,IIndex,
                    TotalTrade,TotalBuyTrade,TotalBuyTradeVolume,TotalSellTrade,TotalSellTradeVolume,ReferencePriceAdjusted,
                    OpenPriceAdjusted,ClosePriceAdjusted,PriceChangeAdjusted,PercentPriceChangeAdjusted,
                    HighestPriceAdjusted,LowestPriceAdjusted,RateAdjusted,a.Status,CreateDate,UpdateDate,
                    ShareIssue,DealPrice,TotalMatchVolumeEven,TotalMatchValueEven,SecurityTradingStatus,
                    ListingStatus,BestBidPrice,BestBidVolume,BestOfferPrice,BestOfferVolume,PriorOpenPrice,
                    PriorClosePrice,TotalListingVolume,ReferenceStatus,CurrentPrice,CurrentVolume,PriorPrice,
                    TotalBuyTradingVolume,BuyCount,TotalBuyTradingValue,TotalSellTradingVolume,SellCount,
                    TotalSellTradingValue,TotalBidQtty_OD,TotalOfferQtty_OD,MaturityDate,CouponRate,BoardCode,IndexCode,
                    RANK() OVER (PARTITION BY a.ticker ORDER BY a.updatedate DESC ,a.TradingDate DESC) r
                    FROM TTDN_STOCK a
                    --join securitis
                    LEFT JOIN securities s ON a.ticker = s.symbol
                    WHERE a.tradingdate = V_SYSDATE AND a.STATUS = '1'
            ) WHERE r = 1
          ) SRC
        ON (M.symbol = SRC.symbol)
            WHEN MATCHED THEN UPDATE SET
                M.TXDATE = SRC.TXDATE,
                M.CEILINGPRICE = SRC.CEILINGPRICE,
                M.FLOORPRICE = SRC.FLOORPRICE,
                M.BASICPRICE = SRC.BASICPRICE,
                M.OPENPRICE = SRC.OPENPRICE,
                M.CLOSEPRICE = SRC.CLOSEPRICE,
                M.CURRPRICE = SRC.CURRPRICE,
                M.PriceChange = SRC.PriceChange,
                M.PercentPriceChange = SRC.PercentPriceChange,
                M.HighestPrice = SRC.HighestPrice,
                M.LowestPrice = SRC.LowestPrice,
                M.AVGPRICE = SRC.AVGPRICE,
                M.MatchVolume = SRC.MatchVolume,
                M.MatchValue = SRC.MatchValue,
                M.DealVolume = SRC.DealVolume,
                M.DealValue = SRC.DealValue,
                M.TotalMatchVolume = SRC.TotalMatchVolume,
                M.TotalMatchValue = SRC.TotalMatchValue,
                M.TotalDealVolume = SRC.TotalDealVolume,
                M.TotalDealValue = SRC.TotalDealValue,
                M.TotalVolume = SRC.TotalVolume,
                M.TotalValue = SRC.TotalValue,
                M.ForeignBuyValueMatched = SRC.ForeignBuyValueMatched,
                M.ForeignBuyVolumeMatched = SRC.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched = SRC.ForeignSellValueMatched,
                M.ForeignSellVolumeMatched = SRC.ForeignSellVolumeMatched,
                M.ForeignBuyValueDeal = SRC.ForeignBuyValueDeal,
                M.ForeignBuyVolumeDeal = SRC.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal = SRC.ForeignSellValueDeal,
                M.ForeignSellVolumeDeal = SRC.ForeignSellVolumeDeal,
                M.ForeignBuyValueTotal = SRC.ForeignBuyValueTotal,
                M.ForeignBuyVolumeTotal = SRC.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal = SRC.ForeignSellValueTotal,
                M.ForeignSellVolumeTotal = SRC.ForeignSellVolumeTotal,
                M.ForeignTotalRoom = SRC.ForeignTotalRoom,
                M.ForeignCurrentRoom = SRC.ForeignCurrentRoom,
                M.Parvalue = SRC.Parvalue,
                M.Suspension = SRC.Suspension,
                M.Delist = SRC.Delist,
                M.HaltResumeFlag = SRC.HaltResumeFlag,
                M.Split = SRC.Split,
                M.Benefit = SRC.Benefit,
                M.Meeting = SRC.Meeting,
                M.Notice = SRC.Notice,
                M.IssueDate = SRC.IssueDate,
                M.INav = SRC.INav,
                M.IIndex = SRC.IIndex,
                M.TotalTrade = SRC.TotalTrade,
                M.TotalBuyTrade = SRC.TotalBuyTrade,
                M.TotalBuyTradeVolume = SRC.TotalBuyTradeVolume,
                M.TotalSellTrade = SRC.TotalSellTrade,
                M.TotalSellTradeVolume = SRC.TotalSellTradeVolume,
                M.ReferencePriceAdjusted = SRC.ReferencePriceAdjusted,
                M.OpenPriceAdjusted = SRC.OpenPriceAdjusted,
                M.ClosePriceAdjusted = SRC.ClosePriceAdjusted,
                M.PriceChangeAdjusted = SRC.PriceChangeAdjusted,
                M.PercentPriceChangeAdjusted = SRC.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted = SRC.HighestPriceAdjusted,
                M.LowestPriceAdjusted = SRC.LowestPriceAdjusted,
                M.RateAdjusted = SRC.RateAdjusted,
                --M.Status = SRC.Status,
                M.UpdateDate = SRC.UpdateDate,
                M.ShareIssue = SRC.ShareIssue,
                M.DealPrice = SRC.DealPrice,
                M.TotalMatchVolumeEven = SRC.TotalMatchVolumeEven,
                M.TotalMatchValueEven = SRC.TotalMatchValueEven,
                M.SecurityTradingStatus = SRC.SecurityTradingStatus,
                M.ListingStatus = SRC.ListingStatus,
                M.BestBidPrice = SRC.BestBidPrice,
                M.BestBidVolume = SRC.BestBidVolume,
                M.BestOfferPrice = SRC.BestOfferPrice,
                M.BestOfferVolume = SRC.BestOfferVolume,
                M.PriorOpenPrice = SRC.PriorOpenPrice,
                M.PriorClosePrice = SRC.PriorClosePrice,
                M.TotalListingVolume = SRC.TotalListingVolume,
                M.ReferenceStatus = SRC.ReferenceStatus,
                M.CurrentPrice = SRC.CurrentPrice,
                M.CurrentVolume = SRC.CurrentVolume,
                M.PriorPrice = SRC.PriorPrice,
                M.TotalBuyTradingVolume = SRC.TotalBuyTradingVolume,
                M.BuyCount = SRC.BuyCount,
                M.TotalBuyTradingValue = SRC.TotalBuyTradingValue,
                M.TotalSellTradingVolume = SRC.TotalSellTradingVolume,
                M.SellCount = SRC.SellCount,
                M.TotalSellTradingValue = SRC.TotalSellTradingValue,
                M.TotalBidQtty_OD = SRC.TotalBidQtty_OD,
                M.TotalOfferQtty_OD = SRC.TotalOfferQtty_OD,
                M.MaturityDate = SRC.MaturityDate,
                M.CouponRate = SRC.CouponRate,
                M.BoardCode = SRC.BoardCode,
                M.IndexCode = SRC.IndexCode,
                M.LASTDATE_FIIN = SYSDATE ,
                M.LASTBY_FIIN   ='UPDATE FROM FIIN GROUP'
        WHEN NOT MATCHED THEN
            INSERT (M.secid,M.SYMBOL,M.TXDATE,M.CeilingPrice,M.FloorPrice,M.BASICPRICE,
                M.OpenPrice,M.ClosePrice,M.CURRPRICE,M.PriceChange,M.PercentPriceChange,M.HighestPrice,M.LowestPrice,M.AVGPRICE,
                M.MatchVolume,M.MatchValue,M.DealVolume,M.DealValue,M.TotalMatchVolume,M.TotalMatchValue,M.TotalDealVolume,
                M.TotalDealValue,M.TotalVolume,M.TotalValue,M.ForeignBuyValueMatched,M.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched,M.ForeignSellVolumeMatched,M.ForeignBuyValueDeal,M.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal,M.ForeignSellVolumeDeal,M.ForeignBuyValueTotal,M.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal,M.ForeignSellVolumeTotal,M.ForeignTotalRoom,M.ForeignCurrentRoom,M.ParValue,
                M.Suspension,M.Delist,M.HaltResumeFlag,M.Split,M.Benefit,M.Meeting,M.Notice,M.IssueDate,M.INav,M.IIndex,
                M.TotalTrade,M.TotalBuyTrade,M.TotalBuyTradeVolume,M.TotalSellTrade,M.TotalSellTradeVolume,M.ReferencePriceAdjusted,
                M.OpenPriceAdjusted,M.ClosePriceAdjusted,M.PriceChangeAdjusted,M.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted,M.LowestPriceAdjusted,M.RateAdjusted,M.Status,M.UpdateDate,
                M.ShareIssue,M.DealPrice,M.TotalMatchVolumeEven,M.TotalMatchValueEven,M.SecurityTradingStatus,
                M.ListingStatus,M.BestBidPrice,M.BestBidVolume,M.BestOfferPrice,M.BestOfferVolume,M.PriorOpenPrice,
                M.PriorClosePrice,M.TotalListingVolume,M.ReferenceStatus,M.CurrentPrice,M.CurrentVolume,M.PriorPrice,
                M.TotalBuyTradingVolume,M.BuyCount,M.TotalBuyTradingValue,M.TotalSellTradingVolume,M.SellCount,
                M.TotalSellTradingValue,M.TotalBidQtty_OD,M.TotalOfferQtty_OD,M.MaturityDate,M.CouponRate,M.BoardCode,M.IndexCode, M.CREATEDATE_FIIN,M.CREATEBY_FIIN)
            VALUES (SRC.secid,SRC.SYMBOL,SRC.TXDATE,SRC.CeilingPrice,SRC.FloorPrice,SRC.BASICPRICE,
                SRC.OpenPrice,SRC.ClosePrice,SRC.CURRPRICE,SRC.PriceChange,SRC.PercentPriceChange,SRC.HighestPrice,SRC.LowestPrice,SRC.AVGPRICE,SRC.
                MatchVolume,SRC.MatchValue,SRC.DealVolume,SRC.DealValue,SRC.TotalMatchVolume,SRC.TotalMatchValue,SRC.TotalDealVolume,
                SRC.TotalDealValue,SRC.TotalVolume,SRC.TotalValue,SRC.ForeignBuyValueMatched,SRC.ForeignBuyVolumeMatched,
                SRC.ForeignSellValueMatched,SRC.ForeignSellVolumeMatched,SRC.ForeignBuyValueDeal,SRC.ForeignBuyVolumeDeal,
                SRC.ForeignSellValueDeal,SRC.ForeignSellVolumeDeal,SRC.ForeignBuyValueTotal,SRC.ForeignBuyVolumeTotal,
                SRC.ForeignSellValueTotal,SRC.ForeignSellVolumeTotal,SRC.ForeignTotalRoom,SRC.ForeignCurrentRoom,SRC.ParValue,
                SRC.Suspension,SRC.Delist,SRC.HaltResumeFlag,SRC.Split,SRC.Benefit,SRC.Meeting,SRC.Notice,SRC.IssueDate,SRC.INav,SRC.IIndex,
                SRC.TotalTrade,SRC.TotalBuyTrade,SRC.TotalBuyTradeVolume,SRC.TotalSellTrade,SRC.TotalSellTradeVolume,SRC.ReferencePriceAdjusted,
                SRC.OpenPriceAdjusted,SRC.ClosePriceAdjusted,SRC.PriceChangeAdjusted,SRC.PercentPriceChangeAdjusted,
                SRC.HighestPriceAdjusted,SRC.LowestPriceAdjusted,SRC.RateAdjusted,'N' /*SRC.Status*/,SRC.UpdateDate,
                SRC.ShareIssue,SRC.DealPrice,SRC.TotalMatchVolumeEven,SRC.TotalMatchValueEven,SRC.SecurityTradingStatus,
                SRC.ListingStatus,SRC.BestBidPrice,SRC.BestBidVolume,SRC.BestOfferPrice,SRC.BestOfferVolume,SRC.PriorOpenPrice,
                SRC.PriorClosePrice,SRC.TotalListingVolume,SRC.ReferenceStatus,SRC.CurrentPrice,SRC.CurrentVolume,SRC.PriorPrice,
                SRC.TotalBuyTradingVolume,SRC.BuyCount,SRC.TotalBuyTradingValue,SRC.TotalSellTradingVolume,SRC.SellCount,
                SRC.TotalSellTradingValue,SRC.TotalBidQtty_OD,SRC.TotalOfferQtty_OD,SRC.MaturityDate,SRC.CouponRate,SRC.BoardCode,SRC.IndexCode,SYSDATE,'SOURCE FIIN GROUP') ;

       COMMIT ;

       EXCEPTION
          WHEN OTHERS  THEN
               ROLLBACK;
              PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
               COMMIT ;
               RAISE;
       END;

       --LinhPH_Thêm xử lý insert dữ liệu từ bảng TTDN_BOND_TRADING vào SECURITIES_INFO
       BEGIN
       MERGE INTO securities_info M
       USING (
        SELECT DISTINCT * FROM
            (SELECT DISTINCT s.secid,b.organcode,b.bondcode AS symbol,a.tradingdate AS TXDATE,b.BONDTYPECODE AS StockType,
                a.HIGHESTPRICE  CeilingPrice,a.LOWESTPRICE FloorPrice,a.QUOTEPRICE  BASICPRICE,'' ReferenceDate,
                a.openprice,a.closeprice,a.matchprice AS CURRPRICE,'' PriceChange,'' PercentPriceChange,
                a.highestprice,a.lowestprice,'' AVGPRICE,
                a.totalmatchvolume MatchVolume,a.totalmatchvalue MatchValue,'' DealVolume,'' DealValue,a.TotalMatchVolume,a.TotalMatchValue,'' TotalDealVolume,
                '' TotalDealValue,a.totalvolume,a.totalvalue,'' ForeignBuyValueMatched,'' ForeignBuyVolumeMatched,
                '' ForeignSellValueMatched,'' ForeignSellVolumeMatched,'' ForeignBuyValueDeal,'' ForeignBuyVolumeDeal,
                '' ForeignSellValueDeal,'' ForeignSellVolumeDeal,a.ForeignBuyValueTotal,a.ForeignBuyVolumeTotal,
                a.ForeignSellValueTotal,a.ForeignSellVolumeTotal,'' ForeignTotalRoom,'' ForeignCurrentRoom,b.parvalue,
                '' Suspension,'' Delist,'' HaltResumeFlag,'' Split,'' Benefit,'' Meeting,'' Notice,b.IssueDate,'' INav,'' IIndex,
                '' TotalTrade,'' TotalBuyTrade,'' TotalBuyTradeVolume,'' TotalSellTrade,'' TotalSellTradeVolume,'' ReferencePriceAdjusted,
                '' OpenPriceAdjusted,'' ClosePriceAdjusted,'' PriceChangeAdjusted,'' PercentPriceChangeAdjusted,
                '' HighestPriceAdjusted,'' LowestPriceAdjusted,'' RateAdjusted,a.status,a.CreateDate,a.UpdateDate,
                '' ShareIssue,'' DealPrice,'' TotalMatchVolumeEven,'' TotalMatchValueEven,'' SecurityTradingStatus,
                '' ListingStatus,'' BestBidPrice,'' BestBidVolume,'' BestOfferPrice,'' BestOfferVolume,'' PriorOpenPrice,
                '' PriorClosePrice,b.outstandingshare as TotalListingVolume,'' ReferenceStatus,'' CurrentPrice,'' CurrentVolume,'' PriorPrice,
                '' TotalBuyTradingVolume,'' BuyCount,'' TotalBuyTradingValue,'' TotalSellTradingVolume,'' SellCount,
                '' TotalSellTradingValue,'' TotalBidQtty_OD,'' TotalOfferQtty_OD,b.maturitydate,b.coupon CouponRate,'' BoardCode,'' IndexCode,
                RANK() OVER (PARTITION BY b.bondcode ORDER BY b.updatedate DESC ,b.createdate DESC) r
                FROM ttdn_bond_trading a
                JOIN ttdn_bond_info b on a.bondid = b.bondid --join ttdn_bond_info de lay ma bond
                LEFT JOIN securities s ON b.bondcode = s.symbol        --join securitis
                WHERE a.tradingdate = V_SYSDATE AND a.STATUS = '1'
            ) WHERE r = 1
          ) SRC
        ON (M.symbol = SRC.symbol)
            WHEN MATCHED THEN UPDATE SET
                M.TXDATE = SRC.TXDATE,
                M.CEILINGPRICE = SRC.CEILINGPRICE,
                M.FLOORPRICE = SRC.FLOORPRICE,
                M.BASICPRICE = SRC.BASICPRICE,
                M.OPENPRICE = SRC.OPENPRICE,
                M.CLOSEPRICE = SRC.CLOSEPRICE,
                M.CURRPRICE = SRC.CURRPRICE,
                M.PriceChange = SRC.PriceChange,
                M.PercentPriceChange = SRC.PercentPriceChange,
                M.HighestPrice = SRC.HighestPrice,
                M.LowestPrice = SRC.LowestPrice,
                M.AVGPRICE = SRC.AVGPRICE,
                M.MatchVolume = SRC.MatchVolume,
                M.MatchValue = SRC.MatchValue,
                M.DealVolume = SRC.DealVolume,
                M.DealValue = SRC.DealValue,
                M.TotalMatchVolume = SRC.TotalMatchVolume,
                M.TotalMatchValue = SRC.TotalMatchValue,
                M.TotalDealVolume = SRC.TotalDealVolume,
                M.TotalDealValue = SRC.TotalDealValue,
                M.TotalVolume = SRC.TotalVolume,
                M.TotalValue = SRC.TotalValue,
                M.ForeignBuyValueMatched = SRC.ForeignBuyValueMatched,
                M.ForeignBuyVolumeMatched = SRC.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched = SRC.ForeignSellValueMatched,
                M.ForeignSellVolumeMatched = SRC.ForeignSellVolumeMatched,
                M.ForeignBuyValueDeal = SRC.ForeignBuyValueDeal,
                M.ForeignBuyVolumeDeal = SRC.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal = SRC.ForeignSellValueDeal,
                M.ForeignSellVolumeDeal = SRC.ForeignSellVolumeDeal,
                M.ForeignBuyValueTotal = SRC.ForeignBuyValueTotal,
                M.ForeignBuyVolumeTotal = SRC.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal = SRC.ForeignSellValueTotal,
                M.ForeignSellVolumeTotal = SRC.ForeignSellVolumeTotal,
                M.ForeignTotalRoom = SRC.ForeignTotalRoom,
                M.ForeignCurrentRoom = SRC.ForeignCurrentRoom,
                M.Parvalue = SRC.Parvalue,
                M.Suspension = SRC.Suspension,
                M.Delist = SRC.Delist,
                M.HaltResumeFlag = SRC.HaltResumeFlag,
                M.Split = SRC.Split,
                M.Benefit = SRC.Benefit,
                M.Meeting = SRC.Meeting,
                M.Notice = SRC.Notice,
                M.IssueDate = SRC.IssueDate,
                M.INav = SRC.INav,
                M.IIndex = SRC.IIndex,
                M.TotalTrade = SRC.TotalTrade,
                M.TotalBuyTrade = SRC.TotalBuyTrade,
                M.TotalBuyTradeVolume = SRC.TotalBuyTradeVolume,
                M.TotalSellTrade = SRC.TotalSellTrade,
                M.TotalSellTradeVolume = SRC.TotalSellTradeVolume,
                M.ReferencePriceAdjusted = SRC.ReferencePriceAdjusted,
                M.OpenPriceAdjusted = SRC.OpenPriceAdjusted,
                M.ClosePriceAdjusted = SRC.ClosePriceAdjusted,
                M.PriceChangeAdjusted = SRC.PriceChangeAdjusted,
                M.PercentPriceChangeAdjusted = SRC.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted = SRC.HighestPriceAdjusted,
                M.LowestPriceAdjusted = SRC.LowestPriceAdjusted,
                M.RateAdjusted = SRC.RateAdjusted,
                --M.Status = SRC.Status,
                M.UpdateDate = SRC.UpdateDate,
                M.ShareIssue = SRC.ShareIssue,
                M.DealPrice = SRC.DealPrice,
                M.TotalMatchVolumeEven = SRC.TotalMatchVolumeEven,
                M.TotalMatchValueEven = SRC.TotalMatchValueEven,
                M.SecurityTradingStatus = SRC.SecurityTradingStatus,
                M.ListingStatus = SRC.ListingStatus,
                M.BestBidPrice = SRC.BestBidPrice,
                M.BestBidVolume = SRC.BestBidVolume,
                M.BestOfferPrice = SRC.BestOfferPrice,
                M.BestOfferVolume = SRC.BestOfferVolume,
                M.PriorOpenPrice = SRC.PriorOpenPrice,
                M.PriorClosePrice = SRC.PriorClosePrice,
                M.TotalListingVolume = SRC.TotalListingVolume,
                M.ReferenceStatus = SRC.ReferenceStatus,
                M.CurrentPrice = SRC.CurrentPrice,
                M.CurrentVolume = SRC.CurrentVolume,
                M.PriorPrice = SRC.PriorPrice,
                M.TotalBuyTradingVolume = SRC.TotalBuyTradingVolume,
                M.BuyCount = SRC.BuyCount,
                M.TotalBuyTradingValue = SRC.TotalBuyTradingValue,
                M.TotalSellTradingVolume = SRC.TotalSellTradingVolume,
                M.SellCount = SRC.SellCount,
                M.TotalSellTradingValue = SRC.TotalSellTradingValue,
                M.TotalBidQtty_OD = SRC.TotalBidQtty_OD,
                M.TotalOfferQtty_OD = SRC.TotalOfferQtty_OD,
                M.MaturityDate = SRC.MaturityDate,
                M.CouponRate = SRC.CouponRate,
                M.BoardCode = SRC.BoardCode,
                M.IndexCode = SRC.IndexCode,
                M.LASTDATE_FIIN = SYSDATE ,
                M.LASTBY_FIIN   ='UPDATE FROM FIIN GROUP'


        WHEN NOT MATCHED THEN

            INSERT (M.secid,M.SYMBOL,M.TXDATE,M.CeilingPrice,M.FloorPrice,M.BASICPRICE,
                M.OpenPrice,M.ClosePrice,M.CURRPRICE,M.PriceChange,M.PercentPriceChange,M.HighestPrice,M.LowestPrice,M.AVGPRICE,
                M.MatchVolume,M.MatchValue,M.DealVolume,M.DealValue,M.TotalMatchVolume,M.TotalMatchValue,M.TotalDealVolume,
                M.TotalDealValue,M.TotalVolume,M.TotalValue,M.ForeignBuyValueMatched,M.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched,M.ForeignSellVolumeMatched,M.ForeignBuyValueDeal,M.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal,M.ForeignSellVolumeDeal,M.ForeignBuyValueTotal,M.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal,M.ForeignSellVolumeTotal,M.ForeignTotalRoom,M.ForeignCurrentRoom,M.ParValue,
                M.Suspension,M.Delist,M.HaltResumeFlag,M.Split,M.Benefit,M.Meeting,M.Notice,M.IssueDate,M.INav,M.IIndex,
                M.TotalTrade,M.TotalBuyTrade,M.TotalBuyTradeVolume,M.TotalSellTrade,M.TotalSellTradeVolume,M.ReferencePriceAdjusted,
                M.OpenPriceAdjusted,M.ClosePriceAdjusted,M.PriceChangeAdjusted,M.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted,M.LowestPriceAdjusted,M.RateAdjusted,M.Status,M.UpdateDate,
                M.ShareIssue,M.DealPrice,M.TotalMatchVolumeEven,M.TotalMatchValueEven,M.SecurityTradingStatus,
                M.ListingStatus,M.BestBidPrice,M.BestBidVolume,M.BestOfferPrice,M.BestOfferVolume,M.PriorOpenPrice,
                M.PriorClosePrice,M.TotalListingVolume,M.ReferenceStatus,M.CurrentPrice,M.CurrentVolume,M.PriorPrice,
                M.TotalBuyTradingVolume,M.BuyCount,M.TotalBuyTradingValue,M.TotalSellTradingVolume,M.SellCount,
                M.TotalSellTradingValue,M.TotalBidQtty_OD,M.TotalOfferQtty_OD,M.MaturityDate,M.CouponRate,M.BoardCode,M.IndexCode, M.CREATEDATE_FIIN,M.CREATEBY_FIIN)
            VALUES (SRC.secid,SRC.SYMBOL,SRC.TXDATE,SRC.CeilingPrice,SRC.FloorPrice,SRC.BASICPRICE,
                SRC.OpenPrice,SRC.ClosePrice,SRC.CURRPRICE,SRC.PriceChange,SRC.PercentPriceChange,SRC.HighestPrice,SRC.LowestPrice,SRC.AVGPRICE,SRC.
                MatchVolume,SRC.MatchValue,SRC.DealVolume,SRC.DealValue,SRC.TotalMatchVolume,SRC.TotalMatchValue,SRC.TotalDealVolume,
                SRC.TotalDealValue,SRC.TotalVolume,SRC.TotalValue,SRC.ForeignBuyValueMatched,SRC.ForeignBuyVolumeMatched,
                SRC.ForeignSellValueMatched,SRC.ForeignSellVolumeMatched,SRC.ForeignBuyValueDeal,SRC.ForeignBuyVolumeDeal,
                SRC.ForeignSellValueDeal,SRC.ForeignSellVolumeDeal,SRC.ForeignBuyValueTotal,SRC.ForeignBuyVolumeTotal,
                SRC.ForeignSellValueTotal,SRC.ForeignSellVolumeTotal,SRC.ForeignTotalRoom,SRC.ForeignCurrentRoom,SRC.ParValue,
                SRC.Suspension,SRC.Delist,SRC.HaltResumeFlag,SRC.Split,SRC.Benefit,SRC.Meeting,SRC.Notice,SRC.IssueDate,SRC.INav,SRC.IIndex,
                SRC.TotalTrade,SRC.TotalBuyTrade,SRC.TotalBuyTradeVolume,SRC.TotalSellTrade,SRC.TotalSellTradeVolume,SRC.ReferencePriceAdjusted,
                SRC.OpenPriceAdjusted,SRC.ClosePriceAdjusted,SRC.PriceChangeAdjusted,SRC.PercentPriceChangeAdjusted,
                SRC.HighestPriceAdjusted,SRC.LowestPriceAdjusted,SRC.RateAdjusted,'N' /*SRC.Status*/,SRC.UpdateDate,
                SRC.ShareIssue,SRC.DealPrice,SRC.TotalMatchVolumeEven,SRC.TotalMatchValueEven,SRC.SecurityTradingStatus,
                SRC.ListingStatus,SRC.BestBidPrice,SRC.BestBidVolume,SRC.BestOfferPrice,SRC.BestOfferVolume,SRC.PriorOpenPrice,
                SRC.PriorClosePrice,SRC.TotalListingVolume,SRC.ReferenceStatus,SRC.CurrentPrice,SRC.CurrentVolume,SRC.PriorPrice,
                SRC.TotalBuyTradingVolume,SRC.BuyCount,SRC.TotalBuyTradingValue,SRC.TotalSellTradingVolume,SRC.SellCount,
                SRC.TotalSellTradingValue,SRC.TotalBidQtty_OD,SRC.TotalOfferQtty_OD,SRC.MaturityDate,SRC.CouponRate,SRC.BoardCode,SRC.IndexCode,SYSDATE,'SOURCE FIIN GROUP') ;
PKG_LOG.LOGMSG(' MATCHED');
       COMMIT ;

       EXCEPTION
          WHEN OTHERS  THEN
               ROLLBACK;
              PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
               COMMIT ;
               RAISE;
       END;
   END ;

   PROCEDURE proc_syndata_secinfo_hist
   IS
        V_SYSDATE DATE;
        V_RETURN NUMBER;
   BEGIN
   SELECT F_BUSDATE INTO V_SYSDATE FROM DUAL;
       --LinhPH_Xử lý insert dữ liệu từ bảng TTDN_STOCK vào SECURITIES_INFO_HIST
       BEGIN
       MERGE INTO securities_info_hist M
       USING (
        SELECT DISTINCT * FROM
            (SELECT DISTINCT s.secid,OrganCode,Ticker AS symbol,TradingDate AS TXDATE,StockType,CeilingPrice,FloorPrice,ReferencePrice AS BASICPRICE,ReferenceDate,
                    OpenPrice,ClosePrice,MatchPrice AS CURRPRICE,PriceChange,PercentPriceChange,HighestPrice,LowestPrice,AveragePrice AS AVGPRICE,
                    MatchVolume,MatchValue,DealVolume,DealValue,TotalMatchVolume,TotalMatchValue,TotalDealVolume,
                    TotalDealValue,TotalVolume,TotalValue,ForeignBuyValueMatched,ForeignBuyVolumeMatched,
                    ForeignSellValueMatched,ForeignSellVolumeMatched,ForeignBuyValueDeal,ForeignBuyVolumeDeal,
                    ForeignSellValueDeal,ForeignSellVolumeDeal,ForeignBuyValueTotal,ForeignBuyVolumeTotal,
                    ForeignSellValueTotal,ForeignSellVolumeTotal,ForeignTotalRoom,ForeignCurrentRoom,a.ParValue,
                    Suspension,Delist,HaltResumeFlag,Split,Benefit,Meeting,Notice,a.IssueDate,INav,IIndex,
                    TotalTrade,TotalBuyTrade,TotalBuyTradeVolume,TotalSellTrade,TotalSellTradeVolume,ReferencePriceAdjusted,
                    OpenPriceAdjusted,ClosePriceAdjusted,PriceChangeAdjusted,PercentPriceChangeAdjusted,
                    HighestPriceAdjusted,LowestPriceAdjusted,RateAdjusted,a.Status,CreateDate,UpdateDate,
                    ShareIssue,DealPrice,TotalMatchVolumeEven,TotalMatchValueEven,SecurityTradingStatus,
                    ListingStatus,BestBidPrice,BestBidVolume,BestOfferPrice,BestOfferVolume,PriorOpenPrice,
                    PriorClosePrice,TotalListingVolume,ReferenceStatus,CurrentPrice,CurrentVolume,PriorPrice,
                    TotalBuyTradingVolume,BuyCount,TotalBuyTradingValue,TotalSellTradingVolume,SellCount,
                    TotalSellTradingValue,TotalBidQtty_OD,TotalOfferQtty_OD,MaturityDate,CouponRate,BoardCode,IndexCode,
                    RANK() OVER (PARTITION BY a.ticker, TradingDate ORDER BY a.updatedate DESC ,a.TradingDate DESC) r
                    FROM TTDN_STOCK a
                    --join securitis
                    LEFT JOIN securities s ON a.ticker = s.symbol
                    WHERE a.Status = '1' AND TradingDate BETWEEN TRUNC(V_SYSDATE - INTERVAL '6' MONTH) AND TRUNC(V_SYSDATE - 1)
            ) WHERE r = 1
          ) SRC
        ON (M.symbol = SRC.symbol AND M.histdate = SRC.TXDATE)
            WHEN MATCHED THEN UPDATE SET
                M.TXDATE = SRC.TXDATE,
                M.CEILINGPRICE = SRC.CEILINGPRICE,
                M.FLOORPRICE = SRC.FLOORPRICE,
                M.BASICPRICE = SRC.BASICPRICE,
                M.OPENPRICE = SRC.OPENPRICE,
                M.CLOSEPRICE = SRC.CLOSEPRICE,
                M.CURRPRICE = SRC.CURRPRICE,
                M.PriceChange = SRC.PriceChange,
                M.PercentPriceChange = SRC.PercentPriceChange,
                M.HighestPrice = SRC.HighestPrice,
                M.LowestPrice = SRC.LowestPrice,
                M.AVGPRICE = SRC.AVGPRICE,
                M.MatchVolume = SRC.MatchVolume,
                M.MatchValue = SRC.MatchValue,
                M.DealVolume = SRC.DealVolume,
                M.DealValue = SRC.DealValue,
                M.TotalMatchVolume = SRC.TotalMatchVolume,
                M.TotalMatchValue = SRC.TotalMatchValue,
                M.TotalDealVolume = SRC.TotalDealVolume,
                M.TotalDealValue = SRC.TotalDealValue,
                M.TotalVolume = SRC.TotalVolume,
                M.TotalValue = SRC.TotalValue,
                M.ForeignBuyValueMatched = SRC.ForeignBuyValueMatched,
                M.ForeignBuyVolumeMatched = SRC.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched = SRC.ForeignSellValueMatched,
                M.ForeignSellVolumeMatched = SRC.ForeignSellVolumeMatched,
                M.ForeignBuyValueDeal = SRC.ForeignBuyValueDeal,
                M.ForeignBuyVolumeDeal = SRC.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal = SRC.ForeignSellValueDeal,
                M.ForeignSellVolumeDeal = SRC.ForeignSellVolumeDeal,
                M.ForeignBuyValueTotal = SRC.ForeignBuyValueTotal,
                M.ForeignBuyVolumeTotal = SRC.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal = SRC.ForeignSellValueTotal,
                M.ForeignSellVolumeTotal = SRC.ForeignSellVolumeTotal,
                M.ForeignTotalRoom = SRC.ForeignTotalRoom,
                M.ForeignCurrentRoom = SRC.ForeignCurrentRoom,
                M.Parvalue = SRC.Parvalue,
                M.Suspension = SRC.Suspension,
                M.Delist = SRC.Delist,
                M.HaltResumeFlag = SRC.HaltResumeFlag,
                M.Split = SRC.Split,
                M.Benefit = SRC.Benefit,
                M.Meeting = SRC.Meeting,
                M.Notice = SRC.Notice,
                M.IssueDate = SRC.IssueDate,
                M.INav = SRC.INav,
                M.IIndex = SRC.IIndex,
                M.TotalTrade = SRC.TotalTrade,
                M.TotalBuyTrade = SRC.TotalBuyTrade,
                M.TotalBuyTradeVolume = SRC.TotalBuyTradeVolume,
                M.TotalSellTrade = SRC.TotalSellTrade,
                M.TotalSellTradeVolume = SRC.TotalSellTradeVolume,
                M.ReferencePriceAdjusted = SRC.ReferencePriceAdjusted,
                M.OpenPriceAdjusted = SRC.OpenPriceAdjusted,
                M.ClosePriceAdjusted = SRC.ClosePriceAdjusted,
                M.PriceChangeAdjusted = SRC.PriceChangeAdjusted,
                M.PercentPriceChangeAdjusted = SRC.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted = SRC.HighestPriceAdjusted,
                M.LowestPriceAdjusted = SRC.LowestPriceAdjusted,
                M.RateAdjusted = SRC.RateAdjusted,
                --M.Status = SRC.Status,
                M.UpdateDate = SRC.UpdateDate,
                M.ShareIssue = SRC.ShareIssue,
                M.DealPrice = SRC.DealPrice,
                M.TotalMatchVolumeEven = SRC.TotalMatchVolumeEven,
                M.TotalMatchValueEven = SRC.TotalMatchValueEven,
                M.SecurityTradingStatus = SRC.SecurityTradingStatus,
                M.ListingStatus = SRC.ListingStatus,
                M.BestBidPrice = SRC.BestBidPrice,
                M.BestBidVolume = SRC.BestBidVolume,
                M.BestOfferPrice = SRC.BestOfferPrice,
                M.BestOfferVolume = SRC.BestOfferVolume,
                M.PriorOpenPrice = SRC.PriorOpenPrice,
                M.PriorClosePrice = SRC.PriorClosePrice,
                M.TotalListingVolume = SRC.TotalListingVolume,
                M.ReferenceStatus = SRC.ReferenceStatus,
                M.CurrentPrice = SRC.CurrentPrice,
                M.CurrentVolume = SRC.CurrentVolume,
                M.PriorPrice = SRC.PriorPrice,
                M.TotalBuyTradingVolume = SRC.TotalBuyTradingVolume,
                M.BuyCount = SRC.BuyCount,
                M.TotalBuyTradingValue = SRC.TotalBuyTradingValue,
                M.TotalSellTradingVolume = SRC.TotalSellTradingVolume,
                M.SellCount = SRC.SellCount,
                M.TotalSellTradingValue = SRC.TotalSellTradingValue,
                M.TotalBidQtty_OD = SRC.TotalBidQtty_OD,
                M.TotalOfferQtty_OD = SRC.TotalOfferQtty_OD,
                M.MaturityDate = SRC.MaturityDate,
                M.CouponRate = SRC.CouponRate,
                M.BoardCode = SRC.BoardCode,
                M.IndexCode = SRC.IndexCode,
                M.LASTDATE_FIIN = SYSDATE ,
                M.LASTBY_FIIN   ='UPDATE FROM FIIN GROUP'
        WHEN NOT MATCHED THEN
            INSERT (M.secid,M.SYMBOL,M.TXDATE,M.CeilingPrice,M.FloorPrice,M.BASICPRICE,
                M.OpenPrice,M.ClosePrice,M.CURRPRICE,M.PriceChange,M.PercentPriceChange,M.HighestPrice,M.LowestPrice,M.AVGPRICE,
                M.MatchVolume,M.MatchValue,M.DealVolume,M.DealValue,M.TotalMatchVolume,M.TotalMatchValue,M.TotalDealVolume,
                M.TotalDealValue,M.TotalVolume,M.TotalValue,M.ForeignBuyValueMatched,M.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched,M.ForeignSellVolumeMatched,M.ForeignBuyValueDeal,M.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal,M.ForeignSellVolumeDeal,M.ForeignBuyValueTotal,M.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal,M.ForeignSellVolumeTotal,M.ForeignTotalRoom,M.ForeignCurrentRoom,M.ParValue,
                M.Suspension,M.Delist,M.HaltResumeFlag,M.Split,M.Benefit,M.Meeting,M.Notice,M.IssueDate,M.INav,M.IIndex,
                M.TotalTrade,M.TotalBuyTrade,M.TotalBuyTradeVolume,M.TotalSellTrade,M.TotalSellTradeVolume,M.ReferencePriceAdjusted,
                M.OpenPriceAdjusted,M.ClosePriceAdjusted,M.PriceChangeAdjusted,M.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted,M.LowestPriceAdjusted,M.RateAdjusted,M.Status,M.UpdateDate,
                M.ShareIssue,M.DealPrice,M.TotalMatchVolumeEven,M.TotalMatchValueEven,M.SecurityTradingStatus,
                M.ListingStatus,M.BestBidPrice,M.BestBidVolume,M.BestOfferPrice,M.BestOfferVolume,M.PriorOpenPrice,
                M.PriorClosePrice,M.TotalListingVolume,M.ReferenceStatus,M.CurrentPrice,M.CurrentVolume,M.PriorPrice,
                M.TotalBuyTradingVolume,M.BuyCount,M.TotalBuyTradingValue,M.TotalSellTradingVolume,M.SellCount,
                M.TotalSellTradingValue,M.TotalBidQtty_OD,M.TotalOfferQtty_OD,M.MaturityDate,M.CouponRate,M.BoardCode,M.IndexCode, M.CREATEDATE_FIIN,M.CREATEBY_FIIN,M.HISTDATE)
            VALUES (SRC.secid,SRC.SYMBOL,SRC.TXDATE,SRC.CeilingPrice,SRC.FloorPrice,SRC.BASICPRICE,
                SRC.OpenPrice,SRC.ClosePrice,SRC.CURRPRICE,SRC.PriceChange,SRC.PercentPriceChange,SRC.HighestPrice,SRC.LowestPrice,SRC.AVGPRICE,SRC.
                MatchVolume,SRC.MatchValue,SRC.DealVolume,SRC.DealValue,SRC.TotalMatchVolume,SRC.TotalMatchValue,SRC.TotalDealVolume,
                SRC.TotalDealValue,SRC.TotalVolume,SRC.TotalValue,SRC.ForeignBuyValueMatched,SRC.ForeignBuyVolumeMatched,
                SRC.ForeignSellValueMatched,SRC.ForeignSellVolumeMatched,SRC.ForeignBuyValueDeal,SRC.ForeignBuyVolumeDeal,
                SRC.ForeignSellValueDeal,SRC.ForeignSellVolumeDeal,SRC.ForeignBuyValueTotal,SRC.ForeignBuyVolumeTotal,
                SRC.ForeignSellValueTotal,SRC.ForeignSellVolumeTotal,SRC.ForeignTotalRoom,SRC.ForeignCurrentRoom,SRC.ParValue,
                SRC.Suspension,SRC.Delist,SRC.HaltResumeFlag,SRC.Split,SRC.Benefit,SRC.Meeting,SRC.Notice,SRC.IssueDate,SRC.INav,SRC.IIndex,
                SRC.TotalTrade,SRC.TotalBuyTrade,SRC.TotalBuyTradeVolume,SRC.TotalSellTrade,SRC.TotalSellTradeVolume,SRC.ReferencePriceAdjusted,
                SRC.OpenPriceAdjusted,SRC.ClosePriceAdjusted,SRC.PriceChangeAdjusted,SRC.PercentPriceChangeAdjusted,
                SRC.HighestPriceAdjusted,SRC.LowestPriceAdjusted,SRC.RateAdjusted,'N' /*SRC.Status*/,SRC.UpdateDate,
                SRC.ShareIssue,SRC.DealPrice,SRC.TotalMatchVolumeEven,SRC.TotalMatchValueEven,SRC.SecurityTradingStatus,
                SRC.ListingStatus,SRC.BestBidPrice,SRC.BestBidVolume,SRC.BestOfferPrice,SRC.BestOfferVolume,SRC.PriorOpenPrice,
                SRC.PriorClosePrice,SRC.TotalListingVolume,SRC.ReferenceStatus,SRC.CurrentPrice,SRC.CurrentVolume,SRC.PriorPrice,
                SRC.TotalBuyTradingVolume,SRC.BuyCount,SRC.TotalBuyTradingValue,SRC.TotalSellTradingVolume,SRC.SellCount,
                SRC.TotalSellTradingValue,SRC.TotalBidQtty_OD,SRC.TotalOfferQtty_OD,SRC.MaturityDate,SRC.CouponRate,SRC.BoardCode,SRC.IndexCode,SYSDATE,'SOURCE FIIN GROUP',SRC.TXDATE) ;

       COMMIT ;

       PKG_APP_LOG.PROC_JOB_INSERT_ACTIVITES(P_RETURN=> V_RETURN, P_APPNAME=> 'DATABASE', P_JOBNAME=> 'JOB_INSERT_SECURITIES_INFO_HIST', P_APP_IPADDRESS=> 'DB.LOCAL', P_DESCRIPTION=> 'JOB SINH EMAIL NGHIEP VU');

       EXCEPTION
          WHEN OTHERS  THEN
               ROLLBACK;
              PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
               COMMIT ;
               RAISE;
       END ;

       --LinhPH_Thêm xử lý insert dữ liệu từ bảng TTDN_BOND_TRADING vào SECURITIES_INFO_HIST
       BEGIN
       MERGE INTO securities_info_hist M
       USING (
        SELECT DISTINCT * FROM
            (SELECT DISTINCT s.secid,b.organcode,b.bondcode AS symbol,a.tradingdate AS TXDATE,b.BONDTYPECODE AS StockType,
                a.HIGHESTPRICE  CeilingPrice,a.LOWESTPRICE FloorPrice,a.QUOTEPRICE  BASICPRICE,'' ReferenceDate,
                a.openprice,a.closeprice,a.matchprice AS CURRPRICE,'' PriceChange,'' PercentPriceChange,
                a.highestprice,a.lowestprice,'' AVGPRICE,
                a.totalmatchvolume MatchVolume,a.totalmatchvalue MatchValue,'' DealVolume,'' DealValue,a.TotalMatchVolume,a.TotalMatchValue,'' TotalDealVolume,
                '' TotalDealValue,a.totalvolume,a.totalvalue,'' ForeignBuyValueMatched,'' ForeignBuyVolumeMatched,
                '' ForeignSellValueMatched,'' ForeignSellVolumeMatched,'' ForeignBuyValueDeal,'' ForeignBuyVolumeDeal,
                '' ForeignSellValueDeal,'' ForeignSellVolumeDeal,a.ForeignBuyValueTotal,a.ForeignBuyVolumeTotal,
                a.ForeignSellValueTotal,a.ForeignSellVolumeTotal,'' ForeignTotalRoom,'' ForeignCurrentRoom,b.parvalue,
                '' Suspension,'' Delist,'' HaltResumeFlag,'' Split,'' Benefit,'' Meeting,'' Notice,b.IssueDate,'' INav,'' IIndex,
                '' TotalTrade,'' TotalBuyTrade,'' TotalBuyTradeVolume,'' TotalSellTrade,'' TotalSellTradeVolume,'' ReferencePriceAdjusted,
                '' OpenPriceAdjusted,'' ClosePriceAdjusted,'' PriceChangeAdjusted,'' PercentPriceChangeAdjusted,
                '' HighestPriceAdjusted,'' LowestPriceAdjusted,'' RateAdjusted,a.status,a.CreateDate,a.UpdateDate,
                '' ShareIssue,'' DealPrice,'' TotalMatchVolumeEven,'' TotalMatchValueEven,'' SecurityTradingStatus,
                '' ListingStatus,'' BestBidPrice,'' BestBidVolume,'' BestOfferPrice,'' BestOfferVolume,'' PriorOpenPrice,
                '' PriorClosePrice,b.outstandingshare as TotalListingVolume,'' ReferenceStatus,'' CurrentPrice,'' CurrentVolume,'' PriorPrice,
                '' TotalBuyTradingVolume,'' BuyCount,'' TotalBuyTradingValue,'' TotalSellTradingVolume,'' SellCount,
                '' TotalSellTradingValue,'' TotalBidQtty_OD,'' TotalOfferQtty_OD,b.maturitydate,b.coupon CouponRate,'' BoardCode,'' IndexCode,
                RANK() OVER (PARTITION BY b.bondcode,a.tradingdate ORDER BY b.updatedate DESC ,b.createdate DESC) r
                FROM ttdn_bond_trading a
                JOIN ttdn_bond_info b on a.bondid = b.bondid --join ttdn_bond_info de lay ma bond
                LEFT JOIN securities s ON b.bondcode = s.symbol        --join securitis
                WHERE a.status = '1' AND a.tradingdate BETWEEN TRUNC(V_SYSDATE - INTERVAL '6' MONTH) AND TRUNC(V_SYSDATE - 1)
            ) WHERE r = 1
          ) SRC
        ON (M.symbol = SRC.symbol  AND M.histdate = SRC.TXDATE)
            WHEN MATCHED THEN UPDATE SET
                M.TXDATE = SRC.TXDATE,
                M.CEILINGPRICE = SRC.CEILINGPRICE,
                M.FLOORPRICE = SRC.FLOORPRICE,
                M.BASICPRICE = SRC.BASICPRICE,
                M.OPENPRICE = SRC.OPENPRICE,
                M.CLOSEPRICE = SRC.CLOSEPRICE,
                M.CURRPRICE = SRC.CURRPRICE,
                M.PriceChange = SRC.PriceChange,
                M.PercentPriceChange = SRC.PercentPriceChange,
                M.HighestPrice = SRC.HighestPrice,
                M.LowestPrice = SRC.LowestPrice,
                M.AVGPRICE = SRC.AVGPRICE,
                M.MatchVolume = SRC.MatchVolume,
                M.MatchValue = SRC.MatchValue,
                M.DealVolume = SRC.DealVolume,
                M.DealValue = SRC.DealValue,
                M.TotalMatchVolume = SRC.TotalMatchVolume,
                M.TotalMatchValue = SRC.TotalMatchValue,
                M.TotalDealVolume = SRC.TotalDealVolume,
                M.TotalDealValue = SRC.TotalDealValue,
                M.TotalVolume = SRC.TotalVolume,
                M.TotalValue = SRC.TotalValue,
                M.ForeignBuyValueMatched = SRC.ForeignBuyValueMatched,
                M.ForeignBuyVolumeMatched = SRC.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched = SRC.ForeignSellValueMatched,
                M.ForeignSellVolumeMatched = SRC.ForeignSellVolumeMatched,
                M.ForeignBuyValueDeal = SRC.ForeignBuyValueDeal,
                M.ForeignBuyVolumeDeal = SRC.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal = SRC.ForeignSellValueDeal,
                M.ForeignSellVolumeDeal = SRC.ForeignSellVolumeDeal,
                M.ForeignBuyValueTotal = SRC.ForeignBuyValueTotal,
                M.ForeignBuyVolumeTotal = SRC.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal = SRC.ForeignSellValueTotal,
                M.ForeignSellVolumeTotal = SRC.ForeignSellVolumeTotal,
                M.ForeignTotalRoom = SRC.ForeignTotalRoom,
                M.ForeignCurrentRoom = SRC.ForeignCurrentRoom,
                M.Parvalue = SRC.Parvalue,
                M.Suspension = SRC.Suspension,
                M.Delist = SRC.Delist,
                M.HaltResumeFlag = SRC.HaltResumeFlag,
                M.Split = SRC.Split,
                M.Benefit = SRC.Benefit,
                M.Meeting = SRC.Meeting,
                M.Notice = SRC.Notice,
                M.IssueDate = SRC.IssueDate,
                M.INav = SRC.INav,
                M.IIndex = SRC.IIndex,
                M.TotalTrade = SRC.TotalTrade,
                M.TotalBuyTrade = SRC.TotalBuyTrade,
                M.TotalBuyTradeVolume = SRC.TotalBuyTradeVolume,
                M.TotalSellTrade = SRC.TotalSellTrade,
                M.TotalSellTradeVolume = SRC.TotalSellTradeVolume,
                M.ReferencePriceAdjusted = SRC.ReferencePriceAdjusted,
                M.OpenPriceAdjusted = SRC.OpenPriceAdjusted,
                M.ClosePriceAdjusted = SRC.ClosePriceAdjusted,
                M.PriceChangeAdjusted = SRC.PriceChangeAdjusted,
                M.PercentPriceChangeAdjusted = SRC.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted = SRC.HighestPriceAdjusted,
                M.LowestPriceAdjusted = SRC.LowestPriceAdjusted,
                M.RateAdjusted = SRC.RateAdjusted,
                --M.Status = SRC.Status,
                M.UpdateDate = SRC.UpdateDate,
                M.ShareIssue = SRC.ShareIssue,
                M.DealPrice = SRC.DealPrice,
                M.TotalMatchVolumeEven = SRC.TotalMatchVolumeEven,
                M.TotalMatchValueEven = SRC.TotalMatchValueEven,
                M.SecurityTradingStatus = SRC.SecurityTradingStatus,
                M.ListingStatus = SRC.ListingStatus,
                M.BestBidPrice = SRC.BestBidPrice,
                M.BestBidVolume = SRC.BestBidVolume,
                M.BestOfferPrice = SRC.BestOfferPrice,
                M.BestOfferVolume = SRC.BestOfferVolume,
                M.PriorOpenPrice = SRC.PriorOpenPrice,
                M.PriorClosePrice = SRC.PriorClosePrice,
                M.TotalListingVolume = SRC.TotalListingVolume,
                M.ReferenceStatus = SRC.ReferenceStatus,
                M.CurrentPrice = SRC.CurrentPrice,
                M.CurrentVolume = SRC.CurrentVolume,
                M.PriorPrice = SRC.PriorPrice,
                M.TotalBuyTradingVolume = SRC.TotalBuyTradingVolume,
                M.BuyCount = SRC.BuyCount,
                M.TotalBuyTradingValue = SRC.TotalBuyTradingValue,
                M.TotalSellTradingVolume = SRC.TotalSellTradingVolume,
                M.SellCount = SRC.SellCount,
                M.TotalSellTradingValue = SRC.TotalSellTradingValue,
                M.TotalBidQtty_OD = SRC.TotalBidQtty_OD,
                M.TotalOfferQtty_OD = SRC.TotalOfferQtty_OD,
                M.MaturityDate = SRC.MaturityDate,
                M.CouponRate = SRC.CouponRate,
                M.BoardCode = SRC.BoardCode,
                M.IndexCode = SRC.IndexCode,
                M.LASTDATE_FIIN = SYSDATE ,
                M.LASTBY_FIIN   ='UPDATE FROM FIIN GROUP'
        WHEN NOT MATCHED THEN
            INSERT (M.secid,M.SYMBOL,M.TXDATE,M.CeilingPrice,M.FloorPrice,M.BASICPRICE,
                M.OpenPrice,M.ClosePrice,M.CURRPRICE,M.PriceChange,M.PercentPriceChange,M.HighestPrice,M.LowestPrice,M.AVGPRICE,
                M.MatchVolume,M.MatchValue,M.DealVolume,M.DealValue,M.TotalMatchVolume,M.TotalMatchValue,M.TotalDealVolume,
                M.TotalDealValue,M.TotalVolume,M.TotalValue,M.ForeignBuyValueMatched,M.ForeignBuyVolumeMatched,
                M.ForeignSellValueMatched,M.ForeignSellVolumeMatched,M.ForeignBuyValueDeal,M.ForeignBuyVolumeDeal,
                M.ForeignSellValueDeal,M.ForeignSellVolumeDeal,M.ForeignBuyValueTotal,M.ForeignBuyVolumeTotal,
                M.ForeignSellValueTotal,M.ForeignSellVolumeTotal,M.ForeignTotalRoom,M.ForeignCurrentRoom,M.ParValue,
                M.Suspension,M.Delist,M.HaltResumeFlag,M.Split,M.Benefit,M.Meeting,M.Notice,M.IssueDate,M.INav,M.IIndex,
                M.TotalTrade,M.TotalBuyTrade,M.TotalBuyTradeVolume,M.TotalSellTrade,M.TotalSellTradeVolume,M.ReferencePriceAdjusted,
                M.OpenPriceAdjusted,M.ClosePriceAdjusted,M.PriceChangeAdjusted,M.PercentPriceChangeAdjusted,
                M.HighestPriceAdjusted,M.LowestPriceAdjusted,M.RateAdjusted,M.Status,M.UpdateDate,
                M.ShareIssue,M.DealPrice,M.TotalMatchVolumeEven,M.TotalMatchValueEven,M.SecurityTradingStatus,
                M.ListingStatus,M.BestBidPrice,M.BestBidVolume,M.BestOfferPrice,M.BestOfferVolume,M.PriorOpenPrice,
                M.PriorClosePrice,M.TotalListingVolume,M.ReferenceStatus,M.CurrentPrice,M.CurrentVolume,M.PriorPrice,
                M.TotalBuyTradingVolume,M.BuyCount,M.TotalBuyTradingValue,M.TotalSellTradingVolume,M.SellCount,
                M.TotalSellTradingValue,M.TotalBidQtty_OD,M.TotalOfferQtty_OD,M.MaturityDate,M.CouponRate,M.BoardCode,M.IndexCode, M.CREATEDATE_FIIN,M.CREATEBY_FIIN,M.HISTDATE)
            VALUES (SRC.secid,SRC.SYMBOL,SRC.TXDATE,SRC.CeilingPrice,SRC.FloorPrice,SRC.BASICPRICE,
                SRC.OpenPrice,SRC.ClosePrice,SRC.CURRPRICE,SRC.PriceChange,SRC.PercentPriceChange,SRC.HighestPrice,SRC.LowestPrice,SRC.AVGPRICE,SRC.
                MatchVolume,SRC.MatchValue,SRC.DealVolume,SRC.DealValue,SRC.TotalMatchVolume,SRC.TotalMatchValue,SRC.TotalDealVolume,
                SRC.TotalDealValue,SRC.TotalVolume,SRC.TotalValue,SRC.ForeignBuyValueMatched,SRC.ForeignBuyVolumeMatched,
                SRC.ForeignSellValueMatched,SRC.ForeignSellVolumeMatched,SRC.ForeignBuyValueDeal,SRC.ForeignBuyVolumeDeal,
                SRC.ForeignSellValueDeal,SRC.ForeignSellVolumeDeal,SRC.ForeignBuyValueTotal,SRC.ForeignBuyVolumeTotal,
                SRC.ForeignSellValueTotal,SRC.ForeignSellVolumeTotal,SRC.ForeignTotalRoom,SRC.ForeignCurrentRoom,SRC.ParValue,
                SRC.Suspension,SRC.Delist,SRC.HaltResumeFlag,SRC.Split,SRC.Benefit,SRC.Meeting,SRC.Notice,SRC.IssueDate,SRC.INav,SRC.IIndex,
                SRC.TotalTrade,SRC.TotalBuyTrade,SRC.TotalBuyTradeVolume,SRC.TotalSellTrade,SRC.TotalSellTradeVolume,SRC.ReferencePriceAdjusted,
                SRC.OpenPriceAdjusted,SRC.ClosePriceAdjusted,SRC.PriceChangeAdjusted,SRC.PercentPriceChangeAdjusted,
                SRC.HighestPriceAdjusted,SRC.LowestPriceAdjusted,SRC.RateAdjusted,'N' /*SRC.Status*/,SRC.UpdateDate,
                SRC.ShareIssue,SRC.DealPrice,SRC.TotalMatchVolumeEven,SRC.TotalMatchValueEven,SRC.SecurityTradingStatus,
                SRC.ListingStatus,SRC.BestBidPrice,SRC.BestBidVolume,SRC.BestOfferPrice,SRC.BestOfferVolume,SRC.PriorOpenPrice,
                SRC.PriorClosePrice,SRC.TotalListingVolume,SRC.ReferenceStatus,SRC.CurrentPrice,SRC.CurrentVolume,SRC.PriorPrice,
                SRC.TotalBuyTradingVolume,SRC.BuyCount,SRC.TotalBuyTradingValue,SRC.TotalSellTradingVolume,SRC.SellCount,
                SRC.TotalSellTradingValue,SRC.TotalBidQtty_OD,SRC.TotalOfferQtty_OD,SRC.MaturityDate,SRC.CouponRate,SRC.BoardCode,SRC.IndexCode,SYSDATE,'SOURCE FIIN GROUP',SRC.TXDATE);
       COMMIT ;

       PKG_APP_LOG.PROC_JOB_INSERT_ACTIVITES(P_RETURN=> V_RETURN, P_APPNAME=> 'DATABASE', P_JOBNAME=> 'JOB_INSERT_SECURITIES_HIST', P_APP_IPADDRESS=> 'DB.LOCAL', P_DESCRIPTION=> 'JOB SINH BAN GHI SECURITIES_HIST');

       EXCEPTION
          WHEN OTHERS  THEN
               ROLLBACK;
              PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
               COMMIT ;
               RAISE;
       END;
   END;
   -- Enter further code below as specified in the Package spec.
END;
/
