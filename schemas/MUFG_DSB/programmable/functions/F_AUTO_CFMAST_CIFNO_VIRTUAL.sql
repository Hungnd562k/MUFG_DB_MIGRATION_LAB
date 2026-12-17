CREATE OR REPLACE FUNCTION               f_auto_cfmast_cifno_virtual
    RETURN  VARCHAR2
IS
    --so cif khach hang: tu dong tang(so)
    V_CIFNO number default 0;


BEGIN

    SELECT CIFNO INTO V_CIFNO
    FROM (
            SELECT TO_CHAR(NVL(MAX(CIFNO)+1,100000000001)) CIFNO  FROM CFMAST WHERE IS_OTHERBANK = '1'AND LENGTH(CIFNO) = 12 ORDER BY CIFNO
        );

    RETURN V_CIFNO ;

EXCEPTION WHEN OTHERS  THEN
    RETURN  V_CIFNO;
    RAISE;
END;
/
