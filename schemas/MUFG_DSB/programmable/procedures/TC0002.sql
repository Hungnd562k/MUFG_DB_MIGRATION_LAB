CREATE OR REPLACE PROCEDURE                             tc0002
   (
       PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
       OPT IN VARCHAR2,
       BRID IN VARCHAR2,
       P_FROM_DATE IN VARCHAR2,
       P_TO_DATE IN VARCHAR2,
       P_TCPH  IN VARCHAR2
    )
    --BAO CAO KI?M KE XU?T NH?P T?N PHOI GCNSHCK
IS

    V_STROPTION    VARCHAR2 (50);            -- A: ALL; B: BRANCH; S: SUB-BRANCH
    V_STRBRID      VARCHAR2 (40);
    V_BUSDATE DATE ;
    V_TCPH VARCHAR2(50);
BEGIN
   V_STROPTION := OPT;

   IF (V_STROPTION <> 'A') AND (BRID <> 'ALL')
   THEN
      V_STRBRID := BRID;
   ELSE
      V_STRBRID := '%%';
   END IF;

   IF (P_TCPH <> 'ALL') THEN
      V_TCPH := P_TCPH;
   ELSE
      V_TCPH := '%%';
   END IF;

PKG_LOG.LOGMSG('TC0002 - param: fromdate: ' || P_FROM_DATE || ' todate: ' || P_TO_DATE || ' tcph: ' || P_TCPH  || ' like tcph: ' || V_TCPH || ' like brid: ' || V_STRBRID ) ;
   OPEN PV_REFCURSOR FOR
    WITH
       V_DAUKY AS (
            SELECT A.BRANCHID, A.IO, A.ARCHIVETYPE, A.IE, A.ISSUERID, SUM(A.AMOUNT) AMOUNT
                FROM TC_ARCHIVE_IO A
                WHERE A.TXDATE < TO_DATE(P_FROM_DATE, 'DD/MM/YYYY') AND TO_CHAR(A.ISSUERID) LIKE V_TCPH
                GROUP BY A.BRANCHID, A.IO, A.ARCHIVETYPE, A.IE, A.ISSUERID
       ),
       V_TRONGKY AS (
            SELECT A.BRANCHID, A.IO, A.ARCHIVETYPE, A.IE, A.ISSUERID,SUM(A.AMOUNT) AMOUNT
                FROM TC_ARCHIVE_IO A
                WHERE A.TXDATE >= TO_DATE(P_FROM_DATE, 'DD/MM/YYYY') AND A.TXDATE <= TO_DATE(P_TO_DATE, 'DD/MM/YYYY')
                    AND TO_CHAR(A.ISSUERID) LIKE V_TCPH
                GROUP BY A.BRANCHID, A.IO, A.ARCHIVETYPE, A.IE, A.ISSUERID
       )

   --------------
        --HOI SO
        SELECT P_FROM_DATE AS TU_NGAY, P_TO_DATE AS DEN_NGAY, I.SHORTNAME || ' - ' || I.ISSUERNAME AS ISSUERNAME,
            AL.* FROM
            (
                SELECT
                    P_TCPH AS TCPH,
                    0 BRANCHID, ' BO' KHO,
                    BO.BT_BALANCE_TRANG,
                    BO.BT_BALANCE_HUY,

                    BO.IT_ITCPH_TRANG,
                    BO.IT_ITCPH_HUY,

                    BO.IT_IMSB_TRANG,
                    BO.IT_IMSB_HUY,

                    BO.IT_EMSB_TRANG,
                    BO.IT_EMSB_HUY,
                    BO.IT_EMSB_INPHOI,

                    BO.IT_ETCPH_TRANG,
                    BO.IT_ETCPH_HUY
                FROM (
                        SELECT
                            --dau ky
                            NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'I' AND A.ARCHIVETYPE = 'T' ), 0 )--nhap phoi trang tai BO
                            - NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'O' AND A.ARCHIVETYPE = 'T' ), 0 )--xuat phoi trang BO
                            AS BT_BALANCE_TRANG,

                            NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'I' AND A.ARCHIVETYPE = 'H' ), 0 )--nhap phoi huy tai BO
                            - NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'O' AND A.ARCHIVETYPE = 'H' ), 0 )--xuat phoi huy BO
                            AS BT_BALANCE_HUY,
                            --end dau ky


                            --nhap trong ky TCPH
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'I' AND A.ARCHIVETYPE = 'T' AND A.IE = 'E' ), 0 )--nhap phoi trang tai BO tu TCPH
                            AS IT_ITCPH_TRANG,
                            0 IT_ITCPH_HUY,
                            --end nhap trong ky TCPH


                            --nhap trong ky MSB
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'I' AND A.ARCHIVETYPE = 'T' AND A.IE = 'I' ), 0 )--BO nhap phoi trang tu noi bo
                            AS IT_IMSB_TRANG,

                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'I' AND A.ARCHIVETYPE = 'H' AND A.IE = 'I' ), 0 ) --BO nhap phoi huy tu noi bo
                            AS IT_IMSB_HUY,
                            --end nhap trong ky MSB


                            --xuat trong ky MSB
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'O' AND A.ARCHIVETYPE = 'T' AND A.IE = 'I' ), 0 ) --BO xuat phoi trang noi bo
                            AS IT_EMSB_TRANG,
                            0 IT_EMSB_HUY,
                            0 IT_EMSB_INPHOI,
                            --end xuat trong ky MSB


                            --xuat trong ky TCPH
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'O' AND A.ARCHIVETYPE = 'T' AND A.IE = 'E' ), 0 ) --BO xuat trang huy cho tcph
                            AS IT_ETCPH_TRANG, --thu hoi C
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = PKG_TC_COMMOM.GET_HO_BRID() AND A.IO = 'O' AND A.ARCHIVETYPE = 'H' AND A.IE = 'O' ), 0 ) -- BO xuat phoi huy cho tcph
                            AS IT_ETCPH_HUY
                            --end xuat trong ky TCPH

                        FROM DUAL
                    ) BO


                --CAC CHI NHANH
                UNION ALL
                    SELECT
                        P_TCPH AS TCPH,
                        CN.BRANCHID, CN.KHO AS KHO,
                        CN.BT_BALANCE_TRANG,
                        CN.BT_BALANCE_HUY,

                        CN.IT_ITCPH_TRANG,
                        CN.IT_ITCPH_HUY,

                        CN.IT_IMSB_TRANG,
                        CN.IT_IMSB_HUY,

                        CN.IT_EMSB_TRANG,
                        CN.IT_EMSB_HUY,
                        CN.IT_EMSB_INPHOI,

                        CN.IT_ETCPH_TRANG,
                        CN.IT_ETCPH_HUY

                    FROM (
                        SELECT
                            I.ID BRANCHID, I.NAME KHO,
                            --dau ky
                            NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = I.ID  AND A.IO = 'I' AND A.ARCHIVETYPE = 'T' ), 0 )--nhap phoi trang tai CN
                            - NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = I.ID AND A.IO = 'O' AND A.ARCHIVETYPE = 'T' ), 0 )--xuat phoi trang CN
                            AS BT_BALANCE_TRANG,

                            NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = I.ID AND A.IO = 'I' AND A.ARCHIVETYPE = 'H' ), 0 )--nhap phoi trang tai CN
                            - NVL( ( SELECT SUM(NVL(AMOUNT,0)) QTTY FROM V_DAUKY A WHERE A.BRANCHID = I.ID AND A.IO = 'O' AND A.ARCHIVETYPE = 'H' ), 0 )--xuat phoi trang CN
                            AS BT_BALANCE_HUY, --phoihuy
                            --end dau ky


                            --nhap trong ky TCPH
                            0 IT_ITCPH_TRANG,
                            0 IT_ITCPH_HUY,
                            --end nhap trong ky TCPH


                            --nhap trong ky MSB
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = I.ID AND A.IO = 'I' AND A.ARCHIVETYPE = 'T' AND A.IE = 'I' ), 0 )--nhap phoi trang tai BO
                            AS IT_IMSB_TRANG,

                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = I.ID AND A.IO = 'I' AND A.ARCHIVETYPE = 'H' AND A.IE = 'I' ), 0 )--nhap phoi huy tai CN
                            AS IT_IMSB_HUY,
                            --end nhap trong ky MSB


                            --xuat trong ky MSB
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = I.ID AND A.IO = 'O' AND A.ARCHIVETYPE = 'T' AND A.IE = 'I' ), 0 )--CN xuat phoi trang trong ky
                            AS IT_EMSB_TRANG,

                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = I.ID AND A.IO = 'O' AND A.ARCHIVETYPE = 'H' AND A.IE = 'I' ), 0 )--CN xuat phoi HUY trong ky
                            AS IT_EMSB_HUY,
                            NVL( ( SELECT NVL(AMOUNT,0) QTTY FROM V_TRONGKY A WHERE A.BRANCHID = I.ID AND A.IO = 'O' AND A.ARCHIVETYPE = 'I' ), 0 )--CN xuat phoi IN CHO KHACH HANG
                            AS IT_EMSB_INPHOI,
                            --end xuat trong ky MSB


                            --xuat trong ky TCPH
                            0 IT_ETCPH_TRANG,
                            0 IT_ETCPH_HUY
                            --end xuat trong ky TCPH

                        FROM TS_AGENCY_INFO I WHERE NVL(I.DELETED, 0) = 0 AND I.STATUS = 'A' AND I.ID <> PKG_TC_COMMOM.GET_HO_BRID()
                    )CN
                    WHERE
                        CN.BT_BALANCE_TRANG > 0 OR CN.BT_BALANCE_HUY > 0 OR
                        CN.IT_ITCPH_TRANG > 0 OR CN.IT_ITCPH_HUY > 0 OR
                        CN.IT_IMSB_TRANG > 0 OR CN.IT_IMSB_HUY > 0 OR
                        CN.IT_EMSB_TRANG > 0 OR CN.IT_EMSB_HUY > 0 OR
                        CN.IT_ETCPH_TRANG > 0 OR CN.IT_ETCPH_HUY > 0
            ) AL
            LEFT JOIN ISSUERS I ON TO_CHAR(I.ISSUERID)  = AL.TCPH AND NVL(I.DELETED, 0) = 0
            ORDER BY AL.KHO ASC
    ;



EXCEPTION
   WHEN OTHERS
   THEN
    PKG_LOG.LOGMSG(' TC0002:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
      RETURN;
END;
/
