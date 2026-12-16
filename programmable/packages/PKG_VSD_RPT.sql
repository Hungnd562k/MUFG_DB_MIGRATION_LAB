CREATE OR REPLACE PACKAGE pkg_vsd_rpt
  IS
  -- Modified by: LinhPH
  -- Modified date: 18.07.2025_1
  -- Purpose: Sửa pro_insert_rptvsd
  -- Thêm đoạn xử lý đọc ngày tạo báo cáo lấy theo tên File đối với bc DE083

  TYPE tcursor is REF CURSOR;

   PROCEDURE pro_insert_rptvsd
     (  v_mabc In rptvsd.mabc%TYPE,
        v_noidung In rptvsd.noidung%TYPE,
        v_tenfile In rptvsd.tenfile%TYPE,
        v_createdby In rptvsd.createdby%TYPE,
        v_createddate In rptvsd.createddate%Type,
        v_mack In rptvsd.mack%TYPE,
        v_sochungtu In rptvsd.sochungtu%TYPE,
        v_requestid In rptvsd.requestid%TYPE,
        v_san_gd IN rptvsd.san_gd%TYPE,
        v_intError Out number);


PROCEDURE pro_rptvsd_getbymabc
(
    p_mabc IN VARCHAR2,
    p_cursor OUT tcursor
);

PROCEDURE pro_rptvsd_getdetail
(
    p_mabc IN VARCHAR2,
    p_date IN date,
    p_autoid  in number,
    p_cursor OUT tcursor
);

    PROCEDURE pro_rptvsd_searchPage
    (
        p_mabc in varchar2,
        p_txtdate in date,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    );
 PROCEDURE pro_getmarketcode_MT598B1
    (
        p_mack IN VARCHAR2,
        p_return OUT varchar2
    );
  PROCEDURE pro_getdata_MT598B1
    (
        p_mack in varchar2,
        p_txtdate in date,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    );

    PROCEDURE pro_getdata_MT598C1
    (
        p_txtdate in date,
        p_masan in varchar2,
        p_mabc in varchar2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    );

PROCEDURE pro_get_stplogout_confirm
    (
      p_tranid in varchar2,
        p_accountno IN VARCHAR2,
        p_txdate in date,
        p_status in varchar2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    );
    PROCEDURE pro_get_stplogout_notice_1
    (
            p_cursor OUT tcursor
    );

    PROCEDURE pro_get_stplogout_notice
    (
        p_mtcode in varchar2,
        p_txdate in date,
        p_mack IN VARCHAR2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    );
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_vsd_rpt
IS

  PROCEDURE pro_insert_rptvsd
     (  v_mabc In rptvsd.mabc%TYPE,
        v_noidung In rptvsd.noidung%TYPE,
        v_tenfile In rptvsd.tenfile%TYPE,
        v_createdby In rptvsd.createdby%TYPE,
        v_createddate In rptvsd.createddate%Type,
        v_mack In rptvsd.mack%TYPE,
        v_sochungtu In rptvsd.sochungtu%TYPE,
        v_requestid In rptvsd.requestid%TYPE,
        v_san_gd IN rptvsd.san_gd%TYPE,
        v_intError Out number)
    Is
        v_autoid_rptvsd number;
        hd_count NUMBER;
        v_masan_gd varchar2(50);
        v_mack_THQ varchar2(50);
        v_masan_DE083 varchar2(50);
        v_count_DE083 number;
        v_createddate_busdate date;
        v_createddate_DE083 varchar2(20);
        V_DATE_CONVERTED DATE;
    BEGIN
        --SELECT F_BUSDATE INTO v_createddate_busdate FROM DUAL;
        --20250304 hungtd gan lai create tu gate
        v_createddate_busdate := v_createddate;
               SELECT rptvsd_seq.NEXTVAL INTO v_autoid_rptvsd FROM DUAL;

                 if INSTR(v_san_gd, 'HNX') <> 0 then
                    v_masan_gd :='0001';
               elsif INSTR(v_san_gd , 'HOSE')<> 0 then
                    v_masan_gd :='0002';
               elsif INSTR(v_san_gd , 'UPCOM') <> 0 then
                    v_masan_gd :='0003';
               elsif INSTR(v_san_gd, 'BOND') <> 0 then
                    v_masan_gd :='0004';
               elsif INSTR(v_san_gd,'USDBOND') <> 0 then
                    v_masan_gd :='0005';
               elsif INSTR(v_san_gd,'BOND_TP') <> 0 then
                    v_masan_gd :='0006';
               elsif INSTR(v_san_gd, 'DCCNY') <> 0 then
                    v_masan_gd :='0007';
               else
                    v_masan_gd := v_san_gd;
               end if;

        If (v_mabc = 'CS077' OR v_mabc = 'CS070') Then

            --UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
            --Update ph?i vi?t tru?c insert
            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd, INSERT_DATE)
            VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_masan_gd,v_autoid_rptvsd, sysdate);

            COMMIT;

        elsif (v_mabc = 'PAREP' OR v_mabc = 'CONFREP' OR v_mabc = 'ASREP' OR v_mabc = 'PROC') Then
                SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc;
                PKG_LOG.LOGMSG('PRO_INSERT_RPTVSD_v_masan_gd = ' ||v_masan_gd||', v_mack = '||v_mack);
                BEGIN
                     SELECT FLD06 INTO v_mack_THQ FROM KRX_STPLOGIN A WHERE A.MTCODE = '598/564' AND A.FLD04 = v_masan_gd;
                EXCEPTION
                WHEN OTHERS THEN
                  PKG_LOG.LOGMSGALL(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
                END;


                PKG_LOG.LOGMSG('PRO_INSERT_RPTVSD_v_mack_THQ = ' ||v_mack_THQ||', hd_count = '||hd_count);
                 IF (hd_count > 0) THEN
                            --UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
                            --Update ph?i vi?t tru?c insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,rpt.sochungtu,rpt.mack, INSERT_DATE, VSD_CAID)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_masan_gd,v_autoid_rptvsd,v_sochungtu,v_mack_THQ, SYSDATE, v_masan_gd);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd,rpt.sochungtu,rpt.mack, INSERT_DATE, VSD_CAID)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_masan_gd,v_autoid_rptvsd,v_sochungtu,v_mack_THQ, SYSDATE, v_masan_gd);
                         COMMIT;
                 END IF;
        elsif(v_mabc = 'DE083') then
            -- Lấy chuỗi ngày từ tên file để insert vào CREATEDDATE
            v_createddate_DE083 := SUBSTR(v_tenfile, INSTR(v_tenfile, '+') + 1, 8);
            PKG_LOG.LOGMSG('PKG_VSD_PROC.PRO_INSERT_RPTVSD: v_createddate_DE083 = '||v_createddate_DE083);
            -- Cố gắng chuyển sang DATE
            BEGIN
                V_DATE_CONVERTED := TO_DATE(v_createddate_DE083, 'DDMMYYYY');
            EXCEPTION
                WHEN OTHERS THEN
                    -- Nếu lỗi, gán SYSDATE
                    V_DATE_CONVERTED := v_createddate_busdate;
            END;

             select count(*) into v_count_DE083 from securities where symbol= v_mack;
                    if(v_count_DE083 > 0 ) then
                        select market_code into v_masan_DE083 from (select market_code from markets where market_id in (select marketid from securities where symbol = v_mack));
                    end if;

                    if INSTR(v_san_gd, 'HNX') <> 0 then
                        v_masan_gd :='0001';
                   elsif INSTR(v_san_gd , 'HOSE')<> 0 then
                        v_masan_gd :='0002';
                   elsif INSTR(v_san_gd , 'UPCOM') <> 0 then
                        v_masan_gd :='0003';
                   elsif INSTR(v_san_gd, 'BOND') <> 0 then
                        v_masan_gd :='0004';
                   elsif INSTR(v_san_gd,'USDBOND') <> 0 then
                        v_masan_gd :='0005';
                   elsif INSTR(v_san_gd,'BOND_TP') <> 0 then
                        v_masan_gd :='0006';
                   elsif INSTR(v_san_gd, 'DCCNY') <> 0 then
                        v_masan_gd :='0007';
                   else
                        v_masan_gd := v_san_gd;
                   end if;

            SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc and s.san_gd = v_masan_gd ;
                 IF (hd_count > 0) THEN
                            --UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
                            --Update phai viet truoc insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd, INSERT_DATE)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(V_DATE_CONVERTED),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_masan_gd,v_autoid_rptvsd, sysdate);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.san_gd,rpt.autoid_rptvsd, INSERT_DATE)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(V_DATE_CONVERTED),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_masan_gd,v_autoid_rptvsd, sysdate);
                         COMMIT;
                 END IF;
        else
             If (v_requestid is null) THEN
                INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.mack,rpt.sochungtu,rpt.autoid_rptvsd, INSERT_DATE)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_mack,v_sochungtu,v_autoid_rptvsd, sysdate);
                         COMMIT;
            ELSE
                SELECT COUNT(*) INTO hd_count FROM RPTVSD s WHERE s.mabc = v_mabc;
                 IF (hd_count > 0) THEN
                            --UPDATE rptvsd vsd_1 SET vsd_1.deleted = 1 WHERE vsd_1.mabc = v_mabc;
                            ---Update phai viet truoc insert
                            INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.autoid_rptvsd, INSERT_DATE)
                             VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_autoid_rptvsd, sysdate);

                             COMMIT;
                 ELSIF(hd_count = 0) THEN
                         INSERT into rptvsd rpt(rpt.mabc,rpt.noidung,rpt.tenfile,rpt.createdby,rpt.createddate,rpt.txtime,rpt.deleted,rpt.requestid,rpt.autoid_rptvsd, INSERT_DATE)
                         VALUES(v_mabc, v_noidung,v_tenfile,v_createdby,TRUNC(v_createddate_busdate),TO_CHAR(SYSDATE, 'HH24:MM:SS'),0,v_requestid,v_autoid_rptvsd, sysdate);
                         COMMIT;
                 END IF;

            END IF;
        end if;

        if v_requestid is not null then
             -- 04-12-2017 quangnv
             -- chang so vs ban goc gate k?t n?i vsd
             Update stplogout set txstatus = '30' where autoid = v_requestid;
        end if;
             v_intError := 0;
        EXCEPTION WHEN OTHERS THEN
            v_intError := -1;
             ROLLBACK;
            raise;


    End ;


    PROCEDURE pro_rptvsd_getbymabc
    (
        p_mabc IN VARCHAR2,
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
         SELECT mabc, createddate FROM rptvsd
            WHERE/* deleted = 0 AND*/ UPPER(mabc) = UPPER(p_mabc);
    END;

    PROCEDURE pro_rptvsd_getdetail
    (
        p_mabc IN VARCHAR2,
        p_date IN date,
        p_autoid  in number,
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
         SELECT * FROM rptvsd
            WHERE /*deleted = 0 AND*/ UPPER(mabc) = UPPER(p_mabc) AND createddate = p_date
            and autoid_rptvsd = p_autoid;
    END;

    PROCEDURE pro_rptvsd_searchPage
    (
        p_mabc in varchar2,
        p_txtdate in date,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    )
    IS
        v_sql varchar2(32000) default '';
        v_sql_total varchar2(32000) default '';
        v_order_by varchar2(32000) default '';
        v_order_type varchar2(4) default '';
    BEGIN
         if(trim(p_order_by) is not null) then
            if UPPER (p_order_by) = UPPER('CREATEDDATE') then
                v_order_by :=  'CREATEDDATE';
            else
               v_order_by := 'NLSSORT(UPPER('|| p_order_by||'), ''NLS_SORT=BINARY_AI'')';
            end if;
        else
            v_order_by :=  'CREATEDDATE';
        end if;

        if(p_order_type is not null and UPPER(TRIM(p_order_type)) = 'ASC') then
            v_order_type := 'ASC';
        else
            v_order_type := 'DESC';
        end if;

        v_sql := '
              SELECT * FROM (
                 select * from rptvsd
                 ) ORDER BY ' || v_order_by  ||'  '|| v_order_type ;
        if p_mabc is not null and  p_mabc not in ('0','-1','-2')  then
            v_sql := 'select * from ('||v_sql||') where UPPER(mabc) like ''%'||UPPER(p_mabc)||'%'' ';
        end if;

        if TO_CHAR(p_txtdate,'DDMMYYYY') <> '01010001' then
            v_sql := 'select rpt.* from ('||v_sql||') rpt where TRUNC(rpt.createddate) = TRUNC(TO_DATE('''||p_txtdate||''')) ';
        end if;

        v_sql_total := 'select count(*) from ('||v_sql||')';
        v_sql := 'select a1.*,rownum as STT from ('||v_sql||') a1' ;
        if p_start <> -1 and p_end <> -1 then
            v_sql := 'select * from ('||v_sql||') where STT between '|| p_start ||' and '|| p_end;
        else
            v_sql := 'select * from ('||v_sql||') where '||p_start||' = '|| p_end;
        end if;
        -- execute command and return dataset
        execute immediate v_sql_total into p_total_record ;
        open p_cursor for v_sql ;
    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;

    PROCEDURE pro_getmarketcode_MT598B1
    (
        p_mack IN VARCHAR2,
        p_return OUT varchar2
    )
    IS
        v_masan varchar2(20) default '';
    BEGIN
        select MASAN into v_masan from (
            select s.*, CASE  WHEN  m.market_code =   'HNX' THEN '0001'
             WHEN  m.market_code  =  'HOSE' THEN '0002'
             WHEN  m.market_code  =  'UPCOM' THEN '0003'
             WHEN   m.market_code  = 'BOND' THEN '0004'
             WHEN   m.market_code  = 'USDBOND' THEN '0005'
             WHEN   m.market_code  = 'BOND' THEN '0006'
             WHEN  m.market_code  = 'DCCNY' THEN '0007'
              END MASAN  from securities s
            join markets m on m.market_id =  s.marketid  where s.deleted = 0 AND S.symbol = p_mack ) ;
            p_return := v_masan;
        EXCEPTION
        WHEN OTHERS THEN
        p_return := '';
        RAISE;
    END;

    -- lay danh sach bao cao cho xac nh?n di?n th?c hi?n quy?n MT598B1
    PROCEDURE pro_getdata_MT598B1
    (
        p_mack in varchar2,
        p_txtdate in date,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    )
    IS
        v_sql varchar2(32000) default '';
        v_sql_total varchar2(32000) default '';
        v_order_by varchar2(32000) default '';
        v_order_type varchar2(4) default '';
    BEGIN
         if(trim(p_order_by) is not null) then
            if UPPER (p_order_by) = UPPER('CREATEDDATE') then
                v_order_by :=  'CREATEDDATE';
            else
               v_order_by := 'NLSSORT(UPPER('|| p_order_by||'), ''NLS_SORT=BINARY_AI'')';
            end if;
        else
            v_order_by :=  'CREATEDDATE';
        end if;

        if(p_order_type is not null and UPPER(TRIM(p_order_type)) = 'ASC') then
            v_order_type := 'ASC';
        else
            v_order_type := 'DESC';
        end if;

        v_sql := '
              SELECT * FROM (
                 select rpt.*,
                      case rpt.mabc when ''CA001'' then UNISTR(''Ch\1EE9ng kho\00E1n - Ph\00E2n b\1ED5 quy\1EC1n b\1ECF phi\1EBFu'')
                            when ''CA005'' then UNISTR(''Ch\1EE9ng kho\00E1n - Ph\00E2n b\1ED5 quy\1EC1n mua'' )
                            when ''CA009'' then UNISTR(''Ch\1EE9ng kho\00E1n - Nh\1EADn c\1ED5 t\1EE9c b\1EB1ng ti\1EC1n'')
                            when ''CA012'' then UNISTR(''Ch\1EE9ng kho\00E1n - Nh\1EADn c\1ED5 phi\1EBFu th\01B0\1EDFng'')
                            when ''CA014'' then UNISTR(''Ch\1EE9ng kho\00E1n - Nh\1EADn c\1ED5 t\1EE9c b\1EB1ng c\1ED5 phi\1EBFu'')
                            when ''CA029'' then UNISTR(''Tr\00E1i phi\1EBFu - Nh\1EADn thanh to\00E1n l\00E3i/l\00E3i v\00E0 g\1ED1c'') end as GHICHU ,
                            stp.txstatus as STPLOGOUT_STATUS
                         from rptvsd rpt
                           left join stplogout stp  on stp.fld05 = rpt.sochungtu
                         where rpt.mabc like ''%CA%''
                         -- and rpt.sochungtu not in( select s.fld05 from stplogout s where (s.fld01 = ''MT598B1'' or  s.fld01 = ''MT598B2'' )  and s.txstatus = ''31'' )
                 ) ORDER BY ' || v_order_by  ||'  '|| v_order_type ;
        if p_mack is not null and  LENGTH(p_mack) > 0  then
            v_sql := 'select * from ('||v_sql||') where UPPER(mack) like ''%'||UPPER(p_mack)||'%'' ';
        end if;

        if TO_CHAR(p_txtdate,'DDMMYYYY') <> '01010001' then
            v_sql := 'select rpt.* from ('||v_sql||') rpt where TRUNC(rpt.createddate) = TRUNC(TO_DATE('''||p_txtdate||''')) ';
        end if;

        v_sql_total := 'select count(*) from ('||v_sql||')';
        v_sql := 'select a1.*,rownum as STT from ('||v_sql||') a1' ;
        if p_start <> -1 and p_end <> -1 then
            v_sql := 'select * from ('||v_sql||') where STT between '|| p_start ||' and '|| p_end;
        else
            v_sql := 'select * from ('||v_sql||') where '||p_start||' = '|| p_end;
        end if;
        -- execute command and return dataset
        execute immediate v_sql_total into p_total_record ;
        open p_cursor for v_sql ;
    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;

    PROCEDURE pro_getdata_MT598C1
    (
        p_txtdate in date,
        p_masan in varchar2,
        p_mabc in varchar2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    )
    IS
        v_sql varchar2(32000) default '';
        v_sql_total varchar2(32000) default '';
        v_order_by varchar2(32000) default '';
        v_order_type varchar2(4) default '';
    BEGIN
         if(trim(p_order_by) is not null) then
            if UPPER (p_order_by) = UPPER('CREATEDDATE') then
                v_order_by :=  'CREATEDDATE';
            else
               v_order_by := 'NLSSORT(UPPER('|| p_order_by||'), ''NLS_SORT=BINARY_AI'')';
            end if;
        else
            v_order_by :=  'CREATEDDATE';
        end if;

        if(p_order_type is not null and UPPER(TRIM(p_order_type)) = 'ASC') then
            v_order_type := 'ASC';
        else
            v_order_type := 'DESC';
        end if;

        v_sql := '
              SELECT * FROM (
                     select rpt.*,
                     case rpt.san_gd when ''0001'' then ''HNX'' when ''0002'' then ''HOSE''
                        when ''0003'' then ''UPCOM'' when ''0004'' then ''BOND'' when ''0005'' then ''USDBOND''
                        when ''0006'' then ''BOND_TP'' when ''0007'' then ''DCCNY'' end as TENSAN,
                      stp.txstatus as STPLOGOUT_STATUS
                from rptvsd rpt
                    left join stplogout stp  on stp.fld05 = rpt.requestid
                where  ( rpt.mabc = ''CS070'' or rpt.mabc = ''CS077'' )
                -- and rpt.requestid not in( select s.fld05 from stplogout s where (s.fld01 = ''MT598C1'' or s.fld01 = ''MT598C2'' ) and s.txstatus  = ''31'' )
                 ) ORDER BY ' || v_order_by  ||'  '|| v_order_type ;
        if p_masan is not null and  p_masan not in ('-1','-2','0')  then
            v_sql := 'select * from ('||v_sql||') where UPPER(san_gd) = '''||UPPER(p_masan)||'''';
        end if;

        if p_mabc is not null  then
            v_sql := 'select * from ('||v_sql||') where UPPER(mabc) = '''||UPPER(p_mabc)||'''';
        end if;

        if TO_CHAR(p_txtdate,'DDMMYYYY') <> '01010001' then
            v_sql := 'select rpt.* from ('||v_sql||') rpt where TRUNC(rpt.createddate) = TRUNC(TO_DATE('''||p_txtdate||''')) ';
        end if;

        v_sql_total := 'select count(*) from ('||v_sql||')';
        v_sql := 'select a1.*,rownum as STT from ('||v_sql||') a1' ;
        if p_start <> -1 and p_end <> -1 then
            v_sql := 'select * from ('||v_sql||') where STT between '|| p_start ||' and '|| p_end;
        else
            v_sql := 'select * from ('||v_sql||') where '||p_start||' = '|| p_end;
        end if;
        -- execute command and return dataset
        execute immediate v_sql_total into p_total_record ;
        open p_cursor for v_sql ;
    EXCEPTION
        WHEN OTHERS THEN
        RAISE;
    END;

    PROCEDURE pro_get_stplogout_confirm
    (
        p_tranid in varchar2,
        p_accountno IN VARCHAR2,
        p_txdate in date,
        p_status in varchar2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    )
    IS
        v_sql varchar2(32000) default '';
        v_sql_total varchar2(32000) default '';
        v_order_by varchar2(32000) default '';
        v_order_type varchar2(4) default '';
    BEGIN
        if(trim(p_order_by) is not null) then
            if UPPER (p_order_by) = UPPER('TXDATE') then
                v_order_by :=  'TXDATE';
            elsif  UPPER (p_order_by) = UPPER('TRANID') then
                 v_order_by :=  'TO_NUMBER(TRANID)';
            else
               v_order_by := 'NLSSORT(UPPER('|| p_order_by||'), ''NLS_SORT=BINARY_AI'')';
            end if;
        else
            v_order_by :=  'TO_NUMBER(TRANID)';
        end if;

        if(p_order_type is not null and UPPER(TRIM(p_order_type)) = 'ASC') then
            v_order_type := 'ASC';
        else
            v_order_type := 'DESC';
        end if;

        v_sql := '
            SELECT * FROM (
                        SELECT A.*, CASE A.STATUS_2 WHEN ''1'' THEN UNISTR (''Ch\01B0a g\1EEDi l\00EAn VSD'') WHEN ''3'' THEN UNISTR(''\0110\00E3 g\1EEDi l\00EAn VSD'')
                                        WHEN ''4'' THEN UNISTR(''G\1EEDi \0111i\1EC7n l\1ED7i'') WHEN ''5'' THEN UNISTR(''Ch\1EDD g\1EEDi \0111i\1EC7n l\00EAn VSD'')
                                      WHEN ''30'' THEN UNISTR(''VSD \0111\00E3 x\00E1c nh\1EADn'') WHEN ''31'' THEN UNISTR(''Ch\1EDD VSD duy\1EC7t'')
                                      WHEN ''32'' THEN UNISTR(''\0110i\1EC7n kh\00F4ng h\1EE3p l\1EC7'') WHEN ''33'' THEN UNISTR(''VSD t\1EEB ch\1ED1i y\00EAu c\1EA7u'')
                                     Else UNISTR( A.STATUS_2) End As TXSTATUS
                    FROM ( SELECT DISTINCT S.AUTOID, S.TXNUM TRANID,S.MTCODE, S.BUSDATE TXDATE,
                        S.TXTIME , '''' BRANCH, case S.MTCODE when ''MT598RPT'' then '''' else  S.FLD05 end as AFACCTNO,
                        case S.MTCODE when ''MT598RPT'' then '''' else  S.FLD05 end as AFACCTNAME, S.TXSTATUS as STATUS_2 ,
                        case S.MTCODE when ''MT598RPT'' then ''Request bao cao ''|| s.FLD07 else S.FLD15 end as TXDESC,
                        ST.FLD02 NOTE,S.TXSTATUS AS STATUS_1
                    FROM STPLOGOUT S
                --JOIN BRGRP BR ON S.BRID = BR.BRID And BR.BRID = ''BranchId''
                --JOIN AFMAST AF ON S.FLD05 = AF.AFACCTNO And AF.DELETED = 0
                    LEFT JOIN ( SELECT * FROM STPLOGIN WHERE AUTOID IN ( SELECT MAX(AUTOID) FROM STPLOGIN GROUP BY REFAUTOID ) )
                    ST ON ST.REFAUTOID = S.AUTOID ORDER BY TO_NUMBER(S.TXNUM ) DESC ) A
                     WHERE A.MTCODE NOT IN (''MT598B1'',''MT598B2'',''MT598C1'',''MT598C2'')
                UNION ALL

                SELECT B.*, Case B.STATUS_2 When ''1'' THEN UNISTR(''Ch\01B0a g\1EEDi l\00EAn VSD'') WHEN ''3'' THEN UNISTR(''\0110\00E3 g\1EEDi l\00EAn VSD'')
                                        WHEN ''4'' THEN UNISTR(''G\1EEDi \0111i\1EC7n l\1ED7i'') WHEN ''30'' THEN UNISTR(''VSD \0111\00E3 x\00E1c nh\1EADn'')
                                        WHEN ''31'' THEN UNISTR(''VSD \0111\00E3 x\00E1c nh\1EADn'') WHEN ''32'' THEN UNISTR(''\0110i\1EC7n kh\00F4ng h\1EE3p l\1EC7'')
                                        WHEN ''33'' THEN UNISTR(''VSD t\1EEB ch\1ED1i y\00EAu c\1EA7u'')  ELSE UNISTR( B.STATUS_2) END AS TXSTATUS
                      FROM ( SELECT DISTINCT S.AUTOID,S.TXNUM TRANID,S.MTCODE,S.BUSDATE TXDATE,
                    S.TXTIME,'''' BRANCH,S.FLD05 AFACCTNO,S.FLD90 AFACCTNAME, S.TXSTATUS AS STATUS_2,
                        CASE S.MTCODE WHEN ''MT598B1'' THEN S.FLD10 WHEN ''MT598C1'' THEN S.FLD07
                        WHEN ''MT598C2'' THEN S.FLD07  END AS TXDESC,
                       '''' AS NOTE,S.TXSTATUS AS STATUS_1
                    FROM STPLOGOUT S
                   --JOIN BRGRP BR ON S.BRID = BR.BRID  AND BR.BRID = ''BranchId''
                    LEFT JOIN STPLOGIN ST ON S.AUTOID = ST.REFAUTOID
                   WHERE S.MTCODE IN (''MT598B1'',''MT598B2'',''MT598C1'',''MT598C2'') ORDER BY TO_NUMBER(S.TXNUM ) DESC ) B
               ) ORDER BY ' || v_order_by  ||'  '|| v_order_type ;
         if  p_tranid is not null then
            v_sql := 'select * from ('||v_sql||') where TO_NUMBER( TRANID ) = '||p_tranid ;
        end if;

         if  p_txdate is not null and TO_CHAR(p_txdate,'DDMMYYYY') <> '01010001' then
            v_sql := 'select * from ('||v_sql||') where TRUNC(TXDATE) = TRUNC(TO_DATE('''||p_txdate||'''))';
        end if;

        if  p_status is not null and  p_status  not in ('0','-1','-2') then
            v_sql := 'select * from ('||v_sql||') where STATUS_1 in ('||p_status||')';
        end if;

        if p_accountno is not null then
        v_sql := 'select * from ('||v_sql||') where  UPPER(AFACCTNO) like UPPER(''%'||p_accountno||'%'')';
        end if;

        v_sql_total := 'select count(*) from ('||v_sql||')';
        v_sql := 'select a1.*,rownum as STT from ('||v_sql||') a1' ;
        if p_start <> -1 and p_end <> -1 then
            v_sql := 'select * from ('||v_sql||') where STT between '|| p_start ||' and '|| p_end;
        else
            v_sql := 'select * from ('||v_sql||') where '||p_start||' = '|| p_end;
        end if;
        -- execute command and return dataset
        execute immediate v_sql_total into p_total_record ;
        open p_cursor for v_sql ;
    EXCEPTION
      WHEN others THEN
          raise;
    END;


     PROCEDURE pro_get_stplogout_notice_1
    (
        p_cursor OUT tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR
            SELECT  VSDREFNUM, MTCODE, TXDATE, TXTIME , MACK,
        case TYPEMTCODE when '564' then UNISTR('Th\00F4ng b\00E1o THQ')
            when '508' then UNISTR('Th\00F4ng b\00E1o thay \0111\1ED5i lo\1EA1i CK')
            when '544' then UNISTR('Th\00F4ng b\00E1o nh\1EADn chuy\1EC3n nh\01B0\1EE3ng CK t\1EEB ngo\00E0i v\00E0os')
            when '598ISSU' then UNISTR('Th\00F4ng b\00E1o ph\00E1t h\00E0nh th\00EAm')
            when '598DLST' then UNISTR('Th\00F4ng b\00E1o CK h\1EE7y ni\00EAm y\1EBFt')
            when '598ISIN' then  UNISTR('Th\00F4ng b\00E1o CK \0111\0103ng k\00FD m\1EDBi')
            else UNISTR(TYPEMTCODE) end as TYPEMTCODE,
        case GHICHU when 'MEET' then UNISTR('Th\00F4ng b\00E1o \0111\1EA1i h\1ED9i c\1ED5 \0111\00F4ng th\01B0\1EDDng ni\00EAn')
            when 'XMET' then UNISTR('Th\00F4ng b\00E1o \0111\1EA1i h\1ED9i c\1ED5 \0111\00F4ng b\1EA5t th\01B0\1EDDng')
            when 'DVCA' then UNISTR('Chia c\1ED5 t\1EE9c b\1EB1ng ti\1EC1n m\1EB7t')
            when 'DVSE' then UNISTR('Chia c\1ED5 t\1EE9c b\1EB1ng c\1ED5 phi\1EBFu')
            when 'RHTS' then UNISTR('Quy\1EC1n mua th\00EAm ch\1EE9ng kho\00E1n')
            when 'CONV' then UNISTR('Ho\00E1n \0111\1ED5i tr\00E1i phi\1EBFu th\00E0nh c\1ED5 phi\1EBFu')
            when 'REDM' then UNISTR('Thanh to\00E1n V\1ED1n g\1ED1c tr\00E1i phi\1EBFu')
            when 'INTR' then UNISTR('Thanh to\00E1n L\00E3i tr\00E1i phi\1EBFu')
            when 'PRII' then UNISTR('Thanh to\00E1n V\1ED1n g\1ED1c + L\00E3i tr\00E1i phi\1EBFu')
            when 'BONU' then UNISTR('Th\01B0\1EDFng c\1ED5 phi\1EBFu')
            when 'OTHR' then UNISTR('Ho\00E1n \0111\1ED5i t\1EEB c\1ED5 phi\1EBFu n\00E0y sang c\1ED5 phi\1EBFu kh\00E1c')
            when 'HSTC' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: HANOI STOCK EXCHANGE(s\00E0n 0001-HNX)')
            when 'XSTC' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: HOCHIMINH STOCK EXCHANGE(s\00E0n 0002-HOSE)')
            when 'XHNX' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: HANOI STOCK EXCHANGE(s\00E0n 0003-UPCOM)')
            when 'OTCO' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: OTC(s\00E0n 0007-DCCNY)')
            when 'BOND' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: BOND(s\00E0n 0004-BOND')
            when 'BUSD' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: BUSD s\00E0n 0005-USDBOND)')
            when 'BTNP' then UNISTR('N\01A1i ni\00EAm y\1EBFt m\1EDBi: BOND_TP(s\00E0n 0006-BOND_TP)')
            else UNISTR(GHICHU) end as GHICHU
        FROM (
                 SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,
                    S.FLD08 MACK,S.MTCODE TYPEMTCODE, S.FLD06 AS GHICHU
                    FROM STPLOGIN S WHERE S.FLD03 ='NOTICE' AND MTCODE = '564'
                UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,
                    S.FLD05,S.MTCODE TYPEMTCODE,
                      'STK nhan:' || S.FLD08 || '; STK gui: ' || S.FLD15 || '; KL: ' || S.FLD07 ||  '; Loai CK: ' ||
                                 CASE WHEN S.FLD11 = 'PEND/1' THEN 'Cho giao dich/ TDCN' WHEN S.FLD11 = 'PEND/2' THEN 'Cho giao dich/ HCCN'
                                 WHEN  S.FLD11 = 'NORM/1' THEN 'Giao dich/ TDCN' WHEN  S.FLD11 = 'NORM/2' THEN 'Giao dich/ HCCN' END AS GHICHU
                    From STPLOGIN S WHERE S.FLD03 ='NOTICE' AND  MTCODE = '544'
                UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD05,S.MTCODE TYPEMTCODE,
                        CASE WHEN S.FLD06 = 'ADDI' THEN 'Phat hanh them ' WHEN S.FLD06 = 'NEWI' THEN 'Phat hanh lan dau ' END
                                 || 'Chung khoan ' || S.FLD05 || ' KL:' || S.FLD08 AS GHICHU
                        From STPLOGIN S WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598ISSU'
                UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD04,S.MTCODE TYPEMTCODE,  S.FLD05 AS GHICHU
                            From STPLOGIN S WHERE S.FLD03 ='NOTICE' AND  S.MTCODE = '598ISIN'
                UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD05,S.MTCODE TYPEMTCODE,
                    S.FLD04 || ' - '||S.FLD06 AS GHICHU
                        From STPLOGIN S WHERE S.FLD03 ='NOTICE' AND  MTCODE = '598DLST'
                UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD08,S.MTCODE TYPEMTCODE,S.FLD91
                    From STPLOGIN S Where S.FLD03 ='NOTICE' AND MTCODE = '508'
                UNION ALL Select S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD90,S.MTCODE TYPEMTCODE,S.FLD91
                    FROM STPLOGIN S WHERE S.FLD03 ='NOTICE' AND MTCODE NOT IN ('564','508','544','598ISSU','598ISIN','598DLST')

        ) ;
    END;

     PROCEDURE pro_get_stplogout_notice
    (
        p_mtcode in varchar2,
        p_txdate in date,
        p_mack IN VARCHAR2,
        p_start in number,
        p_end in number,
        p_order_by in varchar2,
        p_order_type in varchar2,
        p_total_record out number,
        p_cursor out tcursor
    )
    IS
        v_sql varchar2(32000) default '';
        v_sql_total varchar2(32000) default '';
        v_order_by varchar2(32000) default '';
        v_order_type varchar2(4) default '';
    BEGIN
        if(trim(p_order_by) is not null) then
            if UPPER (p_order_by) = UPPER('TXDATE') then
                v_order_by :=  'TXDATE';
            elsif  UPPER (p_order_by) = UPPER('VSDREFNUM') then
                 v_order_by :=  'TO_NUMBER(VSDREFNUM)';
            else
               v_order_by := 'NLSSORT(UPPER('|| p_order_by||'), ''NLS_SORT=BINARY_AI'')';
            end if;
        else
            v_order_by :=  'TO_NUMBER(VSDREFNUM)';
        end if;

        if(p_order_type is not null and UPPER(TRIM(p_order_type)) = 'ASC') then
            v_order_type := 'ASC';
        else
            v_order_type := 'DESC';
        end if;

        v_sql := '
            SELECT * FROM (
                          SELECT  VSDREFNUM, MTCODE, TXDATE, TXTIME , MACK,
                    case TYPEMTCODE when ''564'' then UNISTR(''Th\00F4ng b\00E1o THQ'')
                        when ''508'' then UNISTR(''Th\00F4ng b\00E1o thay \0111\1ED5i lo\1EA1i CK'')
                        when ''544'' then UNISTR(''Th\00F4ng b\00E1o nh\1EADn chuy\1EC3n nh\01B0\1EE3ng CK t\1EEB ngo\00E0i v\00E0os'')
                        when ''598ISSU'' then UNISTR(''Th\00F4ng b\00E1o ph\00E1t h\00E0nh th\00EAm'')
                        when ''598DLST'' then UNISTR(''Th\00F4ng b\00E1o CK h\1EE7y ni\00EAm y\1EBFt'')
                        when ''598ISIN'' then  UNISTR(''Th\00F4ng b\00E1o CK \0111\0103ng k\00FD m\1EDBi'')
                        else UNISTR(TYPEMTCODE) end as TYPEMTCODE,
                    case GHICHU when ''MEET'' then UNISTR(''Th\00F4ng b\00E1o \0111\1EA1i h\1ED9i c\1ED5 \0111\00F4ng th\01B0\1EDDng ni\00EAn'')
                        when ''XMET'' then UNISTR(''Th\00F4ng b\00E1o \0111\1EA1i h\1ED9i c\1ED5 \0111\00F4ng b\1EA5t th\01B0\1EDDng'')
                        when ''DVCA'' then UNISTR(''Chia c\1ED5 t\1EE9c b\1EB1ng ti\1EC1n m\1EB7t'')
                        when ''DVSE'' then UNISTR(''Chia c\1ED5 t\1EE9c b\1EB1ng c\1ED5 phi\1EBFu'')
                        when ''RHTS'' then UNISTR(''Quy\1EC1n mua th\00EAm ch\1EE9ng kho\00E1n'')
                        when ''CONV'' then UNISTR(''Ho\00E1n \0111\1ED5i tr\00E1i phi\1EBFu th\00E0nh c\1ED5 phi\1EBFu'')
                        when ''REDM'' then UNISTR(''Thanh to\00E1n V\1ED1n g\1ED1c tr\00E1i phi\1EBFu'')
                        when ''INTR'' then UNISTR(''Thanh to\00E1n L\00E3i tr\00E1i phi\1EBFu'')
                        when ''PRII'' then UNISTR(''Thanh to\00E1n V\1ED1n g\1ED1c + L\00E3i tr\00E1i phi\1EBFu'')
                        when ''BONU'' then UNISTR(''Th\01B0\1EDFng c\1ED5 phi\1EBFu'')
                        when ''OTHR'' then UNISTR(''Ho\00E1n \0111\1ED5i t\1EEB c\1ED5 phi\1EBFu n\00E0y sang c\1ED5 phi\1EBFu kh\00E1c'')
                        when ''HSTC'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: HANOI STOCK EXCHANGE(s\00E0n 0001-HNX)'')
                        when ''XSTC'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: HOCHIMINH STOCK EXCHANGE(s\00E0n 0002-HOSE)'')
                        when ''XHNX'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: HANOI STOCK EXCHANGE(s\00E0n 0003-UPCOM)'')
                        when ''OTCO'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: OTC(s\00E0n 0007-DCCNY)'')
                        when ''BOND'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: BOND(s\00E0n 0004-BOND'')
                        when ''BUSD'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: BUSD s\00E0n 0005-USDBOND)'')
                        when ''BTNP'' then UNISTR(''N\01A1i ni\00EAm y\1EBFt m\1EDBi: BOND_TP(s\00E0n 0006-BOND_TP)'')
                        else UNISTR(GHICHU) end as GHICHU
                    FROM (
                         SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,
                            S.FLD08 MACK,S.MTCODE TYPEMTCODE, S.FLD06 AS GHICHU
                            FROM STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND MTCODE = ''564''
                        UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,
                            S.FLD05,S.MTCODE TYPEMTCODE,
                              ''STK nh\1EADn:'' || S.FLD08 || ''; STK g\1EEDi: '' || S.FLD15 || ''; KL: '' || S.FLD07 ||  ''; Lo\1EA1i CK: '' ||
                                         CASE WHEN S.FLD11 = ''PEND/1'' THEN ''Ch\1EDD giao d\1ECBch/ TDCN'' WHEN S.FLD11 = ''PEND/2'' THEN ''Ch\1EDD giao d\1ECBch/ HCCN''
                                         WHEN  S.FLD11 = ''NORM/1'' THEN ''Giao d\1ECBch/ TDCN'' WHEN  S.FLD11 = ''NORM/2'' THEN ''Giao d\1ECBch/ HCCN'' END AS GHICHU
                            From STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND  MTCODE = ''544''
                        UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD05,S.MTCODE TYPEMTCODE,
                                CASE WHEN S.FLD06 = ''ADDI'' THEN ''Ph\00E1t h\00E0nh th\00EAm '' WHEN S.FLD06 = ''NEWI'' THEN ''Ph\00E1t h\00E0nh l\1EA7n \0111\1EA7u '' END
                                         || ''ch\1EE9ng kho\00E1n : '' || S.FLD05 || '' - KL : '' || S.FLD08 AS GHICHU
                                From STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND  MTCODE = ''598ISSU''
                        UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD04,S.MTCODE TYPEMTCODE,  S.FLD05 AS GHICHU
                                    From STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND  S.MTCODE = ''598ISIN''
                        UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE,S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD05,S.MTCODE TYPEMTCODE,
                            S.FLD04 || '' - ''||S.FLD06 AS GHICHU
                                From STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND  MTCODE = ''598DLST''
                        UNION ALL SELECT S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD08,S.MTCODE TYPEMTCODE,S.FLD91
                            From STPLOGIN S Where S.FLD03 =''NOTICE'' AND MTCODE = ''508''
                        UNION ALL Select S.VSDREFNUM VSDREFNUM,S.MTCODE MTCODE, S.TXDATE TXDATE,S.TXTIME TXTIME,S.FLD90,S.MTCODE TYPEMTCODE,S.FLD91
                            FROM STPLOGIN S WHERE S.FLD03 =''NOTICE'' AND MTCODE NOT IN (''564'',''508'',''544'',''598ISSU'',''598ISIN'',''598DLST'')
                    )
               )';/* ORDER BY ' || v_order_by  ||'  '|| v_order_type ;*/
         if  p_mtcode is not null and  p_mtcode  not in ('0','-1','-2') then
            v_sql := 'select * from ('||v_sql||') where  MTCODE  = '''||p_mtcode||'''' ;
        end if;

         if  p_txdate is not null and TO_CHAR(p_txdate,'DDMMYYYY') <> '01010001' then
            v_sql := 'select * from ('||v_sql||') where TRUNC(TXDATE) = TRUNC(TO_DATE('''||p_txdate||'''))';
        end if;

        if p_mack is not null and p_mack  not in ('0','-1','-2') then
        v_sql := 'select * from ('||v_sql||') where  UPPER(MACK) like UPPER(''%'||p_mack||'%'')';
        end if;

        v_sql_total := 'select count(*) from ('||v_sql||')';
        v_sql := 'select a1.*,rownum as STT from ('||v_sql||') a1' ;
        if p_start <> -1 and p_end <> -1 then
            v_sql := 'select * from ('||v_sql||') where STT between '|| p_start ||' and '|| p_end;
        else
            v_sql := 'select * from ('||v_sql||') where '||p_start||' = '|| p_end;
        end if;
        -- execute command and return dataset
        execute immediate v_sql_total into p_total_record ;
        open p_cursor for v_sql ;
    EXCEPTION
      WHEN others THEN
          raise;
    END;
END;
/
