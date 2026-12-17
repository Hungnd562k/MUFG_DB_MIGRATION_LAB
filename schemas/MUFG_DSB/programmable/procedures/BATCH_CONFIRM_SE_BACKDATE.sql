CREATE OR REPLACE PROCEDURE batch_confirm_se_backdate (p_tranid   IN NUMBER,
         p_date     IN VARCHAR)
IS



 /*
-- Version 2025.11.10.1

-- MODIFICATION HISTORY
-- Person      Date    Comments
-- ---------   ------  ------------------------------------------
-- HungTD    2025.11.10, SUA PHI LUU KY BACKDATE
-- HungTD    2025.11.27, sua backdate gd 2227, 2266

*/


    -- HAINN
    v_date          DATE;
    t_date          DATE;
    c_date          DATE;
    v_count         NUMBER;
    p_seacctid      NUMBER;
    v_co_seacctid   NUMBER;
    v_tltxcd        VARCHAR2 (4);
    v_txtype        VARCHAR2 (50);
    V_RETURN        NUMBER;
    V_AFACCTNO      VARCHAR2(20);
    V_TLID          VARCHAR2(20);
    V_AFACCTID      NUMBER;
    V_SE_SECID      NUMBER;
    V_TRADINGDATE_TO DATE;
-- DECLARE PROGRAM VARIABLES AS SHOWN ABOVE
BEGIN


    SELECT   seacctid,
             tltxcd,
             co_seacctid,
             txtype,
             AFACCTNO,
             TLID,
             AFACCTID,
             SECID
      INTO   p_seacctid,
             v_tltxcd,
             v_co_seacctid,
             v_txtype,
             V_AFACCTNO,
             V_TLID,
             V_AFACCTID,
             V_SE_SECID
      FROM   setran
     WHERE   tranid = p_tranid  ;

    pkg_log.LOGMSG('batch_confirm_se_backdate. p_tranid : ' || p_tranid || ',p_date:' || p_date || ', p_seacctid:' || p_seacctid || ',v_tltxcd:' || v_tltxcd
    || ',v_co_seacctid:' || v_co_seacctid || ',v_txtype:' || v_txtype || ',V_AFACCTNO:' || V_AFACCTNO || ',V_AFACCTID:' || V_AFACCTID || ',V_SE_SECID:' || V_SE_SECID);

     IF v_tltxcd = '2201' then

     -- luu ly ck
         check_se_history (p_tranid, p_date);
           -- TAI KHOAN CAP 1
        UPDATE   semast_hist m
           SET   DEPOSITQTTY =
                     NVL (DEPOSITQTTY, 0)
                     + (SELECT   SUM (quantity + restrictedqtty)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   DEPOSITQTTY =
                     NVL (DEPOSITQTTY, 0)
                     + (SELECT   SUM (quantity + restrictedqtty)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

    elsif  v_tltxcd = '2211' then
    -- rut chung khoan
       check_se_history (p_tranid, p_date);

         IF  v_txtype = '13'  THEN
              -- CK GIAO DICH
                UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     restrictedqtty =
                         NVL (restrictedqtty, 0)
                         - (SELECT   SUM (NVL (restrictedqtty, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                          WITHDRAWQTTY =
                         NVL (WITHDRAWQTTY, 0)
                         + (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))

             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date, 'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
       -- TAI KHOAN CAP 2


                       UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     restrictedqtty =
                         NVL (restrictedqtty, 0)
                        - (SELECT   SUM (NVL (restrictedqtty, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),

                           WITHDRAWQTTY =
                         NVL (WITHDRAWQTTY, 0)
                        + (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)


             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');





           elsif  v_txtype = '12' THEN
              -- CHO GIAO DICH
                 UPDATE   semast_hist m
               SET   LISTINGQTTY =
                         NVL (LISTINGQTTY, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     RELISTINGQTTY =
                         NVL (RELISTINGQTTY, 0)
                         - (SELECT   SUM (NVL (RESTRICTEDQTTY, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                          WITHDRAWQTTY =
                         NVL (WITHDRAWQTTY, 0)
                         + (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))

             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date, 'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
       -- TAI KHOAN CAP 2

                           UPDATE   semast_hist m
               SET   LISTINGQTTY =
                         NVL (LISTINGQTTY, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     RELISTINGQTTY =
                         NVL (RELISTINGQTTY, 0)
                        - (SELECT   SUM (NVL (restrictedqtty, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),

                           WITHDRAWQTTY =
                         NVL (WITHDRAWQTTY, 0)
                        + (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)


             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');



         END IF;

    elsif  v_tltxcd = '2227'
    THEN                         -- NHAN CHUYEN KHOAN CHUNG KHOAN TU BEN NGOAI
        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
        check_se_history (p_tranid, p_date);


      SELECT    SUBSTR( TXTYPE, 4, 2) INTO v_txtype FROM setran a WHERE a.tranid  = p_tranid;

      IF v_txtype = '12' THEN
         -- TAI KHOAN CAP 1
        UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

      ELSIF  v_txtype = '13' THEN
        -- ck cho gd
           -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     restrictedqtty =
                         NVL (restrictedqtty, 0)
                         + (SELECT   SUM (NVL (restrictedqtty, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date, 'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     restrictedqtty =
                         NVL (restrictedqtty, 0)
                         + (SELECT   SUM (NVL (restrictedqtty, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
      END IF;




     ELSIF v_tltxcd = '2266'
    THEN                                -- CHUYEN KHOAN GIUA 2 TAI KHOAN CAP 2
        -- KIEM TRA TAI KHOAN NGUON
        -- CHECK_SE_HISTORY(P_TRANID,P_DATE);
        -- TAI KHOAN CAP 2
        check_se_history (p_tranid, p_date);


        SELECT SUBSTR( TXTYPE, 4, 2) INTO v_txtype FROM setran a WHERE a.tranid = p_tranid;

        IF v_txtype = '13' THEN
           UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     - (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');



        -- TAI KHOAN nhan

              UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.CO_SEACCTID
                                 AND m.afacctid = setran.CO_AFACCTID
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.CO_SEACCTID
                                 AND m.afacctid = setran.CO_AFACCTID
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.CO_SEACCTID
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.CO_SEACCTID
                                      AND m.afacctid = t.CO_AFACCTID
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF v_txtype = '12' THEN

           UPDATE   semast_hist m
           SET   LISTINGQTTY  =
                     NVL (LISTINGQTTY , 0)
                     - (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 RELISTINGQTTY  =
                     NVL (RELISTINGQTTY , 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');



        -- TAI KHOAN nhan

              UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.CO_SEACCTID
                                 AND m.afacctid = setran.CO_AFACCTID
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.CO_SEACCTID
                                 AND m.afacctid = setran.CO_AFACCTID
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.CO_SEACCTID
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.CO_SEACCTID
                                      AND m.afacctid = t.CO_AFACCTID
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;






    ELSIF v_tltxcd = '2224'
    THEN                                          -- CHUYEN KHOAN RA BEN NGOAI

    check_se_history (p_tranid, p_date);
     IF  SUBSTR(v_txtype,4,5) = '13'  THEN
          -- CK GIAO DICH
            UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     - (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                      TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
   -- TAI KHOAN CAP 2


                   UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     - (SELECT   SUM (quantity)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                    - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),

                       TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                    + (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)


         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');





       elsif   SUBSTR(v_txtype,4,5) = '12' THEN
          -- CHO GIAO DICH
             UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     - (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                     - (SELECT   SUM (NVL (RESTRICTEDQTTY, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                      TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
   -- TAI KHOAN CAP 2

                       UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     - (SELECT   SUM (quantity)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                    - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),

                       TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                    + (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)


         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');



     END IF;

     ELSIF v_tltxcd = '2225'
    THEN                                          --HUY CHUYEN KHOAN RA BEN NGOAI

    check_se_history (p_tranid, p_date);
     IF  SUBSTR(v_txtype,4,5) = '13'  THEN
          -- CK GIAO DICH
            UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                      TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
   -- TAI KHOAN CAP 2
    UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                   + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),

                       TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                    - (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)


         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');


       elsif   SUBSTR(v_txtype,4,5) = '12' THEN
          -- CHO GIAO DICH
             UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                     + (SELECT   SUM (NVL (RESTRICTEDQTTY, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                      TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
   -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   LISTINGQTTY =
                     NVL (LISTINGQTTY, 0)
                     + (SELECT   SUM (quantity)
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 RELISTINGQTTY =
                     NVL (RELISTINGQTTY, 0)
                    + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),

                       TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                    - (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)


         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

     END IF;

     ELSIF v_tltxcd = '2226'
    THEN                                          --HOAN TAT CHUYEN KHOAN RA NGOAI
    check_se_history (p_tranid, p_date);
         UPDATE   semast_hist m
           SET     TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0)) + SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))

         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
   -- TAI KHOAN nhan
    UPDATE   semast_hist m SET
          TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                    - (SELECT   SUM (NVL (quantity, 0)) + SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)


         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');


    ELSIF v_tltxcd = '2231'
    THEN                                                 -- CAM CO CHUNG KHOAN
        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
        check_se_history (p_tranid, p_date);

        IF v_txtype = '13'
        THEN                                                   -- CK GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF v_txtype = '12'
        THEN                                               -- CK CHO GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   listingqtty =
                         NVL (listingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   listingqtty =
                         NVL (listingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;
    ELSIF v_tltxcd = '2229'
    THEN                                             -- HUY CAM CO CHUNG KHOAN
        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
        check_se_history (p_tranid, p_date);

        IF v_txtype = '13'
        THEN                                                   -- CK GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF v_txtype = '12'
        THEN                                               -- CK CHO GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   listingqtty =
                         NVL (listingqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   listingqtty =
                         NVL (listingqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;
    ELSIF v_tltxcd = '2230'
    THEN                                        -- HOAN TAT CAM CO CHUNG KHOAN
        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
        check_se_history (p_tranid, p_date);

        IF v_txtype = '13'
        THEN                                                   -- CK GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   mortageqtty =
                         NVL (mortageqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   mortageqtty =
                         NVL (mortageqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_tran =
                         NVL (mor_wait_tran, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF v_txtype = '12'
        THEN                                               -- CK CHO GIAO DICH
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   morqttypend =
                         NVL (morqttypend, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   morqttypend =
                         NVL (morqttypend, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     mor_wait_pend =
                         NVL (mor_wait_pend, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;
    --  END TUYENVV

    --  KHOANH: THEM BACKDATE CHO GD OTC
    ELSIF v_tltxcd = '2292'
    THEN
        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
            check_se_history (p_tranid, p_date);
                       -- GD OTC
        -- TAI KHOAN CAP 1
        IF    (v_txtype = '10')
           OR (v_txtype = '12')
           OR (v_txtype = '13')
           OR (v_txtype = '14')
           OR (v_txtype = '15')
        THEN                  -- GD MUA, LK CP THUONG, QUYEN MUA, NHAN UY THAC


            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF (v_txtype = '11') OR  (v_txtype = '16')
        THEN                                                         -- GD BAN
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         + (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;


    ELSIF v_tltxcd = '2276'
    THEN                                                    -- GD TAI SAN KHAC
        -- TAI KHOAN CAP 1
          -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
         check_se_history (p_tranid, p_date);


        IF (v_txtype = '10') OR (v_txtype = '12') OR (v_txtype = '14')
        THEN                  -- GD MUA, LK CP THUONG, QUYEN MUA, NHAN UY THAC


            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         + (SELECT   SUM (amount)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         + (SELECT   SUM (amount)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF (v_txtype = '11') OR (v_txtype = '13')
        THEN                                                         -- GD BAN
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   assetvalue =
                         NVL (assetvalue, 0)
                         - (SELECT   SUM (amount)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         + (SELECT   SUM (NVL (amount, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   assetvalue =
                         NVL (assetvalue, 0)
                         - (SELECT   SUM (amount)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         + (SELECT   SUM (NVL (amount, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;
    ELSIF v_tltxcd = '2277'
    THEN                                           -- HOAN TAT GD T?I S?N KH?C

        -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU

            check_se_history (p_tranid, p_date);
        -- TAI KHOAN CAP 1
        IF (v_txtype = '10') OR (v_txtype = '12')
        THEN                                          -- GD MUA,  NHAN UY THAC


            UPDATE   semast_hist m
               SET   assetvalue =
                         assetvalue
                         + (SELECT   SUM (amount)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (amount)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   assetvalue =
                         assetvalue
                         + (SELECT   SUM (amount)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (amount)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF (v_txtype = '11') OR (v_txtype = '13')
        THEN                                           -- GD BAN , TRA UY THAC
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (amount, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (amount, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;
    ELSIF v_tltxcd = '2293'
    THEN                                                         -- HUY GD OTC
      -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
            check_se_history (p_tranid, p_date);

        -- TAI KHOAN CAP 1
        IF    (v_txtype = '10')
           OR (v_txtype = '12')
           OR (v_txtype = '13')
           OR (v_txtype = '14')
        THEN                  -- GD MUA, LK CP THUONG, QUYEN MUA, NHAN UY THAC


            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF (v_txtype = '11')
        THEN                                                         -- GD BAN
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         NVL (tradeqtty, 0)
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;

 ELSIF v_tltxcd = '2294'   THEN                                                    -- HOAN TAT GD OTC

     -- SINH GIAO DICH QUA KHU NEU CHUA CO DU LIEU
            check_se_history (p_tranid, p_date);
        -- TAI KHOAN CAP 1
        IF    (v_txtype = '10')
           OR (v_txtype = '12')
           OR (v_txtype = '13')
           OR (v_txtype = '14')
           OR (v_txtype = '15')
        THEN                  -- GD MUA, LK CP THUONG, QUYEN MUA, NHAN UY THAC


            UPDATE   semast_hist m
               SET   tradeqtty =
                         tradeqtty
                         + (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR')),
                     receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   tradeqtty =
                         tradeqtty
                         + (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid),
                     receivingqtty =
                         NVL (receivingqtty, 0)
                         - (SELECT   SUM (quantity)
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        ELSIF (v_txtype = '11') OR (v_txtype = '16')
        THEN                                                         -- GD BAN
            -- TAI KHOAN CAP 1
            UPDATE   semast_hist m
               SET   nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setran
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setran.seacctid
                                     AND m.afacctid = setran.afacctid
                                     AND setran.busdate =
                                            TO_DATE (p_date, 'DD/MM/RRRR'))
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setran t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid
                                          AND t.busdate =
                                                 TO_DATE (p_date,
                                                          'DD/MM/RRRR'))
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   semast_hist m
               SET   nettingqtty =
                         NVL (nettingqtty, 0)
                         - (SELECT   SUM (NVL (quantity, 0))
                              FROM   setrandtl
                             WHERE       tranid = p_tranid
                                     AND m.seacctid = setrandtl.seacctid
                                     AND m.afacctid = setrandtl.afacctid)
             WHERE   m.deleted = 0
                     AND m.seacctid IN
                                (SELECT   t.seacctid
                                   FROM   setrandtl t
                                  WHERE       t.deleted = 0
                                          AND t.tranid = p_tranid
                                          AND m.seacctid = t.seacctid
                                          AND m.afacctid = t.afacctid)
                     AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
        END IF;

    ELSIF v_tltxcd = '2269'
    THEN                                       -- CHUYEN NHUONG TDCN SANG HCCN
        check_se_history (p_tranid, p_date);

        -- TAI KHOAN CAP 1
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
    ELSIF v_tltxcd = '2261'
    THEN                                      -- CHUYEN NHUONG HCCN SANG  TDCN
        check_se_history (p_tranid, p_date);

        -- TAI KHOAN CAP 1
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');
    ELSIF v_tltxcd = '2268'
    THEN
        -- CHUYEN TRANG THAI CHUNG KHOAN CHO GIAO DICH SANG GIAO DICH
        check_se_history (p_tranid, p_date);

        -- TAI KHOAN CAP 1
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 listingqtty =
                     NVL (listingqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR')),
                 relistingqtty =
                     NVL (relistingqtty, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setran
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setran.seacctid
                                 AND m.afacctid = setran.afacctid
                                 AND setran.busdate =
                                        TO_DATE (p_date, 'DD/MM/RRRR'))
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setran t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid
                                      AND t.busdate =
                                             TO_DATE (p_date, 'DD/MM/RRRR'))
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');


        -- TAI KHOAN CAP 2
        UPDATE   semast_hist m
           SET   tradeqtty =
                     NVL (tradeqtty, 0)
                     + (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 restrictedqtty =
                     NVL (restrictedqtty, 0)
                     + (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 listingqtty =
                     NVL (listingqtty, 0)
                     - (SELECT   SUM (NVL (quantity, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid),
                 relistingqtty =
                     NVL (relistingqtty, 0)
                     - (SELECT   SUM (NVL (restrictedqtty, 0))
                          FROM   setrandtl
                         WHERE       tranid = p_tranid
                                 AND m.seacctid = setrandtl.seacctid
                                 AND m.afacctid = setrandtl.afacctid)
         WHERE   m.deleted = 0
                 AND m.seacctid IN
                            (SELECT   t.seacctid
                               FROM   setrandtl t
                              WHERE       t.deleted = 0
                                      AND t.tranid = p_tranid
                                      AND m.seacctid = t.seacctid
                                      AND m.afacctid = t.afacctid)
                 AND histdate >= TO_DATE (p_date, 'DD/MM/RRRR');

                 ELSIF V_TLTXCD = '2251' THEN             -- 2251 GIAO DICH LO LE
          CHECK_SE_HISTORY (P_TRANID, P_DATE);
        -- TAI KHOAN CAP 1
        UPDATE   SEMAST_HIST M
           SET   TRADEQTTY =
                     NVL (TRADEQTTY, 0)
                     - (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRAN
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRAN.SEACCTID
                                 AND M.AFACCTID = SETRAN.AFACCTID
                                 AND SETRAN.BUSDATE =
                                        TO_DATE (P_DATE, 'DD/MM/RRRR')),
                 TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     + (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRAN
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRAN.SEACCTID
                                 AND M.AFACCTID = SETRAN.AFACCTID
                                 AND SETRAN.BUSDATE =
                                        TO_DATE (P_DATE, 'DD/MM/RRRR'))
         WHERE   M.DELETED = 0
                 AND M.SEACCTID IN
                            (SELECT   T.SEACCTID
                               FROM   SETRAN T
                              WHERE       T.DELETED = 0
                                      AND T.TRANID = P_TRANID
                                      AND M.SEACCTID = T.SEACCTID
                                      AND M.AFACCTID = T.AFACCTID
                                      AND T.BUSDATE =
                                             TO_DATE (P_DATE, 'DD/MM/RRRR'))
                 AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   SEMAST_HIST M
           SET   TRADEQTTY =
                     NVL (TRADEQTTY, 0)
                     - (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRANDTL
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRANDTL.SEACCTID
                                 AND M.AFACCTID = SETRANDTL.AFACCTID),
                 TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     + (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRANDTL
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRANDTL.SEACCTID
                                 AND M.AFACCTID = SETRANDTL.AFACCTID)
         WHERE   M.DELETED = 0
                 AND M.SEACCTID IN
                            (SELECT   T.SEACCTID
                               FROM   SETRANDTL T
                              WHERE       T.DELETED = 0
                                      AND T.TRANID = P_TRANID
                                      AND M.SEACCTID = T.SEACCTID
                                      AND M.AFACCTID = T.AFACCTID)
                 AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');

    ELSIF V_TLTXCD = '2253' THEN      -- 2253 HOAN TAT GIAO DICH LO LE
        CHECK_SE_HISTORY (P_TRANID, P_DATE);
        -- TAI KHOAN CAP 1
        UPDATE   SEMAST_HIST M
           SET   TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     - (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRAN
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRAN.SEACCTID
                                 AND M.AFACCTID = SETRAN.AFACCTID
                                 AND SETRAN.BUSDATE =
                                        TO_DATE (P_DATE, 'DD/MM/RRRR'))
         WHERE   M.DELETED = 0
                 AND M.SEACCTID IN
                            (SELECT   T.SEACCTID
                               FROM   SETRAN T
                              WHERE       T.DELETED = 0
                                      AND T.TRANID = P_TRANID
                                      AND M.SEACCTID = T.SEACCTID
                                      AND M.AFACCTID = T.AFACCTID
                                      AND T.BUSDATE =
                                             TO_DATE (P_DATE, 'DD/MM/RRRR'))
                 AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');

        -- TAI KHOAN CAP 2
        UPDATE   SEMAST_HIST M
           SET   TRANSFERQTTY =
                     NVL (TRANSFERQTTY, 0)
                     - (SELECT   SUM (NVL (QUANTITY, 0))
                          FROM   SETRANDTL
                         WHERE       TRANID = P_TRANID
                                 AND M.SEACCTID = SETRANDTL.SEACCTID
                                 AND M.AFACCTID = SETRANDTL.AFACCTID)
         WHERE   M.DELETED = 0
                 AND M.SEACCTID IN
                            (SELECT   T.SEACCTID
                               FROM   SETRANDTL T
                              WHERE       T.DELETED = 0
                                      AND T.TRANID = P_TRANID
                                      AND M.SEACCTID = T.SEACCTID
                                      AND M.AFACCTID = T.AFACCTID)
                 AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');
             ELSIF V_TLTXCD = '2226' THEN      -- 2226 HOAN TAT CHUYEN KHOAN RA NGOAI

          CHECK_SE_HISTORY (P_TRANID, P_DATE);
            -- TAI KHOAN CAP 1
            UPDATE   SEMAST_HIST M
               SET   TRANSFERQTTY =
                         NVL (TRANSFERQTTY, 0)
                         - (SELECT   SUM (NVL (QUANTITY, 0) + NVL(RESTRICTEDQTTY, 0) )
                              FROM   SETRAN
                             WHERE       TRANID = P_TRANID
                                     AND M.SEACCTID = SETRAN.SEACCTID
                                     AND M.AFACCTID = SETRAN.AFACCTID
                                     AND SETRAN.BUSDATE =
                                            TO_DATE (P_DATE, 'DD/MM/RRRR'))
             WHERE   M.DELETED = 0
                     AND M.SEACCTID IN
                                (SELECT   T.SEACCTID
                                   FROM   SETRAN T
                                  WHERE       T.DELETED = 0
                                          AND T.TRANID = P_TRANID
                                          AND M.SEACCTID = T.SEACCTID
                                          AND M.AFACCTID = T.AFACCTID
                                          AND T.BUSDATE =
                                                 TO_DATE (P_DATE, 'DD/MM/RRRR'))
                     AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');

            -- TAI KHOAN CAP 2
            UPDATE   SEMAST_HIST M
               SET   TRANSFERQTTY =
                         NVL (TRANSFERQTTY, 0)
                         - (SELECT   SUM (NVL (QUANTITY, 0) +  NVL(RESTRICTEDQTTY, 0))
                              FROM   SETRANDTL
                             WHERE       TRANID = P_TRANID
                                     AND M.SEACCTID = SETRANDTL.SEACCTID
                                     AND M.AFACCTID = SETRANDTL.AFACCTID)
             WHERE   M.DELETED = 0
                     AND M.SEACCTID IN
                                (SELECT   T.SEACCTID
                                   FROM   SETRANDTL T
                                  WHERE       T.DELETED = 0
                                          AND T.TRANID = P_TRANID
                                          AND M.SEACCTID = T.SEACCTID
                                          AND M.AFACCTID = T.AFACCTID)
                     AND HISTDATE >= TO_DATE (P_DATE, 'DD/MM/RRRR');

    END IF;

    --2025.11.10 HUNGTD SUA TINH PHI BACKDATE
    --B1. XOA PHI DA TINH

   /* IF V_TLTXCD NOT IN ('2201', '2211') THEN

    -- lấy ngày hiện tại -1;
    -- để tính lại phí lưu ký từ ngày backdate đến ngày hiện tại -1, k tính ngày hiện tại vì cuối ngày sẽ tính cho ngày hiện tại rồi
     V_TRADINGDATE_TO :=  FUNC_GET_BACK_TRADING_DATE(p_date_in=> f_busdate, p_add_date=> 1, p_calencar_type=> '01') ;


    -- voi cac giao dich not in thi k can tinh lai vi so du tinh phi luu ky sẽ k thay doi
           PKG_CALCULATOR_FEE_DESPOSIT.PROC_DELETE_FEE_BY_TRADINGDATE(p_created_by=> V_TLID, p_afacctno=> V_AFACCTNO,
         p_tranid=> p_tranid, p_table_name=> 'SETRAN', p_tradingdate=> TO_DATE(p_date, 'DD/MM/YYYY'), P_SECID => V_SE_SECID, p_return=> V_RETURN);


      IF V_RETURN >= 0 THEN
      --B2 TINH LAI PHI
      PKG_CALCULATOR_FEE_DESPOSIT.PROC_RE_CALC_DESPOSIT_FEE_BY_TRADINGDATE(p_created_by=> V_TLID, p_afacctno=> V_AFACCTNO,
         p_tranid=> p_tranid, p_table_name=> 'SETRAN', p_tradingdate=> TO_DATE(p_date, 'DD/MM/YYYY'), P_TRADINGDATE_TO => V_TRADINGDATE_TO, P_SECID => V_SE_SECID, p_return=> V_RETURN);

       --END 2025.11.10 HUNGTD SUA TINH PHI BACKDATE
     END IF;

    end if;*/


    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;

            ROLLBACK;

END;
/
