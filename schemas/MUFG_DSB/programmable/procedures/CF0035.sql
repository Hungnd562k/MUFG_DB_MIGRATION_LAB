CREATE OR REPLACE PROCEDURE               cf0035
 ( PV_REFCURSOR IN OUT PKG_REPORT.REF_CURSOR,
    OPT IN VARCHAR2,
    BRID IN VARCHAR2,
    -- NGAY KY NAY
    --CIFNO IN VARCHAR2,
    P_AFACCTNO IN VARCHAR2
    )
   IS
   V_COUNT NUMBER;
   v_dorf varchar2(3);
   v_account_info varchar2(100);
    v_stc_info varchar2(100) := 'The STC online approval shall be sent via separate email shortly.';

BEGIN

    PKG_LOG.LOGMSG('cf0035: P_AFACCTNO ' || P_AFACCTNO);

        --KIỂM TRA XEM VỚI CÁC ĐIỀU KIỆN ĐẦU VÀO CÓ DỮ LIỆU K
        SELECT COUNT(*) INTO V_COUNT FROM afmast a WHERE A.afacctno = P_AFACCTNO ;

    IF V_COUNT > 0 THEN --NẾU CÓ DỮ LIỆU
       select a.dorf into v_dorf from afmast a where a.afacctno = p_afacctno;
       if v_dorf = 'F' then
            v_account_info := 'IICA/ Tài khoản vốn đầu tư gián tiếp:';
       elsif v_dorf = 'D' then
            V_ACCOUNT_INFO := 'Current account/ Tài khoản thanh toán:';
       end if;
        open PV_REFCURSOR for
            select V_ACCOUNT_INFO AS DORF, case when a.tradingcode is null then '' ELSE v_stc_info END as stc_info, a.afname, TO_CHAR(a.cifno) AS CIFNO,
            case when a.tradingcode is null then a.tradingcode else a.tradingcode || ' on' end as tradingcode, TO_CHAR(a.tradingdate, 'DD/MM/YYYY') AS TRADINGDATE, a.afacctno, to_Char(a.created_date, 'DD/MM/YYYY') AS CREATED_DATE,
                   a.cashaccount, api.accinfoinquiry FROM AFMAST A
                             LEFT JOIN api_account_balance api
                                           ON api.accountnumber =
                                              NVL (a.fee_bankaccount,
                                                   a.cashaccount)
                             WHERE A.afacctno = p_afacctno;

    ELSE
        pkg_log.LOGMSG('cf0035 V_COUNT = 0 K CÓ p_afacctno!');
    END IF;

EXCEPTION
    WHEN OTHERS
   THEN
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   RAISE;


      RETURN;
END; -- Procedure
/
