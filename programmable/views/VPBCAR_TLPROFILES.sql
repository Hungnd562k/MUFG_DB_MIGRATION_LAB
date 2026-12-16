CREATE OR REPLACE FORCE VIEW "VPBCAR_TLPROFILES" AS
select to_char(F_BUSDATE,'YYYYMMDD') as ExportDateTime,'' as EmployeeID ,'DSB' as ApplicationID,CAST(t.tlname AS NVARCHAR2(256))  as AccountID,'' as Name,
to_char(t.created_date,'YYYYMMDD') as CreateDateTimeDSB,
        (case 
            when LENGTH(t.modified_date) > 0 then to_char(t.modified_date,'YYYYMMDD') else to_char(t.created_date,'YYYYMMDD') end ) as LastUpdateDateTimeDSB,
        '' as EffectiveDateTime,
         (case  
             When tlstatus ='A' and deleted = '0' then 'ACTIVE' ELSE 'INACTIVE' END ) as StatusDSB,
        CAST(t.tltype AS NVARCHAR2(256))   as RoleID,CAST(a.vn_cdcontent AS NVARCHAR2(256)) as RoleName,'' as Permission, '' as Privilege, '' as CreateDateTime, '' as LastUpdateDateTime, '' as EffectiveDateTime2,
        '' as Status,CAST(t.active_directory_name AS NVARCHAR2(512)) as IDEmail,'' as OtherVPBank,(case 
        when LENGTH(t.lastlogin) > 0 then TO_CHAR(TO_DATE ( SUBSTR(t.LASTLOGIN, 0,REGEXP_INSTR (t.LASTLOGIN, ' ') ),'MM/DD/YYYY'),'yyyymmdd')
        else '' end ) as LastLogOn
from tlprofiles t
left join (select * from allcode WHERE cdtype = 'TLPROFILES') a ON a.CDVAL = t.tltype

/* --UAT va PROD thi mo doan nay ra
UNION all

SELECT  to_char(f_busdate,'YYYYMMDD') as ExportDateTime, '' as EmployeeID, 'FA' as ApplicationID, iu.username AS AccountID, '' as Name,
to_char(iu.CREATED_DATE,'YYYYMMDD') as CreateDateTimeDSB,
(case when LENGTH(iu.MODIFIED_DATE) > 0 then to_char(iu.MODIFIED_DATE,'YYYYMMDD') else to_char(iu.CREATED_DATE,'YYYYMMDD') end ) as LastUpdateDateTimeDSB,
'' as EffectiveDateTime,
(CASE WHEN iu.WORK_FOLLOW_STATUS = 2 AND iu.ISDELETE = 0 THEN 'ACTIVE' ELSE 'INACTIVE' END) as StatusDSB,
pg.Code  as RoleID, pg.NAME as RoleName,'' as Permission,'' as Privilege, '' as CreateDateTime, '' as LastUpdateDateTime, '' as EffectiveDateTime2,
'' as Status, iu.EMAIL as IDEmail,'' as OtherVPBank,(case 
        when LENGTH(iu.LASTLOGINTIME) > 0 then TO_CHAR(iu.LASTLOGINTIME,'YYYYMMDD')
        else '' end ) as LastLogOn
FROM VPB_SB_OWNER.IDENTITY_USERS iu
LEFT JOIN VPB_SB_OWNER.PRIVILEGES_USER_ROLE_MAPS PURM on iu.ID = purm.IDENTITY_USER_ID
LEFT JOIN VPB_SB_OWNER.PRIVILEGES_GROUPS pg on purm.PRIVILEGES_GROUP_ID= pg.ID

UNION ALL 

SELECT  to_char(f_busdate,'YYYYMMDD') as ExportDateTime, '' as EmployeeID, 'SB' as ApplicationID, iu.username  AS AccountID, '' as Name,
to_char(iu.CREATED_DATE,'YYYYMMDD') as CreateDateTimeDSB,
(case when LENGTH(iu.MODIFIED_DATE) > 0 then to_char(iu.MODIFIED_DATE,'YYYYMMDD') else to_char(iu.CREATED_DATE,'YYYYMMDD') end ) as LastUpdateDateTimeDSB,
'' as EffectiveDateTime,
(CASE WHEN iu.WORK_FOLLOW_STATUS = 2 AND iu.ISDELETE = 0 THEN 'ACTIVE' ELSE 'INACTIVE' END) as StatusDSB,
pg.Code  as RoleID, pg.NAME as RoleName,'' as Permission,'' as Privilege, '' as CreateDateTime, '' as LastUpdateDateTime, '' as EffectiveDateTime2,
'' as Status, iu.EMAIL as IDEmail,'' as OtherVPBank,(case 
        when LENGTH(iu.LASTLOGINTIME) > 0 then TO_CHAR(iu.LASTLOGINTIME,'YYYYMMDD')
        else '' end ) as LastLogOn
FROM VPB_FA_OWNER.IDENTITY_USERS iu
LEFT JOIN VPB_FA_OWNER.PRIVILEGES_USER_ROLE_MAPS PURM on iu.ID = purm.IDENTITY_USER_ID
LEFT JOIN VPB_FA_OWNER.PRIVILEGES_GROUPS pg on purm.PRIVILEGES_GROUP_ID= pg.ID;*/
;
