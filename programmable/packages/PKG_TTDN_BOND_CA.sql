CREATE OR REPLACE PACKAGE                             pkg_ttdn_bond_ca
  IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,
     p_organcode IN ttdn_bond_ca.organcode % TYPE,
     p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,
     p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
     p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
     p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
     p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
     p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
     p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
     p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
     p_parvalue IN ttdn_bond_ca.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
     p_volumn IN ttdn_bond_ca.volumn % TYPE,
     p_price IN ttdn_bond_ca.price % TYPE,
     p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,
     p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
     p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
     p_object IN ttdn_bond_ca.object % TYPE,
     p_goal IN ttdn_bond_ca.goal % TYPE,
     p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,
     p_baliname IN ttdn_bond_ca.baliname % TYPE,
     p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
     p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,
     p_en_object IN ttdn_bond_ca.en_object % TYPE,
     p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
     p_en_note IN ttdn_bond_ca.en_note % TYPE,
     p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
     p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,
     p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
     p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
     p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
     p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
     p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
     p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
     p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
     p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
     p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,
     p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
     p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
     p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
     p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
     p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
     p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
     p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
     p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
     p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
     P_RESULT OUT NUMBER
);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,
     p_organcode IN ttdn_bond_ca.organcode % TYPE,
     p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,
     p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
     p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
     p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
     p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
     p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
     p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
     p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
     p_parvalue IN ttdn_bond_ca.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
     p_volumn IN ttdn_bond_ca.volumn % TYPE,
     p_price IN ttdn_bond_ca.price % TYPE,
     p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,
     p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
     p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
     p_object IN ttdn_bond_ca.object % TYPE,
     p_goal IN ttdn_bond_ca.goal % TYPE,
     p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,
     p_baliname IN ttdn_bond_ca.baliname % TYPE,
     p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
     p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,
     p_en_object IN ttdn_bond_ca.en_object % TYPE,
     p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
     p_en_note IN ttdn_bond_ca.en_note % TYPE,
     p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
     p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,
     p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
     p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
     p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
     p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
     p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
     p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
     p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
     p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
     p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,
     p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
     p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
     p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
     p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
     p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
     p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
     p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
     p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
     p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
     P_RESULT OUT NUMBER
);
--2.end


--3.GetAll
PROCEDURE proc_getall
(
     p_cursor out tcursor
);

--4.get by id

PROCEDURE proc_getbyid
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_cursor out tcursor
);
--4.end

PROCEDURE proc_with_GetBondIssue
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,
     p_organcode IN ttdn_bond_ca.organcode % TYPE,
     p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,
     p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
     p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
     p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
     p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
     p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
     p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
     p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
     p_parvalue IN ttdn_bond_ca.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
     p_volumn IN ttdn_bond_ca.volumn % TYPE,
     p_price IN ttdn_bond_ca.price % TYPE,
     p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,
     p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
     p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
     p_object IN ttdn_bond_ca.object % TYPE,
     p_goal IN ttdn_bond_ca.goal % TYPE,
     p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,
     p_baliname IN ttdn_bond_ca.baliname % TYPE,
     p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
     p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,
     p_en_object IN ttdn_bond_ca.en_object % TYPE,
     p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
     p_en_note IN ttdn_bond_ca.en_note % TYPE,
     p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
     p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_GetBondInterest
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,


     p_bondcode IN ttdn_bond_ca.bondcode % TYPE,

     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,

     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

     p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
     p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
     p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
     p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
     p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
     p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
     p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
     p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,

     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_GetBondRedemption
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,

     p_bondcode IN ttdn_bond_ca.bondcode % TYPE,

     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,

     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

     p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
     p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,


     p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
     p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
     p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,

     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_GetBondIssueTransfer
(
     p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
     p_type IN ttdn_bond_ca.type % TYPE,

     p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
     p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
     p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
     p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
     p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
     p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
     p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
     p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,


     p_volumn IN ttdn_bond_ca.volumn % TYPE,
     p_price IN ttdn_bond_ca.price % TYPE,


     p_statuscode IN ttdn_bond_ca.statuscode % TYPE,

     p_note IN ttdn_bond_ca.note % TYPE,
     p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

     p_status IN ttdn_bond_ca.status % TYPE,
     p_createdate IN ttdn_bond_ca.createdate % TYPE,
     p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

     p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
     p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,


     p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
     p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,

     p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,

     p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
     p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
     p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
     p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
     p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
     p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
     p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
     p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
     p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
     P_RESULT OUT NUMBER
);

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_bond_ca
IS
    PROCEDURE Proc_Insert
    (
        p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
        p_type IN ttdn_bond_ca.type % TYPE,
        p_organcode IN ttdn_bond_ca.organcode % TYPE,
        p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
        p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,
        p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
        p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
        p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
        p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
        p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
        p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
        p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
        p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
        p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
        p_parvalue IN ttdn_bond_ca.parvalue % TYPE,
        p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
        p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
        p_volumn IN ttdn_bond_ca.volumn % TYPE,
        p_price IN ttdn_bond_ca.price % TYPE,
        p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,
        p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
        p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
        p_object IN ttdn_bond_ca.object % TYPE,
        p_goal IN ttdn_bond_ca.goal % TYPE,
        p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,
        p_baliname IN ttdn_bond_ca.baliname % TYPE,
        p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
        p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
        p_note IN ttdn_bond_ca.note % TYPE,
        p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,
        p_en_object IN ttdn_bond_ca.en_object % TYPE,
        p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
        p_en_note IN ttdn_bond_ca.en_note % TYPE,
        p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
        p_status IN ttdn_bond_ca.status % TYPE,
        p_createdate IN ttdn_bond_ca.createdate % TYPE,
        p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
        p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,
        p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
        p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
        p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
        p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
        p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
        p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
        p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
        p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
        p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
        p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,
        p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
        p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
        p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
        p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
        p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
        p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
        p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
        p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
        p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
        p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
        p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_CA.nextval INTO v_id FROM dual;
        INSERT INTO ttdn_bond_ca
        (
            ca_bondid, type, organcode, postpaytypecode, bondtypecode, bondcode, currencycode, nodispath, publicdate, recorddate, exrightdate, issuedate, issueyear, planvolumn, parvalue, bondtermstagecode, bondinterest, volumn, price, totalvalue, transfer_rateplan, statuscode, object, goal, baliorgancode, baliname, advisororgancode, advisorname, note, sourceurl, en_object, en_goal, en_note, en_sourceurl, status, createdate, updatedate, warrantycode, payoutdate, maturitydate, intereststagecode, interestyear, bondinterestrate, valuepershare, deadlineconfirmation, placefordeposited, placeforundeposited, redemptionvalue, bondissueid, transfer_rate, last_volumn, regperiodstart, regperiodend, exerciseratioown, exerciseratioearn, handingoddshare, handingoddshareprice, timenacptdepositstart, timenacptdepositend, CREATED_DATE

        )
        VALUES
        (
            p_ca_bondid, p_type, p_organcode, p_postpaytypecode, p_bondtypecode, p_bondcode, p_currencycode, p_nodispath, p_publicdate, p_recorddate, p_exrightdate, p_issuedate, p_issueyear, p_planvolumn, p_parvalue, p_bondtermstagecode, p_bondinterest, p_volumn, p_price, p_totalvalue, p_transfer_rateplan, p_statuscode, p_object, p_goal, p_baliorgancode, p_baliname, p_advisororgancode, p_advisorname, p_note, p_sourceurl, p_en_object, p_en_goal, p_en_note, p_en_sourceurl, p_status, p_createdate, p_updatedate, p_warrantycode, p_payoutdate, p_maturitydate, p_intereststagecode, p_interestyear, p_bondinterestrate, p_valuepershare, p_deadlineconfirmation, p_placefordeposited, p_placeforundeposited, p_redemptionvalue, p_bondissueid, p_transfer_rate, p_last_volumn, p_regperiodstart, p_regperiodend, p_exerciseratioown, p_exerciseratioearn, p_handingoddshare, p_handingoddshareprice, p_timenacptdepositstart, p_timenacptdepositend, V_SYSDATE

        );


    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;



    PROCEDURE proc_update
    (
        p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
        p_type IN ttdn_bond_ca.type % TYPE,
        p_organcode IN ttdn_bond_ca.organcode % TYPE,
        p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
        p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,
        p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
        p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
        p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
        p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
        p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
        p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
        p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
        p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
        p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
        p_parvalue IN ttdn_bond_ca.parvalue % TYPE,
        p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
        p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
        p_volumn IN ttdn_bond_ca.volumn % TYPE,
        p_price IN ttdn_bond_ca.price % TYPE,
        p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,
        p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
        p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
        p_object IN ttdn_bond_ca.object % TYPE,
        p_goal IN ttdn_bond_ca.goal % TYPE,
        p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,
        p_baliname IN ttdn_bond_ca.baliname % TYPE,
        p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
        p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
        p_note IN ttdn_bond_ca.note % TYPE,
        p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,
        p_en_object IN ttdn_bond_ca.en_object % TYPE,
        p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
        p_en_note IN ttdn_bond_ca.en_note % TYPE,
        p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
        p_status IN ttdn_bond_ca.status % TYPE,
        p_createdate IN ttdn_bond_ca.createdate % TYPE,
        p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
        p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,
        p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
        p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
        p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
        p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
        p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
        p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
        p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
        p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
        p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
        p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,
        p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
        p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
        p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
        p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
        p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
        p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
        p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
        p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
        p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
        p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
        p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
        P_RESULT OUT NUMBER
    )
    IS
        V_SYSDATE DATE;
    BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;

        UPDATE ttdn_bond_ca SET
            ca_bondid = p_ca_bondid,
            type = p_type,
            organcode = p_organcode,
            postpaytypecode = p_postpaytypecode,
            bondtypecode = p_bondtypecode,
            bondcode = p_bondcode,
            currencycode = p_currencycode,
            nodispath = p_nodispath,
            publicdate = p_publicdate,
            recorddate = p_recorddate,
            exrightdate = p_exrightdate,
            issuedate = p_issuedate,
            issueyear = p_issueyear,
            planvolumn = p_planvolumn,
            parvalue = p_parvalue,
            bondtermstagecode = p_bondtermstagecode,
            bondinterest = p_bondinterest,
            volumn = p_volumn,
            price = p_price,
            totalvalue = p_totalvalue,
            transfer_rateplan = p_transfer_rateplan,
            statuscode = p_statuscode,
            object = p_object,
            goal = p_goal,
            baliorgancode = p_baliorgancode,
            baliname = p_baliname,
            advisororgancode = p_advisororgancode,
            advisorname = p_advisorname,
            note = p_note,
            sourceurl = p_sourceurl,
            en_object = p_en_object,
            en_goal = p_en_goal,
            en_note = p_en_note,
            en_sourceurl = p_en_sourceurl,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            warrantycode = p_warrantycode,
            payoutdate = p_payoutdate,
            maturitydate = p_maturitydate,
            intereststagecode = p_intereststagecode,
            interestyear = p_interestyear,
            bondinterestrate = p_bondinterestrate,
            valuepershare = p_valuepershare,
            deadlineconfirmation = p_deadlineconfirmation,
            placefordeposited = p_placefordeposited,
            placeforundeposited = p_placeforundeposited,
            redemptionvalue = p_redemptionvalue,
            bondissueid = p_bondissueid,
            transfer_rate = p_transfer_rate,
            last_volumn = p_last_volumn,
            regperiodstart = p_regperiodstart,
            regperiodend = p_regperiodend,
            exerciseratioown = p_exerciseratioown,
            exerciseratioearn = p_exerciseratioearn,
            handingoddshare = p_handingoddshare,
            handingoddshareprice = p_handingoddshareprice,
            timenacptdepositstart = p_timenacptdepositstart,
            timenacptdepositend = TRUNC(p_timenacptdepositend),
            MODIFIED_DATE = V_SYSDATE
        WHERE ca_bondid = p_ca_bondid;


    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


    PROCEDURE proc_getall
    (
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN p_cursor FOR SELECT * from ttdn_bond_ca;
    END;


    PROCEDURE proc_getbyid
    (
        p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
        p_cursor out tcursor
    )
    IS
    BEGIN
        OPEN P_CURSOR FOR SELECT * FROM TTDN_BOND_CA WHERE ca_bondid = p_ca_bondid;
    END;

    PROCEDURE proc_with_GetBondIssue
    (
         p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
         p_type IN ttdn_bond_ca.type % TYPE,
         p_organcode IN ttdn_bond_ca.organcode % TYPE,
         p_postpaytypecode IN ttdn_bond_ca.postpaytypecode % TYPE,
         p_bondtypecode IN ttdn_bond_ca.bondtypecode % TYPE,

         p_bondcode IN ttdn_bond_ca.bondcode % TYPE,
         p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
         p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
         p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
         p_recorddate IN ttdn_bond_ca.recorddate % TYPE,

         p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
         p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
         p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
         p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,
         p_parvalue IN ttdn_bond_ca.parvalue % TYPE,

         p_bondtermstagecode IN ttdn_bond_ca.bondtermstagecode % TYPE,
         p_bondinterest IN ttdn_bond_ca.bondinterest % TYPE,
         p_volumn IN ttdn_bond_ca.volumn % TYPE,
         p_price IN ttdn_bond_ca.price % TYPE,
         p_totalvalue IN ttdn_bond_ca.totalvalue % TYPE,

         p_transfer_rateplan IN ttdn_bond_ca.transfer_rateplan % TYPE,
         p_statuscode IN ttdn_bond_ca.statuscode % TYPE,
         p_object IN ttdn_bond_ca.object % TYPE,
         p_goal IN ttdn_bond_ca.goal % TYPE,
         p_baliorgancode IN ttdn_bond_ca.baliorgancode % TYPE,

         p_baliname IN ttdn_bond_ca.baliname % TYPE,
         p_advisororgancode IN ttdn_bond_ca.advisororgancode % TYPE,
         p_advisorname IN ttdn_bond_ca.advisorname % TYPE,
         p_note IN ttdn_bond_ca.note % TYPE,
         p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

         p_en_object IN ttdn_bond_ca.en_object % TYPE,
         p_en_goal IN ttdn_bond_ca.en_goal % TYPE,
         p_en_note IN ttdn_bond_ca.en_note % TYPE,
         p_en_sourceurl IN ttdn_bond_ca.en_sourceurl % TYPE,
         p_status IN ttdn_bond_ca.status % TYPE,

         p_createdate IN ttdn_bond_ca.createdate % TYPE,
         p_updatedate IN ttdn_bond_ca.updatedate % TYPE,
         p_warrantycode IN ttdn_bond_ca.warrantycode % TYPE,

         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_CA.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_ca A WHERE A.ca_bondid= p_ca_bondid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_ca
            (
                ca_bondid, type, organcode, postpaytypecode, bondtypecode,
                bondcode, currencycode, nodispath, publicdate, recorddate,
                exrightdate, issuedate, issueyear, planvolumn, parvalue,
                bondtermstagecode, bondinterest, volumn, price, totalvalue,
                transfer_rateplan, statuscode, object, goal, baliorgancode,
                baliname, advisororgancode, advisorname, note, sourceurl,
                en_object, en_goal, en_note, en_sourceurl, status,
                createdate, updatedate, warrantycode, CREATED_DATE

            )
            VALUES
            (
                p_ca_bondid, p_type, p_organcode, p_postpaytypecode, p_bondtypecode,
                p_bondcode, p_currencycode, p_nodispath, p_publicdate, p_recorddate,
                p_exrightdate, p_issuedate, p_issueyear, p_planvolumn, p_parvalue,
                p_bondtermstagecode, p_bondinterest, p_volumn, p_price, p_totalvalue,
                p_transfer_rateplan, p_statuscode, p_object, p_goal, p_baliorgancode,
                p_baliname, p_advisororgancode, p_advisorname, p_note, p_sourceurl,
                p_en_object, p_en_goal, p_en_note, p_en_sourceurl, p_status,
                p_createdate, p_updatedate, p_warrantycode, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_ca SET
            ca_bondid = p_ca_bondid,
            type = p_type,
            organcode = p_organcode,
            postpaytypecode = p_postpaytypecode,
            bondtypecode = p_bondtypecode,
            bondcode = p_bondcode,
            currencycode = p_currencycode,
            nodispath = p_nodispath,
            publicdate = p_publicdate,
            recorddate = p_recorddate,
            exrightdate = p_exrightdate,
            issuedate = p_issuedate,
            issueyear = p_issueyear,
            planvolumn = p_planvolumn,
            parvalue = p_parvalue,
            bondtermstagecode = p_bondtermstagecode,
            bondinterest = p_bondinterest,
            volumn = p_volumn,
            price = p_price,
            totalvalue = p_totalvalue,
            transfer_rateplan = p_transfer_rateplan,
            statuscode = p_statuscode,
            object = p_object,
            goal = p_goal,
            baliorgancode = p_baliorgancode,
            baliname = p_baliname,
            advisororgancode = p_advisororgancode,
            advisorname = p_advisorname,
            note = p_note,
            sourceurl = p_sourceurl,
            en_object = p_en_object,
            en_goal = p_en_goal,
            en_note = p_en_note,
            en_sourceurl = p_en_sourceurl,
            status = p_status,
            createdate = p_createdate,
            updatedate = p_updatedate,
            warrantycode = p_warrantycode,
            MODIFIED_DATE = V_SYSDATE

        WHERE ca_bondid = p_ca_bondid and type=p_type;

        END IF;

    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


    PROCEDURE proc_with_GetBondInterest
    (
         p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
         p_type IN ttdn_bond_ca.type % TYPE,


         p_bondcode IN ttdn_bond_ca.bondcode % TYPE,

         p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
         p_recorddate IN ttdn_bond_ca.recorddate % TYPE,

         p_note IN ttdn_bond_ca.note % TYPE,
         p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

         p_status IN ttdn_bond_ca.status % TYPE,
         p_createdate IN ttdn_bond_ca.createdate % TYPE,
         p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

         p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
         p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,
         p_intereststagecode IN ttdn_bond_ca.intereststagecode % TYPE,
         p_interestyear IN ttdn_bond_ca.interestyear % TYPE,
         p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,

         p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,
         p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
         p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
         p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,

         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_CA.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_ca A WHERE A.ca_bondid= p_ca_bondid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_ca
            (
                ca_bondid, type, bondcode, publicdate, recorddate,  note, sourceurl,  status, createdate, updatedate,
                 payoutdate, maturitydate, intereststagecode, interestyear, bondinterestrate, valuepershare, deadlineconfirmation, placefordeposited, placeforundeposited, CREATED_DATE

            )
            VALUES
            (
                 p_ca_bondid, p_type, p_bondcode, p_publicdate, p_recorddate,  p_note, p_sourceurl,  p_status, p_createdate, p_updatedate,
                 p_payoutdate, p_maturitydate, p_intereststagecode, p_interestyear, p_bondinterestrate, p_valuepershare, p_deadlineconfirmation, p_placefordeposited, p_placeforundeposited, V_SYSDATE

            );
        ELSE
            UPDATE ttdn_bond_ca set
              ca_bondid=p_ca_bondid,
              type=p_type,
              bondcode=p_bondcode,
              publicdate=p_publicdate,
              recorddate=p_recorddate,
              note=p_note,
              sourceurl=p_sourceurl,
              status=p_status,
              createdate=p_createdate,
              updatedate=p_updatedate,
              payoutdate=p_payoutdate,
              maturitydate=p_maturitydate,
              intereststagecode=p_intereststagecode,
              interestyear=p_interestyear,
              bondinterestrate=p_bondinterestrate,
              valuepershare=p_valuepershare,
              deadlineconfirmation=p_deadlineconfirmation,
              placefordeposited=p_placefordeposited,
              placeforundeposited =p_placeforundeposited,
              MODIFIED_DATE = V_SYSDATE
              where ca_bondid=p_ca_bondid and type=p_type;
        END IF;


    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_GetBondRedemption
    (
         p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
         p_type IN ttdn_bond_ca.type % TYPE,

         p_bondcode IN ttdn_bond_ca.bondcode % TYPE,

         p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
         p_recorddate IN ttdn_bond_ca.recorddate % TYPE,

         p_note IN ttdn_bond_ca.note % TYPE,
         p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

         p_status IN ttdn_bond_ca.status % TYPE,
         p_createdate IN ttdn_bond_ca.createdate % TYPE,
         p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

         p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
         p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,


         p_deadlineconfirmation IN ttdn_bond_ca.deadlineconfirmation % TYPE,
         p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
         p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,
         p_redemptionvalue IN ttdn_bond_ca.redemptionvalue % TYPE,

         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST NUMBER DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_CA.nextval INTO v_id FROM dual;
        SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_ca A WHERE A.ca_bondid= p_ca_bondid and a.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_ca
            (
                ca_bondid, type,  bondcode,  publicdate, recorddate, note, sourceurl, status, createdate, updatedate,  payoutdate, maturitydate,
                deadlineconfirmation, placefordeposited, placeforundeposited, redemptionvalue, CREATED_DATE

            )
            VALUES
            (
                p_ca_bondid, p_type, p_bondcode,  p_publicdate, p_recorddate, p_note, p_sourceurl, p_status, p_createdate, p_updatedate,
                p_payoutdate, p_maturitydate,  p_deadlineconfirmation, p_placefordeposited, p_placeforundeposited, p_redemptionvalue, V_SYSDATE

            );
        ELSE
            update ttdn_bond_ca set
            ca_bondid=p_ca_bondid, type=p_type,  bondcode=p_bondcode,  publicdate=p_publicdate, recorddate=p_recorddate,
            note=p_note, sourceurl=p_sourceurl , status=p_status, createdate=p_createdate, updatedate=p_updatedate,
            payoutdate=p_payoutdate, maturitydate=p_maturitydate,
            deadlineconfirmation=p_deadlineconfirmation, placefordeposited=p_placefordeposited, placeforundeposited=p_placeforundeposited, redemptionvalue=p_redemptionvalue, MODIFIED_DATE = V_SYSDATE
            where ca_bondid=p_ca_bondid and type=p_type;
        END IF;


    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_GetBondIssueTransfer
    (
         p_ca_bondid IN ttdn_bond_ca.ca_bondid % TYPE,
         p_type IN ttdn_bond_ca.type % TYPE,

         p_currencycode IN ttdn_bond_ca.currencycode % TYPE,
         p_nodispath IN ttdn_bond_ca.nodispath % TYPE,
         p_publicdate IN ttdn_bond_ca.publicdate % TYPE,
         p_recorddate IN ttdn_bond_ca.recorddate % TYPE,
         p_exrightdate IN ttdn_bond_ca.exrightdate % TYPE,
         p_issuedate IN ttdn_bond_ca.issuedate % TYPE,
         p_issueyear IN ttdn_bond_ca.issueyear % TYPE,
         p_planvolumn IN ttdn_bond_ca.planvolumn % TYPE,


         p_volumn IN ttdn_bond_ca.volumn % TYPE,
         p_price IN ttdn_bond_ca.price % TYPE,


         p_statuscode IN ttdn_bond_ca.statuscode % TYPE,

         p_note IN ttdn_bond_ca.note % TYPE,
         p_sourceurl IN ttdn_bond_ca.sourceurl % TYPE,

         p_status IN ttdn_bond_ca.status % TYPE,
         p_createdate IN ttdn_bond_ca.createdate % TYPE,
         p_updatedate IN ttdn_bond_ca.updatedate % TYPE,

         p_payoutdate IN ttdn_bond_ca.payoutdate % TYPE,
         p_maturitydate IN ttdn_bond_ca.maturitydate % TYPE,


         p_bondinterestrate IN ttdn_bond_ca.bondinterestrate % TYPE,
         p_valuepershare IN ttdn_bond_ca.valuepershare % TYPE,

         p_placefordeposited IN ttdn_bond_ca.placefordeposited % TYPE,
         p_placeforundeposited IN ttdn_bond_ca.placeforundeposited % TYPE,

         p_bondissueid IN ttdn_bond_ca.bondissueid % TYPE,
         p_transfer_rate IN ttdn_bond_ca.transfer_rate % TYPE,
         p_last_volumn IN ttdn_bond_ca.last_volumn % TYPE,
         p_regperiodstart IN ttdn_bond_ca.regperiodstart % TYPE,
         p_regperiodend IN ttdn_bond_ca.regperiodend % TYPE,
         p_exerciseratioown IN ttdn_bond_ca.exerciseratioown % TYPE,
         p_exerciseratioearn IN ttdn_bond_ca.exerciseratioearn % TYPE,
         p_handingoddshare IN ttdn_bond_ca.handingoddshare % TYPE,
         p_handingoddshareprice IN ttdn_bond_ca.handingoddshareprice % TYPE,
         p_timenacptdepositstart IN ttdn_bond_ca.timenacptdepositstart % TYPE,
         p_timenacptdepositend IN ttdn_bond_ca.timenacptdepositend % TYPE,
         P_RESULT OUT NUMBER
    )
    IS
        -- v_id NUMBER;
        V_CHECKEXIST  NUMBER  DEFAULT 0;
        V_SYSDATE DATE;
    BEGIN

        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        --SELECT seq_TTDN_BOND_CA.nextval INTO v_id FROM dual;
         SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_bond_ca A WHERE A.ca_bondid= p_ca_bondid and A.type=p_type;
        IF V_CHECKEXIST=0 THEN
            INSERT INTO ttdn_bond_ca
            (
                ca_bondid, type, currencycode, nodispath,
                publicdate, recorddate, exrightdate, issuedate, issueyear, planvolumn,
                volumn, price,
                statuscode,
                note, sourceurl,
                status, createdate, updatedate,
                payoutdate, maturitydate,
                bondinterestrate, valuepershare,
                placefordeposited, placeforundeposited,
                bondissueid, transfer_rate, last_volumn, regperiodstart, regperiodend, exerciseratioown, exerciseratioearn,
                handingoddshare, handingoddshareprice, timenacptdepositstart, timenacptdepositend, CREATED_DATE

            )
            VALUES
            (
                p_ca_bondid, p_type, p_currencycode, p_nodispath,
                p_publicdate, p_recorddate, p_exrightdate, p_issuedate, p_issueyear, p_planvolumn,
                p_volumn, p_price,
                p_statuscode,
                p_note, p_sourceurl,
                p_status, p_createdate, p_updatedate,
                p_payoutdate, p_maturitydate,
                p_bondinterestrate, p_valuepershare,
                p_placefordeposited, p_placeforundeposited,
                p_bondissueid,p_transfer_rate, p_last_volumn, p_regperiodstart, p_regperiodend, p_exerciseratioown, p_exerciseratioearn,
                p_handingoddshare, p_handingoddshareprice, p_timenacptdepositstart, p_timenacptdepositend, V_SYSDATE

            );
        ELSE
            update ttdn_bond_ca set
                currencycode=p_currencycode, nodispath=p_nodispath,
                publicdate=p_publicdate, recorddate=p_recorddate, exrightdate=p_exrightdate, issuedate=p_issuedate, issueyear=p_issueyear, planvolumn=p_planvolumn,
                volumn=p_volumn, price=p_price,
                statuscode=p_statuscode,
                note=p_note, sourceurl=p_sourceurl,
                status=p_status, createdate=p_createdate, updatedate=p_updatedate,
                payoutdate=p_payoutdate, maturitydate=p_maturitydate,
                bondinterestrate=p_bondinterestrate, valuepershare=p_valuepershare,
                placefordeposited=p_placefordeposited, placeforundeposited=p_placeforundeposited,
                bondissueid=p_bondissueid, transfer_rate=p_transfer_rate, last_volumn=p_last_volumn, regperiodstart=p_regperiodstart,
                regperiodend=p_regperiodend, exerciseratioown=p_exerciseratioown, exerciseratioearn=p_exerciseratioearn,
                handingoddshare=p_handingoddshare, handingoddshareprice=p_handingoddshareprice,
                timenacptdepositstart=p_timenacptdepositstart, timenacptdepositend=p_timenacptdepositend, MODIFIED_DATE = V_SYSDATE
            where ca_bondid=p_ca_bondid and type=p_type;
        END IF;


    P_RESULT := 1;
    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;
   -- Enter further code below as specified in the Package spec.
END;
/
