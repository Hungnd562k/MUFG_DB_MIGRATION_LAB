CREATE OR REPLACE PACKAGE                             pkg_sv_common
  IS

FUNCTION F_NAV_MAKE_TXNUM
(
P_MODCODE IN VARCHAR2,
P_BUSDATE IN DATE,
P_ITEMCODE IN VARCHAR2,
P_AFACCTNO IN VARCHAR2,
P_REFTRANID IN VARCHAR2,
P_TRANID IN VARCHAR2
) RETURN VARCHAR2;


procedure PROC_SV_NAV_CACL_INSERT (
     P_ID           IN NUMBER,
     P_TXNUM        IN sv_nav_cacl_data.TXNUM  % TYPE,
     P_AFACCTNO     IN sv_nav_cacl_data.afacctno %TYPE,
     p_BUSDATE      IN date,
     p_CODE         IN sv_nav_cacl_data.code  % TYPE,
     p_DATAVAL      IN sv_nav_cacl_data.DATAVAL  % TYPE,
     p_REFTRANID    IN sv_nav_cacl_data.REFTRANID  % TYPE,
     p_DESCRIPTION  IN sv_nav_cacl_data.DESCRIPTION  % TYPE,
     p_DELETED      IN sv_nav_cacl_data.DELETED  % TYPE,
     p_CREATED_BY   IN sv_nav_cacl_data.CREATED_BY  % TYPE,
     p_CREATED_DATE IN date,
     P_RETURN       OUT NUMBER,
     p_is_price_change in varchar2 default 'N'
    );
END;
/

CREATE OR REPLACE PACKAGE BODY                             pkg_sv_common
IS

-- SINH TXNUMB CHO DU LIEU INSERT VAO BANG sv_nav_cacl_data
FUNCTION F_NAV_MAKE_TXNUM
(
P_MODCODE IN VARCHAR2, -- MA PHAN HE
P_BUSDATE IN DATE,-- NGAY TINH TOAN
P_ITEMCODE IN VARCHAR2,-- MA CHI TIEU
P_AFACCTNO IN VARCHAR2,-- SO TAI KHOAN
P_REFTRANID IN VARCHAR2,--ID THAM CHIEU BANG NGHIEP VU
P_TRANID IN VARCHAR2 -- TRANID BANG sv_nav_cacl_data
) RETURN VARCHAR2

IS

BEGIN
    RETURN  P_MODCODE || '_' || TO_CHAR( P_BUSDATE, 'YYYYMMDD' ) || '_' || P_ITEMCODE  || '_' || P_AFACCTNO  || '_' || P_REFTRANID  || '_' || P_TRANID;
EXCEPTION WHEN OTHERS THEN
RAISE;
    RETURN P_MODCODE || TO_CHAR( P_BUSDATE, 'YYYYMMDD' ) || P_ITEMCODE || P_AFACCTNO || P_REFTRANID || P_TRANID ;

END;


 procedure PROC_SV_NAV_CACL_INSERT (
     P_ID           IN NUMBER,
     P_TXNUM        IN sv_nav_cacl_data.TXNUM  % TYPE,
     P_AFACCTNO     IN sv_nav_cacl_data.afacctno %TYPE,
     p_BUSDATE      IN date,
     p_CODE         IN sv_nav_cacl_data.code  % TYPE,
     p_DATAVAL      IN sv_nav_cacl_data.DATAVAL  % TYPE,
     p_REFTRANID    IN sv_nav_cacl_data.REFTRANID  % TYPE,
     p_DESCRIPTION  IN sv_nav_cacl_data.DESCRIPTION  % TYPE,
     p_DELETED      IN sv_nav_cacl_data.DELETED  % TYPE,
     p_CREATED_BY   IN sv_nav_cacl_data.CREATED_BY  % TYPE,
     p_CREATED_DATE IN date,
     P_RETURN       OUT NUMBER,
     p_is_price_change in varchar2 default 'N'
    )
    is
    begin
    P_RETURN:=0;
        pkg_log.LOGMSG('p_CODE:'||p_CODE||',p_is_price_change:'||p_is_price_change);
        insert into sv_nav_cacl_data(id, TXNUM, afacctno,BUSDATE,CODE,DATAVAL,REFTRANID,DESCRIPTION,DELETED,CREATED_BY,CREATED_DATE, is_price_change )
        values (P_ID ,P_TXNUM ,P_AFACCTNO,p_BUSDATE,p_CODE,p_DATAVAL,p_REFTRANID,p_DESCRIPTION,p_DELETED,p_CREATED_BY,p_CREATED_DATE, P_is_price_change);
    EXCEPTION WHEN OTHERS THEN
    P_RETURN := -1;
      PKG_LOG.LOGMSG('PROC_SV_NAV_CACL_INSERT TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    END;

END;
/
