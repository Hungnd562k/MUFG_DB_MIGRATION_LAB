CREATE OR REPLACE FORCE VIEW "VIEW_ONLINE_GETUSER" AS
SELECT useronline.id,useronline.username,
         useronline.password,
          useronline.actype,
          useronline.firmno,
          firms.firmname fullname,
         ac.vn_cdcontent ACTYPE_TEXT,
         ac.en_cdcontent ACTYPE_TEXT_EN
        FROM useronline, firms,(SELECT a.cdval, a.en_cdcontent, a.vn_cdcontent
         FROM allcode a WHERE cdtype='USERONLINE') ac
        WHERE useronline.firmno = TO_CHAR(firms.firmid) AND useronline.actype IN ('02', '03')
        AND useronline.actype=AC.cdval and nvl(useronline.DELETED,0) = 0
         UNION ALL
        SELECT useronline.id,username, password, actype, firmno, cfmast.fullname fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
        FROM useronline, cfmast,(SELECT a.cdval, a.en_cdcontent, a.vn_cdcontent
        FROM allcode a WHERE cdtype='USERONLINE') ac
        WHERE useronline.username = TO_CHAR(cfmast.cifno) AND useronline.actype IN ('04')
        AND useronline.actype=AC.cdval and nvl(useronline.DELETED,0) = 0
         UNION ALL
        SELECT useronline.id,username, password, actype, firmno, username fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
        FROM useronline, (SELECT a.cdval, a.en_cdcontent, a.vn_cdcontent
        FROM allcode a WHERE cdtype='USERONLINE') ac
        WHERE useronline.actype IN ('05')
        AND useronline.actype=AC.cdval and nvl(useronline.DELETED,0) = 0
         UNION ALL
        SELECT useronline.id,username, password, actype, firmno, username fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
        FROM useronline, (SELECT a.cdval, a.en_cdcontent, a.vn_cdcontent
        FROM allcode a WHERE cdtype='USERONLINE') ac
        WHERE useronline.actype IN ('06')
        AND useronline.actype=AC.cdval and nvl(useronline.DELETED,0) = 0
        UNION ALL
        SELECT useronline.id,username, password, actype, firmno, username fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
        FROM useronline,(SELECT a.cdval, a.en_cdcontent, a.vn_cdcontent
        FROM allcode a WHERE cdtype='USERONLINE') ac
         WHERE useronline.actype IN ('01')
        AND useronline.actype=AC.cdval and nvl(useronline.DELETED,0) = 0
         UNION ALL
         Select u.id, u.username, u.password, u.actype, u.firmno, a.afname fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
         From useronline u  Join afmast a on a.afacctno = u.username
         Left Join allcode ac on cdtype='USERONLINE' and  ac.cdval = u.actype
         where u.actype IN ('07','08','09','10','11')  and nvl(u.DELETED,0) = 0
        UNION ALL
         Select u.id,u.username, u.password, u.actype, u.firmno, a.afname fullname, ac.vn_cdcontent ACTYPE_TEXT, ac.en_cdcontent ACTYPE_TEXT_EN
         From useronline u
         Join cfmast c on c.idcardno = u.username
         Join afmast a on c.cifno = a.cifno
         Left Join allcode ac on cdtype='USERONLINE' and  ac.cdval = u.actype
         where u.actype IN ('12')  and nvl(u.DELETED,0) = 0
;
