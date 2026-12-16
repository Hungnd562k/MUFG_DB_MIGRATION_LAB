CREATE OR REPLACE PACKAGE pkg_krx_process_vsd_new
  IS


    /*
  	-- v.20250930.1
    PRC_RECEIVE_DATA_FROM_VSD
	--20250930 hungtd gan lai bien nay = 0 do gap loi dien truoc ma xu ly loi thi dien sau cũng bị update status = 4


  ----end version
    */



    V_VSDBICCODE_HN VARCHAR2(50) := 'VSDSVN01';
    V_VSDBICCODE_HCM VARCHAR2(50) := 'VSDSVN02';
    V_VSD_HNX VARCHAR2(50) DEFAULT '01'; -- VSD HA NOI
    V_VSD_HCM VARCHAR2(50) DEFAULT '02'; -- VSD HO CHI MINH
    --Them

    PROCEDURE PRC_SEND_DATA_TO_VSD;

    PROCEDURE PRC_RECEIVE_DATA_FROM_VSD
    (
        P_TRANID NUMBER DEFAULT 0
    );

    PROCEDURE  PRC_GET_SWIFT
    (
        V_STATUS_LOGIN IN VARCHAR2 ,
        V_STATUS_LOGOUT IN VARCHAR2 ,
        V_AUTOID IN VARCHAR2 ,
        V_REFAUTOID IN VARCHAR2 ,
        V_STATUS_VSD IN VARCHAR2 ,
        V_STRRESUlT IN VARCHAR2,
        V_STRMTCODE IN VARCHAR2,
        V_TLTXCD IN VARCHAR2,
        V_CUSTID IN VARCHAR2,
        P_RETURN  OUT VARCHAR2
    );
    PROCEDURE PROC_COMPLETE_TRANS_MANUAL
    (
        P_TRANID IN NUMBER,
        P_VSD_STATUS IN VARCHAR2 DEFAULT 'Y',
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_process_vsd_new
IS

-- Version 4.0626.2
-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- LinhPH   26/06/2025, Thêm hàm xử lý điện PRC_MT996
-- DUONGVV 26/06/2025, rem phần xly PRC_MT501REGI
-- Hieudt 28/10/2025 HDB.DSB.2024HDBDSB-2768

    PROCEDURE PRC_SEND_DATA_TO_VSD
    IS
        V_COUNT NUMBER := 0;
        V_RETURN NUMBER := 0;
        V_VSDSTS VARCHAR2(10) := 'N';
    BEGIN
        --pkg_log.LOGMSG('PRC_SEND_DATA_TO_VSD');
         V_COUNT   := 0;
        SELECT COUNT(*) INTO V_COUNT FROM SYSPARAMS WHERE UPPER(PARAMNAME) = 'CONNVSDSTS';
        IF V_COUNT = 1 THEN
            SELECT  UPPER(PARAMVALUE) INTO V_VSDSTS FROM SYSPARAMS WHERE UPPER(PARAMNAME) = 'CONNVSDSTS';
        END IF;
        IF V_VSDSTS = 'N' THEN
            RETURN;
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD IN ('2203') AND SE.DELETED = 0 AND SE.STATUS = 11;
        IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2203(V_RETURN);
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD IN ('2224') AND SE.DELETED = 0 AND SE.STATUS = 11;
        IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2224(V_RETURN);
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD IN ('2221') AND SE.DELETED = 0 AND SE.STATUS = 11;
        IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2221(V_RETURN);
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM NDTNN_CANHAN_TRANS ND WHERE ND.STATUS = 11 AND ND.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM NDTNN_CANHAN_TRANS ND WHERE ND.STATUS = 11 AND ND.DELETED = 0) LOOP

                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_1121(RN.ID, V_RETURN);
            END LOOP;
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM NDTNN_TOCHUC_TRANS ND WHERE ND.STATUS = 11 AND ND.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM NDTNN_TOCHUC_TRANS ND WHERE ND.STATUS = 11 AND ND.DELETED = 0) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_1122(RN.ID, V_RETURN);
            END LOOP;

        END IF;


        SELECT COUNT(1) INTO V_COUNT FROM cftran cf WHERE cf.TLTXCD IN ('1129') AND cf.DELETED = 0 AND cf.STATUS = 11;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1129') AND CF.DELETED = 0) LOOP
                PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_1129(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --Dong/M? tai kho?n
        SELECT COUNT(1) INTO V_COUNT FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1105','1102') AND CF.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF INNER JOIN AFMAST AF ON CF.AFACCTID = AF.AFACCTID WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1105','1102') AND CF.DELETED = 0 AND AF.DORF = 'D') LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_ACCOUNT_D(RN.TRANID,V_RETURN);
            END LOOP;

            FOR RN IN (SELECT * FROM CFTRAN CF INNER JOIN AFMAST AF ON CF.AFACCTID = AF.AFACCTID WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1105','1102') AND CF.DELETED = 0 AND AF.DORF = 'F') LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_ACCOUNT_F(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --Thay d?i thong tin tai kho?n
        SELECT COUNT(1) INTO V_COUNT FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1113') AND CF.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1113') AND CF.DELETED = 0) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_ACCOUNT_CHANGE(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        -- Hungnd update thêm gd Điều chỉnh thông tin NĐT trong nước/nước ngoài chưa sinh điện
        SELECT COUNT(1) INTO V_COUNT FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1125') AND CF.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1125') AND CF.DELETED = 0) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_ACCOUNT_CHANGE(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --Lien k?t tai kho?n/H?y lien k?t tai kho?n
        SELECT COUNT(1) INTO V_COUNT FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1123','1124') AND CF.DELETED = 0;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF INNER JOIN AFMAST AF ON CF.AFACCTID = AF.AFACCTID WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1123','1124') AND CF.DELETED = 0) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_LINKING_ACCOUNT(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        -- CQSH_NDTNN
        SELECT COUNT(1) INTO V_COUNT FROM cftran cf WHERE cf.TLTXCD IN ('1120') AND cf.DELETED = 0 AND cf.STATUS = 11;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CFTRAN CF WHERE CF.STATUS = 11 AND CF.TLTXCD IN ('1120') AND CF.DELETED = 0) LOOP
                PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_1120(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --MT595_AUTH: Xac nh?n phan b? quy?n
        SELECT COUNT(1) INTO V_COUNT FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3311') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3311') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_ALLOCATION_LIST_SEND(TO_CHAR(RN.TRANID),V_RETURN);
            END LOOP;
        END IF;

        --20230920_LinhPH_G?i xac nh?n ngh?a v? ky qu?
        SELECT COUNT(1) INTO V_COUNT FROM CSTRAN CS WHERE CS.STATUS = 11 AND CS.TLTXCD IN ('5514') AND CS.DELETED = 0 ORDER BY CS.TRANID DESC;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.STATUS = 11 AND CS.TLTXCD IN ('5514') AND CS.DELETED = 0 ORDER BY CS.TRANID DESC) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_OBLIGATION_CONFIRM(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --MT542RTNE: Hungnd Chuyển nhượng quyền mua (nội bộ/ra ngoài)
        SELECT COUNT(1) INTO v_count FROM catran CA WHERE ca.status = 11 AND ca.tltxcd IN ('3323','3321') AND ca.deleted = 0 ORDER BY ca.tranid DESC;
        IF v_count > 0 THEN
            FOR rn IN (SELECT * FROM catran ca WHERE ca.STATUS = 11 AND ca.TLTXCD IN ('3323','3321') AND ca.DELETED = 0 ORDER BY ca.TRANID DESC) LOOP
                IF rn.tltxcd = '3323' THEN
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_3323(RN.TRANID,V_RETURN);
                ELSIF rn.tltxcd = '3321' THEN
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_3321(RN.TRANID,V_RETURN);
                END IF;
            END LOOP;
        END IF;

        --20231208_LinhPH_MT565NE: Đăng ký quyền chuyển đổi trái phiếu thành cổ phiếu
        SELECT COUNT(1) INTO V_COUNT FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3343') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3343') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC) LOOP
                PKG_KRX_VSD_SENDDATA_DETAIL.PRC_REGISTER_CONVERSION(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        --20231208_LinhPH_MT565NE: Đăng ký quyền chuyển đổi trái phiếu thành tiền
        SELECT COUNT(1) INTO V_COUNT FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3394') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC;
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CATRAN CA INNER JOIN CAMAST CAM ON CA.CAID = CAM.CAID WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3394') AND CA.DELETED = 0 AND CAM.VSDCAID IS NOT NULL ORDER BY CA.TRANID DESC) LOOP
                PKG_KRX_VSD_SENDDATA_DETAIL.PRC_REGISTER_CONVERSION_TO_MONEY(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

       select count(0) into V_COUNT from (
        SELECT T.TRANID, T.TXDATE, T.TXNUM, T.BUSDATE, T.TLTXCD, T.TXDESC, A.AFACCTNO, C.FULLNAME FULLNAME, T.SYMBOL, T.QUANTITY, T.STATUS, A1.vn_cdcontent STATUSTXT,
        T.CO_AFACCTNO, T.CO_AFACCTNAME CO_ACCOUNT, U1.TLNAME MAKER, U2.TLNAME CHECKER, T.TLID
        FROM SETRAN T, CFMAST C, AFMAST A, TLPROFILES U1, TLPROFILES U2, ALLCODE A1, BRGRP B, krx_vsd_afconfirm krx
        WHERE T.TLTXCD = '2231' AND T.STATUS = 11 AND T.DELETED = 0
        AND C.DELETED = 0 AND A.DELETED = 0 AND U1.DELETED = 0 AND U2.DELETED (+) = 0 AND C.CIFNO = A.CIFNO AND T.AFACCTID = A.AFACCTID AND T.TLID = U1.TLID
        AND T.CHKID = U2.TLID (+) AND A1.CDTYPE = 'SYSTEM' AND A1.CDNAME = 'TRANSTS' AND T.STATUS = A1.CDVAL
        AND C.BRID = B.BRID
        and krx.cifno(+) = c.cifno);
         IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_MT540_2231(V_RETURN);
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_MT504_2231(V_RETURN);
        END IF;

        select count(0) into V_COUNT from (SELECT T.TRANID, T.TXDATE, T.TXNUM, T.BUSDATE, T.TLTXCD, T.TXDESC, A.AFACCTNO, C.FULLNAME FULLNAME, T.SYMBOL, T.QUANTITY, T.STATUS, A1.vn_cdcontent STATUSTXT,
                T.CO_AFACCTNO, T.CO_AFACCTNAME CO_ACCOUNT, U1.TLNAME MAKER, U2.TLNAME CHECKER, T.TLID,T.OVRRQS,T.BRID,T.DATECONTRACT,A.CIFNO,krx.sidn,T.NOI_NHAN_PHONG_TOA
            FROM SETRAN T, CFMAST C, AFMAST A, TLPROFILES U1, TLPROFILES U2, ALLCODE A1, BRGRP B,  krx_vsd_afconfirm krx
            WHERE T.TLTXCD = '2331' AND C.DELETED = 0 AND A.DELETED  = 0 AND T.STATUS = 11 AND U1.DELETED (+) = 0 AND U2.DELETED (+) = 0 AND C.CIFNO = A.CIFNO AND T.AFACCTID = A.AFACCTID AND T.TLID = U1.TLID (+)
                AND T.CHKID = U2.TLID (+) AND A1.CDTYPE (+) = 'SYSTEM' AND A1.CDNAME (+) = 'TRANSTS' AND T.STATUS = A1.CDVAL (+)
                AND C.BRID = B.BRID
                and krx.cifno (+)= C.cifno);
        IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_MT540_2331(V_RETURN);
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_MT504_2331(V_RETURN);
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD IN ('2232') AND SE.DELETED = 0 AND SE.STATUS = 11;
         IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM SETRAN SE WHERE SE.TLTXCD IN ('2232') AND SE.DELETED = 0 AND SE.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2232(RN.TRANID, V_RETURN);
            END LOOP;
        END IF;

        -- 20240123 - DUYNT  THÊM PHẦN GIẢI TOẢ CẦM CỐ 1 PHẦN NHIỀU MÃ CK ---
        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD IN ('2254') AND SE.DELETED = 0 AND SE.STATUS = 11;
         IF V_COUNT > 0 THEN
         --PKG_LOG.LOGMSG('DUYNT LOG 2254');
            FOR RN IN (SELECT * FROM SETRAN SE WHERE SE.TLTXCD IN ('2254') AND SE.DELETED = 0 AND SE.STATUS = 11) LOOP
            -- SINH 542
                PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2254_542(RN.TRANID, V_RETURN);
            -- SINH 505
                --PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2254(RN.TRANID, V_RETURN);
            END LOOP;
        END IF;

        -- duongvv xly nghi?p v? lien quan d?n ky qu? CS
        SELECT COUNT(1) INTO V_COUNT FROM CSTRAN CS WHERE CS.TLTXCD IN ('5511','5512','5513','5515','5516') AND CS.DELETED = 0 AND CS.STATUS = 11;
         IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.TLTXCD IN ('5511') AND CS.DELETED = 0 AND CS.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_5511(RN.TRANID, V_RETURN);
            END LOOP;
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.TLTXCD IN ('5512') AND CS.DELETED = 0 AND CS.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_5512(RN.TRANID, V_RETURN);
            END LOOP;
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.TLTXCD IN ('5513') AND CS.DELETED = 0 AND CS.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_5513(RN.TRANID, V_RETURN);
            END LOOP;
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.TLTXCD IN ('5515') AND CS.DELETED = 0 AND CS.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_5515(RN.TRANID, V_RETURN);
            END LOOP;
            FOR RN IN (SELECT * FROM CSTRAN CS WHERE CS.TLTXCD IN ('5516') AND CS.DELETED = 0 AND CS.STATUS = 11) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_5516(RN.TRANID, V_RETURN);
            END LOOP;
        END IF;

         --MT540NER: Xác nhận nhận ck từ ngoài vào
        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.STATUS = 11 AND SE.TLTXCD IN ('2243','2356');
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM SETRAN SE WHERE SE.STATUS = 11 AND SE.TLTXCD IN ('2243','2356')) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_CKTUNGOAI_2243(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;
        SELECT COUNT(1) INTO V_COUNT FROM CATRAN CA WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3314','3350');
        IF V_COUNT > 0 THEN
            FOR RN IN (SELECT * FROM CATRAN CA WHERE CA.STATUS = 11 AND CA.TLTXCD IN ('3314','3350')) LOOP
                    PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_CKTUNGOAI_3314(RN.TRANID,V_RETURN);
            END LOOP;
        END IF;

        SELECT COUNT(1) INTO V_COUNT FROM SETRAN SE WHERE SE.TLTXCD = 2211 AND SE.DELETED = 0 AND SE.STATUS = 11;
         IF V_COUNT > 0 THEN
            PKG_KRX_VSD_SENDDATA_DETAIL.PRC_SEND_TLLOG_2211(V_RETURN);
        END IF;

        --20230926 HUNGTD THEM GD NOP TIEN MUA
        SELECT COUNT(0) INTO V_COUNT FROM CATRAN A WHERE A.TLTXCD = '3331' AND A.STATUS = '11' AND A.DELETED = 0;
        IF V_COUNT > 0 THEN
           PKG_KRX_VSD_SENDDATA_DETAIL_CA.PROC_SEND_NOPTIENMUA(V_RETURN);
        END IF;

    EXCEPTION WHEN OTHERS  THEN
        PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        COMMIT;
    END ;

    -- Hungnd thêm đối số mặc định vào để chỉ xử lý đúng gd select
    PROCEDURE PRC_RECEIVE_DATA_FROM_VSD
    (
        P_TRANID NUMBER DEFAULT 0
    )
    IS
        V_COUNT NUMBER := 0;
        V_RETURN NUMBER := 0;
        V_VSDSTS VARCHAR2(10) := 'N';
        v_autoid  VARCHAR(200);
        v_strResult  VARCHAR(200);
        v_strNote  VARCHAR(200);
        v_txnum  VARCHAR(200);
        v_strMTCODE  VARCHAR(200);
        v_brid  VARCHAR(200);
        v_refAutoId  VARCHAR(200);
        v_custid  VARCHAR(200);
        v_busdate  VARCHAR(200);
        v_tltxcd  VARCHAR(200);
        v_tlid  VARCHAR(200);
        v_custodycd  VARCHAR(200);
        v_biccode  VARCHAR(200);
        v_symbol  VARCHAR(200);
        v_qtty  VARCHAR(200);
        v_fullname  VARCHAR(200);
        v_address  VARCHAR(200);
        v_afacctno  VARCHAR(200);
        v_afacctid VARCHAR(200);
        --them
        v_detail  VARCHAR(200);
        v_mt  VARCHAR(200);
        v_sidc  VARCHAR(200);
        v_pcod  VARCHAR(200);
        v_type  VARCHAR(200);
        v_market VARCHAR(200);
        v_caid VARCHAR(200);

        --Them thq
        v_seme  VARCHAR(200);
        v_isin  VARCHAR(200);

        --Them s? Cif
        v_cifno  VARCHAR(200);
        --0: oke.  -1: no oke
        lngErr NUMBER := 0;

        --3:X? ly thanh cong,  -3:x? ly th?t b?i
        v_statusE  VARCHAR(200) := '2';
        TXSTATUS_STPLOGOUT  VARCHAR(200) := '3';
        v_TXSTATUS_STPLOGIN  VARCHAR(200) := '2';
        statusVSD  VARCHAR(200) := '1';

        V_COUNT_CHECK NUMBER := 0;
        V_CHECK_548 number := 0;

        CURSOR CUR_REV_MSG IS
        (
            SELECT * FROM
            (
                (
                    SELECT S.TXNUM, S.AUTOID, S.REFAUTOID, S.VSDREFNUM, S.MTCODE, S.TXDATE, S.TXTIME, S.TXSTATUS, S.FLD01, S.FLD02, S.FLD03, SO.FLD30, SO.BUSDATE, SO.TLID,
                        S.FLD04, SO.FLD05, S.FLD06, SO.FLD06 FLD06SO, S.FLD07, S.FLD08, S.FLD09, S.FLD10, SO.FLD10 FLD10SO, S.FLD11, S.FLD12,  S.FLD13, S.FLD14, S.FLD15, SO.BRID BRID, SO.FLD30 AS CUSTID, SO.TLTXCD, SO.FLD21,
                        SO.FLD26, SO.FLD17, SO.FLD16, SO.FLD32, SO.FLD27, SO.FLD06 FULLNAME, SO.FLD13 ADDRESS,S.FLD40 VSDFILE,SO.FLD37,
                        --Them
                        S.FLD39, S.FLD41, S.FLD42 ,S.FLD43, S.FLD44, S.FLD45, S.FLD40
                    FROM krx_stplogin S
                    join krx_stplogout SO on S.TXNUM = SO.TXNUM and so.autoid = s.refautoid AND S.TXSTATUS = '1'
                )

               --duongvv xly lấy những bản ghi trong krx_stplogin mà ko join với krx_stplogout
                UNION ALL
                SELECT * FROM
                (
                    (
                        SELECT S.TXNUM, S.AUTOID, S.REFAUTOID, S.VSDREFNUM, S.MTCODE, S.TXDATE, S.TXTIME, S.TXSTATUS, S.FLD01, S.FLD02, S.FLD03, SO.FLD30, SO.BUSDATE, SO.TLID,
                        S.FLD04, SO.FLD05, S.FLD06, SO.FLD06 FLD06SO, S.FLD07, S.FLD08, S.FLD09, S.FLD10, SO.FLD10 FLD10SO, S.FLD11, S.FLD12,  S.FLD13, S.FLD14, S.FLD15, SO.BRID BRID, SO.FLD30 AS CUSTID, SO.TLTXCD, SO.FLD21,
                        SO.FLD26, SO.FLD17, SO.FLD16, SO.FLD32, SO.FLD27, SO.FLD06 FULLNAME, SO.FLD13 ADDRESS,S.FLD40 VSDFILE,SO.FLD37,
                        --Them
                        S.FLD39, S.FLD41, S.FLD42 ,S.FLD43, S.FLD44, S.FLD45, S.FLD40
                        FROM krx_stplogin S
                        left join krx_stplogout SO on S.TXNUM = SO.TXNUM and so.autoid = s.refautoid AND S.TXSTATUS = '1'
                    )
                ) B
                WHERE B.MTCODE in
                (
                    '505','548','504','542NOTI','598NT_CS','542CORE','506','540NOTI','542PARE','542MOST','586','501REGI', '996'
                ) and B.TXSTATUS = 1
            )
       );
       MTCODECOREISNOTPROCESSED VARCHAR2(20) := '544';

    BEGIN

        SELECT COUNT(1) INTO V_COUNT FROM SYSPARAMS WHERE UPPER(PARAMNAME) = 'CONNVSDSTS';
        IF V_COUNT > 0 THEN
            SELECT UPPER(PARAMVALUE) INTO V_VSDSTS FROM SYSPARAMS WHERE UPPER(PARAMNAME) = 'CONNVSDSTS';
        END IF;

        --PKG_LOG.LOGMSG('PRC_RECEIVE_DATA_FROM_VSD: V_VSDSTS = '||V_VSDSTS);
        IF V_VSDSTS = 'N' THEN
            RETURN;
        END IF;

        --PKG_LOG.LOGMSG('PRC_RECEIVE_DATA_FROM_VSD: V_COUNT = '||V_COUNT);

        FOR ROW_MSG IN CUR_REV_MSG LOOP

             --20250930 hungtd gan lai bien nay = 0 do gap loi dien truoc ma xu ly loi thi dien sau cũng bị update status = 4
            V_RETURN := 0;
            --end 20250930 hungtd gan lai bien nay = 0 do gap loi dien truoc ma xu ly loi thi dien sau cũng bị update status = 4


            IF P_TRANID <> 0 AND P_TRANID <> ROW_MSG.txnum THEN
                CONTINUE;
            END IF;

            --A: vsd ch?p nh?n di?n g?i len nh?ng ch?a ph?n h?i, R: vsd khong ch?p nh?n di?n g?i len, Y: vsd d?ng y v? nghi?p v?, N: vsd khong d?ng y nghi?p v? , P: vsd dang x? ly
            CASE ROW_MSG.FLD01
            WHEN 'A' THEN
                 TXSTATUS_STPLOGOUT := '31';
                 v_TXSTATUS_STPLOGIN := '3';
                 statusVSD := 'P';
            --Khong chap nhan dien gui len
            WHEN 'R' THEN
                TXSTATUS_STPLOGOUT := '32';
            WHEN 'Y' THEN
                TXSTATUS_STPLOGOUT := '30';
                statusVSD := 'C';
            WHEN 'N' THEN
                TXSTATUS_STPLOGOUT := '33';
                statusVSD := 'R';
            ELSE
                v_TXSTATUS_STPLOGIN := '2';
            END CASE;

            -- duongvv check điện 548 với FLD01 = P thì cho tiếp tục chạy
            IF (ROW_MSG.FLD01 = 'P' AND ROW_MSG.MTCODE = '548') THEN
                V_CHECK_548 := 1;
            END IF;
            IF (ROW_MSG.FLD01 = 'P' AND V_CHECK_548 = 0) OR (ROW_MSG.MTCODE = 'MT542STNE' AND INSTR(MTCODECOREISNOTPROCESSED, ROW_MSG.FLD39) > 0) OR (ROW_MSG.MTCODE = 'MT542RTNE' AND INSTR(MTCODECOREISNOTPROCESSED, ROW_MSG.FLD39) > 0) THEN
                UPDATE KRX_STPLOGIN S SET S.txstatus = v_TXSTATUS_STPLOGIN WHERE S.AUTOID = ROW_MSG.AUTOID;
                   CONTINUE;
            END IF;

            IF ROW_MSG.FLD01 <> 'E' OR  ROW_MSG.FLD01 is null THEN -- TRANG THAI TU CHOI HUY GIAO DICH
                PKG_LOG.LOGMSG('Duongvv lay ra ROW_MSG.TXNUM: '|| ROW_MSG.TXNUM || '- V_RESULT' ||  V_RETURN  || '- MTCODE' ||  ROW_MSG.MTCODE ) ;
                -- Xac nhan mo TK
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598O') OR (ROW_MSG.MTCODE = 'MT598/700') THEN
                        V_SIDC := ROW_MSG.FLD41;
                        V_PCOD := ROW_MSG.FLD42;
                        V_TXNUM := ROW_MSG.TXNUM;
                        V_AFACCTID := ROW_MSG.FLD30;
                        V_TYPE := ROW_MSG.FLD01;

                        SELECT CIFNO INTO V_CIFNO FROM AFMAST WHERE AFACCTID = ROW_MSG.FLD30;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_OPEND_ACCOUNT(V_CIFNO,V_TXNUM,V_AFACCTID,V_TYPE, V_SIDC, V_PCOD, V_RETURN);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;

                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Xac nhan dong TK(NAK/REJECT)
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598C') OR (ROW_MSG.MTCODE = 'MT598/701') THEN
                        v_sidc := ROW_MSG.FLD41;
                        v_pcod := ROW_MSG.FLD42;
                        v_txnum := ROW_MSG.TXNUM;
                        v_afacctid := ROW_MSG.FLD30;
                        v_type := ROW_MSG.FLD01;

                        SELECT CIFNO INTO v_cifno FROM AFMAST WHERE AFACCTID = ROW_MSG.FLD30;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_CLOSE_ACCOUNT(v_txnum,v_afacctid,v_type, lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;

                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Xac nhan dong TK(ACCEPT)
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598C') OR (ROW_MSG.MTCODE = 'MT598/701') THEN
                        v_sidc := ROW_MSG.FLD41;
                        v_pcod := ROW_MSG.FLD42;
                        v_txnum := ROW_MSG.TXNUM;
                        v_afacctid := ROW_MSG.FLD30;
                        v_type := ROW_MSG.FLD01;

                        SELECT CIFNO INTO v_cifno FROM AFMAST WHERE AFACCTID = ROW_MSG.FLD30;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_CLOSE_ACCOUNT_ALL(v_txnum,v_afacctid,v_type, lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;

                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                 --S?a thong tin TK(MODI)
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598/707') AND ROW_MSG.TLTXCD = '1113' THEN
                        v_txnum := ROW_MSG.TXNUM;
                        v_type := ROW_MSG.FLD01;

                        SELECT CIFNO INTO v_cifno FROM CFTRAN WHERE TRANID = v_txnum;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_ACCOUNT_CHANGE(v_cifno,v_txnum,v_type, lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;

                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- duongvv Huỷ Cấp MSGD
                IF (ROW_MSG.MTCODE = 'MT598/703') AND ROW_MSG.TLTXCD = '1129' THEN
                    IF  ROW_MSG.FLD01 = 'Y' THEN
                         PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_HUYMSGD_1129(ROW_MSG.TXNUM, 'Y', V_RETURN);
                    ELSIF ROW_MSG.FLD01 = 'N' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_HUYMSGD_1129(ROW_MSG.TXNUM, 'N', V_RETURN);
                    ELSIF ROW_MSG.FLD01 = 'R' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_HUYMSGD_1129(ROW_MSG.TXNUM, 'R', V_RETURN);
                    END IF;
                END IF;


                --LINHPH_Lien k?t/H?y lien k?t tai kho?n
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598/702') AND ROW_MSG.TLTXCD = '1123' THEN
                        v_txnum := ROW_MSG.TXNUM;
                        v_afacctno := ROW_MSG.FLD06SO;
                        v_market := ROW_MSG.FLD10SO;
                        v_type := ROW_MSG.FLD01;

                        SELECT CIFNO INTO v_cifno FROM CFTRAN WHERE TRANID = v_txnum;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_LINK_ACCOUNT(v_txnum,v_afacctno,v_market,v_type, lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;

                    IF (ROW_MSG.MTCODE = 'MT598/702') AND ROW_MSG.TLTXCD = '1124' THEN
                        v_txnum := ROW_MSG.TXNUM;
                        v_afacctno := ROW_MSG.FLD06SO;
                        v_market := ROW_MSG.FLD10SO;
                        v_type := ROW_MSG.FLD01;

                        SELECT CIFNO INTO v_cifno FROM CFTRAN WHERE TRANID = v_txnum;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_UNLINK_ACCOUNT(v_txnum,v_afacctno,v_market,v_type, lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- Xac nhan phan b? th?c hi?n quy?n
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT595CF') THEN
                        v_txnum := ROW_MSG.TXNUM;
                        v_type := ROW_MSG.FLD01;

                        SELECT CAID INTO v_caid FROM CATRAN WHERE TRANID = v_txnum;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_ALLOCATION_LIST_SEND(v_txnum,v_caid,v_type,lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;

                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Hungnd: Chuyen quyen so huu ho so NDTNN
                BEGIN
                    IF (row_msg.mtcode = 'MT598/704') THEN
                        v_txnum := row_msg.txnum;
                        v_type := row_msg.fld01;

                        PKG_KRX_PROCESS_RECV_VSD.PRC_CQSH_NDTNN(v_txnum,v_type,lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG('MT598/704 TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- Xac nh?n ngh?a v? ky qu?
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598/904') THEN
                        v_txnum := ROW_MSG.TXNUM;
                        v_type := ROW_MSG.FLD01;
                         If v_type = 'A' THEN
                            TXSTATUS_STPLOGOUT := '30';
                        END IF;

                        --Them g?i d?n th? t?c c?n x? ly
                        PKG_KRX_PROCESS_RECV_VSD.PRC_OBLIGATION_CONFIRM(v_txnum,v_type,lngErr);
                        IF lngErr <> 0 THEN
                            v_statusE :=-3;
                        END IF;

                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Luu ky
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT540NE' OR ROW_MSG.MTCODE = 'MT548' OR ROW_MSG.MTCODE = 'MT544') AND ROW_MSG.TLTXCD = '2203' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_LUU_KY_CK(ROW_MSG.TXNUM, ROW_MSG.FLD01, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Cap MGD NDTNN
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT598/707') AND ROW_MSG.TLTXCD = '1121' THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_CANHAN_CK(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'A' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_CANHAN_CK(ROW_MSG.TXNUM, 'A', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_CANHAN_CK(ROW_MSG.TXNUM, 'R', V_RETURN);
                         ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_CANHAN_CK(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        END IF;
                    END IF;

                    IF (ROW_MSG.MTCODE = 'MT598/707') AND ROW_MSG.TLTXCD = '1122' THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_TOCHUC_CK(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'A' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_TOCHUC_CK(ROW_MSG.TXNUM, 'A', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_TOCHUC_CK(ROW_MSG.TXNUM, 'R', V_RETURN);
                         ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NDTNN_TOCHUC_CK(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- C?M C? CK
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT540MORNE') AND ROW_MSG.TLTXCD = '2231' THEN
                    PKG_LOG.LOGMSGALL('MT540MORNE Duongvv lay ra ROW_MSG.TXNUM: '|| ROW_MSG.TXNUM || '- V_RESULT' ||  V_RETURN ) ;
                         IF  ROW_MSG.FLD01 = 'N' THEN
                            --PKG_LOG.LOGMSGALL('duongvv check01 MT540MORNE') ;
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT504MORNE' and fld01 = 'N' and txstatus <> 1;
                            if (V_COUNT_CHECK = 0) then
                                --PKG_LOG.LOGMSGALL('duongvv check01 MT540MORNE - ' ||  ROW_MSG.TXNUM) ;
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE(ROW_MSG.TXNUM, 'N', V_RETURN);
                             end if;
                        end if;
                        if ROW_MSG.FLD01 = 'R' THEN
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT504MORNE' and fld01 = 'R' and txstatus <> 1;
                            if (V_COUNT_CHECK = 0) then
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE(ROW_MSG.TXNUM, 'R', V_RETURN);
                            end if;
                        end if;
                        if ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        END IF;
                    END IF;

                    IF (ROW_MSG.MTCODE = 'MT504MORNE') AND ROW_MSG.TLTXCD = '2231' THEN
                         IF  ROW_MSG.FLD01 = 'N' THEN
                             --PKG_LOG.LOGMSGALL('duongvv check02 MT504MORNE') ;
                             select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT540MORNE' and fld01 = 'N' and txstatus <> 1;
                             if (V_COUNT_CHECK = 0) then
                                --PKG_LOG.LOGMSGALL('duongvv check02 MT504MORNE - ' || ROW_MSG.TXNUM) ;
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT504MORNE(ROW_MSG.TXNUM, 'N', V_RETURN);
                             end if;
                        end if;
                        if ROW_MSG.FLD01 = 'R' THEN
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT540MORNE' and fld01 = 'R' and txstatus <> 1;
                            if  (V_COUNT_CHECK = 0) then
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT504MORNE(ROW_MSG.TXNUM, 'R', V_RETURN);
                            end if;
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- Cầm cố nhiều mã chứng khoán
                BEGIN
                    IF (  (ROW_MSG.MTCODE = 'MT540MORNE') AND ROW_MSG.TLTXCD = '2331' ) THEN
                        --PKG_LOG.LOGMSG('MT540MORNE Duongvv lay ra ROW_MSG.TXNUM: '|| ROW_MSG.TXNUM || '- V_RESULT' ||  V_RETURN ) ;
                        IF  ROW_MSG.FLD01 = 'N' THEN
                            --PKG_LOG.LOGMSG('duongvv check01 MT540MORNE') ;
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT504MORNE' and fld01 = 'N' and txstatus <> 1;
                            if (V_COUNT_CHECK = 0) then
                                --PKG_LOG.LOGMSG('duongvv check01 MT540MORNE - ' ||  ROW_MSG.TXNUM) ;
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE_2331(ROW_MSG.TXNUM, 'N', V_RETURN);
                             end if;
                        end if;
                        if ROW_MSG.FLD01 = 'R' THEN
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT504MORNE' and fld01 = 'R' and txstatus <> 1;
                            if (V_COUNT_CHECK = 0) then
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE_2331(ROW_MSG.TXNUM, 'R', V_RETURN);
                            end if;
                        end if;
                        if ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE_2331(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        END IF;
                    END IF;

                    IF ((ROW_MSG.MTCODE = 'MT504MORNE') AND ROW_MSG.TLTXCD = '2331' ) THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             --PKG_LOG.LOGMSG('duongvv check02 MT504MORNE') ;
                             select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT540MORNE' and fld01 = 'N' and txstatus <> 1;
                             if (V_COUNT_CHECK = 0) then
                                --PKG_LOG.LOGMSG('duongvv check02 MT504MORNE - ' || ROW_MSG.TXNUM) ;
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT504MORNE(ROW_MSG.TXNUM, 'N', V_RETURN);
                             end if;
                        end if;

                        if ROW_MSG.FLD01 = 'R' THEN
                            select count(0) into V_COUNT_CHECK from krx_stplogin where txnum = ROW_MSG.TXNUM and mtcode = 'MT540MORNE' and fld01 = 'R' and txstatus <> 1;
                            if  (V_COUNT_CHECK = 0) then
                                PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT504MORNE(ROW_MSG.TXNUM, 'R', V_RETURN);
                            end if;
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- GI?I TO? C?M C? CK
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT542ACQNE') AND ROW_MSG.TLTXCD = '2232' THEN
                         IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE(ROW_MSG.TXNUM, 'R', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                BEGIN
                    IF ( (ROW_MSG.MTCODE = 'MT542ACQNE') AND ROW_MSG.TLTXCD = '2254' ) THEN

                        PKG_LOG.LOGMSG('MT542ACQNE 2254 ROW_MSG.TXNUM = ' || ROW_MSG.TXNUM);

                         IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(ROW_MSG.TXNUM, 'N', '', '', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'A' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(ROW_MSG.TXNUM, 'A', '', '', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(ROW_MSG.TXNUM, 'R',ROW_MSG.REFAUTOID, '', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(ROW_MSG.TXNUM, 'Y','', '', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'P' AND ROW_MSG.FLD45 = 'CGEN' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(ROW_MSG.TXNUM, 'P', ROW_MSG.FLD44, '', V_RETURN);
                        END IF;
                    END IF;

                    IF ( (ROW_MSG.MTCODE = 'MT505ACQNE') AND ROW_MSG.TLTXCD = '2254' ) THEN

                        PKG_LOG.LOGMSG('MT505ACQNE 2254 ROW_MSG.TXNUM = ' || ROW_MSG.TXNUM);

                         IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT505ACQNE(ROW_MSG.TXNUM, 'N',  V_RETURN);

                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT505ACQNE(ROW_MSG.TXNUM, 'R', V_RETURN);

                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Chuyen khoan chung khoan
                BEGIN
                    IF ROW_MSG.MTCODE = 'MT542STNE' AND ROW_MSG.FLD01 <> 'A' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_CHUYENKHOAN_CK(v_tranid=> ROW_MSG.TXNUM, v_result=> ROW_MSG.FLD01,v_fld37=>ROW_MSG.FLD37, p_return=> V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Nhan chuyen khoan chung khoan tu ngoai vao
                BEGIN
                    IF ROW_MSG.MTCODE = '544' THEN
                        --Them g?i d?n th? t?c c?n x? ly
                        v_statusE := '3';
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Hungnd: hoàn tất chuyển nhượng quyền mua
                BEGIN
                    IF ROW_MSG.MTCODE = 'MT542RTNE' AND ROW_MSG.FLD01 <> 'A' THEN
                        IF row_msg.tltxcd = '3323' THEN -- ra ngoài
                            V_TXNUM := ROW_MSG.TXNUM;
                            V_TYPE := ROW_MSG.FLD01;
                            SELECT CAID INTO v_caid FROM CATRAN WHERE TRANID = v_txnum;
                            --PKG_LOG.LOGMSG('Hungnd_Rev_MT542RTNE: refautoid: ' || ROW_MSG.REFAUTOID);
                            PKG_KRX_PROCESS_RECV_VSD.PRC_TRANSRIGHTOFFOUTWARD(V_TXNUM, V_CAID, V_TYPE, V_RETURN);
                        ELSIF row_msg.tltxcd = '3321' THEN -- nội bộ
                            V_TXNUM := ROW_MSG.TXNUM;
                            V_TYPE := ROW_MSG.FLD01;
                            SELECT CAID INTO v_caid FROM CATRAN WHERE TRANID = v_txnum;
                            --PKG_LOG.LOGMSG('Hungnd_Rev_MT542RTNE: refautoid: ' || ROW_MSG.REFAUTOID);
                            PKG_KRX_PROCESS_RECV_VSD.PRC_TRANSRIGHTOFFINWARD(V_TXNUM, V_CAID, V_TYPE, V_RETURN);
                        END IF;
                        v_statusE := '3';
                    END IF;
                EXCEPTION WHEN OTHERS THEN
                    PKG_LOG.LOGMSG('HUNGND TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                 --duongvv nhận ck từ ngoài vào (quyền và lưu ký)
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT540NER') AND ROW_MSG.TLTXCD = '2243' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(ROW_MSG.TXNUM, ROW_MSG.FLD01,ROW_MSG.TLTXCD,V_RETURN);
                    ELSIF (ROW_MSG.MTCODE = 'MT540NER') AND ( ROW_MSG.TLTXCD = '3314' OR  ROW_MSG.FLD40 = 'MT592' )THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(ROW_MSG.TXNUM, ROW_MSG.FLD01,ROW_MSG.TLTXCD,V_RETURN);
                    ELSIF (ROW_MSG.MTCODE = 'MT540NER') AND ROW_MSG.TLTXCD = '2356' THEN -- Hungnd yêu cầu nhận ck từ ngoài kèm mã đối ứng
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(ROW_MSG.TXNUM, ROW_MSG.FLD01,ROW_MSG.TLTXCD,V_RETURN);
                    ELSIF (ROW_MSG.MTCODE = 'MT540NER') AND ROW_MSG.TLTXCD = '3350' THEN -- Hungnd yêu cầu nhận quyền từ ngoài kèm mã đối ứng
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(ROW_MSG.TXNUM, ROW_MSG.FLD01,ROW_MSG.TLTXCD,V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --D? ngh? ky qu?
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT103CS') AND ROW_MSG.TLTXCD = '5511' THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5511(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5511(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5511(ROW_MSG.TXNUM, 'R', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --duongvv xác nhận giao dịch
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT530TSCF') AND ( ROW_MSG.TLTXCD in ('5515','5516')  ) THEN
                        IF  ROW_MSG.FLD01 = 'Y' AND ROW_MSG.FLD06 = 'RECV' AND ROW_MSG.TLTXCD = '5515' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_XNGD_5515(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R'  AND ROW_MSG.TLTXCD = '5515' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_XNGD_5515(ROW_MSG.TXNUM, 'R', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' AND ROW_MSG.FLD06 = 'ERR' AND ROW_MSG.TLTXCD = '5516' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_TCXNGD_5516(ROW_MSG.TXNUM, 'Y', V_RETURN);
                         ELSIF ROW_MSG.FLD01 = 'R'  AND ROW_MSG.TLTXCD = '5516' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_TCXNGD_5516(ROW_MSG.TXNUM, 'R', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Ycau chuy?n ti?n ky qu?
                 BEGIN
                    IF (ROW_MSG.MTCODE = 'MT103CS') AND ROW_MSG.TLTXCD = '5512' THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5512(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5512(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5512(ROW_MSG.TXNUM, 'R', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Ycau chuy?n ti?n thanh toan
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT103CS') AND ROW_MSG.TLTXCD = '5513' THEN
                        IF  ROW_MSG.FLD01 = 'N' THEN
                             PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5513(ROW_MSG.TXNUM, 'N', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5513(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5513(ROW_MSG.TXNUM, 'R', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --Rút CK
                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT542WSNE') AND ROW_MSG.TLTXCD = '2211' THEN
                        IF ROW_MSG.FLD01 = 'R' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_RUTCK_2211(ROW_MSG.TXNUM, 'R', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'Y' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_RUTCK_2211(ROW_MSG.TXNUM, 'Y', V_RETURN);
                        ELSIF ROW_MSG.FLD01 = 'N' THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_RUTCK_2211(ROW_MSG.TXNUM, 'N', V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --duongvv xly điện nhận về giải-phong toả ck
                /* BEGIN
                    IF (ROW_MSG.MTCODE = '504')  THEN -- Phong tỏa chứng khoán (yêu cầu tạm giữ)
                         PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_PHONGTOACK_YCAUTAMGIU(ROW_MSG.AUTOID, V_RETURN);
                    ELSIF (ROW_MSG.MTCODE = '542NOTI')  THEN -- Giải tỏa chứng khoán(giải tỏa tạm giữ)
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_GIAITOACK_GTOATAMGIU(ROW_MSG.AUTOID, V_RETURN);
                    ELSIF (ROW_MSG.MTCODE = '505')  THEN -- Giải tỏa chứng khoán(giải tỏa tạm giữ) 1 phần
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_GIAITOACK_GTOATAMGIU_1PHAN(ROW_MSG.AUTOID, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;*/



                --duongvv xly điện nhận về giải-phong toả ck
                BEGIN
                    IF (ROW_MSG.MTCODE = '504')  THEN -- Phong tỏa chứng khoán (yêu cầu tạm giữ)
                        PKG_KRX_PROCESS_RECV_VSD.PRC_504_PHONGTOA(ROW_MSG.VSDREFNUM, V_RETURN);
                    END IF;

                    IF ROW_MSG.MTCODE = '548' AND ROW_MSG.FLD01 = 'P' AND ROW_MSG.FLD03 = 'NOTICE' THEN -- Giải tỏa chứng khoán(giải tỏa tạm giữ) 1 phần
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_548_PHANHOI505_GIAITOA_1P(ROW_MSG.AUTOID, 'P', V_RETURN);
                     END IF;

                    IF ROW_MSG.MTCODE = '542CORE' AND ROW_MSG.FLD03 = 'NOTICE' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MT542_GTTBTAMGIU(ROW_MSG.AUTOID, V_RETURN);
                    END IF;

                    IF ROW_MSG.MTCODE = '506' AND ROW_MSG.FLD01 = 'Y' AND ROW_MSG.FLD03 = 'NOTICE' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MT506_GTTBTAMGIU_1P(ROW_MSG.AUTOID, V_RETURN);
                    END IF;

                    IF ROW_MSG.MTCODE = '505' AND ROW_MSG.FLD03 = 'NOTICE' THEN
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MT505_GTTBTAMGIU_1P(ROW_MSG.AUTOID, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --duongvv xly Nhận điện xác nhận Upload Giao dịch lưu ký từ VSD
                /*BEGIN
                        IF (ROW_MSG.MTCODE = '544')  and ROW_MSG.FLD03 = 'NOTICE' AND ROW_MSG.FLD15='REGI' THEN -- Phong tỏa chứng khoán (yêu cầu tạm giữ)
                              PKG_KRX_PROCESS_RECV_VSD.PRC_MT544_XNHANVSD(ROW_MSG.AUTOID, V_RETURN);
                        END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;*/

                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT565NE') AND ( ROW_MSG.TLTXCD = '3343'  ) THEN
                        V_COUNT  := 0;
                        PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3343(ROW_MSG.TXNUM, ROW_MSG.FLD01, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT565NE') AND ( ROW_MSG.TLTXCD = '3394'  ) THEN
                        V_COUNT  := 0;
                        PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3394(ROW_MSG.TXNUM, ROW_MSG.FLD01, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                BEGIN
                    IF (ROW_MSG.MTCODE = 'MT565NE') AND ROW_MSG.TLTXCD = '3331' THEN
                        V_COUNT  := 0;
                        ---20250409 fld01 = P(dien pending) thi giu nguyen trang thai
                        -- status <> P <> A thi moi update
                        IF ROW_MSG.FLD01 NOT IN ( 'P', 'A') THEN
                           PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3331(ROW_MSG.TXNUM, ROW_MSG.FLD01, V_RETURN);
                        END IF;

                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --20240506 duongvv xly tbao chuyển trạng thái CK
                BEGIN
                    IF (ROW_MSG.MTCODE = '542MOST') AND ( ROW_MSG.FLD03 = 'NOTICE') THEN

                        PKG_KRX_PROCESS_RECV_VSD.PRC_MT542MOST_TBCHAGESTATUS(ROW_MSG.AUTOID, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                --duongvv xly điện giải toả tự động
                BEGIN
                    IF ROW_MSG.MTCODE = '548' AND ROW_MSG.FLD01 = 'P' AND ROW_MSG.FLD03 = 'NOTICE' AND (ROW_MSG.FLD12 = 'SLOA' OR ROW_MSG.FLD12 = 'SCRP') THEN -- Giải tỏa chứng khoán(giải tỏa tạm giữ) 1 phần
                        PKG_KRX_PROCESS_RECV_VSD.PRC_MT548_GIAITOATUDONG(ROW_MSG.AUTOID, V_RETURN);
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;
                --end duongvv xly điện giải toả tự động

                 --20250321 duongvv xly điện mt586 thực hiện xác nhận ký quỹ
                BEGIN
                    IF (ROW_MSG.MTCODE = '586') AND ( ROW_MSG.FLD03 = 'NOTICE') THEN
                        v_TXSTATUS_STPLOGIN := 3;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- 20250417 duongvv xly status điện về bcao
                BEGIN
                    IF (ROW_MSG.MTCODE in ('MT595RPT','MT598RPT')) AND ( ROW_MSG.FLD03 = 'CONFIRM') THEN
                        IF (ROW_MSG.FLD01 = 'A') THEN -- ACK
                            TXSTATUS_STPLOGOUT := 36;
                        ELSIF (ROW_MSG.FLD01 = 'R') THEN -- NAK
                            TXSTATUS_STPLOGOUT := 33;
                        ELSIF (ROW_MSG.FLD01 = 'Y') THEN -- DONE
                             TXSTATUS_STPLOGOUT := 30;
                        END IF;

                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

                -- 20250521 duongvv xly luồng điện tự động thêm mã CK mới
                /* BEGIN
                    IF (ROW_MSG.MTCODE = '501REGI') AND ( ROW_MSG.FLD03 = 'NOTICE') THEN
                        IF (ROW_MSG.FLD01 = 'Y') THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MT501REGI(ROW_MSG.AUTOID, V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;*/

                -- 20250626_LinhPH_Thêm luồng xử lý điện 996
                BEGIN
                    IF (ROW_MSG.MTCODE = '996') AND ( ROW_MSG.FLD03 = 'NOTICE') THEN
                    PKG_LOG.LOGMSG('PRC_MT996: ROW_MSG.MTCODE = '||ROW_MSG.MTCODE|| ', ROW_MSG.FLD03 = ' ||ROW_MSG.FLD03);
                        IF (ROW_MSG.FLD01 = 'Y') THEN
                            PKG_KRX_PROCESS_RECV_VSD.PRC_MT996(ROW_MSG.AUTOID, V_RETURN);
                        END IF;
                    END IF;
                EXCEPTION WHEN OTHERS  THEN
                    PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;

            END IF;


            --Sau khi x? ly xong di?n thi update tr?ng thai
            IF V_RETURN >= 0  THEN
                UPDATE KRX_STPLOGIN S SET S.txstatus = v_TXSTATUS_STPLOGIN WHERE S.AUTOID = ROW_MSG.AUTOID;
                UPDATE KRX_STPLOGOUT S SET S.txstatus = TXSTATUS_STPLOGOUT WHERE  S.AUTOID = ROW_MSG.REFAUTOID AND TXSTATUS != 30 AND TXSTATUS != 33;
            END IF;

            IF (ROW_MSG.MTCODE in ('MT540MORNE','MT504MORNE')) AND V_RETURN = 5 THEN
                -- thong bao c?a MT540MORNE ko update status nh? lu?ng c?
                UPDATE KRX_STPLOGOUT S SET S.txstatus = 3 WHERE  S.AUTOID = ROW_MSG.REFAUTOID;
            END IF;

            IF (ROW_MSG.MTCODE = 'MT103CS' AND ROW_MSG.TLTXCD in ('5512','5513')) AND V_RETURN = 5 THEN
                 UPDATE KRX_STPLOGOUT S SET S.txstatus = 3 WHERE  S.AUTOID = ROW_MSG.REFAUTOID;
            ELSIF (ROW_MSG.MTCODE = 'MT103CS' AND ROW_MSG.TLTXCD in ('5512','5513')) AND V_RETURN = -2 THEN
                CONTINUE;
            END IF;

            IF V_RETURN < 0 THEN
                UPDATE KRX_STPLOGIN S SET S.txstatus = 4 WHERE S.AUTOID = ROW_MSG.AUTOID;
            END IF;

        END LOOP;
        COMMIT;

    EXCEPTION WHEN OTHERS  THEN
        PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        COMMIT;
    END ;

    --Nh?n di?n ph?n h?i t? VSD r?i c?p nh?t tr?ng thai vao TLLOG,CFMAST,STPLOGIN,STPLOGOUT,...
    PROCEDURE  PRC_GET_SWIFT
    (
        V_STATUS_LOGIN IN VARCHAR2 ,
        V_STATUS_LOGOUT IN VARCHAR2 ,
        V_AUTOID IN VARCHAR2 ,
        V_REFAUTOID IN VARCHAR2 ,
        V_STATUS_VSD IN VARCHAR2 ,
        V_STRRESUlT IN VARCHAR2,
        V_STRMTCODE IN VARCHAR2,
        V_TLTXCD IN VARCHAR2,
        V_CUSTID IN VARCHAR2,
        P_RETURN  OUT VARCHAR2
    )
    IS
        P_FLD05  VARCHAR2(50) default '';
        P_FLD93  VARCHAR2(50) default '';
        P_TXNUM  VARCHAR2(50) default '';
        P_BUSDATE  VARCHAR2(50) default '';
        P_COUNT  NUMBER;
        P_CLOSEACC VARCHAR(1);
        P_CUSTID VARCHAR (200) default '';
        P_fld42 VARCHAR(200);
    BEGIN
        P_RETURN:=0 ;

    EXCEPTION WHEN OTHERS  THEN
        PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
          P_RETURN:=-1 ;
    END;

    PROCEDURE PROC_COMPLETE_TRANS_MANUAL
    (
        P_TRANID IN NUMBER,
        P_VSD_STATUS IN VARCHAR2,
        P_RETURN OUT NUMBER,
        P_RETURN_ERROR OUT VARCHAR2
    )
    IS
        v_cifno VARCHAR2(50);
        v_caid VARCHAR2(50);
        v_return NUMBER DEFAULT -1;
    BEGIN
        pkg_log.logmsg('PROC_COMPLETE_TRANS_MANUAL TRACE: P_TRANID: ' || P_TRANID || '-P_VSD_STATUS-' || P_VSD_STATUS);
        FOR v_r IN
        (
            SELECT * FROM krx_stplogout s WHERE s.txstatus = 3 AND s.txnum = P_TRANID
        )
        LOOP
            IF v_r.mtcode = 'MT598' OR v_r.mtcode = 'MT598/700' THEN -- Xác nhận mở tài khoản
                pkg_krx_process_recv_vsd.prc_opend_account(
                    p_cifno => v_r.fld46,
                    p_txnum => v_r.txnum,
                    p_afacctid => v_r.fld30,
                    p_type => P_VSD_STATUS,
                    p_sidc => '',
                    p_pcod => '',
                    p_return => v_return
                );
            ELSIF v_r.mtcode = 'MT598C' OR v_r.mtcode = 'MT598/701' THEN -- Đóng tài khoản
                pkg_krx_process_recv_vsd.prc_close_account(
                    p_txnum => v_r.txnum,
                    p_afacctid => v_r.fld30,
                    p_type => P_VSD_STATUS,
                    p_return => v_return
                );
            ELSIF v_r.mtcode = 'MT598/707' AND v_r.tltxcd IN ('1113') THEN -- Sửa thông tin
                SELECT cf.cifno INTO v_cifno FROM cftran cf WHERE cf.tranid = v_r.txnum;
                pkg_krx_process_recv_vsd.prc_account_change(
                    p_cifno => v_cifno,
                    p_txnum => v_r.txnum,
                    p_type => P_VSD_STATUS,
                    p_return => v_return
                );
            ELSIF v_r.mtcode = 'MT598/703' AND v_r.tltxcd = '1129' THEN -- Huỷ cấp MSGD
                pkg_krx_process_recv_vsd.prc_msg_huymsgd_1129(
                    v_tranid => v_r.txnum,
                    v_result => P_VSD_STATUS,
                    p_return => v_return
                );
            ELSIF v_r.mtcode = 'MT598/702' THEN
                IF v_r.tltxcd = '1123' THEN
                    pkg_krx_process_recv_vsd.prc_link_account(
                        p_txnum => v_r.txnum,
                        p_afacctno => v_r.fld06,
                        p_market => v_r.fld10,
                        p_type => P_VSD_STATUS,
                        p_return => v_return
                    );
                ELSIF v_r.tltxcd = '1124' THEN
                    pkg_krx_process_recv_vsd.prc_unlink_account(
                        p_txnum => v_r.txnum,
                        p_afacctno => v_r.fld06,
                        p_market => v_r.fld10,
                        p_type => P_VSD_STATUS,
                        p_return => v_return
                    );
                END IF;
            ELSIF v_r.mtcode = 'MT595CF' THEN
                SELECT caid INTO v_caid FROM catran ca WHERE ca.tranid = p_tranid;
                pkg_krx_process_recv_vsd.PRC_ALLOCATION_LIST_SEND(
                    P_TXNUM => v_r.txnum,
                    P_CAID => v_caid,
                    P_TYPE => P_VSD_STATUS,
                    P_RETURN => v_return
                );
            ELSIF v_r.mtcode = 'MT598/704' THEN -- Chuyển quyền sở hữu NĐTNN
                pkg_krx_process_recv_vsd.PRC_CQSH_NDTNN(
                    P_TXNUM => v_r.txnum,
                    P_TYPE => P_VSD_STATUS,
                    P_RETURN => v_return
                );
            ELSIF v_r.mtcode = 'MT598/904' THEN -- Xác nhận và ký quỹ
                pkg_krx_process_recv_vsd.PRC_OBLIGATION_CONFIRM(
                    P_TXNUM => v_r.txnum,
                    P_TYPE => P_VSD_STATUS,
                    P_RETURN => v_return
                );
            ELSIF (v_r.MTCODE = 'MT540NE' OR v_r.MTCODE = 'MT548' OR v_r.MTCODE = 'MT544') AND v_r.TLTXCD = '2203' THEN -- Lưu ký
                pkg_krx_process_recv_vsd.PRC_LUU_KY_CK(
                    V_TRANID => v_r.txnum,
                    V_RESULT => P_VSD_STATUS,
                    P_RETURN => v_return
                );
            ELSIF v_r.mtcode = 'MT598/707' THEN -- Cấp MSD NDTNN
                IF v_r.tltxcd = '1121' THEN
                    pkg_krx_process_recv_vsd.PRC_MSG_NDTNN_CANHAN_CK(
                        V_TRANID => v_r.txnum,
                        V_RESULT => P_VSD_STATUS,
                        P_RETURN => v_return
                    );
                ELSIF v_r.tltxcd = '1122' THEN
                    pkg_krx_process_recv_vsd.PRC_MSG_NDTNN_TOCHUC_CK(
                        V_TRANID => v_r.txnum,
                        V_RESULT => P_VSD_STATUS,
                        P_RETURN => v_return
                    );
                END IF;
            ELSIF v_r.tltxcd = '2231' THEN -- Cầm cố
                IF v_r.mtcode = 'MT540MORNE' THEN
                    -- Cầm cố chứng khoán
                    pkg_krx_process_recv_vsd.prc_camcock_mt540morne(
                        v_tranid => v_r.txnum,
                        v_result => P_VSD_STATUS,
                        p_return => v_return
                    );
                ELSIF v_r.mtcode = 'MT504MORNE' THEN
                    pkg_krx_process_recv_vsd.prc_camcock_mt504morne(
                        v_tranid => v_r.txnum,
                        v_result => P_VSD_STATUS,
                        p_return => v_return
                    );
                END IF;
            ELSIF v_r.tltxcd = '2331' THEN
                IF v_r.mtcode = 'MT540MORNE' THEN
                    PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT540MORNE_2331(
                        v_tranid => v_r.TXNUM,
                        v_result => P_VSD_STATUS,
                        p_return => V_RETURN
                    );
                ELSIF v_r.mtcode = 'MT504MORNE' THEN
                    PKG_KRX_PROCESS_RECV_VSD.PRC_CAMCOCK_MT504MORNE(
                        v_tranid => v_r.TXNUM,
                        v_result => P_VSD_STATUS,
                        p_return => V_RETURN
                    );
                END IF;
            ELSIF v_r.mtcode = 'MT542ACQNE' AND v_r.tltxcd = '2254' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE_1_PHAN(
                    v_tranid => v_r.TXNUM,
                    v_result => P_VSD_STATUS,
                    V_MT506_542 => '',
                    V_MT506_505 => '',
                    P_RETURN => V_RETURN
                );
            ELSIF v_r.mtcode = 'MT542STNE' THEN -- Chuyển khoản chứng khoán
                PKG_KRX_PROCESS_RECV_VSD.PRC_CHUYENKHOAN_CK(
                    v_tranid=> v_r.TXNUM,
                    v_result=> P_VSD_STATUS,
                    v_fld37=>v_r.FLD37,
                    p_return=> V_RETURN
                );
            ELSIF v_r.mtcode = '544' THEN -- Nhận chuyển khoản từ ngoài vào
                v_return := 0;
            ELSIF v_r.mtcode = 'MT542RTNE' THEN -- Hoàn tất chuyển nhượng quyền mua
                IF v_r.tltxcd = '3323' THEN
                    SELECT ca.caid INTO v_caid FROM catran ca WHERE ca.tranid = P_TRANID;
                    pkg_krx_process_recv_vsd.PRC_TRANSRIGHTOFFOUTWARD(
                        p_txnum => v_r.txnum,
                        p_caid => V_CAID,
                        p_type => P_VSD_STATUS,
                        p_return => V_RETURN
                    );
                ELSIF v_r.tltxcd = '3321' THEN
                    SELECT ca.caid INTO v_caid FROM catran ca WHERE ca.tranid = P_TRANID;
                    PKG_KRX_PROCESS_RECV_VSD.PRC_TRANSRIGHTOFFINWARD(
                        p_txnum => v_r.txnum,
                        p_caid => V_CAID,
                        p_type => P_VSD_STATUS,
                        p_return => V_RETURN
                    );
                END IF;
            ELSIF v_r.mtcode = 'MT540NER' AND v_r.tltxcd = '2243' THEN -- Nhận Ck từ ngoài vào
                IF v_r.tltxcd = '2243' THEN -- Chứng
                    /*PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(
                        v_tranid => v_r.TXNUM,
                        v_result => 'Y',
                        v_tltxcd => v_r.TLTXCD,
                        p_result => V_RETURN
                    );*/
                    P_RETURN := 0;
                ELSIF v_r.tltxcd = '3314' THEN -- Quyền
                    /*PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_NHANCKTUNGOAI(
                        v_tranid => v_r.TXNUM,
                        v_result => 'Y',
                        v_tltxcd => v_r.TLTXCD,
                        p_result => V_RETURN
                    );*/
                    P_RETURN := 0;
                END IF;
            ELSIF v_r.mtcode = 'MT103CS' AND v_r.tltxcd = '5511' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5511(
                    v_tranid => v_r.TXNUM,
                    v_result => P_VSD_STATUS,
                    p_return => V_RETURN
                );
            ELSIF v_r.mtcode = 'MT530TSCF' AND v_r.tltxcd IN ('5515','5516') THEN -- Xác nhận giao dịch
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_XNGD_5515(
                    v_tranid => v_r.TXNUM,
                    v_result => P_VSD_STATUS,
                    p_return => V_RETURN
                );
            ELSIF v_r.mtcode = 'MT103CS' AND v_r.tltxcd = '5512' THEN -- Yêu cầu chuyển tiền ký quỹ
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5512(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
            ELSIF v_r.mtcode = 'MT103CS' AND v_r.tltxcd = '5513' THEN -- Yêu cầu chuyển tiền thanh toán
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_KIQUY_5513(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
            ELSIF v_r.mtcode = 'MT542WSNE' AND v_r.tltxcd = '2211' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_RUTCK_2211(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
            ELSIF v_r.mtcode = '504' THEN
                -- PKG_KRX_PROCESS_RECV_VSD.PRC_504_PHONGTOA(v_r.VSDREFNUM, V_RETURN);
                p_return := 0;
            ELSIF v_r.mtcode = '548' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MSG_548_PHANHOI505_GIAITOA_1P(v_r.AUTOID, 'P', V_RETURN);
            ELSIF v_r.mtcode = '542CORE' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MT542_GTTBTAMGIU(v_r.AUTOID, V_RETURN);
            ELSIF v_r.mtcode = '506' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MT506_GTTBTAMGIU_1P(v_r.AUTOID, V_RETURN);
            ELSIF v_r.mtcode = '505' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MT505_GTTBTAMGIU_1P(v_r.AUTOID, V_RETURN);
            ELSIF v_r.mtcode = 'MT565NE' THEN
                IF v_r.tltxcd = '3343' THEN
                    PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3343(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
                ELSIF v_r.tltxcd = '3394' THEN
                    PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3394(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
                ELSIF v_r.tltxcd = '3331' THEN
                    PKG_KRX_PROCESS_RECV_VSD.PRC_TLTXCD_3331(v_r.TXNUM, P_VSD_STATUS, V_RETURN);
                END IF;
            ELSIF v_r.mtcode = '542MOST' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MT542MOST_TBCHAGESTATUS(v_r.AUTOID, V_RETURN);
            ELSIF v_r.mtcode = '548' THEN
                PKG_KRX_PROCESS_RECV_VSD.PRC_MT548_GIAITOATUDONG(v_r.AUTOID, V_RETURN);
            ELSIF v_r.mtcode = '586' THEN
                P_RETURN := 0;
            ELSIF v_r.mtcode = 'MT542ACQNE' AND v_r.tltxcd = '2232' then
                PKG_KRX_PROCESS_RECV_VSD.PRC_GIAITOACAMCOCK_MT542ACQNE(v_r.txnum,P_VSD_STATUS, V_RETURN);
            END IF;
        END LOOP;
    EXCEPTION WHEN OTHERS THEN
        PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
        P_RETURN:=-1 ;
        P_RETURN_ERROR := 'Lỗi không xác định';
    END PROC_COMPLETE_TRANS_MANUAL;

END;
/
