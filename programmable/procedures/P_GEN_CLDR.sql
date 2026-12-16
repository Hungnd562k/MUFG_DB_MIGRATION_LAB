CREATE OR REPLACE PROCEDURE                             p_gen_cldr
   ( numYear IN NUMBER,strType IN VARCHAR2,strTeller IN VARCHAR2 )
   IS

   v_maxDate   DATE;
   v_minDate   DATE;
   v_date      DATE;
   v_id        NUMBER := 0;
   V_BUSDATE_SETTLE VARCHAR2(1) ;
   V_HOLIDAY  VARCHAR2(1) ;
BEGIN

   v_maxDate := TO_DATE( '31/12/'||TO_CHAR(numYear), 'dd/mm/yyyy') ;
   v_minDate := TO_DATE( '01/01/'||TO_CHAR(numYear), 'dd/mm/yyyy') ;
   v_date :=  TO_DATE( '01/01/'||TO_CHAR(numYear), 'dd/mm/yyyy') ;

   WHILE v_date <= v_maxDate
   LOOP
      -- select SEQ_SBCLDR.nextval into v_id from dual;
      IF TO_NUMBER (TO_CHAR (v_date, 'D')) >= 2 AND TO_NUMBER (TO_CHAR (v_date, 'D')) <= 6 THEN

       V_BUSDATE_SETTLE := 'Y';
       V_HOLIDAY := 'N';
       --2022.07.28.VPB CHUYEN LAI NGAY T7,CN LA NGAY NGHI, VA KO PHAI NGAY THANH TOAN
      /* IF TO_NUMBER (TO_CHAR (v_date, 'D'))  = 7 THEN

           --2022.07.28.VPB CHUYEN LAI NGAY T7,CN LA NGAY NGHI, VA KO PHAI NGAY THANH TOAN
           V_BUSDATE_SETTLE := 'N';
           V_HOLIDAY := 'Y';
       END IF;*/


         SELECT   calendars_seq.NEXTVAL INTO v_id FROM DUAL;

         INSERT INTO calendars (
                                CLDRID,
                                CLDRDATE,
                                EOW,
                                EOM,
                                EOQ,
                                EOY,
                                BOW,
                                BUSDAY,
                                BOM,
                                BOQ,
                                BOY,
                                HOLIDAY,
                                CLDRTYPE
                    )
           VALUES   (
                        v_id, v_date, 'N', 'N', 'N', 'N', 'N', 'Y', 'N', 'N',
                        'N', 'N', '01'
                    );

         SELECT   calendars_seq.NEXTVAL INTO v_id FROM DUAL;

         INSERT INTO calendars (
                                CLDRID,
                                CLDRDATE,
                                EOW,
                                EOM,
                                EOQ,
                                EOY,
                                BOW,
                                BUSDAY,
                                BOM,
                                BOQ,
                                BOY,
                                HOLIDAY,
                                CLDRTYPE
                    )
           VALUES   (
                        v_id, v_date, 'N', 'N', 'N', 'N', 'N',  V_BUSDATE_SETTLE, 'N', 'N',
                        'N', V_HOLIDAY, '02'
                    );


      ELSE
         SELECT   calendars_seq.NEXTVAL INTO v_id FROM DUAL;

         INSERT INTO calendars (
                                CLDRID,
                                CLDRDATE,
                                EOW,
                                EOM,
                                EOQ,
                                EOY,
                                BOW,
                                BUSDAY,
                                BOM,
                                BOQ,
                                BOY,
                                HOLIDAY,
                                CLDRTYPE
                    )
           VALUES   (
                        v_id, v_date, 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N',
                        'N', 'Y', '01'
                    );

         SELECT   calendars_seq.NEXTVAL INTO v_id FROM DUAL;

         INSERT INTO calendars (
                                CLDRID,
                                CLDRDATE,
                                EOW,
                                EOM,
                                EOQ,
                                EOY,
                                BOW,
                                BUSDAY,
                                BOM,
                                BOQ,
                                BOY,
                                HOLIDAY,
                                CLDRTYPE
                    )
           VALUES   (
                        v_id, v_date, 'N', 'N', 'N', 'N', 'N', 'N', 'N', 'N',
                        'N', 'Y', '02'
                    );
      END IF;

      v_date := v_date + 1;
   END LOOP;

EXCEPTION
    WHEN OTHERS THEN
    RAISE;
    dbms_output.put_line('');
END; -- Procedure
/
