CREATE OR REPLACE FUNCTION               fnc_get_sale_all_status
    ( p_tlid IN varchar2)

    RETURN  obj_sale_tab IS

    v_tab obj_sale_tab := obj_sale_tab();
    n number := 0 ;
    V_BRANCH VARCHAR2(200 CHAR) := '';
    V_ISBM VARCHAR2(5 CHAR) DEFAULT 'N';
BEGIN
    null ;
    SELECT A.BRANCH_CODE, A.ISBM INTO V_BRANCH, V_ISBM FROM USERONLINE A WHERE ID = P_TLID AND DELETED = 0;
    IF V_ISBM = 'Y' THEN
        FOR VROW IN ( SELECT ID FROM
                (SELECT * FROM USERONLINE WHERE BRANCH_CODE = V_BRANCH) BR
        ) LOOP
            V_TAB.EXTEND;
            N := N + 1;
            V_TAB(N) := OBJ_SALE(VROW.ID );
        END LOOP;
    ELSE
        --DOAN NAY LAY TAT CA CAC TAI KHOAN SALE C?P DU?I + TK SALE HI?N T?I
        FOR VROW IN (
                SELECT ID FROM
                (SELECT * FROM USERONLINE START WITH ID = P_TLID CONNECT BY PRIOR UPPER(STAFF_CODE) = UPPER(BROKER_MAN)) BR
        ) LOOP

        V_TAB.EXTEND;
        N := N + 1;

        V_TAB(N) := OBJ_SALE(VROW.ID );
        END LOOP;
    END IF;



    RETURN v_tab ;



EXCEPTION
   WHEN others THEN
      return v_tab ;
END;
/
