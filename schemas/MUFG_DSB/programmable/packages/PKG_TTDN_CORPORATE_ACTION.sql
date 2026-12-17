CREATE OR REPLACE PACKAGE                             pkg_ttdn_corporate_action
  IS
type tcursor is ref cursor;
--1.Insert
PROCEDURE proc_insert
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER

);

PROCEDURE proc_insert_convert
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER

);
--1.End

--2.Update

PROCEDURE proc_update
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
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
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_cursor out tcursor
);

---- X? lý luu vào b?ng TTDN_CORPORATE_ACTION
PROCEDURE proc_with_CashDividendPayout
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_placefordeposited IN ttdn_corporate_action.en_placefordeposited % TYPE,
     p_en_placeforundeposited IN ttdn_corporate_action.en_placeforundeposited % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_EVENT
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_BONDISSUE
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_goal IN ttdn_corporate_action.en_goal % TYPE,
     p_en_object IN ttdn_corporate_action.en_object % TYPE,
     P_RESULT OUT NUMBER
);

PROCEDURE proc_with_ShareIssue
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,

     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,

     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,

     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,

     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,

     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,

     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,

     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,

     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,

     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,

     p_en_goal IN ttdn_corporate_action.en_goal % TYPE,
     p_en_financialresource IN ttdn_corporate_action.en_financialresource % TYPE,
     p_en_handingoddshare IN ttdn_corporate_action.en_handingoddshare % TYPE,
     p_en_placefordeposited IN ttdn_corporate_action.en_placefordeposited % TYPE,
     p_en_placeforundeposited IN ttdn_corporate_action.en_placeforundeposited % TYPE,

     P_RESULT OUT NUMBER
);


END;
/

CREATE OR REPLACE PACKAGE BODY pkg_ttdn_corporate_action
IS
PROCEDURE Proc_Insert
(
    p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_CORPORATE_ACTION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_corporate_action A WHERE A.caid= p_caid;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_corporate_action
        (
            caid, organcode, eventtitle, publicdate, recorddate, exrightdate, issuedate, issueyear, eventdescription, attachfile, sourceurl, note, status, createdate, updatedate, eventlistcode, ratio, value, comgroupcodeprevious, comgroupcodenew, tickerold, organnameold, balancefixingdate, executionrate, votingright, address, locationcode, meetingtime, valuepershareplan, totalvalueplan, totalvalueapprove, currencycode, exerciserateplan, exerciserateapprove, valuepershareapprove, devidendyear, sourcename, sourceapprove, valuesharenotapprove, totalvaluenotapprove, exerciseratenotapprove, payoutdate, devidendstagecode, placefordeposited, placeforundeposited, postpaytypecode, bondtypecode, bondcode, nodispath, planvolumn, parvalue, bondtermstagecode, bondinterest, issue_volume, issue_price, issue_totalvalue, tranfer_rateplan, issue_statuscode, object, goal, baliorgancode, baliname, advisororgancode, advisorname, warrantycode, issuemethodcode, sharetypecode, exerciseratio, exerciseratioown, exerciseratioearn, handingoddshare, effectivedate, isstranfer, nontransferableperiod, nontransferableperiodunitcode, nontransferableperiodfrom, listingdate, nontransferableperiodto, fiancialresource, newticker, subscriptionperiodstart, subscriptionperiodend, rightstransferingperiodstart, rightstransferingperiodend, debitdate, rightcode, rightisincode, handingoddshareprice, executionrateshare, executionrateright, type, en_eventtitle, en_eventdescription, en_sourceurl, en_note, en_organnameold, en_address, en_meetingtime, CREATED_DATE

        )
        VALUES
        (
            p_caid, p_organcode, p_eventtitle, p_publicdate, p_recorddate, p_exrightdate, p_issuedate, p_issueyear, p_eventdescription, p_attachfile, p_sourceurl, p_note, p_status, p_createdate, p_updatedate, p_eventlistcode, p_ratio, p_value, p_comgroupcodeprevious, p_comgroupcodenew, p_tickerold, p_organnameold, p_balancefixingdate, p_executionrate, p_votingright, p_address, p_locationcode, p_meetingtime, p_valuepershareplan, p_totalvalueplan, p_totalvalueapprove, p_currencycode, p_exerciserateplan, p_exerciserateapprove, p_valuepershareapprove, p_devidendyear, p_sourcename, p_sourceapprove, p_valuesharenotapprove, p_totalvaluenotapprove, p_exerciseratenotapprove, p_payoutdate, p_devidendstagecode, p_placefordeposited, p_placeforundeposited, p_postpaytypecode, p_bondtypecode, p_bondcode, p_nodispath, p_planvolumn, p_parvalue, p_bondtermstagecode, p_bondinterest, p_issue_volume, p_issue_price, p_issue_totalvalue, p_tranfer_rateplan, p_issue_statuscode, p_object, p_goal, p_baliorgancode, p_baliname, p_advisororgancode, p_advisorname, p_warrantycode, p_issuemethodcode, p_sharetypecode, p_exerciseratio, p_exerciseratioown, p_exerciseratioearn, p_handingoddshare, p_effectivedate, p_isstranfer, p_nontransferableperiod, p_nontransfpunitcode, p_nontransferableperiodfrom, p_listingdate, p_nontransferableperiodto, p_fiancialresource, p_newticker, p_subscriptionperiodstart, p_subscriptionperiodend, p_rightstransferingperiodstart, p_rightstransferingperiodend, p_debitdate, p_rightcode, p_rightisincode, p_handingoddshareprice, p_executionrateshare, p_executionrateright, p_type, p_en_eventtitle, p_en_eventdescription, p_en_sourceurl, p_en_note, p_en_organnameold, p_en_address, p_en_meetingtime, V_SYSDATE

        );
        P_RESULT := 1;
    ELSE
       UPDATE ttdn_corporate_action SET
        caid = p_caid,
        organcode = p_organcode,
        eventtitle = p_eventtitle,
        publicdate = p_publicdate,
        recorddate = p_recorddate,
        exrightdate = p_exrightdate,
        issuedate = p_issuedate,
        issueyear = p_issueyear,
        eventdescription = p_eventdescription,
        attachfile = p_attachfile,
        sourceurl = p_sourceurl,
        note = p_note,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        eventlistcode = p_eventlistcode,
        ratio = p_ratio,
        value = p_value,
        comgroupcodeprevious = p_comgroupcodeprevious,
        comgroupcodenew = p_comgroupcodenew,
        tickerold = p_tickerold,
        organnameold = p_organnameold,
        balancefixingdate = p_balancefixingdate,
        executionrate = p_executionrate,
        votingright = p_votingright,
        address = p_address,
        locationcode = p_locationcode,
        meetingtime = p_meetingtime,
        valuepershareplan = p_valuepershareplan,
        totalvalueplan = p_totalvalueplan,
        totalvalueapprove = p_totalvalueapprove,
        currencycode = p_currencycode,
        exerciserateplan = p_exerciserateplan,
        exerciserateapprove = p_exerciserateapprove,
        valuepershareapprove = p_valuepershareapprove,
        devidendyear = p_devidendyear,
        sourcename = p_sourcename,
        sourceapprove = p_sourceapprove,
        valuesharenotapprove = p_valuesharenotapprove,
        totalvaluenotapprove = p_totalvaluenotapprove,
        exerciseratenotapprove = p_exerciseratenotapprove,
        payoutdate = p_payoutdate,
        devidendstagecode = p_devidendstagecode,
        placefordeposited = p_placefordeposited,
        placeforundeposited = p_placeforundeposited,
        postpaytypecode = p_postpaytypecode,
        bondtypecode = p_bondtypecode,
        bondcode = p_bondcode,
        nodispath = p_nodispath,
        planvolumn = p_planvolumn,
        parvalue = p_parvalue,
        bondtermstagecode = p_bondtermstagecode,
        bondinterest = p_bondinterest,
        issue_volume = p_issue_volume,
        issue_price = p_issue_price,
        issue_totalvalue = p_issue_totalvalue,
        tranfer_rateplan = p_tranfer_rateplan,
        issue_statuscode = p_issue_statuscode,
        object = p_object,
        goal = p_goal,
        baliorgancode = p_baliorgancode,
        baliname = p_baliname,
        advisororgancode = p_advisororgancode,
        advisorname = p_advisorname,
        warrantycode = p_warrantycode,
        issuemethodcode = p_issuemethodcode,
        sharetypecode = p_sharetypecode,
        exerciseratio = p_exerciseratio,
        exerciseratioown = p_exerciseratioown,
        exerciseratioearn = p_exerciseratioearn,
        handingoddshare = p_handingoddshare,
        effectivedate = p_effectivedate,
        isstranfer = p_isstranfer,
        nontransferableperiod = p_nontransferableperiod,
        nontransferableperiodunitcode = p_nontransfpunitcode,
        nontransferableperiodfrom = p_nontransferableperiodfrom,
        listingdate = p_listingdate,
        nontransferableperiodto = p_nontransferableperiodto,
        fiancialresource = p_fiancialresource,
        newticker = p_newticker,
        subscriptionperiodstart = p_subscriptionperiodstart,
        subscriptionperiodend = p_subscriptionperiodend,
        rightstransferingperiodstart = p_rightstransferingperiodstart,
        rightstransferingperiodend = p_rightstransferingperiodend,
        debitdate = p_debitdate,
        rightcode = p_rightcode,
        rightisincode = p_rightisincode,
        handingoddshareprice = p_handingoddshareprice,
        executionrateshare = p_executionrateshare,
        executionrateright = p_executionrateright,
        type = p_type,
        en_eventtitle = p_en_eventtitle,
        en_eventdescription = p_en_eventdescription,
        en_sourceurl = p_en_sourceurl,
        en_note = p_en_note,
        en_organnameold = p_en_organnameold,
        en_address = p_en_address,
        en_meetingtime = p_en_meetingtime,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid;

        P_RESULT := 1;
    END IF;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;


PROCEDURE Proc_Insert_Convert
(
    p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    --V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN
        SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
        INSERT INTO ttdn_corporate_action
        (
            caid, organcode, eventtitle, publicdate, recorddate, exrightdate, issuedate, issueyear, eventdescription, attachfile, sourceurl, note, status, createdate, updatedate, eventlistcode, ratio, value, comgroupcodeprevious, comgroupcodenew, tickerold, organnameold, balancefixingdate, executionrate, votingright, address, locationcode, meetingtime, valuepershareplan, totalvalueplan, totalvalueapprove, currencycode, exerciserateplan, exerciserateapprove, valuepershareapprove, devidendyear, sourcename, sourceapprove, valuesharenotapprove, totalvaluenotapprove, exerciseratenotapprove, payoutdate, devidendstagecode, placefordeposited, placeforundeposited, postpaytypecode, bondtypecode, bondcode, nodispath, planvolumn, parvalue, bondtermstagecode, bondinterest, issue_volume, issue_price, issue_totalvalue, tranfer_rateplan, issue_statuscode, object, goal, baliorgancode, baliname, advisororgancode, advisorname, warrantycode, issuemethodcode, sharetypecode, exerciseratio, exerciseratioown, exerciseratioearn, handingoddshare, effectivedate, isstranfer, nontransferableperiod, nontransferableperiodunitcode, nontransferableperiodfrom, listingdate, nontransferableperiodto, fiancialresource, newticker, subscriptionperiodstart, subscriptionperiodend, rightstransferingperiodstart, rightstransferingperiodend, debitdate, rightcode, rightisincode, handingoddshareprice, executionrateshare, executionrateright, type, en_eventtitle, en_eventdescription, en_sourceurl, en_note, en_organnameold, en_address, en_meetingtime, CREATED_DATE

        )
        VALUES
        (
            p_caid, p_organcode, p_eventtitle, p_publicdate, p_recorddate, p_exrightdate, p_issuedate, p_issueyear, p_eventdescription, p_attachfile, p_sourceurl, p_note, p_status, p_createdate, p_updatedate, p_eventlistcode, p_ratio, p_value, p_comgroupcodeprevious, p_comgroupcodenew, p_tickerold, p_organnameold, p_balancefixingdate, p_executionrate, p_votingright, p_address, p_locationcode, p_meetingtime, p_valuepershareplan, p_totalvalueplan, p_totalvalueapprove, p_currencycode, p_exerciserateplan, p_exerciserateapprove, p_valuepershareapprove, p_devidendyear, p_sourcename, p_sourceapprove, p_valuesharenotapprove, p_totalvaluenotapprove, p_exerciseratenotapprove, p_payoutdate, p_devidendstagecode, p_placefordeposited, p_placeforundeposited, p_postpaytypecode, p_bondtypecode, p_bondcode, p_nodispath, p_planvolumn, p_parvalue, p_bondtermstagecode, p_bondinterest, p_issue_volume, p_issue_price, p_issue_totalvalue, p_tranfer_rateplan, p_issue_statuscode, p_object, p_goal, p_baliorgancode, p_baliname, p_advisororgancode, p_advisorname, p_warrantycode, p_issuemethodcode, p_sharetypecode, p_exerciseratio, p_exerciseratioown, p_exerciseratioearn, p_handingoddshare, p_effectivedate, p_isstranfer, p_nontransferableperiod, p_nontransfpunitcode, p_nontransferableperiodfrom, p_listingdate, p_nontransferableperiodto, p_fiancialresource, p_newticker, p_subscriptionperiodstart, p_subscriptionperiodend, p_rightstransferingperiodstart, p_rightstransferingperiodend, p_debitdate, p_rightcode, p_rightisincode, p_handingoddshareprice, p_executionrateshare, p_executionrateright, p_type, p_en_eventtitle, p_en_eventdescription, p_en_sourceurl, p_en_note, p_en_organnameold, p_en_address, p_en_meetingtime, V_SYSDATE

        );
        P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

PROCEDURE proc_update
(
    p_caid IN ttdn_corporate_action.caid % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_totalvalueplan IN ttdn_corporate_action.totalvalueplan % TYPE,
     p_totalvalueapprove IN ttdn_corporate_action.totalvalueapprove % TYPE,
     p_currencycode IN ttdn_corporate_action.currencycode % TYPE,
     p_exerciserateplan IN ttdn_corporate_action.exerciserateplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_valuepershareapprove IN ttdn_corporate_action.valuepershareapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourcename IN ttdn_corporate_action.sourcename % TYPE,
     p_sourceapprove IN ttdn_corporate_action.sourceapprove % TYPE,
     p_valuesharenotapprove IN ttdn_corporate_action.valuesharenotapprove % TYPE,
     p_totalvaluenotapprove IN ttdn_corporate_action.totalvaluenotapprove % TYPE,
     p_exerciseratenotapprove IN ttdn_corporate_action.exerciseratenotapprove % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,
     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,
     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
    P_RESULT OUT NUMBER
)
IS
    V_SYSDATE DATE;
BEGIN
    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    UPDATE ttdn_corporate_action SET
        caid = p_caid,
        organcode = p_organcode,
        eventtitle = p_eventtitle,
        publicdate = p_publicdate,
        recorddate = p_recorddate,
        exrightdate = p_exrightdate,
        issuedate = p_issuedate,
        issueyear = p_issueyear,
        eventdescription = p_eventdescription,
        attachfile = p_attachfile,
        sourceurl = p_sourceurl,
        note = p_note,
        status = p_status,
        createdate = p_createdate,
        updatedate = p_updatedate,
        eventlistcode = p_eventlistcode,
        ratio = p_ratio,
        value = p_value,
        comgroupcodeprevious = p_comgroupcodeprevious,
        comgroupcodenew = p_comgroupcodenew,
        tickerold = p_tickerold,
        organnameold = p_organnameold,
        balancefixingdate = p_balancefixingdate,
        executionrate = p_executionrate,
        votingright = p_votingright,
        address = p_address,
        locationcode = p_locationcode,
        meetingtime = p_meetingtime,
        valuepershareplan = p_valuepershareplan,
        totalvalueplan = p_totalvalueplan,
        totalvalueapprove = p_totalvalueapprove,
        currencycode = p_currencycode,
        exerciserateplan = p_exerciserateplan,
        exerciserateapprove = p_exerciserateapprove,
        valuepershareapprove = p_valuepershareapprove,
        devidendyear = p_devidendyear,
        sourcename = p_sourcename,
        sourceapprove = p_sourceapprove,
        valuesharenotapprove = p_valuesharenotapprove,
        totalvaluenotapprove = p_totalvaluenotapprove,
        exerciseratenotapprove = p_exerciseratenotapprove,
        payoutdate = p_payoutdate,
        devidendstagecode = p_devidendstagecode,
        placefordeposited = p_placefordeposited,
        placeforundeposited = p_placeforundeposited,
        postpaytypecode = p_postpaytypecode,
        bondtypecode = p_bondtypecode,
        bondcode = p_bondcode,
        nodispath = p_nodispath,
        planvolumn = p_planvolumn,
        parvalue = p_parvalue,
        bondtermstagecode = p_bondtermstagecode,
        bondinterest = p_bondinterest,
        issue_volume = p_issue_volume,
        issue_price = p_issue_price,
        issue_totalvalue = p_issue_totalvalue,
        tranfer_rateplan = p_tranfer_rateplan,
        issue_statuscode = p_issue_statuscode,
        object = p_object,
        goal = p_goal,
        baliorgancode = p_baliorgancode,
        baliname = p_baliname,
        advisororgancode = p_advisororgancode,
        advisorname = p_advisorname,
        warrantycode = p_warrantycode,
        issuemethodcode = p_issuemethodcode,
        sharetypecode = p_sharetypecode,
        exerciseratio = p_exerciseratio,
        exerciseratioown = p_exerciseratioown,
        exerciseratioearn = p_exerciseratioearn,
        handingoddshare = p_handingoddshare,
        effectivedate = p_effectivedate,
        isstranfer = p_isstranfer,
        nontransferableperiod = p_nontransferableperiod,
        nontransferableperiodunitcode = p_nontransfpunitcode,
        nontransferableperiodfrom = p_nontransferableperiodfrom,
        listingdate = p_listingdate,
        nontransferableperiodto = p_nontransferableperiodto,
        fiancialresource = p_fiancialresource,
        newticker = p_newticker,
        subscriptionperiodstart = p_subscriptionperiodstart,
        subscriptionperiodend = p_subscriptionperiodend,
        rightstransferingperiodstart = p_rightstransferingperiodstart,
        rightstransferingperiodend = p_rightstransferingperiodend,
        debitdate = p_debitdate,
        rightcode = p_rightcode,
        rightisincode = p_rightisincode,
        handingoddshareprice = p_handingoddshareprice,
        executionrateshare = p_executionrateshare,
        executionrateright = p_executionrateright,
        type = p_type,
        en_eventtitle = p_en_eventtitle,
        en_eventdescription = p_en_eventdescription,
        en_sourceurl = p_en_sourceurl,
        en_note = p_en_note,
        en_organnameold = p_en_organnameold,
        en_address = p_en_address,
        en_meetingtime = p_en_meetingtime,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid;

        P_RESULT:=1;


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
    OPEN p_cursor FOR SELECT * from ttdn_corporate_action;
END;


PROCEDURE proc_getbyid
(
    p_caid IN ttdn_corporate_action.caid % TYPE,
    p_cursor out tcursor
)
IS
BEGIN
    OPEN P_CURSOR FOR SELECT * FROM TTDN_CORPORATE_ACTION WHERE caid = p_caid;
END;

---- X? lý luu vào b?ng TTDN_CORPORATE_ACTION
PROCEDURE proc_with_CashDividendPayout
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_valuepershareplan IN ttdn_corporate_action.valuepershareplan % TYPE,
     p_exerciserateapprove IN ttdn_corporate_action.exerciserateapprove % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_payoutdate IN ttdn_corporate_action.payoutdate % TYPE,
     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_placefordeposited IN ttdn_corporate_action.en_placefordeposited % TYPE,
     p_en_placeforundeposited IN ttdn_corporate_action.en_placeforundeposited % TYPE,
     P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_CORPORATE_ACTION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_corporate_action A WHERE A.caid= p_caid and A.type=p_type;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_corporate_action
        (
            caid,type, organcode, publicdate, valuepershareplan,exerciserateapprove,devidendyear,note,sourceurl,status,
            createdate,updatedate,recorddate,exrightdate,payoutdate,devidendstagecode,placefordeposited,placeforundeposited,
            en_sourceurl,en_note,en_placefordeposited,en_placeforundeposited, CREATED_DATE
        )
        VALUES
        (
            p_caid,p_type, p_organcode, p_publicdate, p_valuepershareplan,p_exerciserateapprove,p_devidendyear,p_note,p_sourceurl,p_status,
            p_createdate,p_updatedate,p_recorddate,p_exrightdate,p_payoutdate,p_devidendstagecode,p_placefordeposited,p_placeforundeposited,
            p_en_sourceurl,p_en_note,p_en_placefordeposited,p_en_placeforundeposited, V_SYSDATE

        );

    ELSE
       UPDATE ttdn_corporate_action SET
        type=p_type,
        organcode = p_organcode,
        publicdate = p_publicdate,
        valuepershareplan=p_valuepershareplan,
        exerciserateapprove=p_exerciserateapprove,
        devidendyear=p_devidendyear,
        note=p_note,
        sourceurl=p_sourceurl,
        status=p_status,
        createdate=p_createdate,
        updatedate=p_updatedate,
        recorddate=p_recorddate,
        exrightdate=p_exrightdate,
        payoutdate=p_payoutdate,
        devidendstagecode=p_devidendstagecode,
        placefordeposited=p_placefordeposited,
        placeforundeposited=p_placeforundeposited,
        en_sourceurl=p_en_sourceurl,
        en_note=p_en_note,
        en_placefordeposited=p_en_placefordeposited,
        en_placeforundeposited=p_en_placeforundeposited,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid and type=p_type;


    END IF;
     P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_EVENT
    (
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_eventtitle IN ttdn_corporate_action.eventtitle % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_eventdescription IN ttdn_corporate_action.eventdescription % TYPE,
     p_attachfile IN ttdn_corporate_action.attachfile % TYPE,
     p_eventlistcode IN ttdn_corporate_action.eventlistcode % TYPE,
     p_ratio IN ttdn_corporate_action.ratio % TYPE,
     p_value IN ttdn_corporate_action.value % TYPE,
     p_comgroupcodeprevious IN ttdn_corporate_action.comgroupcodeprevious % TYPE,
     p_comgroupcodenew IN ttdn_corporate_action.comgroupcodenew % TYPE,
     p_tickerold IN ttdn_corporate_action.tickerold % TYPE,
     p_organnameold IN ttdn_corporate_action.organnameold % TYPE,
     p_balancefixingdate IN ttdn_corporate_action.balancefixingdate % TYPE,
     p_executionrate IN ttdn_corporate_action.executionrate % TYPE,
     p_votingright IN ttdn_corporate_action.votingright % TYPE,
     p_address IN ttdn_corporate_action.address % TYPE,
     p_locationcode IN ttdn_corporate_action.locationcode % TYPE,
     p_meetingtime IN ttdn_corporate_action.meetingtime % TYPE,
     p_en_eventtitle IN ttdn_corporate_action.en_eventtitle % TYPE,
     p_en_eventdescription IN ttdn_corporate_action.en_eventdescription % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_organnameold IN ttdn_corporate_action.en_organnameold % TYPE,
     p_en_address IN ttdn_corporate_action.en_address % TYPE,
     p_en_meetingtime IN ttdn_corporate_action.en_meetingtime % TYPE,
     P_RESULT OUT NUMBER
    )IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_CORPORATE_ACTION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_corporate_action A WHERE A.caid= p_caid and A.type=p_type;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_corporate_action
        (
            caid,type, organcode, publicdate,sourceurl,note,status,
            createdate,updatedate,recorddate,exrightdate,eventtitle,
            issuedate,issueyear,eventdescription,attachfile,eventlistcode,
            ratio,value,comgroupcodeprevious,comgroupcodenew,tickerold,organnameold,
            balancefixingdate,executionrate,votingright,address,locationcode,meetingtime,
            en_eventtitle,en_eventdescription,en_sourceurl,en_note,en_organnameold,en_address,en_meetingtime, CREATED_DATE
        )
        VALUES
        (
            p_caid,p_type, p_organcode, p_publicdate, p_sourceurl,p_note,p_status,
            p_createdate,p_updatedate,p_recorddate,p_exrightdate,p_eventtitle,
            p_issuedate,p_issueyear,p_eventdescription,p_attachfile,p_eventlistcode,
            p_ratio,p_value,p_comgroupcodeprevious,p_comgroupcodenew,p_tickerold,p_organnameold,
            p_balancefixingdate,p_executionrate,p_votingright,p_address,p_locationcode,p_meetingtime,
            p_en_eventtitle,p_en_eventdescription,p_en_sourceurl,p_en_note,p_en_organnameold,p_en_address,p_en_meetingtime, V_SYSDATE

        );

    ELSE
       UPDATE ttdn_corporate_action SET
        type=p_type,
        organcode=p_organcode,
        publicdate=p_publicdate,
        sourceurl=p_sourceurl,
        note=p_note,
        status=p_status,
        createdate=p_createdate,
        updatedate=p_updatedate,
        recorddate=p_recorddate,
        exrightdate=p_exrightdate,
        eventtitle=p_eventtitle,
        issuedate=p_issuedate,
        issueyear=p_issueyear,
        eventdescription=p_eventdescription,
        attachfile=p_attachfile,
        eventlistcode=p_eventlistcode,
        ratio=p_ratio,
        value=p_value,
        comgroupcodeprevious=p_comgroupcodeprevious,
        comgroupcodenew=p_comgroupcodenew,
        tickerold=p_tickerold,
        organnameold=p_organnameold,
        balancefixingdate=p_balancefixingdate,
        executionrate=p_executionrate,
        votingright=p_votingright,
        address=p_address,
        locationcode=p_locationcode,
        meetingtime=p_meetingtime,
        en_eventtitle=p_en_eventtitle,
        en_eventdescription=p_en_eventdescription,
        en_sourceurl=p_en_sourceurl,
        en_note=p_en_note,
        en_organnameold=p_en_organnameold,
        en_address=p_en_address,
        en_meetingtime=p_en_meetingtime,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid and type=p_type;


    END IF;
     P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_BONDISSUE
    (
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_postpaytypecode IN ttdn_corporate_action.postpaytypecode % TYPE,
     p_bondtypecode IN ttdn_corporate_action.bondtypecode % TYPE,
     p_bondcode IN ttdn_corporate_action.bondcode % TYPE,
     p_nodispath IN ttdn_corporate_action.nodispath % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_parvalue IN ttdn_corporate_action.parvalue % TYPE,
     p_bondtermstagecode IN ttdn_corporate_action.bondtermstagecode % TYPE,
     p_bondinterest IN ttdn_corporate_action.bondinterest % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_tranfer_rateplan IN ttdn_corporate_action.tranfer_rateplan % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_object IN ttdn_corporate_action.object % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,
     p_baliorgancode IN ttdn_corporate_action.baliorgancode % TYPE,
     p_baliname IN ttdn_corporate_action.baliname % TYPE,
     p_advisororgancode IN ttdn_corporate_action.advisororgancode % TYPE,
     p_advisorname IN ttdn_corporate_action.advisorname % TYPE,
     p_warrantycode IN ttdn_corporate_action.warrantycode % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_goal IN ttdn_corporate_action.en_goal % TYPE,
     p_en_object IN ttdn_corporate_action.en_object % TYPE,
     P_RESULT OUT NUMBER
)IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_CORPORATE_ACTION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_corporate_action A WHERE A.caid= p_caid and A.type=p_type;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_corporate_action
        (
            caid,type, organcode, publicdate,devidendyear,sourceurl,note,status,createdate,updatedate,recorddate,
            exrightdate,issuedate,issueyear,postpaytypecode,bondtypecode,bondcode,nodispath,planvolumn,parvalue,
            bondtermstagecode,bondinterest,issue_volume,issue_price,issue_totalvalue,tranfer_rateplan,issue_statuscode,
            object,goal,baliorgancode,baliname,advisororgancode,advisorname,warrantycode,en_sourceurl,en_note,en_goal,en_object, CREATED_DATE
        )
        VALUES
        (
            p_caid,p_type, p_organcode, p_publicdate, p_devidendyear,p_sourceurl,p_note,p_status,p_createdate,p_updatedate,p_recorddate,
            p_exrightdate,p_issuedate,p_issueyear,p_postpaytypecode,p_bondtypecode,p_bondcode,p_nodispath,p_planvolumn,p_parvalue,
            p_bondtermstagecode,p_bondinterest,p_issue_volume,p_issue_price,p_issue_totalvalue,p_tranfer_rateplan,p_issue_statuscode,
            p_object,p_goal,p_baliorgancode,p_baliname,p_advisororgancode,p_advisorname,p_warrantycode,p_en_sourceurl,p_en_note,p_en_goal,p_en_object, V_SYSDATE

        );

    ELSE
       UPDATE ttdn_corporate_action SET
        type=p_type,
        organcode=p_organcode,
        publicdate=p_publicdate,
        devidendyear=p_devidendyear,
        sourceurl=p_sourceurl,
        note=p_note,
        status=p_status,
        createdate=p_createdate,
        updatedate=p_updatedate,
        recorddate=p_recorddate,
        exrightdate=p_exrightdate,
        issuedate=p_issuedate,
        issueyear=p_issueyear,
        postpaytypecode=p_postpaytypecode,
        bondtypecode=p_bondtypecode,
        bondcode=p_bondcode,
        nodispath=p_nodispath,
        planvolumn=p_planvolumn,
        parvalue=p_parvalue,
        bondtermstagecode=p_bondtermstagecode,
        bondinterest=p_bondinterest,
        issue_volume=p_issue_volume,
        issue_price=p_issue_price,
        issue_totalvalue=p_issue_totalvalue,
        tranfer_rateplan=p_tranfer_rateplan,
        issue_statuscode=p_issue_statuscode,
        object=p_object,
        goal=p_goal,
        baliorgancode=p_baliorgancode,
        baliname=p_baliname,
        advisororgancode=p_advisororgancode,
        advisorname=p_advisorname,
        warrantycode=p_warrantycode,
        en_sourceurl=p_en_sourceurl,
        en_note=p_en_note,
        en_goal=p_en_goal,
        en_object=p_en_object,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid and type=p_type;


    END IF;
     P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

    PROCEDURE proc_with_ShareIssue
(
     p_caid IN ttdn_corporate_action.caid % TYPE,
     p_type IN ttdn_corporate_action.type % TYPE,
     p_organcode IN ttdn_corporate_action.organcode % TYPE,
     p_publicdate IN ttdn_corporate_action.publicdate % TYPE,
     p_devidendyear IN ttdn_corporate_action.devidendyear % TYPE,
     p_sourceurl IN ttdn_corporate_action.sourceurl % TYPE,
     p_note IN ttdn_corporate_action.note % TYPE,
     p_status IN ttdn_corporate_action.status % TYPE,
     p_createdate IN ttdn_corporate_action.createdate % TYPE,
     p_updatedate IN ttdn_corporate_action.updatedate % TYPE,
     p_recorddate IN ttdn_corporate_action.recorddate % TYPE,
     p_exrightdate IN ttdn_corporate_action.exrightdate % TYPE,

     p_devidendstagecode IN ttdn_corporate_action.devidendstagecode % TYPE,
     p_placefordeposited IN ttdn_corporate_action.placefordeposited % TYPE,
     p_placeforundeposited IN ttdn_corporate_action.placeforundeposited % TYPE,
     p_issuedate IN ttdn_corporate_action.issuedate % TYPE,
     p_issueyear IN ttdn_corporate_action.issueyear % TYPE,
     p_planvolumn IN ttdn_corporate_action.planvolumn % TYPE,
     p_issue_volume IN ttdn_corporate_action.issue_volume % TYPE,
     p_issue_price IN ttdn_corporate_action.issue_price % TYPE,
     p_issue_totalvalue IN ttdn_corporate_action.issue_totalvalue % TYPE,
     p_issue_statuscode IN ttdn_corporate_action.issue_statuscode % TYPE,
     p_goal IN ttdn_corporate_action.goal % TYPE,

     p_issuemethodcode IN ttdn_corporate_action.issuemethodcode % TYPE,
     p_sharetypecode IN ttdn_corporate_action.sharetypecode % TYPE,
     p_exerciseratio IN ttdn_corporate_action.exerciseratio % TYPE,
     p_exerciseratioown IN ttdn_corporate_action.exerciseratioown % TYPE,
     p_exerciseratioearn IN ttdn_corporate_action.exerciseratioearn % TYPE,
     p_handingoddshare IN ttdn_corporate_action.handingoddshare % TYPE,
     p_effectivedate IN ttdn_corporate_action.effectivedate % TYPE,
     p_listingdate IN ttdn_corporate_action.listingdate % TYPE,

     p_isstranfer IN ttdn_corporate_action.isstranfer % TYPE,
     p_nontransferableperiod IN ttdn_corporate_action.nontransferableperiod % TYPE,
     p_nontransfpunitcode IN ttdn_corporate_action.nontransferableperiodunitcode % TYPE,
     p_nontransferableperiodfrom IN ttdn_corporate_action.nontransferableperiodfrom % TYPE,
     p_nontransferableperiodto IN ttdn_corporate_action.nontransferableperiodto % TYPE,
     p_fiancialresource IN ttdn_corporate_action.fiancialresource % TYPE,
     p_newticker IN ttdn_corporate_action.newticker % TYPE,

     p_subscriptionperiodstart IN ttdn_corporate_action.subscriptionperiodstart % TYPE,
     p_subscriptionperiodend IN ttdn_corporate_action.subscriptionperiodend % TYPE,
     p_rightstransferingperiodstart IN ttdn_corporate_action.rightstransferingperiodstart % TYPE,
     p_rightstransferingperiodend IN ttdn_corporate_action.rightstransferingperiodend % TYPE,
     p_debitdate IN ttdn_corporate_action.debitdate % TYPE,
     p_rightcode IN ttdn_corporate_action.rightcode % TYPE,
     p_rightisincode IN ttdn_corporate_action.rightisincode % TYPE,

     p_handingoddshareprice IN ttdn_corporate_action.handingoddshareprice % TYPE,
     p_executionrateshare IN ttdn_corporate_action.executionrateshare % TYPE,
     p_executionrateright IN ttdn_corporate_action.executionrateright % TYPE,
     p_en_sourceurl IN ttdn_corporate_action.en_sourceurl % TYPE,
     p_en_note IN ttdn_corporate_action.en_note % TYPE,
     p_en_goal IN ttdn_corporate_action.en_goal % TYPE,
     p_en_financialresource IN ttdn_corporate_action.en_financialresource % TYPE,
     p_en_handingoddshare IN ttdn_corporate_action.en_handingoddshare % TYPE,
     p_en_placefordeposited IN ttdn_corporate_action.en_placefordeposited % TYPE,
     p_en_placeforundeposited IN ttdn_corporate_action.en_placeforundeposited % TYPE,
     P_RESULT OUT NUMBER
)
IS
    -- v_id NUMBER;
    V_CHECKEXIST NUMBER DEFAULT 0;
    V_SYSDATE DATE;
BEGIN

    SELECT SYSDATE INTO V_SYSDATE FROM DUAL;
    --SELECT seq_TTDN_CORPORATE_ACTION.nextval INTO v_id FROM dual;
    SELECT COUNT(*) INTO V_CHECKEXIST FROM ttdn_corporate_action A WHERE A.caid= p_caid and A.type=p_type;
    IF V_CHECKEXIST=0 THEN
        INSERT INTO ttdn_corporate_action
        (
            caid,
            type,
            organcode,
            publicdate,
            devidendyear,
            sourceurl,
            note,
            status,
            createdate,
            updatedate,
            recorddate,
            exrightdate,
            devidendstagecode,
            placefordeposited,
            placeforundeposited,
            issuedate,
            issueyear,
            planvolumn,
            issue_volume,
            issue_price,
            issue_totalvalue,
            issue_statuscode,
            goal,
            issuemethodcode,
            sharetypecode,
            exerciseratio,
            exerciseratioown,
            exerciseratioearn,
            handingoddshare,
            effectivedate,
            listingdate,
            isstranfer,
            nontransferableperiod,
            nontransferableperiodunitcode,
            nontransferableperiodfrom,
            nontransferableperiodto,
            fiancialresource,
            newticker,
            subscriptionperiodstart,
            subscriptionperiodend,
            rightstransferingperiodstart,
            rightstransferingperiodend,
            debitdate,
            rightcode,
            rightisincode,
            handingoddshareprice,
            executionrateshare,
            executionrateright,
            en_sourceurl,
            en_note,
            en_goal,
            en_financialresource,
            en_handingoddshare,
            en_placefordeposited,
            en_placeforundeposited,
            CREATED_DATE

        )
        VALUES
        (
            p_caid,
            p_type,
            p_organcode,
            p_publicdate,
            p_devidendyear,
            p_sourceurl,
            p_note,
            p_status,
            p_createdate,
            p_updatedate,
            p_recorddate,
            p_exrightdate,
            p_devidendstagecode,
            p_placefordeposited,
            p_placeforundeposited,
            p_issuedate,
            p_issueyear,
            p_planvolumn,
            p_issue_volume,
            p_issue_price,
            p_issue_totalvalue,
            p_issue_statuscode,
            p_goal,
            p_issuemethodcode,
            p_sharetypecode,
            p_exerciseratio,
            p_exerciseratioown,
            p_exerciseratioearn,
            p_handingoddshare,
            p_effectivedate,
            p_listingdate,
            p_isstranfer,
            p_nontransferableperiod,
            p_nontransfpunitcode,
            p_nontransferableperiodfrom,
            p_nontransferableperiodto,
            p_fiancialresource,
            p_newticker,
            p_subscriptionperiodstart,
            p_subscriptionperiodend,
            p_rightstransferingperiodstart,
            p_rightstransferingperiodend,
            p_debitdate,
            p_rightcode,
            p_rightisincode,
            p_handingoddshareprice,
            p_executionrateshare,
            p_executionrateright,
            p_en_sourceurl,
            p_en_note,
            p_en_goal,
            p_en_financialresource,
            p_en_handingoddshare,
            p_en_placefordeposited,
            p_en_placeforundeposited,
            V_SYSDATE
        );

    ELSE
       UPDATE ttdn_corporate_action SET
        type=p_type,
        organcode=p_organcode,
        publicdate=p_publicdate,
        devidendyear=p_devidendyear,
        sourceurl=p_sourceurl,
        note=p_note,
        status=p_status,
        createdate=p_createdate,
        updatedate=p_updatedate,
        recorddate=p_recorddate,
        exrightdate=p_exrightdate,
        devidendstagecode=p_devidendstagecode,
        placefordeposited=p_placefordeposited,
        placeforundeposited=p_placeforundeposited,
        issuedate=p_issuedate,
        issueyear=p_issueyear,
        planvolumn=p_planvolumn,
        issue_volume=p_issue_volume,
        issue_price=p_issue_price,
        issue_totalvalue=p_issue_totalvalue,
        issue_statuscode=p_issue_statuscode,
        goal=p_goal,
        issuemethodcode=p_issuemethodcode,
        sharetypecode=p_sharetypecode,
        exerciseratio=p_exerciseratio,
        exerciseratioown=p_exerciseratioown,
        exerciseratioearn=p_exerciseratioearn,
        handingoddshare=p_handingoddshare,
        effectivedate=p_effectivedate,
        listingdate=p_listingdate,
        isstranfer=p_isstranfer,
        nontransferableperiod=p_nontransferableperiod,
        nontransferableperiodunitcode=p_nontransfpunitcode,
        nontransferableperiodfrom=p_nontransferableperiodfrom,
        nontransferableperiodto=p_nontransferableperiodto,
        fiancialresource=p_fiancialresource,
        newticker=p_newticker,
        subscriptionperiodstart=p_subscriptionperiodstart,
        subscriptionperiodend=p_subscriptionperiodend,
        rightstransferingperiodstart=p_rightstransferingperiodstart,
        rightstransferingperiodend=p_rightstransferingperiodend,
        debitdate=p_debitdate,
        rightcode= p_rightcode,
        rightisincode=p_rightisincode,
        handingoddshareprice=p_handingoddshareprice,
        executionrateshare=p_executionrateshare,
        executionrateright=p_executionrateright,
        en_sourceurl=p_en_sourceurl,
        en_note=p_en_note,
        en_goal=p_en_goal,
        en_financialresource=p_en_financialresource,
        en_handingoddshare=p_en_handingoddshare,
        en_placefordeposited=p_en_placefordeposited,
        en_placeforundeposited=p_en_placeforundeposited,
        MODIFIED_DATE = V_SYSDATE
        WHERE caid = p_caid and type=p_type;


    END IF;

     P_RESULT := 1;

    EXCEPTION WHEN OTHERS THEN
        P_RESULT := -1001;
        PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
    END;

   -- Enter further code below as specified in the Package spec.
END;
/
