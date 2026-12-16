CREATE OR REPLACE FUNCTION               f_camast_get_ref_typecld
(
 P_CAID IN NUMBER
)
 RETURN VARCHAR2 IS
    V_SECTYPE          VARCHAR2(10);
    V_TYPECLD          VARCHAR2(10);
    V_REFSECID NUMBER;
BEGIN
    SELECT NVL(A.REFSECID,0) INTO V_REFSECID FROM CAMAST A WHERE A.CAID = P_CAID;

    SELECT TYPE INTO V_SECTYPE FROM SECURITIES SEC WHERE SEC.SECID =  V_REFSECID;

    IF V_SECTYPE IN (
        '032',
        '031',
        '034',
        '033',
        '014',
        '022',
        '021',
        '012',
        '011',
        '035',
        '013' ) THEN
         V_TYPECLD := 'BOND';
        ELSE
         V_TYPECLD := 'STOCK' ;
         END IF;



    RETURN V_TYPECLD;
EXCEPTION WHEN OTHERS THEN
    RETURN V_SECTYPE;
END;
/
