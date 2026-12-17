CREATE OR REPLACE PACKAGE                             pkg_ts_se_tran_that
  IS
    --HAM VIET TRANSACTION SCOPE NEN KO COMMIT O CUOI CAC PACKAGE
    --CHUYEN NHUONG CHUNG KHOAN GIUA HAI TAI KHOAN
     PROCEDURE PKG_TRANSFER_BOND_OTC (
        P_BUSDATE           DATE ,
        P_SEACCTID              IN NUMBER  , --TAI KHOAN SE CHUYEN DI
        P_CIFNO_TRANFER         IN VARCHAR2 ,
        P_SYMBOL                IN VARCHAR2 ,
        P_TRANSFER_QTTY         IN NUMBER  ,
        P_TRANSFER_HCCN_QTTY    IN NUMBER  ,
        P_TRANSFER_PRICE        IN NUMBER  ,
        P_CIFNO_RECV            IN VARCHAR2 ,
        P_FEE_TRANFER           IN NUMBER ,
        P_SALEID                IN NUMBER ,
        P_DESC                  IN VARCHAR2 ,
        P_PRODUCT_ID            IN NUMBER ,
        P_BRID                  IN VARCHAR2 , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID                  IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_ACTIONDATE            IN DATE ,   --BUYDATE BACKDATE DEFAULT = BUSDATE
        P_TRANSTYPE             IN VARCHAR2 ,
        P_PAYMONEY              IN VARCHAR2 ,
        P_TAX_VALUE             IN NUMBER  ,
        p_BROKERID_SELL         IN NUMBER  ,
        p_PERCENT               IN NUMBER  ,
        p_TAX_ESOP              IN NUMBER  ,
        p_TAX_OTC               IN NUMBER  ,
        P_BUY_OR_SELL           IN VARCHAR2 ,
        p_CATE_SYMBOL_ID        IN NUMBER ,
        P_TRANID                OUT NUMBER ,
        P_RETURN                OUT NUMBER,
        P_BRANCH_CODE           IN VARCHAR2,
        P_CIFTYPE_FEE           IN VARCHAR2 ,
        P_PAYMENT_TAX           IN VARCHAR2  ,
        P_QTTY_FREE_FEE           IN VARCHAR2
        );

     --TU CHOI DUYET GIAO D?CH
    PROCEDURE PKG_TRANSFER_BOND_OTC_REJECT (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  ,
        P_ACCOUNT_TRANFER   IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_TRAN_QTTY         IN NUMBER ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_PRODUCTID         IN NUMBER ,
        P_RETURN            OUT NUMBER );

     --DONG Y DUYET GIAO DICH
    PROCEDURE PKG_TRANSFER_BOND_OTC_APRROVE (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  , -- ID BANG TS_SEMAST TAI KHOAN CHUYEN
        P_ACCOUNT_TRANFER   IN VARCHAR2 ,
        P_ACCOUNT_RECV      IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_QTTY_RECV         IN NUMBER  ,
        P_COSTPRICE         IN NUMBER  ,
        P_PRODUCTID         IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_SALEID            IN NUMBER ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER ) ;



    --
    PROCEDURE PKG_INIT_TS_SEMAST(
         P_AFACCTNO      IN VARCHAR2 ,
        P_SYMBOL        IN VARCHAR2 ,
        P_PRODUCT_ID    IN NUMBER ,
        P_SALE_ID       IN NUMBER ,
        P_SEID          OUT NUMBER ,
        P_RETURN OUT NUMBER
    );



     --2.......CAM CO TRAI PHIEU ............
    PROCEDURE PKG_MORTGAGE_BOND_OTC (
        P_BUSDATE           DATE ,
        P_SEACCTID          IN NUMBER   , --TAI KHOAN SE CAM CO
        P_CIFNO           IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BANKNAME          IN VARCHAR2 ,
        P_BANKACCOUNT       IN VARCHAR2 ,
        P_SALEID            IN NUMBER   ,
        P_DESC              IN VARCHAR2 ,
        P_PRODUCT_ID        IN NUMBER   ,
        P_BRID              IN NUMBER   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER   , -- TAI KHOAN LOGIN THUC HIEN
        P_MORGAGEDATE       IN DATE     , --NGAY CAM CO
        P_CONTRACT          IN VARCHAR2 , --HOP DONG CAM CO
        P_INTEREST          IN VARCHAR2 ,
        P_STATUS          IN VARCHAR2 ,
        P_TRANID                OUT NUMBER ,
        P_RETURN OUT NUMBER
       ) ;
    --3.DUYET CAM CO TRAI PHIEU
    PROCEDURE PKG_MORTGAGE_BOND_APPROVE (
        P_TRANID            IN NUMBER  ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN VARCHAR2   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BANKNAME          IN VARCHAR2 ,
        P_BANKACCOUNT       IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER
        );
    --CAP NHAT BACKDATE CHO TAI KHOAN NHAN
    PROCEDURE PKG_APPROVE_TRAN_HIST( P_TRANID   IN NUMBER ) ;
    PROCEDURE PKG_APPROVE_TRAN_HIST_BACKDATE( P_TRANID   IN NUMBER );
    PROCEDURE PKG_APPROVE_TS_SEMAST_BACKDATE;

    PROCEDURE PKG_MORTGAGE_BOND_REJECT (
        P_TRANID            IN NUMBER  ,
        P_SEACCTID          IN NUMBER  ,
        P_PRODUCTID         IN NUMBER  ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_MORTAGEQTTY       IN NUMBER  ,
        P_MORTAGEVALUE      IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

   PROCEDURE PKG_CLEAR_MORTGAGE_BOND_OTC (
        P_BUSDATE           DATE ,
        P_SEACCTID          IN NUMBER   , --TAI KHOAN SE CAM CO
        P_CIFNO          IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BANKNAME          IN VARCHAR2 ,
        P_BANKACCOUNT       IN VARCHAR2 ,
        P_SALEID            IN NUMBER   ,
        P_DESC              IN VARCHAR2 ,
        P_PRODUCT_ID        IN NUMBER   ,
        P_BRID              IN VARCHAR2   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER   , -- TAI KHOAN LOGIN THUC HIEN
        P_ACTIONDATE        IN DATE     ,
        P_MG_ID          IN NUMBER , --HOP DONG CAM CO
        P_STATUS IN VARCHAR2,
        P_CONTRACT          IN VARCHAR2 , --HOP DONG CAM CO -TUANNA them 02/07/2020
        P_CONTRACT_DATE     IN VARCHAR2 ,
        P_TRANID                OUT NUMBER ,
        P_RETURN OUT NUMBER ) ;

    PROCEDURE PKG_CLEAR_MORTGAGE_BOND_APPRO (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  , -- ID BANG TS_SEMAST TAI KHOAN CHUYEN
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN VARCHAR2   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BANKNAME          IN VARCHAR2 ,
        P_BANKACCOUNT       IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

    PROCEDURE PKG_CLEAR_MORTGAGE_BOND_REJECT (
         P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  , -- ID BANG TS_SEMAST TAI KHOAN CHUYEN
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN VARCHAR2   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

    PROCEDURE  PKG_DEPOSITY_OTC(
        P_BUSDATE           IN DATE ,
        P_CIFNO                IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_DEPOSITY_QTTY     IN NUMBER  ,
        P_DEPOSITY_REST_QTTY     IN NUMBER  ,
        P_DEPOSITY_PRICE    IN NUMBER  ,
        P_FEE_DEPOSITY      IN NUMBER ,

        P_SALEID            IN NUMBER ,
        P_DESC              IN VARCHAR2 ,
        P_PRODUCT_ID        IN NUMBER ,
        P_BRID              IN VARCHAR2 , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_ACTIONDATE        IN DATE ,
        P_DEPOSITYCODE          IN VARCHAR2,
        P_TLTX                  IN VARCHAR2,
        P_CATE_SYMBOL_ID        IN NUMBER ,
        P_TRANID                OUT NUMBER ,
        P_RETURN            OUT NUMBER
    );

    PROCEDURE  PKG_DEPOSITY_OTC_APPROVE(
        P_TRANID                IN NUMBER  ,
        P_BUSDATE               IN DATE ,
        P_ACCOUNT               IN VARCHAR2 ,
        P_SYMBOL                IN VARCHAR2 ,
        P_DEPOSITY_QTTY         IN NUMBER  ,
        P_DEPOSITY_REST_QTTY   IN NUMBER ,
        P_DEPOSITY_PRICE        IN NUMBER  ,
        P_FEE_DEPOSITY          IN NUMBER ,
        P_DESC                  IN VARCHAR2 ,
        P_BRID                  IN VARCHAR2 , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID                  IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_RETURN                OUT NUMBER
    );

    PROCEDURE  PKG_DEPOSITY_OTC_REJECT(
        P_TRANID            IN NUMBER  ,
        P_BUSDATE           IN DATE ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_DESC              IN VARCHAR2 ,
        P_BRID              IN VARCHAR2 , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_RETURN            OUT NUMBER
    );

    PROCEDURE  PKG_SE_TRAN_DELETE(
        P_TRANID            IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_MODIFIED_DATE IN DATE,
        P_RETURN            OUT NUMBER
    );
    PROCEDURE PKG_TRANSFER_BOND_OTC_DELETE (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  ,
        P_ACCOUNT_TRANFER   IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_TRAN_QTTY         IN NUMBER ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_PRODUCTID         IN NUMBER ,
        P_RETURN            OUT NUMBER ) ;

    PROCEDURE PKG_TRANSFER_BOND_OTC_EDIT (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  ,
        P_ACCOUNT_TRANFER   IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_TRAN_QTTY         IN NUMBER ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_PRODUCTID         IN NUMBER ,
        P_NEW_QTTY          IN NUMBER ,
        P_NEW_HCCN_QTTY     IN NUMBER ,
        P_RETURN            OUT NUMBER ) ;

    PROCEDURE PKG_MORTGAGE_BOND_DELETE  (
        P_TRANID            IN NUMBER  ,
        P_SEACCTID          IN NUMBER  ,
        P_PRODUCTID         IN NUMBER  ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_MORTAGEQTTY       IN NUMBER  ,
        P_MORTAGEVALUE      IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

     PROCEDURE PKG_MORTGAGE_BOND_EDIT  (
        P_TRANID            IN NUMBER  ,
        P_SEACCTID          IN NUMBER  ,
        P_PRODUCTID         IN NUMBER  ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_MORTAGEQTTY       IN NUMBER  ,
        P_MORTAGEVALUE      IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_DESC              IN VARCHAR2 ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );
PROCEDURE PKG_MORTGAGE_BOND_EDIT_VALUE
(
    P_TRANID            IN NUMBER,
    P_MORTAGEVALUE      IN NUMBER,
    P_TLID              IN NUMBER,
    P_RETURN            OUT NUMBER
);


    PROCEDURE PKG_CLEAR_MORTGAGE_BOND_EDIT (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  , -- ID BANG TS_SEMAST TAI KHOAN CHUYEN
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN VARCHAR2   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

    PROCEDURE PKG_CLEAR_MORTGAGE_BOND_DELETE (
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  , -- ID BANG TS_SEMAST TAI KHOAN CHUYEN
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN NUMBER   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_MORTAGEQTTY       IN NUMBER   ,
        P_MORTAGEVALUE      IN NUMBER   ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

    PROCEDURE  PKG_DEPOSITY_OTC_DELETE(
        P_TRANID            IN NUMBER  ,
        P_BUSDATE           DATE ,
        P_CIFNO             IN VARCHAR2 ,
        P_BRID              IN NUMBER , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_RETURN            OUT NUMBER
    );
     PROCEDURE  PKG_DEPOSITY_OTC_EDIT(
        P_TRANID            IN NUMBER  ,
        P_BUSDATE           DATE ,
        P_CIFNO             IN VARCHAR2 ,
        P_BRID              IN NUMBER , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_RETURN            OUT NUMBER
    );

    PROCEDURE PKG_WITHDRAW_BOND_OTC (
        P_BUSDATE           DATE ,
        P_SEACCTID          IN NUMBER   , --TAI KHOAN SE CAM CO
        P_CIFNO             IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_QTTY              IN NUMBER   ,
        P_PRICE             IN NUMBER   ,
        P_SALEID            IN NUMBER   ,
        P_DESC              IN VARCHAR2 ,
        P_PRODUCT_ID        IN NUMBER   ,
        P_BRID              IN NUMBER   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_TLID              IN NUMBER   , -- TAI KHOAN LOGIN THUC HIEN
        P_TRANID                OUT NUMBER ,
        P_RETURN OUT NUMBER ,
        P_BRANCH_CODE IN VARCHAR2) ;

    PROCEDURE PKG_WITHDRAW_BOND_APPROVE (
        P_TRANID            IN NUMBER  ,
        P_ACCOUNT           IN VARCHAR2 ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BRID              IN NUMBER   , -- MA CHI NHANH TAI KHOAN THUC HIEN
        P_QTTY              IN NUMBER   ,
        P_PRICE             IN NUMBER   ,
        P_BUSDATE           IN DATE ,
        P_RETURN            OUT NUMBER );

    PROCEDURE PKG_WITHDRAW_BOND_REJECT (
        P_TRANID            IN NUMBER  ,
        P_TLID              IN NUMBER , -- TAI KHOAN LOGIN THUC HIEN
        P_BUSDATE           IN DATE ,
        P_REJECT              IN VARCHAR2 , --J REJECT, D, XOA
        P_RETURN            OUT NUMBER );

    PROCEDURE PKG_REJECT_TRAN_HIST(
        P_TRANID            IN NUMBER  ,
        P_TS_SEACCTID       IN NUMBER  ,
        P_ACCOUNT_TRANFER   IN VARCHAR2 ,
        P_SYMBOL            IN VARCHAR2 ,
        P_TRAN_QTTY         IN NUMBER ,
        P_BUSDATE           IN DATE ,
        P_PRODUCTID         IN NUMBER ,
        P_RETURN            OUT NUMBER
     );


     --RETURN 0  : THANH CONG
    --RETURN MA LOI  : THAT BAI
    FUNCTION FUNC_CHECK_HOLD_QTTY_MIN
    (
        P_SYMBOL            IN VARCHAR2,
        P_TS_SEMASTID       IN NUMBER  ,
        P_TRADEQTTY         IN NUMBER   ,
        P_AFACCTNO          IN VARCHAR2 ,
        P_PRODUCTID         IN NUMBER ,
        P_TLTXCD            IN VARCHAR2    ,
        P_SOR               IN VARCHAR2 DEFAULT 'S' --SEND OR RECV
    ) RETURN NUMBER ;

    PROCEDURE  PKG_CHECK_BANKACCTNO
    (
        P_BANKNO    IN VARCHAR2 ,
        P_SEID      IN NUMBER ,
        P_CIFNO     IN NUMBER , --CHUA DUNG
        P_RETURN    OUT  NUMBER
    )  ;

    PROCEDURE F_CHECK_MAX_INVESTOR (
        P_SYMBOL            IN VARCHAR2  ,
        P_CIFNO             IN NUMBER ,
        P_SEND_CIFNO        IN NUMBER :=0 ,
        P_CATAID          IN NUMBER   :=0 ,
        P_RETURN            OUT NUMBER
    )  ;

     PROCEDURE F_CHECK_MAX_INVESTORS (
        P_SYMBOL            IN VARCHAR2 ,
        P_CIFNO             IN NUMBER   ,   --cif buy
        P_SEND_CIFNO        IN NUMBER   ,   --cif ban
        P_CATAID            IN NUMBER   ,
        P_QTTY_TRANS        IN NUMBER  DEFAULT 0 ,
        P_RETURN            OUT NUMBER  );

     PROCEDURE PKG_INIT_TS_SEMAST_HIST
     (
        P_HISDATE       IN    DATE  ,
        P_TS_SEMAST_ID  IN NUMBER ,
        P_AFACCTNO      IN VARCHAR2 ,
        P_SYMBOL        IN VARCHAR2 ,
        P_PRODUCT_ID    IN NUMBER ,
        P_SALE_ID       IN NUMBER ,
        P_CATA_ID       IN NUMBER ,
        P_RETURN OUT NUMBER
     );

    --2020.06.25 CAP NHAT VS CAC GIAO DICH LUU KY , RUT , CAM CO, GIAI TOA CAM CO
    PROCEDURE PKG_UPDATE_FEE_TO_SETRAN(P_TRANID IN NUMBER ) ;
END;
/
