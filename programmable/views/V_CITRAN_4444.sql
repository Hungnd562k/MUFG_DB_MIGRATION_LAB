CREATE OR REPLACE FORCE VIEW "V_CITRAN_4444" AS
(
    SELECT
        ci.TRANID,
        ci.TXDATE,
        ci.TXNUM,
        ci.BUSDATE,
        ci.TLTXCD,
        ci.TXDESC,
        af.afacctno || ': ' || cf.fullname FULLNAME,
        ci.CCYNAME,
        ci.AMOUNT,
        a.VN_CDCONTENT STATUSTXT,
        ci.BANKACCOUNT,
        t.TLFULLNAME MAKER,
        t1.TLFULLNAME checker,
        ci.TLID,
        ci.status
    FROM
        CITRAN CI
    LEFT JOIN ALLCODE a on a.CDTYPE = 'SYSTEM' and a.CDNAME = 'TRANSTS' and a.CDVAL = ci.STATUS
    LEFT JOIN AFMAST af on af.AFACCTID = ci.AFACCTID
    LEFT JOIN CFMAST cf ON af.cifno = cf.cifno
    LEFT JOIN TLPROFILES t on t.TLID = ci.TLID
    LEFT JOIN TLPROFILES t1 on t1.TLID = ci.CHKID
    WHERE
        CI.TLTXCD = '4444'
        AND CI.STATUS IN (1, 2, 4)
        AND (CI.FROM_TYPE IS NULL
        OR CI.FROM_TYPE NOT IN ('WEB','CTCK'))
)
;
