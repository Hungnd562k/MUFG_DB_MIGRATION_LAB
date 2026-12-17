CREATE OR REPLACE PACKAGE                             pro_rpt_vsd
  IS
    TYPE p_cursor is REF CURSOR;
   PROCEDURE pro_search_rpt_vsd
     (
        vsd_mabc in rptvsd.mabc%TYPE,
        vsd_ngaytao in rptvsd.createddate%type,
        vsd_cursor out p_cursor
     );



END;
/

CREATE OR REPLACE PACKAGE BODY                             pro_rpt_vsd
IS


   PROCEDURE pro_search_rpt_vsd
    (
        vsd_mabc in rptvsd.mabc%TYPE,
        vsd_ngaytao in rptvsd.createddate%type,
        vsd_cursor out p_cursor
      )
    IS

   BEGIN
        OPEN vsd_cursor for
           select * from rptvsd rpt
             where
                    LOWER(rpt.mabc) like '%'||LOWER (vsd_mabc)||'%'
                and LOWER(rpt.createddate) like '%'||LOWER (vsd_ngaytao)||'%';

      EXCEPTION WHEN OTHERS THEN
            RAISE ;
   END pro_search_rpt_vsd;

   -- Enter further code below as specified in the Package spec.
END;
/
