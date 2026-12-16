CREATE OR REPLACE PROCEDURE OL0003_HEADER
    (
        P_REF_CURSOR OUT PKG_REPORT.REF_CURSOR,
         P_user_id IN VARCHAR2,  --id useronline 
        P_tltxcd IN VARCHAR2,  -- lọa giao dịch
        P_tranid IN VARCHAR2,  -- mã giao dịch
        P_afacctno IN VARCHAR2,   -- Tài khoản lưu ký chứng khoán
        P_create_by IN VARCHAR2,   --Người tạo
        P_txdate IN VARCHAR2,          -- ngày giao dịch
        P_symbol IN VARCHAR2,          -- mã CK
        P_td_status IN VARCHAR2,     -- trạng thái
        P_orderby IN VARCHAR2     -- sắp xếp 
    )
    IS
        V_SYMBOL NVARCHAR2(200);
        V_AFMAST NVARCHAR2(200);
        v_tltxcd NVARCHAR2(200);
        TXDATE NVARCHAR2(50);
        V_STATUS NVARCHAR2(50);
        V_tranid NVARCHAR2(100);
        v_create_by NVARCHAR2(100);
       
    BEGIN
            IF P_tranid IS NULL THEN
                V_tranid := 'Tất Cả';
            ELSE 
                V_tranid:= p_tranid;
            END IF;


            IF P_create_by IS NULL THEN
                v_create_by := 'Tất Cả';
            ELSE 
                v_create_by:= P_create_by;
            END IF;

            IF P_tltxcd IS NULL THEN
                V_TLTXCD := 'Tất Cả';
            ELSE
                 select vn_txdesc INTO V_TLTXCD from tltx a where a.tltxcd = P_tltxcd;  
            END IF;

            IF P_symbol IS NULL THEN
                V_SYMBOL := 'Tất Cả';
            ELSE
                SELECT a.SYMBOL || '_' || a.name 
                INTO V_SYMBOL
                FROM securities a 
                WHERE a.symbol = P_symbol AND a.DELETED = 0;
            END IF;

            IF P_afacctno IS NULL THEN
                V_AFMAST := 'Tất Cả';
            ELSE
                select a.afacctno || '_' || a.afname
                INTO V_AFMAST
                FROM afmast a 
                WHERE a.afacctno = P_afacctno 
                AND A.DELETED = 0;
            END IF;

            
          
            IF P_td_status IS NULL THEN
                V_STATUS := 'Tất Cả';
            ELSE
                SELECT A.VN_CDCONTENT INTO V_STATUS 
                FROM allcode a 
                WHERE A.cdtype ='TD_REGISTER_MASTER' AND A.cdname ='TD_STATUS' and  a.cdval = P_td_status ;
            END IF;
            
            OPEN P_REF_CURSOR FOR SELECT   V_TLTXCD as TLTXCD, 
                                            V_tranid AS TRANID,
                                            V_SYMBOL AS SYMBOL,
                                            v_create_by AS CREATED_BY,
                                            NVL(P_txdate,NULL) AS TXDATE, 
                                            V_AFMAST as AFMAST,
                                            V_STATUS as  STATUS, 
            					  CASE WHEN P_orderby ='asc' THEN 'Tăng đần' ELSE 'Giảm dần' END AS ORDERBY     
                                  FROM dual ; 
    EXCEPTION
       WHEN OTHERS 
       THEN
       BEGIN

          -- PKG_LOG.LOGMSG(SUBSTR(SQLERRM,1,2000)); 
           PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500));
           COMMIT;
                   RAISE;
       END;
    END;
/
