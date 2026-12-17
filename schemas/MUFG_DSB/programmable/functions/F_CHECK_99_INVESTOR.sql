CREATE OR REPLACE FUNCTION               F_CHECK_99_INVESTOR
        (
        P_SYMBOL            IN VARCHAR2 , --CO PHIEU OTC THI KO CHECK
        P_GROUID            IN NUMBER   ,
        P_BUY_CIFNO         IN NUMBER   , --2210.LUU KY TRUYEN  BUY VA SELL = NHAU
        P_SELL_CIFNO        IN NUMBER   , --2210.LUU KY TRUYEN  BUY VA SELL = NHAU
        --S STOP GIAO DICH , O : CHO PHEP LUA CHON
        P_TYPE              IN VARCHAR2 DEFAULT  'S' ,
        P_QTTY_TRAN         IN NUMBER  DEFAULT 0
        )
        RETURN  NUMBER IS

       V_COUNT                          NUMBER:=0 ;
       V_ISSUERDATE                     DATE  ;
       V_BUSDATE                        DATE  ;
       V_ACCOUNT_TCPH                   VARCHAR2(20);
       V_CHECK_TCPH                     NUMBER:=0 ;
       V_CHECK_NDTCN                    NUMBER:=0 ;
       V_CHECK_SEND_ACCT                NUMBER:=0 ;
       V_CHECK_SEND_TCPH                NUMBER:=0 ;
       V_SLNDTSH                        NUMBER :=0;
       V_SLNDTCHODUYET                  NUMBER :=0;
       V_TOTAL_NDT                      NUMBER :=0 ;
       V_SLCN                           NUMBER :=0;
       V_TKMUA                          NUMBER :=0;
       V_TKBAN                          NUMBER :=0;
       V_99                             NUMBER :=99;
       V_95                             NUMBER :=95;
       V_QTTTY_SH                       NUMBER :=0;
       V_TRANFER_ALL                    NUMBER :=0;
       V_NGAYPHATHANH                   DATE;
BEGIN

        V_BUSDATE := F_BUSDATE  ;
        V_TKMUA:=1 ;
        V_TKBAN:=1 ;
        SELECT COUNT(1) INTO V_COUNT FROM SECURITIES WHERE  TYPE IN ('012','014','022','032','034','035','262','272','282')
        AND SYMBOL = P_SYMBOL;
        IF(V_COUNT =0) THEN
            RETURN 0;
        END IF;

        --TK LA TCPH THI KO CAN CHECK
        IF(P_BUY_CIFNO = P_SELL_CIFNO ) THEN
            SELECT COUNT(1) INTO  V_CHECK_TCPH FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                    WHERE A.ISINTENAL =1  AND A.DELETED = 0  AND  B.CIFTYPE='009'  AND  A.CIFNO = P_BUY_CIFNO ;
            IF(V_CHECK_TCPH >0) THEN
                    RETURN 0 ;
            END IF;
        ELSE
            --KHAC NHAU CHECK NEU TK LA TCPH THI KO CAN CHECK TIEP
            SELECT COUNT(1) INTO  V_CHECK_TCPH FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                    WHERE A.ISINTENAL =1  AND A.DELETED = 0  AND  B.CIFTYPE='009'  AND  A.CIFNO IN ( P_BUY_CIFNO , P_SELL_CIFNO) ;
            IF(V_CHECK_TCPH = 2 ) THEN
                    RETURN 0 ;
            END IF;


        END IF;


        SELECT COUNT(1) INTO V_COUNT FROM  SYSPARAMS WHERE    PARAMGRP ='SYSTEM' AND  PARAMNAME ='MAX_INVESTOR' ;
        IF(V_COUNT =1) THEN
           SELECT PARAMVALUE INTO  V_99 FROM SYSPARAMS WHERE    PARAMGRP ='SYSTEM' AND  PARAMNAME ='MAX_INVESTOR' ;
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM  SYSPARAMS WHERE    PARAMGRP ='SYSTEM' AND  PARAMNAME ='WAR_INVESTOR' ;
        IF(V_COUNT =1) THEN
           SELECT PARAMVALUE INTO  V_95 FROM SYSPARAMS WHERE    PARAMGRP ='SYSTEM' AND  PARAMNAME ='WAR_INVESTOR' ;
        END IF;

         IF (V_COUNT=1) THEN
            SELECT SECURITIES.issuedate INTO V_NGAYPHATHANH FROM SECURITIES WHERE  TYPE IN ('012','014','022','032','034','035','262','272','282')
                AND SYMBOL = P_SYMBOL;
            IF (TO_CHAR(V_NGAYPHATHANH,'YYYYMMDD')>='20210101') THEN
                V_99:=0;
                V_95:=0;
            END IF;
        END IF;

           --KIEM TRA CHUNG KHOAN NIEM YET DUOI 1 NAM THI MOI CHECK CON TREN 1 NAM THI KO CAN CHECK
        SELECT COUNT(1) INTO V_COUNT   FROM SECURITIES_CATALOGUE  WHERE CATA_ID  =  P_GROUID AND DELETED =0 AND STATUS ='A'  ;
        IF( V_COUNT =0) THEN
           RETURN   -770055 ;
        END IF;


        SELECT  ISSUEDATE   INTO  V_ISSUERDATE FROM SECURITIES_CATALOGUE  WHERE CATA_ID  =  P_GROUID AND DELETED =0 AND STATUS ='A'  ;

        IF(TO_CHAR(V_ISSUERDATE,'DD/MM/YYYY') ='01/01/0001') THEN
            RETURN   0;
        --NEU TRAI PHIEU PHAT HANH CHUA DEN 1 NAM THI CHECK THEM DK CHI DC 99 NHA DAU TU SO HUU
        ELSIF ADD_MONTHS(V_ISSUERDATE,12)  >  V_BUSDATE THEN
            --1.KIEM TRA TK CO PHAI TK LA TCPH HAY KHONG?
            SELECT COUNT(1) INTO  V_CHECK_TCPH FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                WHERE A.ISINTENAL =1  AND A.DELETED = 0  AND  B.CIFTYPE='009'  AND  A.CIFNO = P_BUY_CIFNO ;
            IF(V_CHECK_TCPH >0) THEN
                RETURN 0 ;
            END IF;

            --2.KIEM TRA XEM TAI KHOAN MUA CO PHAI LA NDT CHUYEN NGHIEP KO
            SELECT COUNT(1) INTO  V_CHECK_NDTCN FROM   AFMAST AF
                                INNER JOIN CFMAST B ON AF.CIFNO = B.CIFNO
                                WHERE AF.ISINTENAL =1  AND AF.DELETED = 0 AND  AF.CIFNO = P_BUY_CIFNO AND B.PRO_INVEST ='Y' ;
            IF(V_CHECK_NDTCN >0) THEN
                RETURN 0 ;
            END IF;

            --3.KIEM TRA XEM CO BAO NHIEU TAI KHOAN SO HUU
            SELECT COUNT(1) INTO V_SLNDTSH FROM
            (   --CHI KO CHECK TAI KHOAN MUA
                SELECT DISTINCT  A.AFACCTNO FROM  TS_SEMAST A INNER JOIN AFMAST B ON A.AFACCTNO = B.AFACCTNO
                        INNER JOIN CFMAST C ON B.CIFNO = C.CIFNO
                        WHERE B.ISINTENAL =1 AND B.DELETED=0 AND B.STATUS ='2' AND C.STATUS ='A' AND C.DELETED  =0 AND A.CATA_ID =P_GROUID AND   A.STATUS  ='A' AND   A.DELETED =0
                        AND NVL(C.PRO_INVEST,'N') ='N' --LOAI BO TCPH
                        AND B.CIFNO NOT IN ( SELECT A.CIFNO  FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                            WHERE A.ISINTENAL =1  AND A.DELETED = 0 AND A.STATUS ='2' AND B.DELETED=0   AND B.CIFTYPE='009')
                        AND  B.CIFNO NOT IN ( P_BUY_CIFNO ,P_SELL_CIFNO )
                        AND ( A.TRADEQTTY+ A.RESTRICTEDQTTY+ A.MORTAGEQTTY+ A.TRANSFERQTTY+ A.MORTAGEQTTY_WAITING + NVL(A.KEEPINGQTTY,0)) > 0
                        --BO KHONG CHECK VS TH CHUYEN HET  + A.SECUREDQTTY
            )  ;

           --4.GIAO DICH CHUYEN NHUONG CHO DUYET
           SELECT COUNT(1) INTO V_SLCN FROM  (
            SELECT DISTINCT AFACCTNO FROM
            (
                        --BEN CHUYEN
                        SELECT DISTINCT A.AFACCTNO FROM TS_SETRAN A  INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
                            INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO
                            WHERE   A.TLTXCD ='2209' AND A.STATUS ='N' AND AF.DELETED =0 AND AF.ISINTENAL =1 AND AF.STATUS = 2 AND CF.DELETED=0 AND CF.STATUS ='A'
                            AND NVL(CF.PRO_INVEST,'N') ='N' --NDT KO CHUYEN
                            --TK LA TO CHUC PHAT HANH
                            AND CF.CIFNO NOT IN (SELECT A.CIFNO  FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                                            WHERE A.ISINTENAL =1  AND A.DELETED = 0 AND A.STATUS ='2' AND B.DELETED=0    AND B.CIFTYPE='009' )
                            AND  A.DELETED =0 AND (A.TRANSFER_QTTY  + A.REST_TRANSFER_QTTY )> 0 AND A.CATA_ID =P_GROUID AND  CF.CIFNO NOT IN ( P_BUY_CIFNO , P_SELL_CIFNO)
                        UNION ALL
                        --BEN NHAN
                        SELECT DISTINCT A.RECV_AFACCTNO FROM TS_SETRAN A  INNER JOIN AFMAST AF ON A.RECV_AFACCTNO = AF.AFACCTNO
                            INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO
                            WHERE   A.TLTXCD ='2209' AND A.STATUS ='N' AND AF.DELETED =0 AND AF.ISINTENAL =1 AND AF.STATUS = 2 AND CF.DELETED=0 AND CF.STATUS ='A'
                            AND NVL(CF.PRO_INVEST,'N') ='N' --NDT KO CHUYEN
                            --TK LA TO CHUC PHAT HANH
                            AND CF.CIFNO NOT IN (SELECT A.CIFNO  FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                                            WHERE A.ISINTENAL =1  AND A.DELETED = 0 AND A.STATUS ='2' AND B.DELETED=0  AND B.CIFTYPE='009')
                            AND  A.DELETED =0 AND (A.TRANSFER_QTTY  + A.REST_TRANSFER_QTTY )> 0 AND A.CATA_ID =P_GROUID   AND  CF.CIFNO NOT IN ( P_BUY_CIFNO , P_SELL_CIFNO)
                       --4.DOI VOI GIAO DICH LUU KY CHO DUYET
                        UNION ALL
                        SELECT DISTINCT A.AFACCTNO FROM TS_SETRAN A  INNER JOIN AFMAST AF ON A.AFACCTNO = AF.AFACCTNO
                            INNER JOIN CFMAST CF ON AF.CIFNO = CF.CIFNO
                            WHERE   A.TLTXCD ='2210' AND A.STATUS ='N' AND AF.DELETED =0 AND AF.ISINTENAL =1 AND AF.STATUS = 2 AND CF.DELETED=0 AND CF.STATUS ='A'
                            AND NVL(CF.PRO_INVEST,'N') ='N' --NDT KO CHUYEN ,  --TK LA TO CHUC PHAT HANH
                            AND CF.CIFNO NOT IN (SELECT A.CIFNO  FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                                            WHERE A.ISINTENAL =1  AND A.DELETED = 0 AND A.STATUS ='2' AND B.DELETED=0  AND  B.CIFTYPE='009' )
                            AND  A.DELETED =0 AND (A.TRANSFER_QTTY  + A.REST_TRANSFER_QTTY )> 0 AND A.CATA_ID =P_GROUID
                            AND  CF.CIFNO NOT IN ( P_BUY_CIFNO , P_SELL_CIFNO)

                         UNION ALL
                       --5. CHECK VS PHAN LENH CHO KHOP
                       SELECT DISTINCT  AFACCTNO   FROM
                       (
                            SELECT IO.AFACCTNO , TO_CHAR( IO.CIFNO)  FROM TS_IOD IO
                                        inner join cfmast cf on io.cifno = cf.cifno and NVL(CF.PRO_INVEST,'N') ='N'
                                        INNER JOIN SECURITIES   SEC ON IO.SYMBOL = SEC.SYMBOL
                                        INNER JOIN SECURITIES_CATALOGUE  CA ON SEC.CATA_SYMBOL = CA.CATA_SYMBOL
                                        WHERE  IO.STATUS IN ('N','A','P')  AND IO.DELETED =0  AND IO.SIDE ='B' AND CA.DELETED =0 AND CA.STATUS = 'A'   AND SEC.DELETED =0
                                       AND    IO.CIFNO NOT IN ( P_BUY_CIFNO , P_SELL_CIFNO)  AND CA.CATA_ID =P_GROUID
                            UNION ALL
                            SELECT I.REF_AFACCTNO AFACCTNO , TO_CHAR( I.REF_CIFNO)  CIFNO  FROM TS_IOD I
                                         inner join cfmast cf on I.REF_CIFNO = cf.cifno and NVL(CF.PRO_INVEST,'N') ='N'
                                        INNER JOIN SECURITIES   SEC ON I.SYMBOL = SEC.SYMBOL
                                        INNER JOIN SECURITIES_CATALOGUE  CA ON SEC.CATA_SYMBOL = CA.CATA_SYMBOL
                                        WHERE  I.STATUS IN ('N','A','P')  AND I.DELETED =0  AND I.SIDE ='S' AND CA.DELETED =0 AND CA.STATUS = 'A'   AND SEC.DELETED =0
                                     AND    I.REF_CIFNO NOT IN ( P_BUY_CIFNO , P_SELL_CIFNO) AND CA.CATA_ID =P_GROUID
                        )
                     )
                      WHERE  AFACCTNO NOT IN  (

                      SELECT DISTINCT  A.AFACCTNO FROM  TS_SEMAST A INNER JOIN AFMAST B ON A.AFACCTNO = B.AFACCTNO
                        INNER JOIN CFMAST C ON B.CIFNO = C.CIFNO
                        WHERE B.ISINTENAL =1 AND B.DELETED=0 AND B.STATUS ='2' AND C.STATUS ='A' AND C.DELETED  =0 AND A.CATA_ID =P_GROUID AND   A.STATUS  ='A' AND   A.DELETED =0
                        AND NVL(C.PRO_INVEST,'N') ='N' --LOAI BO TCPH
                        AND B.CIFNO NOT IN ( SELECT A.CIFNO  FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                            WHERE A.ISINTENAL =1  AND A.DELETED = 0 AND A.STATUS ='2' AND B.DELETED=0   AND B.CIFTYPE='009')
                        AND  B.CIFNO NOT IN ( P_BUY_CIFNO ,P_SELL_CIFNO )
                        AND ( A.TRADEQTTY+ A.RESTRICTEDQTTY+ A.MORTAGEQTTY+ A.TRANSFERQTTY+ A.MORTAGEQTTY_WAITING + NVL(A.KEEPINGQTTY,0) ) > 0
                      )
                     ) ;

           --5.KIEM TRA TK BAN XEM TK CO PHAI TCPH, NDTCN HAY CON NAM GIU HAY KO
             SELECT COUNT(1) INTO  V_CHECK_TCPH FROM AFMAST  A INNER JOIN CFMAST B ON A.CIFNO = B.CIFNO
                                WHERE A.ISINTENAL =1  AND A.DELETED = 0   AND   B.CIFTYPE='009'   AND  A.CIFNO = P_SELL_CIFNO ;
            --6.KIEM TRA XEM TAI KHOAN MUA CO PHAI LA NDT CHUYEN NGHIEP KO
            SELECT COUNT(1) INTO  V_CHECK_NDTCN  FROM  AFMAST AF
                                INNER JOIN CFMAST B ON AF.CIFNO = B.CIFNO
                                WHERE AF.ISINTENAL =1  AND AF.DELETED = 0  AND  AF.CIFNO = P_SELL_CIFNO AND B.PRO_INVEST ='Y' ;

            --CHECK THEM TK BAN CO CON NAM GIU HAY KHONG?
            --NEU TK LA TCPH THI KO CAN  CHECK TRONG TS_SEMAST NUA
            IF(V_CHECK_TCPH + V_CHECK_NDTCN >0) THEN
                V_TKBAN:=0;
            ELSE
                V_TKBAN :=0 ;
                SELECT COUNT(1) INTO  V_TRANFER_ALL  FROM TS_SEMAST A INNER JOIN AFMAST B ON A.AFACCTNO = B.AFACCTNO   WHERE A.DELETED =0 AND (A.TRADEQTTY + NVL(A.MORTAGEQTTY,0) +
                NVL(A.MORTAGEQTTY,0) + NVL(A.RESTRICTEDQTTY,0) + NVL(A.CAQTTY,0) )>0 AND A.CATA_ID  = P_GROUID AND B.DELETED =0 AND B.STATUS =2 AND B.ISINTENAL =1
                AND B.CIFNO = P_SELL_CIFNO ;
                --KIEM TRA TIEP XEM CO PHAI CHUYEN HET KO?
                IF(P_QTTY_TRAN >0) THEN
                    SELECT  SUM(A.TRADEQTTY + NVL(A.MORTAGEQTTY,0) +  NVL(A.MORTAGEQTTY,0) + NVL(A.RESTRICTEDQTTY,0) + NVL(A.CAQTTY,0) )
                    INTO V_QTTTY_SH  FROM TS_SEMAST A INNER JOIN AFMAST B ON A.AFACCTNO = B.AFACCTNO   WHERE A.DELETED =0
                    AND (A.TRADEQTTY + NVL(A.MORTAGEQTTY,0) +  NVL(A.MORTAGEQTTY,0) + NVL(A.RESTRICTEDQTTY,0) + NVL(A.CAQTTY,0) )>0
                    AND A.CATA_ID  = P_GROUID AND B.DELETED =0 AND B.STATUS =2 AND B.ISINTENAL =1
                    AND B.CIFNO = P_SELL_CIFNO AND A.SYMBOL = P_SYMBOL ;

                     PKG_LOG.LOGMSG('P_SYMBOL:' ||  P_SYMBOL  || ' V_QTTTY_SH:' || TO_CHAR(V_QTTTY_SH)  || ' TRANFERS:'|| TO_CHAR(P_QTTY_TRAN) ||' V_TKBAN:'|| TO_CHAR(V_TKBAN));
                    --BEN BAN CO SH NHIEU DONG TRONG TS_SEMAST KO THI CUNG CHI TINH LA 1
                    IF( V_TRANFER_ALL  >0 AND V_QTTTY_SH <> P_QTTY_TRAN) THEN
                        V_TKBAN :=1 ;
                    END IF;
                ELSE
                    IF( V_TRANFER_ALL  >0 ) THEN
                        V_TKBAN :=1 ;
                    END IF;
                END IF;
            END IF;
            --KHONG CAN CHECK VS PHAN LENH VI SAU KHI GD XONG MOI GAN VAO NHOM NEN SE CHECK O PHAN GAN NHOM


           V_COUNT:= V_TKMUA  +V_TKBAN  ;
           IF(P_BUY_CIFNO = P_SELL_CIFNO AND V_COUNT >1 ) THEN
            V_COUNT:= 1 ;
           END IF;
           V_TOTAL_NDT:=V_SLNDTSH + V_SLNDTCHODUYET+ V_SLCN  +V_COUNT;

          -- PKG_LOG.LOGMSG('V_SLNDTSH:' || TO_CHAR(V_SLNDTSH) || ' INVEST V_SLNDTCHODUYET:' || TO_CHAR(V_SLNDTCHODUYET) || ' V_SLCN:' || TO_CHAR(V_SLCN)|| ' V_TKMUA/BAN:' || TO_CHAR(V_COUNT)  || ' V_TOTAL_NDT:' ||TO_CHAR(V_TOTAL_NDT) );
           IF(P_TYPE ='S') THEN
               IF(V_TOTAL_NDT <= V_99) THEN
                   RETURN  0 ;
               ELSE
                  -- RETURN  -770020  ;
                  IF (TO_CHAR(V_NGAYPHATHANH,'YYYYMMDD')>='20210101') THEN
                        RETURN -770058;
                    ELSE
                     RETURN  -770020  ;
                   END IF;
               END IF;
           ELSIF(P_TYPE ='B') THEN
              RETURN  V_TOTAL_NDT ;
           ELSE
              IF(V_TOTAL_NDT <= V_95) THEN
                   RETURN  0 ;
               ELSE
                  -- RETURN  -770056  ;
                    IF (TO_CHAR(V_NGAYPHATHANH,'YYYYMMDD')>='20210101') THEN
                        RETURN -770058;
                    ELSE
                     RETURN  -770056  ;
                   END IF;
               END IF;
           END IF;
        ELSE
            RETURN  0;
        END IF  ;

    RETURN  0;

EXCEPTION  WHEN OTHERS  THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RETURN -1 ;
END;
/
