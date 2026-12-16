CREATE OR REPLACE PROCEDURE                             sv_ec_trans_proc
   ( P_SOCT   IN VARCHAR2,
     P_TLTXCD IN VARCHAR2,
     P_MACT   IN VARCHAR2,
     P_STATUS IN VARCHAR2,
     P_FLAG   IN NUMBER,
     P_ERR    OUT NUMBER)
   IS

   v_strSOCT      VARCHAR2(100);
   v_strTLTXCD    VARCHAR2(100);
   v_strMACT      VARCHAR2(100);
   v_strSTATUS    VARCHAR2(100);
   v_strFLAG      NUMBER(10);
   v_strERR       NUMBER(10);
BEGIN

    v_strSOCT   := P_SOCT;
    v_strTLTXCD := P_TLTXCD;
    v_strMACT   := P_MACT;
    v_strSTATUS := P_STATUS;
    v_strFLAG   := P_FLAG;
    P_ERR       := 0;

    IF v_strFLAG = 1 THEN -- M?h? make EC giao d?ch
    -- C?p nh?t tr?ng th?giao d?ch = 9 (ch? duy?t EC giao d?ch)
        UPDATE SVTRAN SET STATUS = 9 WHERE SOCT = v_strSOCT AND MACT = v_strMACT AND STATUS = v_strSTATUS;
    ELSIF v_strFLAG = 4 THEN -- M?h? duy?t EC giao d?ch - Duy?t EC giao d?ch
    -- C?p nh?t tr?ng th?giao d?ch = 10 (duy?t Ec giao d?ch)
        UPDATE SVTRAN SET STATUS = 10 WHERE SOCT = v_strSOCT AND MACT = v_strMACT AND STATUS = v_strSTATUS;
    -- Update tr?ng th?trong b?ng d?nh kho?n (CT00) - DELETED = 1
        UPDATE CT00 SET DELETED = 1 WHERE SOCHUNGTU =  v_strSOCT AND DELETED = 0;
    ELSIF v_strFLAG = 5 THEN -- M?h? duy?t EC giao d?ch - T? ch?i Ec giao d?ch
        UPDATE SVTRAN SET STATUS = 1 WHERE SOCT = v_strSOCT AND MACT = v_strMACT AND STATUS = v_strSTATUS;
    END IF;

    RETURN;
EXCEPTION
   WHEN OTHERS
   THEN
      BEGIN
          P_ERR := -1;
          RETURN;
      END;
END;
/
