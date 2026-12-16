CREATE OR REPLACE PACKAGE                   PKG_CA_EMAIL
  IS
-- Version: 04.20251117.01
-- Modified by: Hungnd
-- Modified date: 17.11.2025
-- Thêm proc: PROC_REPORT_PAYAMT cho job mail giao dịch thanh toán NPF.
-- Sửa thêm param: P_LOG_TRANID ghi log cho gd mail position
-- Task: https://qlda.navisoft.com.vn/browse/HDBDSB-2819
-- Task: https://qlda.navisoft.com.vn/browse/HDBDSB-2982
PROCEDURE PROC_MB21
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
);

 PROCEDURE PROC_MB22
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB23
(
 P_TRANID IN NUMBER,
 P_SOLE IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB23_BUYRIGHT
(
 P_TRANID IN NUMBER,
 P_SOLE IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB24
(
P_BUSDATE IN DATE,
 P_RETURN OUT NUMBER
);

 PROCEDURE PROC_MB25
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);
 PROCEDURE PROC_MB26
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);
 PROCEDURE PROC_MB27
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);
 PROCEDURE PROC_MB28
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);
 PROCEDURE PROC_MB29
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB30
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB31
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB32
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB33
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);

  PROCEDURE PROC_MB34
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
);
PROCEDURE PROC_MB35
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_CHANGE_PASSWORD_SUCCESSFUL

(
 P_EMAIL IN VARCHAR2,
 P_FULLNAME IN VARCHAR2,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_USER_INFO

(
 P_EMAIL IN VARCHAR2,
 P_USERNAME IN VARCHAR2,
 P_PASSWORD IN VARCHAR2,
 P_FULLNAME IN VARCHAR2,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_EMAIL_VSD

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_REPORT_POSITION
(
    P_AFACCTID IN NUMBER,
    P_DATE IN VARCHAR2,
    P_LINKBC IN VARCHAR2,
    P_LOG_TRANID IN NUMBER,
    P_RETURN OUT NUMBER
);

PROCEDURE PROC_REPORT_POSITION_CKNY

(
 P_AFACCTID IN NUMBER,
 P_DATE IN VARCHAR2,
 P_LINKBC IN VARCHAR2,
 P_RETURN OUT NUMBER
);

PROCEDURE PROC_MB21_CANCEL(
    P_CAID IN NUMBER,
    P_RETURN OUT NUMBER
);

PROCEDURE PROC_REPORT_PAYAMT

(

 /*P_DATE IN VARCHAR2,
 P_LINKBC IN VARCHAR2,*/
 P_RETURN OUT NUMBER
);

END;
/

CREATE OR REPLACE PACKAGE BODY PKG_CA_EMAIL
IS

PROCEDURE PROC_MB21
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_TRANSACTIONTYPE VARCHAR2(200);
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);

V_REPORTDATE VARCHAR2(100);
V_ACTIONDATE VARCHAR2(100);
V_EXPIRE_DATE VARCHAR2(100);
V_TRFFROMDATE VARCHAR2(100);
V_TRFTODATE VARCHAR2(100);
V_REGDUEDATE VARCHAR2(100);
V_PAYMENTDUEDATE VARCHAR2(100);

V_CHECKV1 number;
V_CHECKV2 number;
V_CHECKV3 number;
V_SQL varchar2(500);

V_IS_SENT_EMAIL_EVENT varchar2(1);
BEGIN
P_RETURN := 0;
SELECT NVL(IS_SENT_EMAIL_EVENT, 'N') IS_SENT_EMAIL_EVENT INTO V_IS_SENT_EMAIL_EVENT FROM CAMAST WHERE CAID = P_CAID AND DELETED = 0;
SELECT count(0) into V_CHECKV1  from (select count(s.afacctid) from ts_email_customer s where s.tranid = P_CAID group by s.afacctid);
 select count(0) into V_CHECKV2 from v_distributeview_mb21 s where s.caid = P_CAID;

  SELECT count(0) into V_CHECKV3 FROM v_distributeview_mb21 V
                WHERE v.caid = P_CAID and v.AFACCTID in (select s.afacctid from ts_email_customer s where s.tranid = P_CAID);


IF( V_CHECKV2 >= V_CHECKV1 AND V_CHECKV3 = 0 AND V_IS_SENT_EMAIL_EVENT = 'Y') then
         FOR VC IN (SELECT T.*,ma.MARKET_CODE FROM v_distributeview_mb21 T
         inner join securities sec on sec.secid = t.secid
        inner join markets ma on ma.MARKET_ID = sec.MARKETID
        WHERE T.caid = P_CAID  and ma.MARKET_CODE != 'OTC' )
        --WHERE T.caid = P_CAID  AND t.catype not in (05) and ma.MARKET_CODE != 'OTC' ) --Bỏ điều kiện ko gửi mail đối với quyền 05
        /* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
        /*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
        LOOP

          V_EMAIL_CONTENT := '<!DOCTYPE html>
          <html lang="en">
          <head>
          <meta charset="UTF-8">
            <title>MB21.QĐ-GDTC70.Thông báo đợt thực hiện quyền</title>
            <style>
                * {
                    box-sizing: border-box;
                    margin: 0;
                    font-size: 16px;
                }


                body {
                    font-size: 14px;
                    color: #000;
                }

                .container {
                    max-width: 1440px;
                    margin-left: auto;
                    margin-right: auto;
                    padding: 10px;
                }

                table {
                    width: 100%;
                    border-collapse: collapse;
                }

                td {
                    border: 1px solid #000;
                    padding: 10px;
                }

                .table-dash td {
                    border:none;
                }

                .table-title {
                    background-color: #00B541;
                    font-weight: bold;
                }


                .text-label {
                    display: block;
                }
                .text-sub {
                    font-style: italic;
                    font-size: 14px;
                }
                .title {
                    font-size: 20px;
                    color: #000;
                }

                .title-sub {
                    font-style: italic;
                    font-size: 18px;
                    color: #000;
                }



                .overflow-hidden {
                    overflow: hidden;
                }

                .italic {
                    font-style: italic;
                }

                .text_backgr{
                    background:  #d6d6c2;
                }

                .block {
                    display: block;
                }

                .bold {
                    font-weight: bold;
                }

                .text-right {
                    text-align: right;
                }

                .text-center {
                    text-align: center;
                }

                .right {
                    float: right;
                    margin: 10px 0;
                }

                .left {
                    float: left;
                    margin: 10px 0;
                    width: 50%;
                }

                .w-50 {
                    width: 50%;
                }
                .HDB-header-date{
                    padding-top: 20px; text-align: right
                }
                .margin_Range{
                    margin: 10px 0;
                }
                .vp_notes{
                    margin: 0 -25px;
                    border: solid 2px green;
                    background: #d6d6c2;
                }
                .vp_notes > div{
                    padding: 10px 10px;
                }
                .vp_notes > div > div > strong,i {
                    font-size: 12px;
                }

            </style>
        </head>
        <body>
            <div class="container" style="margin: 0px 80px;">
                <div class="HDB-header">
                    <div class="overflow-hidden" style="margin-bottom: 5px">
                        <div class="left">
                            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                        </div>
                        <div class="right">
                            <span class="block text-right"><b>Hội sở chính/ Headquarters</b></span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                        </div>
                    </div>
                    <hr>
                    <div class="HDB-header-date">
                       <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
                   </div>
                </div>
                <div class="HDB-title">
                    <div>
                        <div style="display: block;margin: 10px;text-align: center;">
                            <h1 class="title" style="margin-top: 20px">THÔNG BÁO ĐỢT THỰC HIỆN QUYỀN</h1>
                            <span class="title-sub">CORPORATE EVENT ANNOUNCEMENT</span>
                        </div>
                    </div>
                    <div style="margin-left: 50px;">
                        <p >Kính gửi Quý khách hàng,</p>
                        <p class="italic">Dear Mr/Mrs,</p>
                    </div>
                </div>
                <div class="margin_Range">
                    <span >HDBank xin trân trọng thông báo thông tin về đợt thực hiện quyền liên quan đến danh mục đầu tư Quý khách hàng nắm giữ, chi tiết như sau:</span>
                    <br>
                    <span class="italic">HDBank is pleased to announce the corporate event which related to the portfolio holdings with details as below: </span>
                </div>
                <div class="HDB-content">
                <div>';
        IF (VC.catype = '01' OR VC.catype = '13' OR( VC.catype = '09' AND VC.iorp = 'I')) THEN
          IF VC.catype = '01' OR VC.catype = '13' THEN
            V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
          ELSE
            V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate (per share/bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '10' OR VC.catype = '11')) THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Exercise ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian thực hiện:</span>
                                        <span class="text-sub">Meeting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Địa điểm thực hiện:</span>
                                        <span class="text-sub">Meeting place:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                        <span class="text-sub">Instruction deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.notes||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
            V_EXPIRE_DATE := TO_CHAR(VC.expire_date,'DD/MM/YYYY');
            V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thanh toán:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_EXPIRE_DATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực thanh toán:</span>
                                        <span class="text-sub">Actual payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '06' OR VC.catype = '07') THEN
         V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
         V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
         V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
         V_REGDUEDATE := TO_CHAR(VC.regduedate,'DD/MM/YYYY');
         V_PAYMENTDUEDATE := TO_CHAR(VC.paymentduedate,'DD/MM/YYYY');
         V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');

          IF VC.catype = '06' THEN
            V_SUBSERCURITIESID := VC.symbol;
          ELSE
            V_SUBSERCURITIESID := VC.symbol_ref;
          END IF;
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          IF VC.transfer = 'N' THEN
            V_TRANFER := 'Không được chuyển nhượng';
            V_TRANFERDL := 'Không được chuyển nhượng';
          ELSE
            V_TRANFER := 'Từ ngày/From '||V_TRFFROMDATE||'  đến ngày/ to '||V_TRFTODATE;
            V_TRANFERDL := V_TRFTODATE;
          END IF;


           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã quyền mua:</span>
                                        <span class="text-sub">Right code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN quyền mua:</span>
                                        <span class="text-sub">Right’s ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isinright||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">Subscription Securities ID:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right distribution ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Right exercise ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị </span>
                                         <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit </span>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá phát hành:</span>
                                        <span class="text-sub">Subscription price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right transfer period:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right transfer:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Right subscription period:</span>
                                    </td>
                                    <td>Từ ngày/From<span class="text_backgr">'||V_TRFFROMDATE||'</span>  đến ngày/ to<span class="text_backgr">.'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right subscription:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                        <span class="text-sub">Debit date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_PAYMENTDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH).
                                            Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '02' OR VC.catype = '03') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá thực hiện hoán đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>
                                 </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá chuyển đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration period:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRFTODATE||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                        <span class="text-sub">Conversion date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                        <span class="text-sub">Cash amount per bond:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (***) Convertible bonds are non-transferrable.
                                        </strong>
                                        <br>
                                        <i>
                                            (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '05') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá thực hiện hoán đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = 12) THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Instruction deadline for registration:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype in (15,16,17,18,19,20)) THEN
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hiệu lực:</span>
                                        <span class="text-sub">Effective date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(vc.effective_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.content||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        </div>
                        <p>Trân trọng!</p>
                        <br>
                        <i>Thanks and Best regards!</i>
                        <br><br>
                </div>
            </div>
        </body>';

          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
          || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
           f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
          V_EMAIL_TITLE :=  'CORPORATE EVENT ANNOUNCEMENT_' || VC.symbol || '_' || VC.catypename_eng;

          FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
          LOOP
             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
              VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_CAID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB21',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.AFACCTID) ;
          END LOOP;
        END LOOP;
end if;

if(V_CHECKV1 < V_CHECKV2 and V_CHECKV1 > 0 AND V_IS_SENT_EMAIL_EVENT = 'Y') then
        FOR VC IN (SELECT v.*,ma.MARKET_CODE FROM v_distributeview_mb21 V
                inner join securities sec on sec.secid = v.secid
                inner join markets ma on ma.MARKET_ID = sec.MARKETID
                WHERE v.caid = P_CAID and ma.MARKET_CODE != 'OTC' and v.AFACCTID not in (select s.afacctid from ts_email_customer s where s.tranid = P_CAID) /*AND v.catype not in (05)*/) --Bỏ điều kiện ko lấy quyền 05
        /* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
        /*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
        LOOP

          V_EMAIL_CONTENT := '<!DOCTYPE html>
          <html lang="en">
          <head>
          <meta charset="UTF-8">
            <title>MB21.QĐ-GDTC70.Thông báo đợt thực hiện quyền</title>
            <style>
                * {
                    box-sizing: border-box;
                    margin: 0;
                    font-size: 16px;
                }


                body {
                    font-size: 14px;
                    color: #000;
                }

                .container {
                    max-width: 1440px;
                    margin-left: auto;
                    margin-right: auto;
                    padding: 10px;
                }

                table {
                    width: 100%;
                    border-collapse: collapse;
                }

                td {
                    border: 1px solid #000;
                    padding: 10px;
                }

                .table-dash td {
                    border:none;
                }

                .table-title {
                    background-color: #00B541;
                    font-weight: bold;
                }


                .text-label {
                    display: block;
                }
                .text-sub {
                    font-style: italic;
                    font-size: 14px;
                }
                .title {
                    font-size: 20px;
                    color: #000;
                }

                .title-sub {
                    font-style: italic;
                    font-size: 18px;
                    color: #000;
                }



                .overflow-hidden {
                    overflow: hidden;
                }

                .italic {
                    font-style: italic;
                }

                .text_backgr{
                    background:  #d6d6c2;
                }

                .block {
                    display: block;
                }

                .bold {
                    font-weight: bold;
                }

                .text-right {
                    text-align: right;
                }

                .text-center {
                    text-align: center;
                }

                .right {
                    float: right;
                    margin: 10px 0;
                }

                .left {
                    float: left;
                    margin: 10px 0;
                    width: 50%;
                }

                .w-50 {
                    width: 50%;
                }
                .HDB-header-date{
                    padding-top: 20px; text-align: right
                }
                .margin_Range{
                    margin: 10px 0;
                }
                .vp_notes{
                    margin: 0 -25px;
                    border: solid 2px green;
                    background: #d6d6c2;
                }
                .vp_notes > div{
                    padding: 10px 10px;
                }
                .vp_notes > div > div > strong,i {
                    font-size: 12px;
                }

            </style>
        </head>
        <body>
            <div class="container" style="margin: 0px 80px;">
                <div class="HDB-header">
                    <div class="overflow-hidden" style="margin-bottom: 5px">
                        <div class="left">
                            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                        </div>
                        <div class="right">
                            <span class="block text-right"><b>Hội sở chính/ Headquarters</b></span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                        </div>
                    </div>
                    <hr>
                    <div class="HDB-header-date">
                       <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
                   </div>
                </div>
                <div class="HDB-title">
                    <div>
                        <div style="display: block;margin: 10px;text-align: center;">
                            <h1 class="title" style="margin-top: 20px">THÔNG BÁO ĐỢT THỰC HIỆN QUYỀN</h1>
                            <span class="title-sub">CORPORATE EVENT ANNOUNCEMENT</span>
                        </div>
                    </div>
                    <div style="margin-left: 50px;">
                        <p >Kính gửi Quý khách hàng,</p>
                        <p class="italic">Dear Mr/Mrs,</p>
                    </div>
                </div>
                <div class="margin_Range">
                    <span >HDBank xin trân trọng thông báo thông tin về đợt thực hiện quyền liên quan đến danh mục đầu tư Quý khách hàng nắm giữ, chi tiết như sau:</span>
                    <br>
                    <span class="italic">HDBank is pleased to announce the corporate event which related to the portfolio holdings with details as below: </span>
                </div>
                <div class="HDB-content">
                <div>';
        IF (VC.catype = '01' OR VC.catype = '13'OR( VC.catype = '09' AND VC.iorp = 'I')) THEN
          IF VC.catype = '01' OR VC.catype = '13' THEN
            V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
          ELSE
            V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate (per share/bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '10' OR VC.catype = '11')) THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Exercise ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian thực hiện:</span>
                                        <span class="text-sub">Meeting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Địa điểm thực hiện:</span>
                                        <span class="text-sub">Meeting place:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                        <span class="text-sub">Instruction deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.notes||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
            V_EXPIRE_DATE := TO_CHAR(VC.expire_date,'DD/MM/YYYY');
            V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thanh toán:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_EXPIRE_DATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực thanh toán:</span>
                                        <span class="text-sub">Actual payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '06' OR VC.catype = '07') THEN
         V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
         V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
         V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
         V_REGDUEDATE := TO_CHAR(VC.regduedate,'DD/MM/YYYY');
         V_PAYMENTDUEDATE := TO_CHAR(VC.paymentduedate,'DD/MM/YYYY');
         V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');

          IF VC.catype = '06' THEN
            V_SUBSERCURITIESID := VC.symbol;
          ELSE
            V_SUBSERCURITIESID := VC.symbol_ref;
          END IF;
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          IF VC.transfer = 'N' THEN
            V_TRANFER := 'Không được chuyển nhượng';
            V_TRANFERDL := 'Không được chuyển nhượng';
          ELSE
            V_TRANFER := 'Từ ngày/From '||V_TRFFROMDATE||'  đến ngày/ to '||V_TRFTODATE;
            V_TRANFERDL := V_TRFTODATE;
          END IF;


           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã quyền mua:</span>
                                        <span class="text-sub">Right code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN quyền mua:</span>
                                        <span class="text-sub">Right’s ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isinright||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">Subscription Securities ID:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right distribution ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Right exercise ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị </span>
                                         <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit </span>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá phát hành:</span>
                                        <span class="text-sub">Subscription price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right transfer period:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right transfer:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Right subscription period:</span>
                                    </td>
                                    <td>Từ ngày/From<span class="text_backgr">'||V_TRFFROMDATE||'</span>  đến ngày/ to<span class="text_backgr">.'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right subscription:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                        <span class="text-sub">Debit date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_PAYMENTDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH).
                                            Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '02' OR VC.catype = '03') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá thực hiện hoán đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>
                                 </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá chuyển đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration period:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRFTODATE||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                        <span class="text-sub">Conversion date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                        <span class="text-sub">Cash amount per bond:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (***) Convertible bonds are non-transferrable.
                                        </strong>
                                        <br>
                                        <i>
                                            (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;

        IF (VC.catype = '05') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá thực hiện hoán đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = 12) THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Instruction deadline for registration:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype in (15,16,17,18,19,20)) THEN
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hiệu lực:</span>
                                        <span class="text-sub">Effective date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(vc.effective_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.content||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        </div>
                        <p>Trân trọng!</p>
                        <br>
                        <i>Thanks and Best regards!</i>
                        <br>
                        <br>
                </div>
            </div>
        </body>';

          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
          || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
           f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
          V_EMAIL_TITLE :=  'CORPORATE EVENT ANNOUNCEMENT_' || VC.symbol || '_' || VC.catypename_eng;
          PKG_LOG.LOGMSG(' CA_EMAIL_MB21: ' || P_CAID||', vc.email = '||vc.email);
          FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
          LOOP
            PKG_LOG.LOGMSG(' CA_EMAIL_MB21: INSERT TS_EMAIL_CUSTOMER');
             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
              VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_CAID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB21',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.AFACCTID) ;
          END LOOP;
        END LOOP;
end if;
commit;

   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;


PROCEDURE PROC_MB22
(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);
V_VADD VARCHAR2(100);
V_VSDCAID VARCHAR2(10);
V_IS_SENT_EMAIL_EVENT varchar2(1);
V_CAMAST_STATUS VARCHAR2(10);

BEGIN
P_RETURN := 0;
pkg_log.LOGMSG('PROC_MB22: P_CAID = ' || P_CAID);
--HIEUDT SUA YC NHUNG: NẾU VSDCAID > 0 không gửi mail
 select c.VSDCAID , STATUS INTO V_VSDCAID, V_CAMAST_STATUS from camast c where c.caid = P_CAID;
 IF LENGTH(V_VSDCAID) > 0 AND V_CAMAST_STATUS NOT IN ('02', '03', '06', '09') THEN
    RETURN;
 END IF;

--LINHPH_Nếu IS_SENT_EMAIL_EVENT = N thì không cần sửa mail
SELECT NVL(IS_SENT_EMAIL_EVENT, 'N') IS_SENT_EMAIL_EVENT INTO V_IS_SENT_EMAIL_EVENT FROM CAMAST WHERE CAID = P_CAID AND DELETED = 0;
pkg_log.LOGMSG('PROC_MB22: IS_SENT_EMAIL_EVENT = ' || V_IS_SENT_EMAIL_EVENT);
IF V_IS_SENT_EMAIL_EVENT = 'Y' THEN
    FOR VC IN (
    SELECT T.*,ma.MARKET_CODE FROM v_distributeview_mb22 T
    inner join securities sec on sec.secid = t.secid
    inner join markets ma on ma.MARKET_ID = sec.MARKETID
    WHERE T.caid = P_CAID AND ma.MARKET_CODE != 'OTC'
--WHERE T.caid = P_CAID  AND t.catype not in (05) and ma.MARKET_CODE != 'OTC' ) --Bỏ điều kiện ko gửi mail đối với quyền 05

    )
    LOOP

      V_EMAIL_CONTENT := '<!DOCTYPE html>
      <html lang="en">
      <head>
      <meta charset="UTF-8">
        <title>MB22.QĐ-GDTC70.Thông báo sửa đổi đợt thực hiện quyền_revised</title>
        <style>
            * {
                box-sizing: border-box;
                margin: 0;
                font-size: 16px;
            }


            body {
                font-size: 14px;
                color: #000;
            }

            .container {
                max-width: 1440px;
                margin-left: auto;
                margin-right: auto;
                padding: 10px;
            }

            table {
                width: 100%;
                border-collapse: collapse;
            }

            td {
                border: 1px solid #000;
                padding: 10px;
            }

            .table-dash td {
                border:none;
            }

            .table-title {
                background-color: #00B541;
                font-weight: bold;
            }


            .text-label {
                display: block;
            }
            .text-sub {
                font-style: italic;
                font-size: 14px;
            }
            .title {
                font-size: 20px;
                color: #000;
            }

            .title-sub {
                font-style: italic;
                font-size: 18px;
                color: #000;
            }



            .overflow-hidden {
                overflow: hidden;
            }

            .italic {
                font-style: italic;
            }

            .text_backgr{
                background:  #d6d6c2;
            }

            .block {
                display: block;
            }

            .bold {
                font-weight: bold;
            }

            .text-right {
                text-align: right;
            }

            .text-center {
                text-align: center;
            }

            .right {
                float: right;
                margin: 10px 0;
            }

            .left {
                float: left;
                margin: 10px 0;
            }

            .w-50 {
                width: 50%;
            }
            .HDB-header-date{
                padding-top: 20px; text-align: right
            }
            .margin_Range{
                margin: 10px 0;
            }
            .vp_notes{
                margin: 0 -25px;
                border: solid 2px green;
                background: #d6d6c2;
            }
            .vp_notes > div{
                padding: 10px 10px;
            }
            .vp_notes > div > div > strong,i {
                font-size: 12px;
            }
        </style>
    </head>
    <body>
        <div class="container" style="margin: 0px 80px;">
            <div class="HDB-header">
                <div class="overflow-hidden" style="margin-bottom: 5px">
                    <div class="left">
                        <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 270px;">
                    </div>
                    <div class="right">
                        <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                        <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                    </div>
                </div>
                <hr>
                <div class="HDB-header-date">
                   <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
                </div>
            </div>
            <div class="HDB-title">
                <div>
                    <div style="display: block;margin: 10px;text-align: center;">
                        <h1 class="title" style="margin-top: 20px">THÔNG BÁO SỬA ĐỔI ĐỢT THỰC HIỆN QUYỀN</h1>
                        <span class="title-sub">CORPORATE EVENT AMENDMENT</span>
                    </div>
                </div>
                <div style="margin-left: 50px;">
                    <p >Kính gửi Quý khách hàng,</p>
                    <p class="italic">Dear Mr/Mrs,</p>
                </div>
            </div>
            <div class="margin_Range">
                <span class="bold">HDBank xin trân trọng thông báo về việc sửa đổi thông tin đợt thực hiện quyền liên quan đến danh mục đầu tư Quý khách hàng nắm giữ, chi tiết như sau:</span>
                <br>
                <span class="italic">HDBank is pleased to notice the amendment of the announced corporate event with details as below: </span>
            </div>
            <div class="HDB-content">
            <div>';

    pkg_log.logmsg('PROC_MB22_catype_' || VC.catype);
    IF (VC.catype = '01' OR VC.catype = '13' OR (VC.catype = '09' AND VC.iorp = 'I')) THEN
        IF VC.catype = '01' OR VC.catype = '13' THEN
            V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
        ELSE
            V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
        END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ thực hiện:</span>
                                    <span class="text-sub">Payment rate (per share/bond):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán:</span>
                                    <span class="text-sub">Payment date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>

                        </table>
                        <br>';
    END IF;
    IF ((VC.catype = '10' OR VC.catype = '11')) THEN
         V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ thực hiện:</span>
                                    <span class="text-sub">Exercise ratio:</span>
                                </td>
                                <td>1/1</td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Thời gian thực hiện:</span>
                                    <span class="text-sub">Meeting date:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Địa điểm thực hiện:</span>
                                    <span class="text-sub">Meeting place:</span>
                                </td>
                                <td><span class="text_backgr">'||vc.EXECUTIONVENUE||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                    <span class="text-sub">Instruction deadline:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                    <span class="text-sub">Content:</span>
                                </td>
                                <td><span class="text_backgr">'||vc.notes||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>';
    END IF;
    IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
       V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ thanh toán:</span>
                                    <span class="text-sub">Payment rate (per bond):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đáo hạn:</span>
                                    <span class="text-sub">Maturity date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.expire_date, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thực thanh toán:</span>
                                    <span class="text-sub">Actual payment date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>';
    END IF;
    IF (VC.catype = '06' OR VC.catype = '07') THEN
        IF VC.catype = '06' THEN
            V_SUBSERCURITIESID := VC.symbol;
        ELSE
            V_SUBSERCURITIESID := VC.symbol_ref;
        END IF;
        IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
        ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
        END IF;
        IF VC.transfer = 'N' THEN
            V_TRANFER := 'Không được chuyển nhượng';
            V_TRANFERDL := 'Không được chuyển nhượng';
        ELSE
            V_TRANFER := 'Từ ngày/From '||TO_CHAR(VC.trffromdate, 'DD/MM/YYYY')||'  đến ngày/ to '||TO_CHAR(VC.trftodate, 'DD/MM/YYYY');
            V_TRANFERDL := TO_CHAR(VC.trftodate, 'DD/MM/YYYY');
        END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã quyền mua:</span>
                                    <span class="text-sub">Right code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN quyền mua:</span>
                                    <span class="text-sub">Right’s ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isinright||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                    <span class="text-sub">Subscription Securities ID:</span>
                                </td>
                                <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                    <span class="text-sub">Right distribution ratio:</span>
                                </td>
                                <td>1/1</td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ thực hiện:</span>
                                    <span class="text-sub">Right exercise ratio:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                    <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                    <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Giá phát hành:</span>
                                    <span class="text-sub">Subscription price (per share):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                    <span class="text-sub">Right transfer period:</span>
                                </td>
                                <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                    <span class="text-sub">Instruction deadline for right transfer:</span>
                                </td>
                                <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                    <span class="text-sub">Right subscription period:</span>
                                </td>
                                <td>Từ ngày/From<span class="text_backgr">'||TO_CHAR(VC.trffromdate, 'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.regduedate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                    <span class="text-sub">Instruction deadline for right subscription:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.regduedate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                    <span class="text-sub">Debit date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.paymentduedate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                    <span class="text-sub">Expected payment date (*):</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.::</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>
                        <div class="vp_notes">
                            <div>
                                <div>
                                    <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                </div>
                                <div class="margin_Range">
                                    <strong>
                                        (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH).
                                        Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                    </strong>
                                    <br>
                                    <i>
                                        (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                    </i>
                                </div>
                                <div>
                                    <strong>
                                        (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                    </strong>
                                    <br>
                                    <i>
                                        (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                    </i>
                                </div>
                            </div>
                        </div>
                        <br>';
    END IF;
    IF (VC.catype = '02' OR VC.catype = '03') THEN
        IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
        ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
        END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ thực hiện:</span>
                                    <span class="text-sub">Payment rate:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                    <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                    <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                    <span class="text-sub">Expected payment date (*):</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.::</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>
                        <div class="vp_notes">
                            <div>
                                <div>
                                    <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                </div>
                                <br>
                                <div>
                                    <strong>
                                        (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                    </strong>
                                    <br>
                                    <i>
                                        (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                    </i>
                                </div>
                            </div>
                        </div>
                        <br>';
    END IF;
    IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
        IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
        ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
        END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                    <span class="text-sub">New Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN nhận quyền:</span>
                                    <span class="text-sub">New ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ hoán đổi:</span>
                                    <span class="text-sub">Conversion ratio:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                    <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                    <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Giá thực hiện hoán đổi:</span>
                                    <span class="text-sub">Conversion price (per share):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||VC.coprice||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày hủy niêm yết:</span>
                                    <span class="text-sub">Effective delisting date:</span>
                                </td>
                                <td><span class="text_backgr"></span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                    <span class="text-sub">Last trading date on Stock exchange:</span>
                                </td>
                                <td><span class="text_backgr"></span></td>
                            </tr>

                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                    <span class="text-sub">Expected payment date (*):</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.::</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>
                        <div class="vp_notes">
                            <div>
                                <div>
                                    <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                </div>
                                <br>
                                <div>
                                    <strong>
                                        (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                    </strong>
                                    <br>
                                    <i>
                                        (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                    </i>
                                </div>
                            </div>
                        </div>
                        <br>';
    END IF;
    IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
        IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
        ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
        END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                    <span class="text-sub">New Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN nhận quyền:</span>
                                    <span class="text-sub">New ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ hoán đổi:</span>
                                    <span class="text-sub">Conversion ratio:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                    <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                    <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Giá chuyển đổi:</span>
                                    <span class="text-sub">Conversion price (per share):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||VC.coprice||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                    <span class="text-sub">Conversion registration period:</span>
                                </td>
                                <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                    <span class="text-sub">Conversion registration deadline:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.trftodate, 'DD/MM/YYYY')||'</span></td>
                            </tr>

                            <tr>
                                <td>
                                    <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                    <span class="text-sub">Conversion date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.::</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                    <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                    <span class="text-sub">Expected payment date (*):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                    <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán:</span>
                                    <span class="text-sub">Payment date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                    <span class="text-sub">Cash amount per bond:</span>
                                </td>
                                <td>VND <span class="text_backgr">'||VC.exprice||'</span></td>
                            </tr>
                        </table>
                        <br>
                        <div class="vp_notes">
                            <div>
                                <div>
                                    <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                </div>
                                <div class="margin_Range">
                                    <strong>
                                        (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                    </strong>
                                    <br>
                                    <i>
                                        (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                    </i>
                                </div>
                                <div class="margin_Range">
                                    <strong>
                                        (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                    </strong>
                                    <br>
                                    <i>
                                        (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                    </i>
                                </div>
                                <div>
                                    <strong>
                                        (***) Convertible bonds are non-transferrable.
                                    </strong>
                                    <br>
                                    <i>
                                        (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                    </i>
                                </div>
                            </div>
                        </div>
                        <br>';
    END IF;
    IF (VC.catype = '05') THEN
      IF VC.retail = 'N' THEN
        V_SHARE := 'hủy bỏ';
        V_SHAREEN := 'dropped';
      ELSE
        V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
        V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
      END IF;
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        <table>
                            <tr>
                                <td class="w-50">
                                    <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                    <span class="text-sub">Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                    <span class="text-sub">ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                    <span class="text-sub">New Securities code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã ISIN nhận quyền:</span>
                                    <span class="text-sub">New ISIN code:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                    <span class="text-sub">Record date:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Loại quyền:</span>
                                    <span class="text-sub">Event type:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.catypename||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã đợt thực hiện quyền:</span>
                                    <span class="text-sub">Event Ref No.:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.caid||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tỷ lệ hoán đổi:</span>
                                    <span class="text-sub">Conversion ratio:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                    <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                </td>

                            </tr>
                            <tr>
                                <td colspan="2">
                                    <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                    <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                </td>

                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Giá thực hiện hoán đổi:</span>
                                    <span class="text-sub">Conversion price (per share):</span>
                                </td>
                                <td>VND <span class="text_backgr">'||VC.coprice||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày hủy niêm yết:</span>
                                    <span class="text-sub">Effective delisting date:</span>
                                </td>
                                <td><span class="text_backgr"></span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                    <span class="text-sub">Last trading date on Stock exchange:</span>
                                </td>
                                <td><span class="text_backgr"></span></td>
                            </tr>

                            <tr>
                                <td>
                                    <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                    <span class="text-sub">Expected payment date (*):</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Mã Khách hàng:</span>
                                    <span class="text-sub">CIF:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.cifno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Tên Khách hàng:</span>
                                    <span class="text-sub">Customer name:</span>
                                </td>
                                <td><span class="text_backgr">'||VC.fullname||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số tài khoản lưu ký:</span>
                                    <span class="text-sub">Securities Depository Account No.::</span>
                                </td>
                                <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                    <span class="text-sub">Current holding:</span>
                                </td>
                                <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                            </tr>
                        </table>
                        <br>
                        <div class="vp_notes">
                            <div>
                                <div>
                                    <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                </div>
                                <br>
                                <div>
                                    <strong>
                                        (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                    </strong>
                                    <br>
                                    <i>
                                        (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                    </i>
                                </div>
                            </div>
                        </div>
                        <br>';
    END IF;
    IF (VC.catype = 12) THEN
                 V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                                <table>
                                    <tr>
                                        <td class="w-50">
                                            <span class="text-label">Mã chứng khoán:</span>
                                            <span class="text-sub">Securities code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã ISIN:</span>
                                            <span class="text-sub">ISIN code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                            <span class="text-sub">Record date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Loại quyền:</span>
                                            <span class="text-sub">Event type:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã đợt thực hiện quyền:</span>
                                            <span class="text-sub">Event Ref No.:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.caid||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Tỷ lệ thực hiện:</span>
                                            <span class="text-sub">Execution rate:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Giá mua lại:</span>
                                            <span class="text-sub">Payment rate (per bond):</span>
                                        </td>
                                        <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày đáo hạn:</span>
                                            <span class="text-sub">Maturity date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                            <span class="text-sub">Payment date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                    </tr>

                                    <tr>
                                        <td>
                                            <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                            <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                        </td>
                                        <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                            <span class="text-sub">Instruction deadline for registration:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã Khách hàng:</span>
                                            <span class="text-sub">CIF:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Tên Khách hàng:</span>
                                            <span class="text-sub">Customer name:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số tài khoản lưu ký:</span>
                                            <span class="text-sub">Securities Depository Account No.::</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                            <span class="text-sub">Current holding:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                    </tr>
                                </table>
                                <br>';
            END IF;
            IF (VC.catype in (15,16,17,18,19,20)) THEN
                 V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                                <table>
                                    <tr>
                                        <td class="w-50">
                                            <span class="text-label">Mã chứng khoán:</span>
                                            <span class="text-sub">Securities code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã ISIN:</span>
                                            <span class="text-sub">ISIN code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Loại quyền:</span>
                                            <span class="text-sub">Event type:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã đợt thực hiện quyền:</span>
                                            <span class="text-sub">Event Ref No.:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.caid||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày hiệu lực:</span>
                                            <span class="text-sub">Effective date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(vc.effective_date,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Nội dung:</span>
                                            <span class="text-sub">Content:</span>
                                        </td>
                                        <td><span class="text_backgr">'||vc.content||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã Khách hàng:</span>
                                            <span class="text-sub">CIF:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Tên Khách hàng:</span>
                                            <span class="text-sub">Customer name:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số tài khoản lưu ký:</span>
                                            <span class="text-sub">Securities Depository Account No.::</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                            <span class="text-sub">Current holding:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                    </tr>
                                </table>
                                <br>';
            END IF;
            IF (VC.catype = '14') THEN
                V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                                <table>
                                    <tr>
                                        <td class="w-50">
                                            <span class="text-label">Mã chứng khoán:</span>
                                            <span class="text-sub">Securities code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã ISIN:</span>
                                            <span class="text-sub">ISIN code:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                            <span class="text-sub">Record date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Loại quyền:</span>
                                            <span class="text-sub">Event type:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã đợt thực hiện quyền:</span>
                                            <span class="text-sub">Event Ref No.:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.caid||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                            <span class="text-sub">Conversion ratio:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Ngày thanh toán:</span>
                                            <span class="text-sub">Payment date:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Mã Khách hàng:</span>
                                            <span class="text-sub">CIF:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Tên Khách hàng:</span>
                                            <span class="text-sub">Customer name:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số tài khoản lưu ký:</span>
                                            <span class="text-sub">Securities Depository Account No.:</span>
                                        </td>
                                        <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                            <span class="text-sub">Current holding:</span>
                                        </td>
                                        <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                    </tr>

                                </table>
                                <br>';
            END IF;
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    </div>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
            </div>
        </div>
    </body>';

        /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
        /* V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
        || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
        f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
        V_EMAIL_TITLE :=  'CORPORATE EVENT AMENDMENT_' || VC.symbol || '_' || VC.catypename_eng;
        FOR EMAIL IN (SELECT
            REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
            FROM DUAL
            CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
        LOOP
            pkg_log.LOGMSG('PROC_MB22: INSERT INTO TS_EMAIL_CUSTOMER');
            INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
            VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, VC.caid, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB22',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
        END LOOP;
    END LOOP;
    PKG_LOG.LOGMSG('PROC_MB22: V_RETURN = ' || P_RETURN);
END IF;

   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;


PROCEDURE PROC_MB23
(
 P_TRANID IN NUMBER,
 P_SOLE IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);
V_CAS_QTTY VARCHAR2(100);
V_CAS_AMT VARCHAR2(100);
V_TLTXCD VARCHAR2(100);
V_CAS_DUETYE VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);
V_ACTIONDATE VARCHAR2(100);
V_EXPIRE_DATE VARCHAR2(100);
V_TRFFROMDATE VARCHAR2(100);
V_TRFTODATE VARCHAR2(100);
V_REGDUEDATE VARCHAR2(100);
V_PAYMENTDUEDATE VARCHAR2(100);
V_SUB_TENGOCTRAIPHIEU VARCHAR(100);
TYPE tcursor IS REF CURSOR;
p_cursor tcursor;
record_cursor tcursor;
V_SQL VARCHAR2(500);
V_IS_SENT_EMAIL_EVENT varchar2(1);
V_CAID VARCHAR2(100);

BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

--LINHPH_Nếu IS_SENT_EMAIL_EVENT = N thì sẽ bỏ qua không gửi mail
SELECT CAID INTO V_CAID FROM CATRAN WHERE TRANID = P_TRANID AND DELETED = 0;
SELECT NVL(IS_SENT_EMAIL_EVENT, 'N') IS_SENT_EMAIL_EVENT INTO V_IS_SENT_EMAIL_EVENT FROM CAMAST WHERE CAID = V_CAID AND DELETED = 0;
IF V_IS_SENT_EMAIL_EVENT = 'N' THEN
    RETURN;
 END IF;

    pkg_log.LOGmsg('PROC_MB23_' ||P_TRANID );
    if (P_SOLE <= 0) then
     FOR VC IN ( SELECT v.*,T.tranid,T.tltxcd,ma.MARKET_CODE,T.amount As T_AMOUNT,T.TAXAMT AS T_TAXAMT,T.quantity AS T_QUANTITY ,sec.PARVALUE As SEC_PARVALUE FROM V_CA_DISTRIBUTE_EMAIL V
      left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
      inner join securities sec on sec.secid = v.secid
      inner join markets ma on ma.MARKET_ID = sec.MARKETID
      WHERE T.tranid = P_TRANID  AND v.catype not in (05,06,07,15,16,17,18,19,20) and ma.MARKET_CODE != 'OTC')
     loop

        V_EMAIL_CONTENT := '<!DOCTYPE html>
        <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB23.QĐ-GDTC70.Thông báo chốt danh sách THQ</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||' '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'  '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO CHỐT DANH SÁCH CỔ ĐÔNG THỰC HIỆN QUYỀN</h1>
                    <span class="title-sub">CORPORATE EVENT ENTITLEMENT ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span class="bold">HDBank xin trân trọng thông báo tới Quý khách hàng thông tin tại ngày chốt danh sách cổ đông để thực hiện quyền, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform the entitlement details of the event as below:</span>
        </div>
        <div class="HDB-content">
        <div>';
IF (VC.catype = '01' or vc.catype = '13' OR( VC.catype = '09' AND VC.iorp = 'I')) THEN
  IF VC.catype = '01' or vc.catype = '13' THEN
    V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
  ELSE
    V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
  V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate (per share/bond):</span>
                            </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '10' OR VC.catype = '11')) THEN
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Exercise ratio:</span>
                            </td>
                            <td>1/1</td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian thực hiện:</span>
                                <span class="text-sub">Meeting date:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Địa điểm thực hiện:</span>
                                <span class="text-sub">Meeting place:</span>
                            </td>
                            <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                <span class="text-sub">Instruction deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                <span class="text-sub">Content:</span>
                            </td>
                            <td><span class="text_backgr">'||vc.notes||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán có quyền biểu quyết:</span>
                                <span class="text-sub">No. of voting rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
    V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
    V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EXPIRE_DATE := TO_CHAR(VC.expire_date,'DD/MM/YYYY');
    IF (VC.cas_amt - VC.bond_interest) > 0 THEN
        V_SUB_TENGOCTRAIPHIEU := VC.cas_amt - VC.bond_interest;
    ELSE
        V_SUB_TENGOCTRAIPHIEU := 0;
    END IF;

   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thanh toán:</span>
                                <span class="text-sub">Payment rate (per bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_EXPIRE_DATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực thanh toán:</span>
                                <span class="text-sub">Actual payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                <span class="text-sub">Total principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_SUB_TENGOCTRAIPHIEU, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest - VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Total cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF (VC.catype = '02' OR VC.catype = '03') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;

   V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of resultant shares:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.cas_qtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá thực hiện hoán đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.amt_fix + VC.retailamt_fix), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
  V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
  V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá chuyển đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration period:</span>
                            </td>
                            <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRFTODATE||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                <span class="text-sub">Conversion date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                <span class="text-sub">Cash amount per bond:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Total cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.car_reportqtty * VC.exprice), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                </strong>
                                <br>
                                <i>
                                    (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                </i>
                            </div>
                            <div>
                                <strong>
                                    (***) Convertible bonds are non-transferrable.
                                </strong>
                                <br>
                                <i>
                                    (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                </i>
                            </div>
                        </div>
                    <br>';
END IF;
IF (VC.catype = '05') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá thực hiện hoán đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.amt_fix + VC.retailamt_fix), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = 12) THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Instruction deadline for registration:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                        <span class="text-sub">Total principal amount:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.T_AMOUNT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                        <span class="text-sub">Interest amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.T_AMOUNT - (vc.T_QUANTITY * vc.sec_parvalue)), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế khấu trừ:</span>
                                        <span class="text-sub">Tax amount withheld:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.T_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Interest amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.T_AMOUNT - (VC.T_QUANTITY * vc.SEC_parvalue) - vc.T_taxamt, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền dự kiến được nhận:</span>
                                        <span class="text-sub">Total cash amount to be paid:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.T_AMOUNT - vc.T_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền dự kiến được nhận:</span>
                                        <span class="text-sub">Cash amount to be paid:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
        FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
          LOOP
         V_EMAIL_TITLE :=  'CORPORATE EVENT ENTITLEMENT ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
             VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB23',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
          end loop;



     END loop;
  else
     FOR VC IN (
select t.tranid,t.TLTXCD,s.CAID,s.CANAME,s.STATUS,s.SECID,s.SYMBOL,s.ISINCODE,s.REFSECID,s.SYMBOL_REF,s.ISINCODE_REF,s.CATYPE,
s.CATYPENAME,s.CATYPENAME_ENG,s.IORP,s.REPORTDATE,s.PARVALUE,s.ACTIONDATE,s.AFACCTID,s.AFACCTNO,s.CASHACCOUNT,s.FULLNAME,s.QTTY,s.IDCARDNO,
s.ADDRESS,s.ROUNDTYPE,s.ROUNDUORD,s.R_LEFT,s.R_RIGHT,s.S_LEFT,s.S_RIGHT,s.RETAIL,s.RIGHTRATE,s.RIGHTQTTY_FIX,s.RETAILAMT_FIX,s.REPORTQTTY,
s.NEW_QTTY_FIX,s.AMT_FIX,s.BOND_INTEREST,s.RTOSRATE,s.RTOCRATE,s.EXPRICE,s.AFLEVEL,s.CIFTYPE,s.BRID,s.EXSYMBOL,s.ISINRIGHT,s.ROPARVALUE,
s.TRFFROMDATE,s.TRFTODATE,s.TRANSFER,s.REGDUEDATE,s.PAYMENTDUEDATE,s.EXECUTIONTIME,s.executionvenue,s.deadline_submission,s.notes,s.COPRICE,s.CONVERTCATYPE,s.CIFNO,s.INTRATE,s.ISSUEDATE,s.EXPIRE_DATE,s.CAS_TAXAMT,
c.CAS_QTTY,s.CAS_DUETYPE,s.CAS_AMT,s.buyback_price,s.DELISTING_DATE,s.LASTTRADINGDATE_STOCKEXCHANGE,
s.TAXRATE,s.CAR_REPORTQTTY,s.EMAIL,s.SECTYPE,s.ISSUERNAME
 from v_ca_distribute_email s
  inner join v_ca_distribute_email c ON s.caid = c.caid and  s.AFACCTNO = c.AFACCTNO
  left join catran t on s.caid = t.caid AND s.afacctno = t.afacctno
  inner join securities sec on sec.secid = s.secid
  inner join markets ma on ma.MARKET_ID = sec.MARKETID
   where s.CAS_DUETYPE = 'RC' AND c.CAS_DUETYPE = 'SD' and t.tranid = P_TRANID
   AND  ma.MARKET_CODE != 'OTC' AND s.catype not in (05,06,07,15,16,17,18,19,20)
     )
     loop
     V_EMAIL_CONTENT := '<!DOCTYPE html>
     <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB23.QĐ-GDTC70.Thông báo chốt danh sách THQ</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||' '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||' '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO CHỐT DANH SÁCH CỔ ĐÔNG THỰC HIỆN QUYỀN</h1>
                    <span class="title-sub">CORPORATE EVENT ENTITLEMENT ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span class="bold">HDBank xin trân trọng thông báo tới Quý khách hàng thông tin tại ngày chốt danh sách cổ đông để thực hiện quyền, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform the entitlement details of the event as below:</span>
        </div>
        <div class="HDB-content">
        <div>';
IF (VC.catype = '01' or vc.catype = '13' OR( VC.catype = '09' AND VC.iorp = 'I')) THEN
  IF VC.catype = '01' or vc.catype = '13' THEN
    V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
  ELSE
    V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
  V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate (per share/bond):</span>
                            </td>
                                <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '10' OR VC.catype = '11')) THEN
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Exercise ratio:</span>
                            </td>
                            <td>1/1</td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian thực hiện:</span>
                                <span class="text-sub">Meeting date:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Địa điểm thực hiện:</span>
                                <span class="text-sub">Meeting place:</span>
                            </td>
                            <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                <span class="text-sub">Instruction deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                <span class="text-sub">Content:</span>
                            </td>
                            <td><span class="text_backgr">'||vc.notes||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán có quyền biểu quyết:</span>
                                <span class="text-sub">No. of voting rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
    V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
    V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EXPIRE_DATE := TO_CHAR(VC.expire_date,'DD/MM/YYYY');
    IF (VC.cas_amt - VC.bond_interest) > 0 THEN
        V_SUB_TENGOCTRAIPHIEU := VC.cas_amt - VC.bond_interest;
    ELSE
        V_SUB_TENGOCTRAIPHIEU := 0;
    END IF;

   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thanh toán:</span>
                                <span class="text-sub">Payment rate (per bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_EXPIRE_DATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực thanh toán:</span>
                                <span class="text-sub">Actual payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                <span class="text-sub">Total principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_SUB_TENGOCTRAIPHIEU, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest - VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Total cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF (VC.catype = '07') THEN
 V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
 V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
 V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
 V_REGDUEDATE := TO_CHAR(VC.regduedate,'DD/MM/YYYY');
 V_PAYMENTDUEDATE := TO_CHAR(VC.paymentduedate,'DD/MM/YYYY');
  V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');

  V_SUBSERCURITIESID := VC.symbol_ref;
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  IF VC.transfer = 'N' THEN
    V_TRANFER := 'Không được chuyển nhượng';
    V_TRANFERDL := 'Không được chuyển nhượng';
  ELSE
    V_TRANFER := 'Từ ngày/From '||V_TRFFROMDATE||'  đến ngày/ to '||V_TRFTODATE;
    V_TRANFERDL := V_TRFTODATE;
  END IF;
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rightrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá phát hành:</span>
                                <span class="text-sub">Subscription price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right transfer period:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right transfer:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Right subscription period:</span>
                            </td>
                           <td>Từ ngày/From<span class="text_backgr">'||V_TRFFROMDATE||'</span>  đến ngày/ to<span class="text_backgr">.'||V_REGDUEDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right subscription:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REGDUEDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Debit date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_PAYMENTDUEDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được mua: </span>
                                <span class="text-sub">No. of new shares to purchase:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến phải nộp (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.new_qtty_fix * VC.roparvalue), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                            <div>
                                <strong>
                                    (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                </strong>
                                <br>
                                <i>
                                    (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '02' OR VC.catype = '03') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;

   V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of resultant shares:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.cas_qtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá thực hiện hoán đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount to be paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.amt_fix + VC.retailamt_fix), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
  V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
  V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
  V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
   V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá chuyển đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration period:</span>
                            </td>
                            <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRFTODATE||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                <span class="text-sub">Conversion date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                <span class="text-sub">Cash amount per bond:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Total cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.car_reportqtty * VC.exprice), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                </strong>
                                <br>
                                <i>
                                    (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                </i>
                            </div>
                            <div>
                                <strong>
                                    (***) Convertible bonds are non-transferrable.
                                </strong>
                                <br>
                                <i>
                                    (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                </i>
                            </div>
                        </div>
                    <br>';
END IF;
IF (VC.catype = 12) THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Instruction deadline for registration:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                        <span class="text-sub">Total principal amount:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                        <span class="text-sub">Interest amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.CAS_AMT - (vc.CAS_QTTY * vc.parvalue)), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế khấu trừ:</span>
                                        <span class="text-sub">Tax amount withheld:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Interest amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - (VC.cas_qtty * vc.parvalue) - vc.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền dự kiến được nhận:</span>
                                        <span class="text-sub">Total cash amount to be paid:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - vc.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td> <span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền dự kiến được nhận:</span>
                                        <span class="text-sub">Cash amount to be paid:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

        FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
              LOOP
             V_EMAIL_TITLE :=  'CORPORATE EVENT ENTITLEMENT ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
                 INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
                 VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB23',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
              end loop;

  end loop;
end if;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB23_BUYRIGHT
(
 P_TRANID IN NUMBER,
 P_SOLE IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_COUNT NUMBER;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);
V_PHONE VARCHAR2(50);
V_IDCARDDATE VARCHAR2(50);
V_IDCARDISSUER VARCHAR2(200);
V_TYPECLD VARCHAR2(50);
V_IS_SENT_EMAIL_EVENT varchar2(1);
V_CAID VARCHAR2(100);

BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

--LINHPH_Nếu IS_SENT_EMAIL_EVENT = N thì sẽ bỏ qua không gửi mail
SELECT CAID INTO V_CAID FROM CATRAN WHERE TRANID = P_TRANID AND DELETED = 0;
SELECT NVL(IS_SENT_EMAIL_EVENT, 'N') IS_SENT_EMAIL_EVENT INTO V_IS_SENT_EMAIL_EVENT FROM CAMAST WHERE CAID = V_CAID AND DELETED = 0;
IF V_IS_SENT_EMAIL_EVENT = 'N' THEN
    RETURN;
 END IF;

    pkg_log.LOGmsg('PROC_MB23_' ||P_TRANID );
    if (P_SOLE <= 0) then
     FOR VC IN ( SELECT v.*,T.tranid,T.tltxcd,ma.MARKET_CODE,T.amount As T_AMOUNT,T.TAXAMT AS T_TAXAMT,T.quantity AS T_QUANTITY ,sec.PARVALUE As SEC_PARVALUE FROM V_CA_DISTRIBUTE_EMAIL V
      left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
      inner join securities sec on sec.secid = v.secid
      inner join markets ma on ma.MARKET_ID = sec.MARKETID
      WHERE T.tranid = P_TRANID  AND v.catype in (06,07) and ma.MARKET_CODE != 'OTC')
     loop
        SELECT PHONE, TO_CHAR(IDCARDDATE, 'DD/MM/YYYY'), IDCARDISSUER INTO V_PHONE, V_IDCARDDATE, V_IDCARDISSUER FROM CFMAST A WHERE A.CIFNO = VC.CIFNO;
        SELECT A.VN_CDCONTENT INTO V_TYPECLD FROM ALLCODE A INNER JOIN SECURITIES S ON S.TYPE = A.CDVAL WHERE A.CDTYPE ='SECURITIES' AND A.CDNAME='TYPECLD' AND S.SECID = VC.SECID;

        V_EMAIL_CONTENT := '<!DOCTYPE html>
        <html lang="vi">
          <head>
            <meta charset="UTF-8" />
            <meta name="viewport" content="width=device-width, initial-scale=1.0" />
            <style>
              ul {
                list-style-type: none; /* Bỏ dấu chấm */
                padding-left: 0px;
                margin-top: 0px;
              }
              li.indent {
                padding-left: 40px;
              }
              p.indent {
                padding-left: 40px;
                margin-top: 0px;
                margin-bottom: 0px;
              }
              p.baby_text {
                margin-top: 0px;
                margin-bottom: 0px;
              }
            </style>
            <title>Thông Báo Về Việc Sở Hữu Quyền Mua Chứng Khoán</title>
          </head>
          <body>
            <p
              style="
                text-align: center;
                font-style: italic;
                font-size: 14px;
                padding-top: 40px;
              "
            >
              (Ban hành kèm theo Quy chế thực hiện quyền cho người sở hữu chứng khoán)
            </p>
            <p style="text-align: right; font-size: 14px">
              <strong>Mẫu 17/THQ</strong>
            </p>
            <table style="width: 100%">
              <tr>
                <td style="vertical-align: top; text-align: left; width: 50%">
                  <p
                    style="
                      margin: 0px;
                      font-size: 15px;
                      text-align: center;
                      font-weight: bold;
                    "
                  >
                    NGÂN HÀNG TMCP PHÁT TRIỂN THÀNH PHỐ HỒ CHÍ MINH
                  </p>
                  <p style="margin: 0px; font-size: 15px; text-align: left">
                    25Bis Nguyễn Thị Minh Khai, Phường Bến Nghé, Quận 1, Thành phố Hồ
                    Chí Minh
                  </p>
                  <p
                    style="
                      margin: 0px;
                      font-size: 15px;
                      text-align: left;
                      padding-top: 3px;
                    "
                  >
                    ĐT:  028 73038768 | Fax: 028 62915893
                  </p>
                </td>
                <td style="vertical-align: top; text-align: right; width: 50%">
                  <p style="margin: 0px; font-size: 14px">
                    <strong>CỘNG HOÀ XÃ HỘI CHỦ NGHĨA VIỆT NAM</strong>
                  </p>
                  <br />
                  <strong
                    style="
                      border-bottom: 1px solid black;
                      padding-bottom: 3px;
                      margin-right: 40px;
                    "
                    >Độc lập - Tự do - Hạnh phúc</strong
                  ><br />
                  <br />
                </td>
              </tr>
            </table>
            <p
              style="
                text-align: right;
                font-style: italic;
                font-size: 15px;
                margin-right: 40px;
                margin-top: 0px;
              "
            >
              TP Hồ Chí Minh, ngày ' ||TO_CHAR(SYSDATE, 'DD')|| ' tháng ' ||TO_CHAR(SYSDATE, 'MM')|| ' năm ' ||TO_CHAR(SYSDATE, 'YYYY')|| '
            </p>
            <h3 style="text-align: center; margin-bottom: 0px">THÔNG BÁO</h3>
            <h4 style="text-align: center; margin-top: 0px">
              Về việc sở hữu quyền mua chứng khoán
            </h4>

            <p style="text-align: center"><strong>Kính gửi: Quý khách '||VC.fullname||'</strong></p>

            <p style="text-align: center; padding-left: 40px; margin-bottom: 0px">
              Căn cứ vào danh sách phân bổ quyền của VSDC về thực hiện quyền mua
            </p>
            <p style="margin-top: 0px; margin-bottom: 0px">chứng khoán;</p>

            <ul>
              <li class="indent">Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh xác nhận:</li>
              <li class="indent">Tên khách hàng: '||VC.fullname||'</li>
              <li class="indent">Địa chỉ: '||VC.address||'</li>
              <li class="indent">Điện thoại: '||V_PHONE||'</li>
              <li class="indent">Số ĐKSH: '||VC.idcardno||' Ngày cấp: '||V_IDCARDDATE||' Nơi cấp: '||V_IDCARDISSUER||'</li>
              <li class="indent">Số tài khoản: '||VC.afacctno||' Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh</li>
              <li class="indent">Đã sở hữu quyền mua chứng khoán sau:</li>
              <li class="indent">Tên chứng khoán: '||VC.ISSUERNAME||'</li>
              <li class="indent">Mã chứng khoán: '||VC.SYMBOL||'</li>
              <li class="indent">Loại chứng khoán sở hữu: '||V_TYPECLD||'</li>
              <li class="indent">Tỷ lệ phân bổ quyền: '||VC.rightrate||'</li>
              <li class="indent">Số lượng chứng khoán sở hữu: '||VC.CAR_REPORTQTTY||' </li>
              <li class="indent">Số lượng quyền mua chứng khoán sở hữu: '||VC.NEW_QTTY_FIX||'</li>
            </ul>

            <p style="margin-left: 40px; margin-bottom: 0px">
              Số lượng quyền mua này có hiệu lực kể từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến ngày '||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||' và đây là
            </p>
            <p style="margin-top: 0px">
              căn cứ để người sở hữu có thể chuyển nhượng quyền mua và đặt mua chứng
              khoán phát hành thêm:
            </p>

            <ul>
              <li>
                <p class="indent"><strong>1.Chuyển nhượng quyền mua:</strong></p>
                <p class="indent">
                  Người sở hữu có thể làm thủ tục chuyển nhượng số lượng quyền mua
                </p>
                <p class="baby_text">
                  chứng khoán trên tại Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trong thời gian từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến
                  ngày '||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'
                </p>
              </li>
              <li>
                <p class="indent" style="margin-top: 20px">
                  <strong>2.Đặt mua và nộp tiền mua chứng khoán:</strong>
                </p>
                <p class="indent">
                  Người sở hữu có thể làm thủ tục đặt mua và nộp tiền mua chứng khoán
                </p>
                <p class="baby_text">
                  trên tại Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trong thời gian từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến ngày '||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'
                </p>
              </li>
              <li>
                <p class="indent">Giá đặt mua: '||TO_CHAR(VC.ROPARVALUE, 'fm999G999G999G999G999')||'</p>
              </li>
            </ul>

            <p style="margin: 0px; text-align: justify">
              Phương thức: Đăng ký THQ mua trực tuyến hoặc đăng ký trực tiếp tại Bộ phận
              Lưu ký Chứng khoán HDBank.
            </p>
            <p style="margin: 0px; text-align: justify">
              Nếu Quý khách hàng có bất kỳ thắc mắc, xin vui lòng liên hệ với Bộ phận
              Lưu ký Chứng khoán qua Số điện thoại (028) 73038768 hoặc gửi Email về địa
              chỉ <a href="">LKCK@hdbank.com.vn</a> để được hỗ trợ.
            </p>
            <p style="margin: 0px; text-align: justify">
              Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trân trọng thông báo.
            </p>
            <p style="text-align: right; margin-bottom: 0px; padding-right: 50px">
              <strong>ĐẠI DIỆN HDBANK</strong>
            </p>
            <p
              style="
                text-align: right;
                padding-right: 40px;
                margin-top: 0px;
                padding-bottom: 100px;
              "
            >
              (chữ ký, họ tên, đóng dấu)
            </p>
          </body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
        FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
          LOOP
         V_EMAIL_TITLE :=  'CORPORATE EVENT ENTITLEMENT ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
             VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB23',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
          end loop;



     END loop;
  else
     FOR VC IN (
        select t.tranid,t.TLTXCD,s.CAID,s.CANAME,s.STATUS,s.SECID,s.SYMBOL,s.ISINCODE,s.REFSECID,s.SYMBOL_REF,s.ISINCODE_REF,s.CATYPE,
        s.CATYPENAME,s.CATYPENAME_ENG,s.IORP,s.REPORTDATE,s.PARVALUE,s.ACTIONDATE,s.AFACCTID,s.AFACCTNO,s.CASHACCOUNT,s.FULLNAME,s.QTTY,s.IDCARDNO,
        s.ADDRESS,s.ROUNDTYPE,s.ROUNDUORD,s.R_LEFT,s.R_RIGHT,s.S_LEFT,s.S_RIGHT,s.RETAIL,s.RIGHTRATE,s.RIGHTQTTY_FIX,s.RETAILAMT_FIX,s.REPORTQTTY,
        s.NEW_QTTY_FIX,s.AMT_FIX,s.BOND_INTEREST,s.RTOSRATE,s.RTOCRATE,s.EXPRICE,s.AFLEVEL,s.CIFTYPE,s.BRID,s.EXSYMBOL,s.ISINRIGHT,s.ROPARVALUE,
        s.TRFFROMDATE,s.TRFTODATE,s.TRANSFER,s.REGDUEDATE,s.PAYMENTDUEDATE,s.EXECUTIONTIME,s.executionvenue,s.deadline_submission,s.notes,s.COPRICE,s.CONVERTCATYPE,s.CIFNO,s.INTRATE,s.ISSUEDATE,s.EXPIRE_DATE,s.CAS_TAXAMT,
        c.CAS_QTTY,s.CAS_DUETYPE,s.CAS_AMT,s.buyback_price,s.DELISTING_DATE,s.LASTTRADINGDATE_STOCKEXCHANGE,
        s.TAXRATE,s.CAR_REPORTQTTY,s.EMAIL,s.SECTYPE,s.ISSUERNAME
        from v_ca_distribute_email s
        inner join v_ca_distribute_email c ON s.caid = c.caid and  s.AFACCTNO = c.AFACCTNO
        left join catran t on s.caid = t.caid AND s.afacctno = t.afacctno
        inner join securities sec on sec.secid = s.secid
        inner join markets ma on ma.MARKET_ID = sec.MARKETID
        where s.CAS_DUETYPE = 'RC' AND c.CAS_DUETYPE = 'SD' and t.tranid = P_TRANID
        AND  ma.MARKET_CODE != 'OTC' AND s.catype in (06,07)
     )
     loop
     V_EMAIL_CONTENT := '<!DOCTYPE html>
        <html lang="vi">
          <head>
            <meta charset="UTF-8" />
            <meta name="viewport" content="width=device-width, initial-scale=1.0" />
            <style>
              ul {
                list-style-type: none; /* Bỏ dấu chấm */
                padding-left: 0px;
                margin-top: 0px;
              }
              li.indent {
                padding-left: 40px;
              }
              p.indent {
                padding-left: 40px;
                margin-top: 0px;
                margin-bottom: 0px;
              }
              p.baby_text {
                margin-top: 0px;
                margin-bottom: 0px;
              }
            </style>
            <title>Thông Báo Về Việc Sở Hữu Quyền Mua Chứng Khoán</title>
          </head>
          <body>
            <p
              style="
                text-align: center;
                font-style: italic;
                font-size: 14px;
                padding-top: 40px;
              "
            >
              (Ban hành kèm theo Quy chế thực hiện quyền cho người sở hữu chứng khoán)
            </p>
            <p style="text-align: right; font-size: 14px">
              <strong>Mẫu 17/THQ</strong>
            </p>
            <table style="width: 100%">
              <tr>
                <td style="vertical-align: top; text-align: left; width: 50%">
                  <p
                    style="
                      margin: 0px;
                      font-size: 15px;
                      text-align: center;
                      font-weight: bold;
                    "
                  >
                    NGÂN HÀNG TMCP PHÁT TRIỂN THÀNH PHỐ HỒ CHÍ MINH
                  </p>
                  <p style="margin: 0px; font-size: 15px; text-align: left">
                    25Bis Nguyễn Thị Minh Khai, Phường Bến Nghé, Quận 1, Thành phố Hồ
                    Chí Minh
                  </p>
                  <p
                    style="
                      margin: 0px;
                      font-size: 15px;
                      text-align: left;
                      padding-top: 3px;
                    "
                  >
                    ĐT: 028 73038768 | Fax: 028 62915893
                  </p>
                </td>
                <td style="vertical-align: top; text-align: right; width: 50%">
                  <p style="margin: 0px; font-size: 14px">
                    <strong>CỘNG HOÀ XÃ HỘI CHỦ NGHĨA VIỆT NAM</strong>
                  </p>
                  <br />
                  <strong
                    style="
                      border-bottom: 1px solid black;
                      padding-bottom: 3px;
                      margin-right: 40px;
                    "
                    >Độc lập - Tự do - Hạnh phúc</strong
                  ><br />
                  <br />
                </td>
              </tr>
            </table>
            <p
              style="
                text-align: right;
                font-style: italic;
                font-size: 15px;
                margin-right: 40px;
                margin-top: 0px;
              "
            >
              TP Hồ Chí Minh, ngày' ||TO_CHAR(SYSDATE, 'DD')|| ' tháng' ||TO_CHAR(SYSDATE, 'DD')|| ' năm ' ||TO_CHAR(SYSDATE, 'YYYY')|| '
            </p>
            <h3 style="text-align: center; margin-bottom: 0px">THÔNG BÁO</h3>
            <h4 style="text-align: center; margin-top: 0px">
              Về việc sở hữu quyền mua chứng khoán
            </h4>

            <h3 style="text-align: center; margin-bottom: 0px">THÔNG BÁO</h3>
            <h4 style="text-align: center; margin-top: 0px">
              Về việc sở hữu quyền mua chứng khoán
            </h4>

            <p style="text-align: center"><strong>Kính gửi: Quý khách '||VC.fullname||'</strong></p>

            <p style="text-align: center; padding-left: 40px; margin-bottom: 0px">
              Căn cứ vào danh sách phân bổ quyền của VSDC về thực hiện quyền mua
            </p>
            <p style="margin-top: 0px; margin-bottom: 0px">chứng khoán;</p>

            <ul>
              <li class="indent">Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh xác nhận:</li>
              <li class="indent">Tên khách hàng: '||VC.fullname||'</li>
              <li class="indent">Địa chỉ: '||VC.address||'</li>
              <li class="indent">Điện thoại: '||V_PHONE||'</li>
              <li class="indent">Số ĐKSH: '||VC.idcardno||' Ngày cấp: '||V_IDCARDDATE||' Nơi cấp: '||V_IDCARDISSUER||'</li>
              <li class="indent">Số tài khoản: '||VC.afacctno||' Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh</li>
              <li class="indent">Đã sở hữu quyền mua chứng khoán sau:</li>
              <li class="indent">Tên chứng khoán: '||VC.ISSUERNAME||'</li>
              <li class="indent">Mã chứng khoán: '||VC.SYMBOL||'</li>
              <li class="indent">Loại chứng khoán sở hữu: '||V_TYPECLD||'</li>
              <li class="indent">Tỷ lệ phân bổ quyền: '||VC.rightrate||'</li>
              <li class="indent">Số lượng chứng khoán sở hữu: '||VC.CAR_REPORTQTTY||' </li>
              <li class="indent">Số lượng quyền mua chứng khoán sở hữu: '||VC.NEW_QTTY_FIX||'</li>
            </ul>

            <p style="margin-left: 40px; margin-bottom: 0px">
              Số lượng quyền mua này có hiệu lực kể từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến ngày '||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||' và đây là
            </p>
            <p style="margin-top: 0px">
              căn cứ để người sở hữu có thể chuyển nhượng quyền mua và đặt mua chứng
              khoán phát hành thêm:
            </p>

            <ul>
              <li>
                <p class="indent"><strong>1.Chuyển nhượng quyền mua:</strong></p>
                <p class="indent">
                  Người sở hữu có thể làm thủ tục chuyển nhượng số lượng quyền mua
                </p>
                <p class="baby_text">
                  chứng khoán trên tại Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trong thời gian từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến
                  ngày '||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'
                </p>
              </li>
              <li>
                <p class="indent" style="margin-top: 20px">
                  <strong>2.Đặt mua và nộp tiền mua chứng khoán:</strong>
                </p>
                <p class="indent">
                  Người sở hữu có thể làm thủ tục đặt mua và nộp tiền mua chứng khoán
                </p>
                <p class="baby_text">
                  trên tại Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trong thời gian từ ngày '||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||' đến ngày '||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'
                </p>
              </li>
              <li>
                <p class="indent">Giá đặt mua: '||TO_CHAR(VC.ROPARVALUE, 'fm999G999G999G999G999')||'</p>
              </li>
            </ul>

            <p style="margin: 0px; text-align: justify">
              Phương thức: Đăng ký THQ mua trực tuyến hoặc đăng ký trực tiếp tại Bộ phận
              Lưu ký Chứng khoán HDBank.
            </p>
            <p style="margin: 0px; text-align: justify">
              Nếu Quý khách hàng có bất kỳ thắc mắc, xin vui lòng liên hệ với Bộ phận
              Lưu ký Chứng khoán qua Số điện thoại (028) 73038768 hoặc gửi Email về địa
              chỉ <a href="">LKCK@hdbank.com.vn</a> để được hỗ trợ.
            </p>
            <p style="margin: 0px; text-align: justify">
              Ngân hàng TMCP Phát triển Thành phố Hồ Chí Minh trân trọng thông báo.
            </p>
            <p style="text-align: right; margin-bottom: 0px; padding-right: 50px">
              <strong>ĐẠI DIỆN HDBANK</strong>
            </p>
            <p
              style="
                text-align: right;
                padding-right: 40px;
                margin-top: 0px;
                padding-bottom: 100px;
              "
            >
              (chữ ký, họ tên, đóng dấu)
            </p>
          </body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

        FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
              LOOP
             V_EMAIL_TITLE :=  'CORPORATE EVENT ENTITLEMENT ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
                 INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
                 VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB23',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
              end loop;

  end loop;
end if;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;


PROCEDURE PROC_MB24

(
 P_BUSDATE IN DATE,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_COUNT NUMBER;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);
V_MB24_REPORT_CONFIG varchar2(10);
BEGIN
P_RETURN := 0;
   PKG_LOG.LOGMSG('PROC_MB24:' || P_BUSDATE) ;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/
FOR VC IN (
SELECT * FROM V_CA_DISTRIBUTE_EMAIL A WHERE
 ((func_minus_date(A.regduedate,3) = TRUNC(P_BUSDATE) OR func_minus_date(A.regduedate,6) = TRUNC(P_BUSDATE))
  AND A.catype IN ('06','07') AND A.exerightqtty = 0 and A.status = 03)
  OR ((func_minus_date(A.trftodate,3) = TRUNC(P_BUSDATE) OR func_minus_date(A.trftodate,6) = TRUNC(P_BUSDATE))
  AND A.catype IN ('08') AND A.CAS_AMT = 0  AND A.convertcatype = 'Quyền chuyển đổi' and A.status = 03)
   OR ((func_minus_date(A.actiondate,3) = TRUNC(P_BUSDATE) OR func_minus_date(A.actiondate,6) = TRUNC(P_BUSDATE))
  AND A.catype IN ('10','11') AND A.qtty > 0 and A.status = 08)
)
LOOP
    --LinhPH_Nếu config đang tắt thì sẽ bỏ qua không gửi thông báo tới email của khách hàng
    SELECT PARAMVALUE INTO V_MB24_REPORT_CONFIG FROM SYSPARAMS WHERE PARAMGRP = 'REPORT' AND PARAMNAME = 'MB24_REPORT';
    IF (VC.CATYPE = '10' OR VC.CATYPE = '11') AND V_MB24_REPORT_CONFIG = 'N' THEN
         CONTINUE;  -- Bỏ qua bản ghi hiện tại và tiếp tục vòng lặp
    END IF;

  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB24.QĐ-GDTC70.Thông báo nhắc nhở KH</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||' '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||' '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO NHẮC NHỞ</h1>
                    <span class="title-sub">CORPORATE EVENT REMINDER</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span >HDBank xin trân trọng thông báo tính đến ngày gửi thông báo này, chúng tôi chưa nhận được chỉ thị của Quý khách hàng để thực hiện quyền với thông tin bên dưới. Vui lòng sớm gửi chỉ thị cho chúng tôi để có thể tiến hành các bước tiếp theo:</span>
            <br>
            <span class="italic">HDBank is pleased to remind that up to this notice, we have not received your instruction regarding the below event, please urgently send us for our further processing: </span>
        </div>
        <div class="HDB-content">
        <div>';
IF ((VC.catype = '10' OR VC.catype = '11')) THEN
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate (per share/bond):</span>
                            </td>
                            <td>1/1</td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian thực hiện:</span>
                                <span class="text-sub">Meeting date:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                        </tr>
                        <tr>
                        <tr>
                            <td>
                                <span class="text-label">Địa điểm thực hiện:</span>
                                <span class="text-sub">Meeting place:</span>
                            </td>
                            <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                <span class="text-sub">Instruction deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                <span class="text-sub">Content:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.notes||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán có quyền biểu quyết:</span>
                                <span class="text-sub">No. of voting rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '06' OR VC.catype = '07')) THEN
    IF VC.catype = '06' THEN
        V_SUBSERCURITIESID := VC.symbol;
    ELSE
        V_SUBSERCURITIESID := VC.symbol_ref;
    END IF;
    IF VC.retail = 'N' THEN
        V_SHARE := 'hủy bỏ';
        V_SHAREEN := 'dropped';
    ELSE
        V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
        V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
    END IF;
    IF VC.transfer = 'N' THEN
        V_TRANFER := 'Không được chuyển nhượng';
        V_TRANFERDL := 'Không được chuyển nhượng';
    ELSE
        V_TRANFER := 'Từ ngày/From '||TO_CHAR(VC.trffromdate, 'DD/MM/YYYY')||'  đến ngày/ to '||TO_CHAR(VC.trftodate, 'DD/MM/YYYY');
        V_TRANFERDL := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
    END IF;
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rightrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Right exercise ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Giá phát hành:</span>
                                <span class="text-sub">Subscription price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right transfer period:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right transfer:</span>
                            </td>
                            <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Right subscription period:</span>
                            </td>
                            <td>Từ ngày/From<span class="text_backgr">'||TO_CHAR(VC.trffromdate, 'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.regduedate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right subscription:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.regduedate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Debit date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.paymentduedate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                <span class="text-sub">Current holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được mua:</span>
                                <span class="text-sub">No. of new shares to purchase:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                            <div>
                                <strong>
                                    (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                </strong>
                                <br>
                                <i>
                                    (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF ((VC.catype = '08' and vc.convertcatype = 'Quyền chuyển đổi')) THEN
    IF VC.retail = 'N' THEN
        V_SHARE := 'hủy bỏ';
        V_SHAREEN := 'dropped';
      ELSE
        V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
        V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
      END IF;
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                       <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá chuyển đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration period:</span>
                            </td>
                            <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                <span class="text-sub">Conversion registration deadline:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.trftodate, 'DD/MM/YYYY')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                <span class="text-sub">Conversion date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.new_qtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                <span class="text-sub">Cash amount per bond:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Total cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.car_reportqtty * VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                            <div class="margin_Range">
                                <strong>
                                    (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                </strong>
                                <br>
                                <i>
                                    (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                </i>
                            </div>
                            <div>
                                <strong>
                                    (***) Convertible bonds are non-transferrable.
                                </strong>
                                <br>
                                <i>
                                    (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

       FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
              LOOP
              V_EMAIL_TITLE :=  'CORPORATE EVENT REMINDER_' || VC.symbol || '_' || VC.catypename_eng;
                 INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
                 VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, VC.caid, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB24',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
              end loop;

END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;


PROCEDURE PROC_MB25
(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_SYMBOL VARCHAR2(200);
V_CATYPEENG VARCHAR2(200);
V_CIFNO VARCHAR2(200);
V_CAID VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);
V_CAS_QTTY NUMBER;
V_CAS_AMT NUMBER;
V_DATEMODIFIED DATE;
V_COUNT_CHECK NUMBER;
BEGIN
P_RETURN := 0;
   PKG_LOG.LOGMSG('Test Mb25-TranId' ||P_TRANID) ;

select f_busdate INTO V_DATEMODIFIED from dual;
     SELECT COUNT(0) INTO V_COUNT FROM V_CA_DISTRIBUTE_EMAIL V
     left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
     inner join securities sec on sec.secid = v.secid
     inner join markets ma on ma.MARKET_ID = sec.MARKETID
      WHERE T.tranid = P_TRANID and ma.MARKET_CODE != 'OTC' and v.catype not in (05,15,16,17,18,19,20);
 if (V_COUNT = 1 ) then
     FOR VC IN ( SELECT  v.*,T.tranid,T.tltxcd,t.modified_date  FROM V_CA_DISTRIBUTE_EMAIL V
     left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
     inner join securities sec on sec.secid = v.secid
     inner join markets ma on ma.MARKET_ID = sec.MARKETID
      WHERE T.tranid = P_TRANID and ma.MARKET_CODE != 'OTC' and v.catype not in (05,15,16,17,18,19,20) )
     loop
V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB25.QĐ-GDTC70.Thông báo xác nhận phân bổ</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN</h1>
                    <span class="title-sub">CORPORATE ACTION PAYMENT ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span class="bold">HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited into the account(s) with details as below: </span>
        </div>
        <div class="HDB-content">
        <div>';
IF (VC.catype = '01' or vc.catype = '13' OR (VC.catype = '09' AND VC.iorp = 'I')) THEN
  IF VC.catype = '01' or vc.catype = '13' THEN
    V_PAYMENTRATE := TO_NUMBER(VC.rtocrate)/100 * TO_NUMBER(VC.parvalue);
  ELSE
    V_PAYMENTRATE := TO_NUMBER(VC.intrate)/100 * TO_NUMBER(VC.parvalue);
  END IF;
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate (per share/bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (trước thuế):</span>
                                <span class="text-sub">Cash amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt,'fm999G999G999G999G999') ||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Withheld tax:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Cash amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '09' and VC.iorp = 'B')) THEN
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thanh toán:</span>
                                <span class="text-sub">Payment rate (per bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(((VC.intrate/100*VC.parvalue)+VC.parvalue),'999,999,999.9999999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.expire_date, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực thanh toán:</span>
                                <span class="text-sub">Actual payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                <span class="text-sub">Total principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.bond_interest), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.bond_interest - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Total amount received (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF (VC.catype = '06' OR VC.catype = '07') THEN
  IF VC.catype = '06' THEN
    V_SUBSERCURITIESID := VC.symbol;
  ELSE
    V_SUBSERCURITIESID := VC.symbol_ref;
  END IF;
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'dd/MM/yyyy')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of shares received (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.cas_qtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                     <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '02' OR VC.catype = '03') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;
    V_CAS_QTTY := VC.cas_qtty;

    V_CAS_AMT := VC.cas_amt;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'dd/MM/yyyy')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of shares received (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_CAS_AMT , 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' per share';
  END IF;
    V_CAS_QTTY := VC.cas_qtty;
    V_CAS_AMT := VC.cas_amt;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_CAS_AMT + V_CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN

        V_CAS_AMT := VC.cas_amt;

     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Coupon execution ratio:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>


                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận:</span>
                                <span class="text-sub">Cash amount paid:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>';
END IF;
IF (VC.catype = '05') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' per share';
  END IF;
    V_CAS_QTTY := VC.cas_qtty;
    V_CAS_AMT := VC.cas_amt;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_CAS_AMT + V_CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = 12) THEN
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tài khoản ghi có:</span>
                                        <span class="text-sub">Credited cash account:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CASHACCOUNT||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                        <span class="text-sub">Total principal amount:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                        <span class="text-sub">Interest amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - (vc.CAS_QTTY * vc.parvalue), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                        <span class="text-sub">Tax amount withheld:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (sau thuế):</span>
                                        <span class="text-sub">Interest amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt - (vc.CAS_QTTY * vc.parvalue) - vc.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Tổng số tiền còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Total amount received (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - vc.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tài khoản ghi có:</span>
                                        <span class="text-sub">Credited cash account:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CASHACCOUNT||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền được nhận (trước thuế):</span>
                                        <span class="text-sub">Cash amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                        <span class="text-sub">Withheld tax:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Cash amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.CAS_AMT - VC.CAS_TAXAMT), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br><br>
        </div>
    </div>
</body>';
V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

    select count(0) INTO V_COUNT_CHECK from (
            SELECT v.*,t.tranid,t.tltxcd  FROM V_CA_DISTRIBUTE_EMAIL V left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
            inner join email_ca_tran_mb25 em on  em.caid = v.caid and em.AFACCTID = v.AFACCTID
             WHERE T.tranid in P_TRANID and v.catype not in (05,15,16,17,18,19,20)
              and (v.caid in (select caid from EMAIL_CA_TRAN_MB25 where caid = vc.caid) and v.AFACCTID in (select AFACCTID from EMAIL_CA_TRAN_MB25 where caid = vc.caid)
               and t.tltxcd in (select tltxcd from EMAIL_CA_TRAN_MB25 where caid = vc.caid) and em.EMAIL_TEMP_NAME = 'MB25'
                and v.email in (select email from EMAIL_CA_TRAN_MB25 where caid = vc.caid) )
        );
    FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)


  LOOP
     V_EMAIL_TITLE :=  'CORPORATE EVENT PAYMENT_' ||VC.symbol|| '_' || VC.catypename_eng  ;
     /*duongvv check thêm vào bảng phụ để check 1 đợt thp mua đc nhiều lần nhưng sinh email 1 lần*/

    if V_COUNT_CHECK = 0  then
        INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email , TRUNC(SYSDATE), 'MB25',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.afacctid);

    end if;
    if  VC.tltxcd in (3371,3372) then
        INSERT INTO EMAIL_CA_TRAN_MB25 (CAID,AFACCTID ,SECID ,TLTXCD ,EMAIL_TEMP_NAME ,EMAIL ,CREATED_DATE )
       VALUES(VC.caid, VC.afacctid, VC.SECID , VC.tltxcd, 'MB25',EMAIL.email , TRUNC(SYSDATE));
    END if;


  end loop;

END loop;

else
    FOR VC IN (select t.tranid,t.TLTXCD,s.CAID,s.CANAME,s.STATUS,s.SECID,s.SYMBOL,s.ISINCODE,s.REFSECID,s.SYMBOL_REF,s.ISINCODE_REF,s.CATYPE,
s.CATYPENAME,s.CATYPENAME_ENG,s.IORP,s.REPORTDATE,s.PARVALUE,s.ACTIONDATE,s.AFACCTID,s.AFACCTNO,s.CASHACCOUNT,s.FULLNAME,s.QTTY,s.IDCARDNO,
s.ADDRESS,s.ROUNDTYPE,s.ROUNDUORD,s.R_LEFT,s.R_RIGHT,s.S_LEFT,s.S_RIGHT,s.RETAIL,s.RIGHTRATE,s.RIGHTQTTY_FIX,s.RETAILAMT_FIX,s.REPORTQTTY,
s.NEW_QTTY_FIX,s.AMT_FIX,s.BOND_INTEREST,s.RTOSRATE,s.RTOCRATE,s.EXPRICE,s.AFLEVEL,s.CIFTYPE,s.BRID,s.EXSYMBOL,s.ISINRIGHT,s.ROPARVALUE,
s.TRFFROMDATE,s.TRFTODATE,s.TRANSFER,s.REGDUEDATE,s.PAYMENTDUEDATE,s.COPRICE,s.CONVERTCATYPE,s.CIFNO,s.INTRATE,s.ISSUEDATE,s.EXPIRE_DATE,s.CAS_TAXAMT,
c.CAS_QTTY,s.CAS_DUETYPE,s.CAS_AMT,s.BUYBACK_PRICE,
s.TAXRATE,s.CAR_REPORTQTTY,s.EMAIL,s.SECTYPE,s.ISSUERNAME,t.modified_date
 from v_ca_distribute_email s
  inner join v_ca_distribute_email c ON s.caid = c.caid and  s.AFACCTNO = c.AFACCTNO
  left join catran t on s.caid = t.caid AND s.afacctno = t.afacctno
  inner join securities sec on sec.secid = s.secid
  inner join markets ma on ma.MARKET_ID = sec.MARKETID
   where s.CAS_DUETYPE = 'RC' AND c.CAS_DUETYPE = 'SD' and t.tranid = P_TRANID and s.catype not in (05,15,16,17,18,19,20)
   and ma.MARKET_CODE != 'OTC' )
   loop
   PKG_LOG.LOGMSG('V_DATEMODIFIED: ' || V_DATEMODIFIED);
V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB25.QĐ-GDTC70.Thông báo xác nhận phân bổ</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN</h1>
                    <span class="title-sub">CORPORATE ACTION PAYMENT ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span class="bold">HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited into the account(s) with details as below: </span>
        </div>
        <div class="HDB-content">
        <div>';
IF (VC.catype = '01' OR (VC.catype = '09' AND VC.iorp = 'I')) THEN
  IF VC.catype = '01' THEN
    V_PAYMENTRATE := TO_NUMBER(VC.rtocrate)/100 * TO_NUMBER(VC.parvalue);
  ELSE
    V_PAYMENTRATE := TO_NUMBER(VC.intrate)/100 * TO_NUMBER(VC.parvalue);
  END IF;
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate (per share/bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (trước thuế):</span>
                                <span class="text-sub">Cash amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt,'fm999G999G999G999G999') ||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Withheld tax:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Cash amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '09' and VC.iorp = 'B')) THEN
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thanh toán:</span>
                                <span class="text-sub">Payment rate (per bond):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(((VC.intrate/100*VC.parvalue)+VC.parvalue),'999,999,999.9999999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.expire_date, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực thanh toán:</span>
                                <span class="text-sub">Actual payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                <span class="text-sub">Total principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.bond_interest), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.bond_interest - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Total amount received (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF (VC.catype = '06' OR VC.catype = '07') THEN
  IF VC.catype = '06' THEN
    V_SUBSERCURITIESID := VC.symbol;
  ELSE
    V_SUBSERCURITIESID := VC.symbol_ref;
  END IF;
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty_fix, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of shares received (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.cas_qtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                     <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <br>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '02' OR VC.catype = '03') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
  END IF;

    V_CAS_QTTY := VC.cas_qtty;

    V_CAS_AMT := VC.cas_amt;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Payment rate:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of shares received (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_CAS_AMT , 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
  IF VC.retail = 'N' THEN
    V_SHARE := 'hủy bỏ';
    V_SHAREEN := 'dropped';
  ELSE
    V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
    V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice , 'fm999G999G999G999G999')|| ' per share';
  END IF;

    V_CAS_QTTY := VC.cas_qtty;
    V_CAS_AMT := VC.cas_amt;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                            </td>

                        </tr>
                        <tr>
                            <td colspan="2">
                                <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                            </td>

                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận (*):</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận (nếu có):</span>
                                <span class="text-sub">Cash amount paid (if any):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(V_CAS_AMT + V_CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Xin lưu ý rằng số lượng chứng khoán được nhận sẽ bị tạm phong tỏa cho tới ngày giao dịch chính thức hưởng quyền. Thông tin thời gian số lượng chứng khoán này được phép giao dịch sẽ được thông báo sau.
                                </strong>
                                <br>
                                <i>
                                    (*) Please be noted that these newly paid shares have been segregated until the first trading date. The availability of these shares will be informed later.
                                </i>
                            </div>
                        </div>
                    </div>
                    <br>';
END IF;
IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN

        V_CAS_AMT := VC.cas_amt;

     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện:</span>
                                <span class="text-sub">Coupon execution ratio:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>


                        <tr>
                            <td>
                                <span class="text-label">Số tiền được nhận:</span>
                                <span class="text-sub">Cash amount paid:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>';
END IF;
IF (VC.catype = 12) THEN
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.CAR_REPORTQTTY, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tài khoản ghi có:</span>
                                        <span class="text-sub">Credited cash account:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CASHACCOUNT||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                        <span class="text-sub">Total principal amount:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                        <span class="text-sub">Interest amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - (vc.CAS_QTTY * vc.parvalue), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                        <span class="text-sub">Tax amount withheld:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Số tiền lãi trái phiếu được nhận (sau thuế):</span>
                                        <span class="text-sub">Interest amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt - (vc.CAS_QTTY * vc.parvalue) - vc.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                 <tr>
                                    <td>
                                        <span class="text-label">Tổng số tiền còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Total amount received (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT - vc.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                        <span class="text-sub">Entitled holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tài khoản ghi có:</span>
                                        <span class="text-sub">Credited cash account:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CASHACCOUNT||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền được nhận (trước thuế):</span>
                                        <span class="text-sub">Cash amount (before tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_AMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                        <span class="text-sub">Withheld tax:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.CAS_TAXAMT, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                        <span class="text-sub">Cash amount (after tax):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.CAS_AMT - VC.CAS_TAXAMT), 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;

V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';
V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'CORPORATE EVENT PAYMENT_' ||VC.symbol|| '_' || VC.catypename_eng  ;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB25',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.afacctid) ;
  end loop;
END loop;
end if;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB26

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;
select f_busdate INTO V_DATEMODIFIED from dual;
--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

FOR VC IN (
/* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
/*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
 SELECT v.*,T.tranid,T.tltxcd,T.modified_date,ma.MARKET_CODE   FROM V_CA_DISTRIBUTE_EMAIL V
left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
inner join securities sec on sec.secid = v.secid
inner join markets ma on ma.MARKET_ID = sec.MARKETID
WHERE T.tranid = P_TRANID AND SECTYPE NOT IN (001,002,011,013,021,031,033,041,052,111,122,131,141) AND CATYPE = 12 AND ma.MARKET_CODE = 'OTC'
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>MB26.QĐ-GDTC70.Thông báo xác nhận phân bổ_TT tiền mua lại CK OTC</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
                <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN<sup></sup></h1>
                    <span class="title-sub">UNLISTED BOND BUY-BACK PAYMENT CONFIRMATION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công khoản thanh toán mua lại trái phiếu chưa niêm yết, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited the payment for unlisted bond buy-back into the account(s) with details as below:</span>
        </div>
        <div class="HDB-content">
        <div>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã trái phiếu:</span>
                                <span class="text-sub">Bond code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Tổ chức phát hành:</span>
                                <span class="text-sub">Issuer:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.issuername||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày phát hành:</span>
                                <span class="text-sub">Issue date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.issuedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng giá trị trái phiếu mua lại:</span>
                                <span class="text-sub">Buy-back principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - (VC.cas_qtty*VC.parvalue)), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - (VC.cas_qtty*VC.parvalue) - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền được nhận:</span>
                                <span class="text-sub">Total amount received:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                    </table>
                    <br>
                </div>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
                <hr width="20%" align="left" color="black">
                <br>
                <br>
        </div>
    </div>
</body>';

  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'UNLISTED BOND BUY-BACK PAYMENT CONFIRMATION_' || VC.symbol;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL,P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB26',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.afacctid) ;
  end loop;

END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB27

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;
select f_busdate INTO V_DATEMODIFIED from dual;
--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

FOR VC IN (
 SELECT v.*,T.tranid,T.tltxcd,T.modified_date,ma.MARKET_CODE   FROM V_CA_DISTRIBUTE_EMAIL V
left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
inner join securities sec on sec.secid = v.secid
inner join markets ma on ma.MARKET_ID = sec.MARKETID
WHERE T.tranid = P_TRANID AND SECTYPE NOT IN (001,002,011,013,021,031,033,041,052,111,122,131,141) AND CATYPE = 09 AND IORP = 'B' AND ma.MARKET_CODE = 'OTC'
)
LOOP

  V_EMAIL_CONTENT := '
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>MB27.QĐ-GDTC70.Thông báo xác nhận phân bổ_TT tiền lãi gốc trái phiếu OTC</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
                <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN<sup></sup></h1>
                    <span class="title-sub">UNLISTED BOND COUPON AND REDEMPTION PAYMENT CONFIRMATION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công khoản thanh toán lãi và gốc trái phiếu chưa niêm yết, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited the payment for unlisted bond coupon and redemption into the account(s) with details as below: </span>
        </div>
        <div class="HDB-content">
                <div>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã trái phiếu:</span>
                                <span class="text-sub">Bond code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Tổ chức phát hành:</span>
                                <span class="text-sub">Issuer:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.issuername||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày phát hành:</span>
                                <span class="text-sub">Issue date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.issuedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền gốc trái phiếu được nhận:</span>
                                <span class="text-sub">Total principal amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.bond_interest), 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.bond_interest, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.bond_interest - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền được nhận:</span>
                                <span class="text-sub">Total amount received:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                    </table>
                    <br>';
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'UNLISTED BOND COUPON AND REDEMPTION PAYMENT CONFIRMATION_' ||VC.symbol;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB27',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;

END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB28

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;
select f_busdate INTO V_DATEMODIFIED from dual;
--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

FOR VC IN (
/* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
/*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
 SELECT v.*,T.tranid,T.tltxcd,T.modified_date,ma.MARKET_CODE   FROM V_CA_DISTRIBUTE_EMAIL V
left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
inner join securities sec on sec.secid = v.secid
inner join markets ma on ma.MARKET_ID = sec.MARKETID
WHERE T.tranid = P_TRANID AND SECTYPE NOT IN (001,002,011,013,021,031,033,041,052,111,122,131,141) AND CATYPE = 09 AND IORP = 'I' AND ma.MARKET_CODE = 'OTC'
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>MB28.QĐ-GDTC70.Thông báo xác nhận phân bổ_TT tiền lãi trái phiếu OTC</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
                <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN<sup></sup></h1>
                    <span class="title-sub">UNLISTED BOND COUPON PAYMENT CONFIRMATION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công khoản thanh toán lãi trái phiếu chưa niêm yết, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited the payment for unlisted bond coupon into the account(s) with details as below: </span>
        </div>
        <div class="HDB-content">
        <div>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã trái phiếu:</span>
                                <span class="text-sub">Bond code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Tổ chức phát hành:</span>
                                <span class="text-sub">Issuer:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.issuername||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày phát hành:</span>
                                <span class="text-sub">Issue date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.issuedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đáo hạn:</span>
                                <span class="text-sub">Maturity date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu được nhận (trước thuế):</span>
                                <span class="text-sub">Interest amount (before tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thuế đã khấu trừ:</span>
                                <span class="text-sub">Tax amount withheld:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_taxamt, 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền lãi trái phiếu còn lại được nhận (sau thuế):</span>
                                <span class="text-sub">Net Interest amount (after tax):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                    </table>
                    <br>';
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
                <hr width="20%" align="left" color="black">
                <br>
                <br>
        </div>
    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
    V_EMAIL_TITLE :=  'UNLISTED BOND COUPON PAYMENT CONFIRMATION_' ||VC.symbol;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB28',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;

END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB29

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;
select f_busdate INTO V_DATEMODIFIED from dual;
--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

FOR VC IN (
 SELECT v.*,T.tranid,T.tltxcd,T.modified_date,ma.MARKET_CODE   FROM V_CA_DISTRIBUTE_EMAIL V
left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
inner join securities sec on sec.secid = v.secid
inner join markets ma on ma.MARKET_ID = sec.MARKETID
WHERE T.tranid = P_TRANID AND SECTYPE NOT IN (001,002,011,013,021,031,033,041,052,111,122,131,141) AND CATYPE = 01 AND ma.MARKET_CODE = 'OTC'
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>MB29.QĐ-GDTC70.Thông báo xác nhận phân bổ_TT tiền cổ tức bằng tiền CK OTC</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
                    <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN PHÂN BỔ QUYỀN<sup></sup></h1>
                    <span class="title-sub">UNLISTED DIVIDEND PAYMENT CONFIRMATION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng đã được ghi có thành công khoản thanh toán cổ tức của cổ phiếu chưa niêm yết, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that we have successfully credited unlisted dividend payment into the account(s) with details as below: </span>
        </div>
        <div class="HDB-content">
                <div>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Ticker:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Tổ chức phát hành:</span>
                                <span class="text-sub">Issuer:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.issuername||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày phát hành:</span>
                                <span class="text-sub">Issue date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.issuedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tài khoản ghi có:</span>
                                <span class="text-sub">Credited cash account:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cashaccount||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền cổ tức được nhận:</span>
                                <span class="text-sub">Dividend amount paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR((VC.cas_amt - VC.cas_taxamt), 'fm999G999G999G999G999')||'</span> </td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_DATEMODIFIED, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                    </table>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <br>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <hr width="20%" align="left" color="black" style="margin-bottom: 80px;">
                <br>
                <br>
        </div>
    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'UNLISTED DIVIDEND PAYMENT CONFIRMATION_'  ||VC.symbol;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB29',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;

END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB30

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_COUNT NUMBER;
V_COUNT_CHECK number;
V_SUBSERCURITIESID VARCHAR2(100);
V_SHARE VARCHAR2(200);
V_SHAREEN VARCHAR2(100);
V_TRANFER VARCHAR2(100);
V_TRANFERDL VARCHAR2(100);

V_BUSDATE DATE;
BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/
select f_busdate INTO V_BUSDATE from dual;
PKG_LOG.LOGMSG(' TRANID-MB30:' || P_TRANID) ;
FOR VC IN (
SELECT v.*,T.tranid,T.tltxcd,t.modified_date,ma.MARKET_CODE   FROM V_CA_DISTRIBUTE_EMAIL V
left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
inner join securities sec on sec.secid = v.secid
inner join markets ma on ma.MARKET_ID = sec.MARKETID
WHERE T.tranid = P_TRANID AND ma.MARKET_CODE != 'OTC' and v.cas_duetype = 'SD' and t.tltxcd != 3364
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB30.QĐ-GDTC70.Thông báo ngày giao dịch chính thức</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
                <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO NGÀY GIAO DỊCH CHỨNG KHOÁN HƯỞNG QUYỀN</h1>
                    <span class="title-sub">NOTIFICATION OF FIRST TRADING DATE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span >HDBank xin trân trọng thông báo tới Quý khách hàng ngày giao dịch chính thức của chứng khoán hưởng quyền, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to inform the first trading date of the newly paid shares with details as below: </span>
        </div>
        <div class="HDB-content">
        <div>';
IF ((VC.catype = '06' OR VC.catype = '07')) THEN
    IF VC.catype = '06' THEN
        V_SUBSERCURITIESID := VC.symbol;
      ELSE
        V_SUBSERCURITIESID := VC.symbol_ref;
      END IF;
    IF VC.retail = 'N' THEN
        V_SHARE := 'hủy bỏ';
        V_SHAREEN := 'dropped';
    ELSE
        V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
        V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
    END IF;
    IF VC.transfer = 'N' THEN
        V_TRANFER := 'Không được chuyển nhượng';
        V_TRANFERDL := 'Không được chuyển nhượng';
    ELSE
        V_TRANFER := 'Từ ngày/From '||TO_CHAR(VC.trffromdate, 'DD/MM/YYYY')||'  đến ngày/ to '||TO_CHAR(VC.trftodate, 'DD/MM/YYYY');
        V_TRANFERDL := TO_CHAR(VC.trftodate);
    END IF;
     V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.ISINRIGHT||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">No. of shares received:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày giao dịch chính thức:</span>
                                <span class="text-sub">First trading date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_BUSDATE, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                    </table>
                    <br>';
END IF;
IF ((VC.catype = '02' or VC.catype = '03')) THEN
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày giao dịch chính thức:</span>
                                <span class="text-sub">First trading date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_BUSDATE, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        </table>
                    <br>';
END IF;
IF ((VC.catype = '08')) THEN
   V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td class="w-50"><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.::</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.CAS_QTTY, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Ngày giao dịch chính thức:</span>
                                <span class="text-sub">First trading date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(V_BUSDATE, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        </table>
                    <br>';
END IF;

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <p>Trân trọng!</p>
                <br>
                <i>Thanks and Best regards!</i>
                <br>
                <br>
        </div>
    </div>
</body>';

  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

  select count(0) INTO V_COUNT_CHECK from (
            SELECT v.*,t.tranid,t.tltxcd  FROM V_CA_DISTRIBUTE_EMAIL V left join catran T on v.caid = t.caid AND v.afacctno = t.afacctno
            inner join email_ca_tran_mb25 em on  em.caid = v.caid and em.AFACCTID = v.AFACCTID
            WHERE T.tranid in P_TRANID AND SECTYPE IN (001,002,011,013,021,031,033,041,052,111,122,131,141) and v.catype not in (05,12,14,15,16,17,18,19,20)
              and (v.caid in (select caid from EMAIL_CA_TRAN_MB25 where caid = vc.caid) and v.AFACCTID in (select AFACCTID from EMAIL_CA_TRAN_MB25 where caid = vc.caid)
               and t.tltxcd in (select tltxcd from EMAIL_CA_TRAN_MB25 where caid = vc.caid) and em.EMAIL_TEMP_NAME = 'MB30'
                and v.email in (select email from EMAIL_CA_TRAN_MB25 where caid = vc.caid) )
        );
       FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
              LOOP
              V_EMAIL_TITLE :=  'NOTIFICATION OF FIRST TRADING DATE_' || VC.symbol || '_' || VC.catypename_eng;
                if V_COUNT_CHECK = 0  then
                     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
                    VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB30',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
                end if;
                if  VC.tltxcd in (3371,3372) then
                    INSERT INTO EMAIL_CA_TRAN_MB25 (CAID,AFACCTID ,SECID ,TLTXCD ,EMAIL_TEMP_NAME ,EMAIL ,CREATED_DATE )
                    VALUES(VC.caid, VC.afacctid, VC.SECID , VC.tltxcd, 'MB30',EMAIL.email , TRUNC(SYSDATE));
                END if;
              end loop;
END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;

END;

PROCEDURE PROC_MB31

(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;

v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/
select count(0) into V_COUNT from V_CA_DISTRIBUTE_EMAIL A WHERE A.caid = P_CAID AND A.catype = '08' and A.status = 3 and A.cas_duetype not in ('RC');
if(V_COUNT = 0 ) then
    return;
end if;
FOR VC IN (
SELECT * FROM V_CA_DISTRIBUTE_EMAIL A WHERE A.caid = P_CAID AND A.catype = '08' and A.status = 3 and A.cas_duetype not in ('RC')
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB31.QĐ-GDTC70.Thông báo xác nhận thực hiện quyền hoán đổi-chuyển đổi (bắt buộc)</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN THỰC HIỆN QUYỀN HOÁN ĐỔI CỔ PHIẾU/ CHUYỂN ĐỔI TRÁI PHIẾU</h1>
                    <span class="title-sub">CORPORATE EVENT CONVERSION ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tới Quý khách hàng hôm nay (ngày chuyển đổi/hoán đổi) chúng tôi đã thực hiện quyền chuyển đổi trái phiếu theo chỉ thị/ hoán đổi cổ phiếu của Quý khách. Tất cả các trái phiếu/cổ phiếu đã được rút khỏi danh mục đầu tư Quý khách đang nắm giữ và chứng khoán nhận quyền được ghi nhận tương ứng là khoản chứng khoán phải thu:</span>
            <br>
            <span class="italic">HDBank is pleased to advise that today (conversion date) we have acted on your exercising instruction. All bonds/stocks were already withdrawn out of your holding portfolio and new shares were recorded as receivable relevantly:  </span>
        </div>
        <div class="HDB-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ hoán đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá thực hiện hoán đổi/chuyển đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực hiện hoán đổi/chuyển đổi:</span>
                                <span class="text-sub">Conversion date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán được nhận do chuyển đổi trái phiếu/hoán đổi trái phiếu:</span>
                                <span class="text-sub">No. of new shares to receive:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_qtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>';
    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <br>
                <hr width="20%" align="left" color="black">
                <br>
                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'CORPORATE EVENT CONVERSION ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, VC.caid, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB31',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;



END LOOP;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB32

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;

v_CAS_QTTY VARCHAR2(100);
BEGIN
P_RETURN := 0;
       PKG_LOG.LOGMSG(' LOGOKE:' ||  P_TRANID) ;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/
FOR VC IN (

SELECT distinct car.symbol,sec.isincode,ca.EXSYMBOL,ca.ISINRIGHT,TO_CHAR(ca.REPORTDATE,'DD/MM/YYYY') as REPORTDATE,cat.caid,af.cifno,af.AFNAME as afname,
cat.afacctno,car.RIGHTQTTY,cat.quantity,cf.email,v.CATYPENAME,cat.afacctid
FROM CATRAN CAT
INNER JOIN CAMAST CA ON CAT.CAID = CA.CAID
INNER JOIN SECURITIES SEC ON CAT.SECID = SEC.SECID
INNER JOIN AFMAST AF ON CAT.AFACCTID = AF.AFACCTID
INNER JOIN CARIGHT CAR ON CAT.CAID = CAR.CAID AND CAT.AFACCTNO = CAR.AFACCTNO
INNER JOIN cfmast cf ON AF.CIFNO =  cf.CIFNO AND cf.DELETED = 0
inner join v_ca_distribute_email v on v.CAID = CAT.CAID
WHERE CAT.TLTXCD IN (3324, 3322) AND CAT.STATUS = 2 AND cat.tranid = P_TRANID
)
LOOP
  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB32.QĐ-GDTC70.Thông báo xác nhận chuyển nhượng quyền mua</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN CHUYỂN NHƯỢNG QUYỀN MUA</h1>
                    <span class="title-sub">RIGHTS TRANSFER REGISTERED CONFIRMATION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tới Quý khách hàng ngày hôm nay chúng tôi đã đăng ký chuyển nhượng quyền mua thành công với VSDC, chi tiết như sau:</span>
            <br>
            <span class="italic">HDBank is pleased to confirm that today we have successfully registered with VSDC for your transfer of entitled purchasing rights. Please refer to the details of the transfer as below:   </span>
        </div>
        <div class="HDB-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.REPORTDATE||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.CATYPENAME||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty + VC.quantity,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua đăng ký chuyển nhượng:</span>
                                <span class="text-sub">No. of  rights registered to be transferred:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.quantity,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua còn lại sau khi chuyển nhượng:</span>
                                <span class="text-sub">No. of remaining rights after transfer:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty,'fm999G999G999G999G999')||'</span></td>
                        </tr>

                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Chúng tôi sẽ thông báo cho Quý khách hàng bất cứ khi nào việc chuyển nhượng quyền mua được VSD chấp thuận.
                                </strong>
                                <br>
                                <i>
                                    (*) We will keep you posted whenever the transfer gets approval from VSD.
                                </i>
                            </div>
                        </div>
                    </div>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

  V_EMAIL_TITLE :=  'RIGHTS TRANSFER REGISTERED CONFIRMATION_' || VC.symbol;

  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,afacctid)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB32',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
  END LOOP;

END LOOP;
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;



PROCEDURE PROC_MB33

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;

v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

FOR VC IN (
/* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
/*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
SELECT distinct CAR.SYMBOL,SEC.ISINCODE,CA.EXSYMBOL,CA.ISINRIGHT,
CA.REPORTDATE,CAT.CAID,CA.RIGHTRATE,CA.RTOSRATE,CA.ROPARVALUE,
CA.PAYMENTDUEDATE,CA.ACTIONDATE,
AF.CIFNO,AF.AFNAME,CAT.AFACCTNO,
CAR.REPORTQTTY,CAR.RIGHTQTTY, CAT.QUANTITY, CAT.AMOUNT ,CAT.TLTXCD,cf.email,v.CATYPENAME,cat.afacctid
FROM CATRAN CAT
INNER JOIN CAMAST CA ON CAT.CAID = CA.CAID
INNER JOIN SECURITIES SEC ON CAT.SECID = SEC.SECID
INNER JOIN AFMAST AF ON CAT.AFACCTID = AF.AFACCTID
INNER JOIN CARIGHT CAR ON CAT.CAID = CAR.CAID AND CAT.AFACCTNO = CAR.AFACCTNO
INNER JOIN cfmast cf ON AF.CIFNO =  cf.CIFNO AND cf.DELETED = 0
inner join v_ca_distribute_email v on v.CAID = CAT.CAID
WHERE CAT.TLTXCD IN (3331) AND CAT.STATUS = 2 AND cat.tranid = P_TRANID
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB33.QĐ-GDTC70.Thông báo xác nhận thực hiện quyền mua</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 40%;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN THỰC HIỆN QUYỀN MUA</h1>
                    <span class="title-sub">RIGHTS SUBSCRIPTION ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tới Quý khách hàng ngày hôm nay (ngày chuyển tiền đặt mua cổ phiếu), chúng tôi đã thực hiện quyền mua Quý khách đăng ký và chuyển tiền đặt mua cổ phiếu thành công cho VSDC. Tất cả các quyền mua đã được rút ra khỏi danh mục đầu tư Quý khách đang nắm giữ và chứng khoán được nhận/ đã đăng ký mua sẽ được ghi nhận là khoản chứng khoán phải thu tương ứng:</span>
            <br>
            <span class="italic">HDBank is pleased to advise that today (debit date) we have exercised your entitled purchasing rights and successfully transferred the subscription cost to VSD accordingly. All rights were already withdrawn out of your holding portfolio and new shares were recorded as receivable relevantly:</span>
        </div>
        <div class="HDB-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.CATYPENAME||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rightrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right exercise ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá phát hành:</span>
                                <span class="text-sub">Subscription price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Debit date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.paymentduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                         <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán đăng ký mua:</span>
                                <span class="text-sub">No. of new shares purchased:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.quantity,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Subscription amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.amount,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

     V_EMAIL_TITLE :=  'RIGHTS SUBSCRIPTION ADVICE_' || VC.symbol;
     FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
      LOOP
         INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
         VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno ,null, EMAIL.email, TRUNC(SYSDATE), 'MB33',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
      END LOOP;

END LOOP;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;


PROCEDURE PROC_MB34

(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;

v_CAS_AMT varchar2(100);
BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/

select count(0) into V_COUNT from V_CA_DISTRIBUTE_EMAIL A WHERE A.caid = P_CAID AND A.catype = '08' and A.status = 3 and A.cas_duetype = 'RC';
if(V_COUNT = 0 ) then
    return;
end if;
FOR VC IN (
/* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
/*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
SELECT * FROM V_CA_DISTRIBUTE_EMAIL A WHERE A.caid = P_CAID AND A.catype = '08' and A.status = 3 and A.cas_duetype = 'RC'

)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB34.QĐ-GDTC70.Thông báo xác nhận thực hiện quyền hoán đổi-chuyển đổi (tự nguyện)</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 270px;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO XÁC NHẬN THỰC HIỆN QUYỀN CHUYỂN ĐỔI TRÁI PHIẾU</h1>
                    <span class="title-sub">CORPORATE EVENT CONVERSION ADVICE</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tới Quý khách hàng hôm nay (ngày chuyển đổi) chúng tôi đã thực hiện quyền chuyển đổi trái phiếu theo chỉ thị của Quý khách. Khi Quý khách xác định không thực hiện chuyển đổi trái phiếu thành cổ phiếu, Quý khách sẽ nhận một khoản tiền tương đương được ghi có vào tài khoản:</span>
            <br>
            <span class="italic">HDBank is pleased to advise that today (conversion date) we have acted on your exercising instruction. As you decided not to convert entitled bonds into new shares, you will receive a certain amount which is credited to your cash account relevantly:</span>
        </div>
        <div class="HDB-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">New Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN nhận quyền:</span>
                                <span class="text-sub">New ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.catypename||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                <span class="text-sub">Conversion ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá chuyển đổi:</span>
                                <span class="text-sub">Conversion price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                <span class="text-sub">Conversion date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.fullname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.car_reportqtty, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán:</span>
                                <span class="text-sub">Payment date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate, 'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                <span class="text-sub">Cash amount per bond:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tiền dự kiến được nhận:</span>
                                <span class="text-sub">Cash amount to be paid:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.cas_amt, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
     V_EMAIL_TITLE :=  'CORPORATE EVENT CONVERSION ADVICE_' || VC.symbol || '_' || VC.catypename_eng;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, VC.caid, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB34',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.AFACCTID) ;
  END LOOP;

END LOOP;
COMMIT;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB35

(
 P_CAID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;

v_CAS_QTTY VARCHAR2(100);
BEGIN
P_RETURN := 0;

--LAY TU SYSPARAM
/*SELECT COUNT(0) INTO V_COUNT FROM SYSPARAMS A WHERE A.PARAMGRP = 'ONLINE' AND A.PARAMNAME = 'BANK_LOGO'
IF V_COUNT = 0 THEN
    INSERT INTO SYSPARAMS (PARAMGRP,PARAMNAME,PARAMVALUE,PARAMDESC) VALUES ('ONLINE','BANK_LOGO',V_LOGOGILE,'Logo VP Bank');
    INSE
END IF;*/
FOR VC IN (

SELECT CAR.SYMBOL,SEC.ISINCODE,CA.EXSYMBOL,CA.ISINRIGHT,
CA.REPORTDATE,CAT.CAID,CA.RIGHTRATE,CA.RTOSRATE,CA.ROPARVALUE,
CA.TRFFROMDATE,CA.REGDUEDATE ,CA.PAYMENTDUEDATE,CA.ACTIONDATE,
AF.CIFNO,AF.AFNAME,CAT.AFACCTNO,
CAR.REPORTQTTY,CAR.RIGHTQTTY, CAT.QUANTITY, CAT.AMOUNT
FROM CATRAN CAT
INNER JOIN CAMAST CA ON CAT.CAID = CA.CAID
INNER JOIN SECURITIES SEC ON CAT.SECID = SEC.SECID
INNER JOIN AFMAST AF ON CAT.AFACCTID = AF.AFACCTID
INNER JOIN CARIGHT CAR ON CAT.CAID = CAR.CAID AND CAT.AFACCTNO = CAR.AFACCTNO
WHERE CAT.TLTXCD IN (3331) AND CAT.STATUS = 2 AND cat.caid = P_CAID
)
LOOP
  V_EMAIL_CONTENT := '<!DOCTYPE html>
  <html lang="en">
  <head>
  <meta charset="UTF-8">
    <title>MB35.QĐ-GDTC70.Thông báo TKTT không đủ số dư để chuyển tiền đặt mua CK</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }


        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }

    </style>
</head>
<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-header">
            <div class="overflow-hidden" style="margin-bottom: 5px">
                <div class="left">
                    <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 270px;">
                </div>
                <div class="right">
                    <span class="block text-right"><b>Hội Sở chính/ Headquarters</b></span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                    <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'  Website: <a href="'||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||'">'||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||'</a></span>
                </div>
            </div>
            <hr>
            <div class="HDB-header-date">
               <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
            </div>
        </div>
        <div class="HDB-title">
            <div>
                <div style="display: block;margin: 10px;text-align: center;">
                    <h1 class="title" style="margin-top: 20px">THÔNG BÁO KHÔNG ĐỦ SỐ DƯ TIỀN ĐẶT MUA CHỨNG KHOÁN<sup>1</sup></h1>
                    <span class="title-sub">NOTICE OF INSUFFICIENT FUNDS FOR RIGHT SUBSCRIPTION</span>
                </div>
            </div>
            <div style="margin-left: 50px;">
                <p >Kính gửi Quý khách hàng,</p>
                <p class="italic">Dear Mr/Mrs,</p>
            </div>
        </div>
        <div class="margin_Range">
            <span>HDBank xin trân trọng thông báo tài khoản của Quý khách hàng hiện tại không đủ số dư VND để thực hiện chuyển tiền đặt mua chứng khoán theo sự kiện quyền dưới đây. Quý khách vui lòng nộp tiền đặt mua vào tài khoản sớm nhất để chúng tôi thực hiện chuyển tiền cho VSDC đúng hạn:</span>
            <br>
            <span class="italic">HDBank is pleased to inform that currently, your cash account has insufficient VND balance to cover the subscription amount for the below event. Please URGENTLY process the funding ASAP for our subscription action with VSDC: </span>
        </div>
        <div class="HDB-content">
        <div>
                    <table>
                        <tr>
                            <td class="w-50">
                                <span class="text-label">Mã chứng khoán:</span>
                                <span class="text-sub">Securities code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN:</span>
                                <span class="text-sub">ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isincode||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã quyền mua:</span>
                                <span class="text-sub">Right code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã ISIN quyền mua:</span>
                                <span class="text-sub">Right’s ISIN code:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.isinright||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                <span class="text-sub">Subscription Securities ID:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.symbol||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                <span class="text-sub">Record date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportdate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Loại quyền:</span>
                                <span class="text-sub">Event type:</span>
                            </td>
                            <td><span class="text_backgr">Thực hiện quyền mua chứng khoán phát hành thêm</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã đợt thực hiện quyền:</span>
                                <span class="text-sub">Event Ref No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.caid||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right distribution ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rightrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tỷ lệ thực hiện quyền mua cổ phiếu:</span>
                                <span class="text-sub">Right exercise ratio:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Giá phát hành:</span>
                                <span class="text-sub">Subscription price (per share):</span>
                            </td>
                            <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Right subscription period:</span>
                            </td>
                            <td>Từ ngày/From<span class="text_backgr">'||TO_CHAR(VC.trffromdate,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.regduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                <span class="text-sub">Instruction deadline for right subscription:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.regduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Debit date:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.paymentduedate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                <span class="text-sub">Expected payment date (*):</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.actiondate,'DD/MM/YYYY')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Mã Khách hàng:</span>
                                <span class="text-sub">CIF:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.cifno||'</span></td>
                        </tr>
                        <tr>
                            <td style="width: 50%;">
                                <span class="text-label">Tên Khách hàng:</span>
                                <span class="text-sub">Customer name:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afname||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số tài khoản lưu ký:</span>
                                <span class="text-sub">Securities Depository Account No.:</span>
                            </td>
                            <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán hưởng quyền:</span>
                                <span class="text-sub">Entitled holding:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng quyền mua được nhận:</span>
                                <span class="text-sub">No. of entitled rights:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.rightqtty,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Số lượng chứng khoán đăng ký mua:</span>
                                <span class="text-sub">No. of new shares to purchase:</span>
                            </td>
                            <td><span class="text_backgr">'||TO_CHAR(VC.quantity,'fm999G999G999G999G999')||'</span></td>
                        </tr>
                        <tr>
                            <td>
                                <span class="text-label">Tổng số tiền đặt mua cổ phiếu:</span>
                                <span class="text-sub">Subscription amount:</span>
                            </td>
                            <td>VND <span class="text_backgr">'||VC.amount||'</span></td>
                        </tr>
                    </table>
                    <br>
                    <p>Trân trọng!</p>
                    <br>
                    <i>Thanks and Best regards!</i>
                    <br>
                    <br>
                    <div class="vp_notes">
                        <div>
                            <div>
                                <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                            </div>
                            <div>
                                <strong>
                                    (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                </strong>
                                <br>
                                <i>
                                    (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                </i>
                            </div>
                        </div>
                    </div>';

    V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                </div>
                <br>

                <br>
        </div>
    </div>
</body>';

  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
  /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
  || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
   f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</html>';

     V_EMAIL_TITLE :=  'NOTICE OF INSUFFICIENT FUNDS FOR RIGHT SUBSCRIPTION_' || VC.symbol;
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_CAID, VC.cifno , NULL, null, TRUNC(SYSDATE), 'MB32',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;

END LOOP;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_CHANGE_PASSWORD_SUCCESSFUL

(
 P_EMAIL IN VARCHAR2,
 P_FULLNAME IN VARCHAR2,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);

V_COUNT NUMBER;

BEGIN
P_RETURN := 0;
pkg_log.logmsg('pkg_ca_email.proc_change_password_successful: p_email ' || p_email || ' p_fullname ' || P_FULLNAME);

V_EMAIL_CONTENT := '<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Password change notification</title>
    <style>
      body {
        font-family: Arial, sans-serif;
        font-size: 14px;
        color: #444444;
      }
      .container {
        max-width: 600px;
        margin: 0 auto;
        padding: 20px;
        background-color: #f8f8f8;
        border: 1px solid #dddddd;
      }
      h1 {
        font-size: 20px;
        margin-top: 0;
      }
      p {
        margin-top: 0;
      }
    </style>
  </head>
  <body>
    <div class="container">
      <h1>Password changed successfully!</h1>
      <p>Dear Mr/Ms ' ||  P_FULLNAME || ',</p>
      <p>Thank you for requesting on HDBank Webclient Custody.</p>
      <p>Your password has been successfully changed at ' || TO_CHAR(SYSDATE, 'DD/MM/YYYY') || '.</p>
      <p>Please do not reply this email. This is an automatic email from our system.</p>
      <p>Best regards,</p>
      <p>HDBANK</p>
    </div>
  </body>
</html>
';

V_EMAIL_TITLE := 'PASSWORD CHANGE';

INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, NULL, NULL , NULL, P_EMAIL, TRUNC(SYSDATE), NULL ,V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;

COMMIT;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_USER_INFO

(
 P_EMAIL IN VARCHAR2,
 P_USERNAME IN VARCHAR2,
 P_PASSWORD IN VARCHAR2,
 P_FULLNAME IN VARCHAR2,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);

V_COUNT NUMBER;

BEGIN
P_RETURN := 0;

V_EMAIL_CONTENT := '<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Registration confirmation</title>
    <style>
      body {
        font-family: Arial, sans-serif;
        font-size: 14px;
        color: #444444;
      }
      .container {
        max-width: 600px;
        margin: 0 auto;
        padding: 20px;
        background-color: #f8f8f8;
        border: 1px solid #dddddd;
      }
      h1 {
        font-size: 20px;
        margin-top: 0;
      }
      p {
        margin-top: 0;
      }
      .login-info {
        margin-top: 20px;
        border: 1px solid #dddddd;
        padding: 10px;
        background-color: #f0f0f0;
      }
      .login-info p {
        margin-top: 5px;
      }
      .login-link {
        margin-top: 20px;
      }
    </style>
  </head>
  <body>
    <div class="container">
      <h1>Registration confirmation</h1>
      <p>Dear Mr/Ms ' || P_FULLNAME || ',</p>
      <p>Thank you for registering HDBank Webclient Custody.</p>
      <div class="login-info">
        <p>Your login information is:</p>
        <p>Username: '|| P_USERNAME || '</p>
        <p>Password: '|| P_PASSWORD || '</p>
      </div>
      <div class="login-link">
        <p>Please log in this link <a href="https://neobizplus.HDBank.com.vn/vss/authentication/login">https://neobizplus.HDBank.com.vn/vss/authentication/login</a> and follow instruction to change your password.</p>
      </div>
      <p>Please do not reply this email. This is an automatic email from our system.</p>
      <p>Best regards,</p>
      <p>HDBANK</p>
    </div>
  </body>
</html>
';

V_EMAIL_TITLE := 'Registration confirmation';

INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, NULL, NULL , NULL, P_EMAIL, TRUNC(SYSDATE), NULL ,V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE) ;

COMMIT;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_EMAIL_VSD

(
 P_TRANID IN NUMBER,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);
V_TLTXCD VARCHAR(10);
V_AFACCTID NUMBER;
V_REMARK  varchar(500);
V_EMAIL varchar(100);
V_SQL varchar(500);
V_CIFNO VARCHAR2(30);
V_AFACCTNO varchar(100);
V_AFNAME varchar(100);
V_TYPE_XUATNHAP_KHO varchar(100);
V_RS_TYPE_XUATNHAP_KHO varchar(200);
V_STRING varchar(200);

V_AFNO_TKC1_2266 varchar(100);
V_AFNAME_TKC1_2266 varchar(100);
V_AFNO_TKC2_2266 varchar(100);
V_AFNAME_TKC2_2266 varchar(100);
V_CIFNO_TKC2_2266 VARCHAR2(30);
V_REFAFACCTID_TKC2_2266 number;

V_AFNO_TKC2_SENDER varchar(100);
V_AFNAME_TKC2_SENDER varchar(100);
V_AFNO_TKC2_RECIVER varchar(100);
V_AFNAME_TKC2_RECIVER varchar(100);
 BEGIN

P_RETURN := 0;

PKG_LOG.LOGMSG('P_TRANID H1 TEST: ' || P_TRANID);

SELECT s.tltxcd INTO V_TLTXCD FROM setran s WHERE s.tranid = P_TRANID;

IF(V_TLTXCD = '2223') THEN

FOR VC IN ( SELECT ROW_NUMBER() OVER (ORDER BY s.tranid) AS STT, s.tranid,s.MODIFIED_DATE,s.afacctid,s.AFACCTNO,s.SYMBOL,s.SEACCTID,s.QUANTITY,s.RESTRICTEDQTTY,s.tltxcd,af.cifno,af.afname,cf.email,s.TXTYPE,
         (CASE
              WHEN s.TLTXCD = '2223' THEN (CASE WHEN s.TXTYPE LIKE '%|13' AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                                WHEN s.TXTYPE LIKE '%|13' AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                                WHEN s.TXTYPE LIKE '%|12' AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                                ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                             END)

          END) AS type, AG.CO_AFACCTID AS AFACCTID_RECIVER,AG.AFACCTID AS AFACCTID_SENDER
         FROM setran s
         INNER JOIN afmast af ON  af.afacctid = s.afacctid
         INNER JOIN cfmast cf ON af.CIFNO =  cf.CIFNO AND cf.DELETED = 0
         INNER JOIN (
            SELECT T.TRANID,T.CO_AFACCTID, T.AFACCTID FROM SETRAN T, AFMAST A,AFMAST A1
            WHERE T.TRANID = P_TRANID AND T.DELETED = 0 AND T.AFACCTID = A.AFACCTID AND T.CO_AFACCTID = A1.AFACCTID
         ) AG ON AG.TRANID = s.TRANID WHERE s.tranid = P_TRANID
)
LOOP
   FOR Lcntr IN 1..2
    LOOP
         IF(Lcntr = 1) THEN
            V_AFACCTID := VC.AFACCTID_SENDER;
            V_REMARK := 'Chuyển khoản/Chuyển nhượng chứng khoán <span class="en">(Securities transferred)</span>';
             SELECT cf.email,cf.CIFNO,af.afacctno,af.afname INTO V_EMAIL,V_CIFNO,V_AFACCTNO,V_AFNAME FROM afmast af INNER JOIN cfmast cf ON af.cifno = cf.cifno WHERE af.AFACCTID = V_AFACCTID;
          END IF;
         IF(Lcntr = 2) THEN
            V_AFACCTID := VC.AFACCTID_RECIVER;
            V_REMARK := 'Chuyển khoản/Chuyển nhượng chứng khoán <span class="en">(Securities transferred)</span>';
            SELECT cf.email,cf.CIFNO,af.afacctno,af.afname INTO V_EMAIL,V_CIFNO,V_AFACCTNO,V_AFNAME FROM afmast af INNER JOIN cfmast cf ON af.cifno = cf.cifno WHERE af.AFACCTID = V_AFACCTID;
         END IF;

         V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td, th {
            border: 1px solid #000;
            padding: 10px;
            vertical-align: middle;
        }

        th {
            background-color: #d6d6c2;
            font-weight: bold;
            text-align: center;
        }

        td {
            text-align: left;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .margin_Range {
            margin: 10px 0;
        }

        .HDB-header {
            margin-top: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .HDB-header img {
            width: 180px;
            height: auto;
        }

        .HDB-header .info {
            flex: 1;
            text-align: left;
            font-size: 14px;
            line-height: 1.4;
        }

        .contact-text {
            margin-top: 10px;
            line-height: 1.5;
        }

        .bank-footer-text {
            color: #d71920;
            font-weight: bold;
            margin-top: 30px;
            line-height: 1.4;
            text-align: left;
        }

        .disclaimer {
            margin-top: 30px;
            font-size: 12px;
            color: #666;
            line-height: 1.5;
            text-align: justify;
        }

        .italic {
            font-style: italic;
        }

        .en {
            font-style: italic;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">

        <!-- PHẦN MỞ ĐẦU -->
        <div class="margin_Range">
            <p>Kính gửi <strong>'||VC.afname||'</strong>,</p>
            <p class="en">Dear <strong>'||VC.afname||'</strong>,</p>
            <br>
            <p>
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL' )||' xin thông báo giao dịch đã được hoàn tất
                theo yêu cầu của Quý Khách hàng với các thông tin như sau:
            </p>
            <p class="en">
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL_EN' )||' would like to announce that
                the transaction has been completed at the request of the customer with the following details:
            </p>
        </div>

        <!-- BẢNG GIAO DỊCH -->
        <div class="HDB-content">
            <div style="overflow: auto;">
                <table>
                    <tr>
                        <th>STT<br><span class="en">(No.)</span></th>
                        <th>Ngày hiệu lực<br><span class="en">(Effective Date)</span></th>
                        <th>CIF</th>
                        <th>Chủ tài khoản<br><span class="en">(Account Holder)</span></th>
                        <th>Số tài khoản<br><span class="en">(Account Number)</span></th>
                        <th>Mã CK<br><span class="en">(Ticker)</span></th>
                        <th>Trạng thái<br><span class="en">(Status)</span></th>
                        <th>Số lượng<br><span class="en">(Quantity)</span></th>
                        <th>Ghi chú<br><span class="en">(Remark)</span></th>
                    </tr>
                    <tr>
                        <td>'||VC.STT||'</td>
                        <td>'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</td>
                        <td>'||VC.cifno||'</td>
                        <td>'||VC.afname||'</td>
                        <td>'||VC.AFACCTNO||'</td>
                        <td>'||VC.symbol||'</td>
                        <td>'||VC.type||'</td>
                        <td>'||(vc.QUANTITY + vc.RESTRICTEDQTTY)||'</td>
                        <td>'||V_REMARK||'</td>
                    </tr>
                </table>
                <br>
            </div>


            <!-- THÔNG TIN LIÊN HỆ -->
            <div class="contact-text">
                <p>
                    Để biết thêm chi tiết, xin vui lòng liên hệ với Bộ phận Lưu ký Chứng khoán qua Số điện thoại '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    hoặc gửi email về địa chỉ '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' để được hỗ trợ.
                </p>
                <p class="en">
                    For more information, please contact the Securities Depository Department at phone number '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    or send an email to '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' for assistance.
                </p>
                <br>
                <p>Trân trọng thông báo,</p>
                <p class="en">Sincerely yours,</p>
            </div>
        </div>

        <!-- TÊN NGÂN HÀNG -->
        <div class="bank-footer-text">
            <p>'||f_getvalues_sysparam('ONLINE', 'BANK_NAME' )||'</p>
            <p class="en">'||f_getvalues_sysparam('ONLINE', 'BANK_NAME_ENG' )||'</p>
        </div>

        <!-- HEADER Ở CUỐI TRANG -->
        <div class="HDB-header">
            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="HDBank Logo">
            <div class="info italic">
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS_ENG' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'</span>
                <span class="block">E: '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL')||' | W: '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
            </div>
        </div>

        <!-- GHI CHÚ BẢO MẬT -->
        <div class="disclaimer">
            <p>
                Thông tin có trong thông báo này chỉ dành riêng cho cá nhân hoặc tổ chức được gửi đến và những người được ủy quyền nhận. Mọi hành vi tiết lộ, sao chép, phân phối hoặc sử dụng thông tin
                này đều bị cấm và có thể vi phạm pháp luật. Nếu bạn không phải là người nhận, vui lòng xóa bản gốc và mọi bản sao của thông báo này, và chúng tôi xin lỗi vì bất kỳ sự bất tiện gây ra.
                Vui lòng không trả lời email này vì đây là email được gửi tự động.
            </p>
            <p>
                The information contained in this communication is intended solely for the use of the individual or entity to whom it is addressed and others authorized to receive it. Any disclosure,
                copy, distribution or action taken in reliance on it is prohibited and may be unlawful. If you are not an intended recipient, please delete the original and any copy of this message,
                and accept our apologies for any inconvenience. Please do not respond to this email as this email is sent automatically.
            </p>
        </div>

    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

  V_EMAIL_TITLE :=  'XÁC NHẬN GIAO DỊCH CHỨNG KHOÁN/ SECURITIES TRANSACTION CONFIRMATION';
  PKG_LOG.LOGMSG('P_TRANID_4: ' || P_TRANID);
  INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
   VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, V_CIFNO , vc.SEACCTID, V_EMAIL, TRUNC(SYSDATE), 'EMAIL_VSD',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,V_AFACCTID);

 END LOOP;
PKG_LOG.LOGMSG('P_TRANID_5: ' || P_TRANID);
END LOOP;
end if;


IF(V_TLTXCD = '2266') THEN -- <span class="en"></span>

FOR VC IN ( SELECT ROW_NUMBER() OVER (ORDER BY se.tranid) AS STT, se.TRANID,af.afname,af.cifno,se.SEACCTID, NVL(se.QUANTITY, 0) QUANTITY, NVL(se.RESTRICTEDQTTY, 0) RESTRICTEDQTTY, NVL(se.COSTPRICE, 0)
 COSTPRICE, se.CO_AFACCTID, se.CO_SEACCTID, se.AFACCTID, se.SECID, se.SYMBOL, se.TXTYPE, se.AFACCTNO, se.CO_AFACCTNO, se.TXDESC,se.TLTXCD,se.modified_date,
 se.BUSDATE,se.TXDATE,se.OVRRQS,(
             CASE
                WHEN se.TLTXCD = '2266' THEN (CASE WHEN se.TXTYPE like '%|13' AND se.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                                   WHEN se.TXTYPE like '%|13' AND se.RESTRICTEDQTTY > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                                   WHEN se.TXTYPE like '%|12' AND se.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                                   ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                                END)
             END ) AS type
           FROM SETRAN se
           INNER JOIN afmast af ON af.afacctid = se.afacctid
           WHERE se.TRANID = P_TRANID AND se.DELETED = 0 )
LOOP
 V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td, th {
            border: 1px solid #000;
            padding: 10px;
            vertical-align: middle;
        }

        th {
            background-color: #d6d6c2;
            font-weight: bold;
            text-align: center;
        }

        td {
            text-align: left;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .margin_Range {
            margin: 10px 0;
        }

        .HDB-header {
            margin-top: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .HDB-header img {
            width: 180px;
            height: auto;
        }

        .HDB-header .info {
            flex: 1;
            text-align: left;
            font-size: 14px;
            line-height: 1.4;
        }

        .contact-text {
            margin-top: 10px;
            line-height: 1.5;
        }

        .bank-footer-text {
            color: #d71920;
            font-weight: bold;
            margin-top: 30px;
            line-height: 1.4;
            text-align: left;
        }

        .disclaimer {
            margin-top: 30px;
            font-size: 12px;
            color: #666;
            line-height: 1.5;
            text-align: justify;
        }

        .italic {
            font-style: italic;
        }

        .en {
            font-style: italic;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">

        <!-- PHẦN MỞ ĐẦU -->
        <div class="margin_Range">
            <p>Kính gửi <strong>'||VC.afname||'</strong>,</p>
            <p class="en">Dear <strong>'||VC.afname||'</strong>,</p>
            <br>
            <p>
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL' )||' xin thông báo giao dịch đã được hoàn tất
                theo yêu cầu của Quý Khách hàng với các thông tin như sau:
            </p>
            <p class="en">
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL_EN' )||' would like to announce that
                the transaction has been completed at the request of the customer with the following details:
            </p>
        </div>';

        IF (V_TLTXCD = '2266') THEN

            SELECT COUNT(0) INTO V_COUNT FROM ( SELECT DISTINCT  CIFNO, REFAFACCTID FROM afmast WHERE AFACCTID = vc.AFACCTID OR AFACCTID = vc.CO_AFACCTID AND AFLEVEL = '2' );
             IF (V_COUNT = 1) THEN

                SELECT DISTINCT CIFNO, REFAFACCTID INTO V_CIFNO_TKC2_2266,V_REFAFACCTID_TKC2_2266  FROM afmast
                WHERE AFACCTID = vc.AFACCTID OR AFACCTID = vc.CO_AFACCTID AND AFLEVEL = '2';-- lấy ra dlieu để check ra tkc1

                SELECT af.AFACCTNO,af.AFNAME,cf.email INTO V_AFNO_TKC1_2266,V_AFNAME_TKC1_2266,V_EMAIL  FROM afmast af INNER JOIN cfmast cf ON cf.cifno = af.cifno WHERE af.cifno = V_CIFNO_TKC2_2266 AND  af.AFLEVEL='1' AND af.AFACCTID = V_REFAFACCTID_TKC2_2266; -- laáy ra tt của tkc1

                SELECT  af.afacctno,af.afname INTO V_AFNO_TKC2_SENDER,V_AFNAME_TKC2_SENDER  FROM afmast af  WHERE af.AFACCTID = vc.AFACCTID;

                SELECT  af.afacctno,af.afname INTO V_AFNO_TKC2_RECIVER,V_AFNAME_TKC2_RECIVER  FROM afmast af  WHERE af.AFACCTID = vc.CO_AFACCTID;

                V_REMARK := 'Chuyển khoản giữa hai tài khoản cấp 2 <span class="en">(Transfer between sub-accounts)</span>';

             END IF;

        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
        <!-- BẢNG GIAO DỊCH -->
        <div class="HDB-content">
            <div style="overflow: auto;">
                <table>
                    <tr>
                        <th>STT<br><span class="en">(No.)</span></th>
                        <th>Ngày hiệu lực<br><span class="en">(Effective Date)</span></th>
                        <th>CIF</th>
                        <th>Chủ tài khoản<br><span class="en">(Account Holder)</span></th>
                        <th>Số tài khoản<br><span class="en">(Account Number)</span></th>
                        <th>Mã CK<br><span class="en">(Ticker)</span></th>
                        <th>Trạng thái<br><span class="en">(Status)</span></th>
                        <th>Số lượng<br><span class="en">(Quantity)</span></th>
                        <th>Ghi chú<br><span class="en">(Remark)</span></th>
                    </tr>
                    <tr>
                        <td>'||VC.STT||'</td>
                        <td>'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</td>
                        <td>'||VC.cifno||'</td>
                        <td>'||VC.afname||'</td>
                        <td>'||VC.AFACCTNO||'</td>
                        <td>'||VC.symbol||'</td>
                        <td>'||VC.type||'</td>
                        <td>'||(vc.QUANTITY + vc.RESTRICTEDQTTY)||'</td>
                        <td>'||V_REMARK||'</td>
                    </tr>
                </table>
                <br>
            </div>


            <!-- THÔNG TIN LIÊN HỆ -->
            <div class="contact-text">
               <p>
                    Để biết thêm chi tiết, xin vui lòng liên hệ với Bộ phận Lưu ký Chứng khoán qua Số điện thoại '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    hoặc gửi email về địa chỉ '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' để được hỗ trợ.
                </p>
                <p class="en">
                    For more information, please contact the Securities Depository Department at phone number '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    or send an email to '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' for assistance.
                </p>
                <br>
                <p>Trân trọng thông báo,</p>
                <p class="en">Sincerely yours,</p>
            </div>
        </div>

        <!-- TÊN NGÂN HÀNG -->
        <div class="bank-footer-text">
            <p>'||f_getvalues_sysparam('ONLINE', 'BANK_NAME' )||'</p>
            <p class="en">'||f_getvalues_sysparam('ONLINE', 'BANK_NAME_ENG' )||'</p>
        </div>

        <!-- HEADER Ở CUỐI TRANG -->
        <div class="HDB-header">
            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="HDBank Logo">
            <div class="info italic">
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS_ENG' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL')||' | '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
            </div>
        </div>

        <!-- GHI CHÚ BẢO MẬT -->
        <div class="disclaimer">
            <p>
                Thông tin có trong thông báo này chỉ dành riêng cho cá nhân hoặc tổ chức được gửi đến và những người được ủy quyền nhận. Mọi hành vi tiết lộ, sao chép, phân phối hoặc sử dụng thông tin
                này đều bị cấm và có thể vi phạm pháp luật. Nếu bạn không phải là người nhận, vui lòng xóa bản gốc và mọi bản sao của thông báo này, và chúng tôi xin lỗi vì bất kỳ sự bất tiện gây ra.
                Vui lòng không trả lời email này vì đây là email được gửi tự động.
            </p>
            <p>
                The information contained in this communication is intended solely for the use of the individual or entity to whom it is addressed and others authorized to receive it. Any disclosure,
                copy, distribution or action taken in reliance on it is prohibited and may be unlawful. If you are not an intended recipient, please delete the original and any copy of this message,
                and accept our apologies for any inconvenience. Please do not respond to this email as this email is sent automatically.
            </p>
        </div>';
        END IF;

        V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';

  V_EMAIL_TITLE :=  'XÁC NHẬN GIAO DỊCH CHỨNG KHOÁN/ SECURITIES TRANSACTION CONFIRMATION';
  INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
  VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , vc.SEACCTID, V_EMAIL, TRUNC(SYSDATE), 'EMAIL_VSD',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.afacctid);

 END LOOP;
END IF;



IF (V_TLTXCD != '2223' AND V_TLTXCD != '2266' ) THEN

    IF V_TLTXCD = '2291' OR V_TLTXCD = '2295' THEN
         SELECT TXTYPE into V_TYPE_XUATNHAP_KHO FROM setran WHERE TRANID=P_TRANID;
         V_STRING := 'Giấy chứng nhận sở hữu (Số seri 0) <span class="en">(Certificate (Serial No. 0))</span>';
         V_RS_TYPE_XUATNHAP_KHO := REPLACE(V_STRING, '0', SUBSTR(V_TYPE_XUATNHAP_KHO, 1, INSTR(V_TYPE_XUATNHAP_KHO, '|') - 1));
    END IF;

FOR VC IN (
SELECT ROW_NUMBER() OVER (ORDER BY s.tranid) AS STT, s.tranid,s.MODIFIED_DATE,s.afacctid,s.AFACCTNO,s.SYMBOL,s.SEACCTID,s.QUANTITY,s.RESTRICTEDQTTY,s.tltxcd,af.cifno,af.afname,cf.email,s.TXTYPE,
  (CASE WHEN s.TLTXCD = '2213' THEN 'Rút lưu ký chứng khoán <span class="en">(Withdraw securities from depository)</span>'
        WHEN s.TLTXCD = '2205' THEN 'Gửi lưu ký chứng khoán tại VSDC <span class="en">(Deposit securities at VSDC)</span>'
        WHEN s.TLTXCD = '2223' THEN 'Chuyển khoản/Chuyển nhượng chứng khoán <span class="en">(Securities transferred)</span>'
        WHEN s.TLTXCD = '2226' THEN 'Chuyển khoản/Chuyển nhượng chứng khoán <span class="en">(Securities transferred)</span>'
        WHEN s.TLTXCD = '2230' THEN 'Cầm cố <span class="en">(Pledged)</span>'
        WHEN s.TLTXCD = '2245' THEN 'Giải toả cầm cố <span class="en">(Unpledged)</span>'
        WHEN s.TLTXCD = '2253' THEN 'Chuyển khoản/Chuyển nhượng chứng khoán <span class="en">(Securities transferred)</span>'
        WHEN s.TLTXCD = '2241' THEN 'Phong toả <span class="en">(Blocked)</span>'
        WHEN s.TLTXCD = '2242' THEN 'Giải toả <span class="en">(Released)</span>'
        WHEN s.TLTXCD = '2227' THEN 'Nhận chứng khoán được chuyển khoản/chuyển nhượng <span class="en">(Receive securities transferred)</span>'
        WHEN s.TLTXCD = '2266' THEN 'Chuyển khoản giữa hai tài khoản cấp 2 <span class="en">(Transfer between sub-accounts)</span>'
        WHEN s.TLTXCD = '2291' THEN 'Gửi chứng khoán vào kho lưu ký <span class="en">(Deposit of physical securities)</span>'
        WHEN s.TLTXCD = '2295' THEN 'Rút chứng khoán khỏi kho lưu ký <span class="en">(Withdrawal of physical securities)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 10 THEN 'Mua chứng khoán OTC <span class="en">(Buy OTC securities)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 11 THEN 'Bán chứng khoán OTC <span class="en">(Sell OTC securities)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 12 THEN 'Chứng khoán OTC – Cổ phiếu thưởng <span class="en">(OTC securities - Bonus shares)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 13 THEN 'Chứng khoán OTC – Quyền mua <span class="en">(OTC securities - Rights issue)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 14 THEN 'Chứng khoán OTC – Cổ tức bằng cổ phiếu <span class="en">(OTC securities - Stock dividend)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 15 THEN 'Chứng khoán OTC - Nhận chứng khoán được chuyển khoản/chuyển nhượng <span class="en">(OTC securities - Receive securities transferred)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 16 THEN 'Chứng khoán OTC - Chuyển khoản/chuyển nhượng <span class="en">(OTC securities - Outward transfer)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 17 THEN 'Chứng khoán OTC – Lưu ký <span class="en">(OTC securities - Deposit)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 18 THEN 'Chứng khoán OTC – Rút lưu ký <span class="en">(OTC securities - Withdraw)</span>'
        WHEN s.TLTXCD = '2294' AND s.TXTYPE = 19 THEN 'Chứng khoán OTC – Sự kiện quyền <span class="en">(OTC securities - CA)</span>'
  END) AS remark,

  (CASE
      WHEN s.TLTXCD = '2213' THEN (CASE WHEN s.TXTYPE = 13 AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE = 13 AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE = 12 AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2205' THEN (CASE WHEN s.TXTYPE = 13 AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE = 13 AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE = 12 AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2223' THEN (CASE WHEN s.TXTYPE LIKE '%|13' AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE LIKE '%|13' AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE LIKE '%|12' AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2226' THEN (CASE WHEN s.TXTYPE LIKE '%|13' AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE LIKE '%|13' AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        when s.TXTYPE LIKE '%|12' and s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        else 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2227' THEN (CASE WHEN s.TXTYPE LIKE '%|13' AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE LIKE '%|13' AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE LIKE '%|12' AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2230' THEN (CASE WHEN s.TXTYPE = 13 AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE = 13 AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE = 12 AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2245' THEN (CASE WHEN s.TXTYPE = 13 AND s.QUANTITY > 0 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
                                        WHEN s.TXTYPE = 13 AND s.RESTRICTEDQTTY  > 0 THEN 'Hạn chế chuyển nhượng <span class="en">(Restricted from transferring)</span>'
                                        WHEN s.TXTYPE = 12 AND s.QUANTITY > 0 THEN 'Chờ giao dịch <span class="en">(Waiting for first trading day)</span>'
                                        ELSE 'Chờ giao dịch HCCN <span class="en">(Waiting for first trading day - Restricted)</span>'
                                    END)

      WHEN s.TLTXCD = '2253' THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2241' THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2242' THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 10 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 11 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 12 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 13 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 14 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 15 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 16 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 17 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 18 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2294' AND s.TXTYPE = 19 THEN 'Tự do chuyển nhượng <span class="en">(Transferable)</span>'
      WHEN s.TLTXCD = '2291' THEN V_RS_TYPE_XUATNHAP_KHO
      WHEN s.TLTXCD = '2295' THEN V_RS_TYPE_XUATNHAP_KHO
  END) AS TYPE

 FROM setran s
 INNER JOIN afmast af ON  af.afacctid = s.afacctid
 INNER JOIN cfmast cf ON af.CIFNO =  cf.CIFNO AND cf.DELETED = 0
 WHERE s.tranid = P_TRANID
)
LOOP

  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td, th {
            border: 1px solid #000;
            padding: 10px;
            vertical-align: middle;
        }

        th {
            background-color: #d6d6c2;
            font-weight: bold;
            text-align: center;
        }

        td {
            text-align: left;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .margin_Range {
            margin: 10px 0;
        }

        .HDB-header {
            margin-top: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
        }

        .HDB-header img {
            width: 180px;
            height: auto;
        }

        .HDB-header .info {
            flex: 1;
            text-align: left;
            font-size: 14px;
            line-height: 1.4;
        }

        .contact-text {
            margin-top: 10px;
            line-height: 1.5;
        }

        .bank-footer-text {
            color: #d71920;
            font-weight: bold;
            margin-top: 30px;
            line-height: 1.4;
            text-align: left;
        }

        .disclaimer {
            margin-top: 30px;
            font-size: 12px;
            color: #666;
            line-height: 1.5;
            text-align: justify;
        }

        .italic {
            font-style: italic;
        }

        .en {
            font-style: italic;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">

        <!-- PHẦN MỞ ĐẦU -->
        <div class="margin_Range">
            <p>Kính gửi <strong>'||VC.afname||'</strong>,</p>
            <p class="en">Dear <strong>'||VC.afname||'</strong>,</p>
            <br>
            <p>
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL' )||' xin thông báo giao dịch đã được hoàn tất
                theo yêu cầu của Quý Khách hàng với các thông tin như sau:
            </p>
            <p class="en">
                '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_NAME_FULL_EN' )||' would like to announce that
                the transaction has been completed at the request of the customer with the following details:
            </p>
        </div>

        <!-- BẢNG GIAO DỊCH -->
        <div class="HDB-content">
            <div style="overflow: auto;">
                <table>
                    <tr>
                        <th>STT<br>(No.)</th>
                        <th>Ngày hiệu lực<br>(Effective Date)</th>
                        <th>CIF</th>
                        <th>Chủ tài khoản<br>(Account Holder)</th>
                        <th>Số tài khoản<br>(Account Number)</th>
                        <th>Mã CK<br>(Ticker)</th>
                        <th>Trạng thái<br>(Status)</th>
                        <th>Số lượng<br>(Quantity)</th>
                        <th>Ghi chú<br>(Remark)</th>
                    </tr>
                    <tr>
                        <td>'||VC.STT||'</td>
                        <td>'||TO_CHAR(VC.modified_date, 'DD/MM/YYYY')||'</td>
                        <td>'||VC.cifno||'</td>
                        <td>'||VC.afname||'</td>
                        <td>'||VC.AFACCTNO||'</td>
                        <td>'||VC.symbol||'</td>
                        <td>'||VC.type||'</td>
                        <td>'||(vc.QUANTITY + vc.RESTRICTEDQTTY)||'</td>
                        <td>'||VC.remark||'</td>
                    </tr>
                </table>
                <br>
            </div>


            <!-- THÔNG TIN LIÊN HỆ -->
            <div class="contact-text">
               <p>
                    Để biết thêm chi tiết, xin vui lòng liên hệ với Bộ phận Lưu ký Chứng khoán qua Số điện thoại '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    hoặc gửi email về địa chỉ '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' để được hỗ trợ.
                </p>
                <p class="en">
                    For more information, please contact the Securities Depository Department at phone number '||f_getvalues_sysparam('BANK_CONFIG', 'BANK_PHONE' )||'
                    or send an email to '||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL' )||' for assistance.
                </p>
                <br>
                <p>Trân trọng thông báo,</p>
                <p class="en">Sincerely yours,</p>
            </div>
        </div>

        <!-- TÊN NGÂN HÀNG -->
        <div class="bank-footer-text">
            <p>'||f_getvalues_sysparam('ONLINE', 'BANK_NAME' )||'</p>
            <p class="en">'||f_getvalues_sysparam('ONLINE', 'BANK_NAME_ENG' )||'</p>
        </div>

        <!-- HEADER Ở CUỐI TRANG -->
        <div class="HDB-header">
            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="HDBank Logo">
            <div class="info italic">
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS_ENG' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'</span>
                <span class="block">'||f_getvalues_sysparam('ONLINE', 'BANK_EMAIL')||' | '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
            </div>
        </div>

        <!-- GHI CHÚ BẢO MẬT -->
        <div class="disclaimer">
            <p>
                Thông tin có trong thông báo này chỉ dành riêng cho cá nhân hoặc tổ chức được gửi đến và những người được ủy quyền nhận. Mọi hành vi tiết lộ, sao chép, phân phối hoặc sử dụng thông tin
                này đều bị cấm và có thể vi phạm pháp luật. Nếu bạn không phải là người nhận, vui lòng xóa bản gốc và mọi bản sao của thông báo này, và chúng tôi xin lỗi vì bất kỳ sự bất tiện gây ra.
                Vui lòng không trả lời email này vì đây là email được gửi tự động.
            </p>
            <p>
                The information contained in this communication is intended solely for the use of the individual or entity to whom it is addressed and others authorized to receive it. Any disclosure,
                copy, distribution or action taken in reliance on it is prohibited and may be unlawful. If you are not an intended recipient, please delete the original and any copy of this message,
                and accept our apologies for any inconvenience. Please do not respond to this email as this email is sent automatically.
            </p>
        </div>

    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
    V_EMAIL_TITLE :=  'XÁC NHẬN GIAO DỊCH CHỨNG KHOÁN/ SECURITIES TRANSACTION CONFIRMATION';
     INSERT INTO ts_email_customer (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_TRANID, VC.cifno , vc.SEACCTID, EMAIL.email, TRUNC(SYSDATE), 'EMAIL_VSD',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;

END LOOP;
END IF;

COMMIT;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   RAISE;
END;

    PROCEDURE PROC_REPORT_POSITION
    (
        P_AFACCTID IN NUMBER,
        P_DATE IN VARCHAR2,
        P_LINKBC IN VARCHAR2,
        P_LOG_TRANID IN NUMBER,
        P_RETURN OUT NUMBER
    )
    IS
        -- Biến CLOB để lưu template thô từ DB
        V_TEMPLATE_CLOB     CLOB;

        -- Biến CLOB để lưu nội dung email sau khi thay thế placeholders
        V_EMAIL_CONTENT     CLOB := '';

        V_EMAIL_TITLE       VARCHAR2(500);
        V_LINK              VARCHAR2(200);
        V_REPORT_DATE_TEXT_EN  VARCHAR2(200); -- Ví dụ: "November 10, 2025"
        V_REPORT_DATE_TEXT_VN  VARCHAR2(200); -- Ví dụ: "Ngày 11, tháng 11, năm 2025"
        V_REPORT_DATE_DDMMYYYY VARCHAR2(10); -- Ví dụ: "10/11/2025"

        -- Biến cho việc xử lý ngày tháng
        v_month_en          VARCHAR2(20);
        v_month             VARCHAR2(5);

        -- Hằng số cho template type
        C_EMAIL_TYPE        CONSTANT VARCHAR2(50) := 'REPORT_POSITION';

        v_ts_email_customer_id number;

        v_bank_address varchar(1000);
        v_bank_phone varchar(50);
        v_bank_fax varchar(50);
        v_bank_swift varchar(50);
        v_bank_website varchar(200);
    BEGIN
        -- pkg_log.logmsg('hungnd_trace: Chay vao day chua?');
        pkg_log.logmsg('P_AFACCTID: ' || P_AFACCTID || ', P_DATE: ' || P_DATE || ', P_LINKBC: ' || P_LINKBC || ', P_LOG_TRANID: ' || P_LOG_TRANID);
        P_RETURN := 0;

        -- 1. Xử lý logic ngày tháng để tạo chuỗi văn bản
        -- Giả sử f_busdate là một function trả về ngày giao dịch
        SELECT TO_CHAR(f_busdate, 'MM') INTO v_month FROM DUAL;

        select s.paramvalue into v_bank_address from sysparams s where s.paramgrp = 'BANK_CONFIG' and s.paramname = 'BANK_ADDRESS';
        select s.paramvalue into v_bank_phone from sysparams s where s.paramgrp = 'BANK_CONFIG' and s.paramname = 'BANK_PHONE';
        select s.paramvalue into v_bank_fax from sysparams s where s.paramgrp = 'BANK_CONFIG' and s.paramname = 'BANK_FAX';
        select s.paramvalue into v_bank_swift from sysparams s where s.paramgrp = 'BANK_CONFIG' and s.paramname = 'BANK_SWIFT';
        select s.paramvalue into v_bank_website from sysparams s where s.paramgrp = 'BANK_CONFIG' and s.paramname = 'BANK_WEBSITE';

        CASE v_month
            WHEN '01' THEN v_month_en := 'January';
            WHEN '02' THEN v_month_en := 'February';
            WHEN '03' THEN v_month_en := 'March';
            WHEN '04' THEN v_month_en := 'April';
            WHEN '05' THEN v_month_en := 'May';
            WHEN '06' THEN v_month_en := 'June';
            WHEN '07' THEN v_month_en := 'July';
            WHEN '08' THEN v_month_en := 'August';
            WHEN '09' THEN v_month_en := 'September';
            WHEN '10' THEN v_month_en := 'October';
            WHEN '11' THEN v_month_en := 'November';
            WHEN '12' THEN v_month_en := 'December';
        END CASE;

        -- Tạo chuỗi ngày tháng hoàn chỉnh cho template
        V_REPORT_DATE_TEXT_EN := v_month_en || ' ' || TO_CHAR(f_busdate, 'DD') || ', ' || TO_CHAR(f_busdate, 'YYYY');
        V_REPORT_DATE_TEXT_VN := 'Ngày ' || to_char(sysdate, 'DD') || ', tháng ' || to_char(sysdate, 'MM') || ', năm ' || to_char(sysdate, 'YYYY');
        -- V_REPORT_DATE_DDMMYYYY := TO_CHAR(TO_DATE(P_DATE,'DD-MON-RR'), 'DD/MM/YYYY');

        -- 2. Lấy đường dẫn link report
        v_LINK := f_getvalues_sysparam('ONLINE','API_LOCAL') || '/home/download_allfileV3?documentID='||P_LINKBC;

        -- 3. Đọc Email Template từ DB
        BEGIN
            SELECT email_template INTO V_TEMPLATE_CLOB
            FROM HDB_DSB_OWNER_KRX.EMAIL_TEMPLATE
            WHERE email_type = C_EMAIL_TYPE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                PKG_LOG.LOGMSG('ERROR: Template ' || C_EMAIL_TYPE || ' khong ton tai trong DB.');
                P_RETURN := -2;
                RETURN;
        END;

        -- 4. Vòng lặp lấy thông tin khách hàng và gửi email
        FOR VC IN (
            SELECT s.AFACCTID, s.CIFNO, CFMAST.EMAIL, CFMAST.FULLNAME, s.AFACCTNO
            FROM AFMAST s
            INNER JOIN CFMAST ON CFMAST.CIFNO = s.CIFNO
            WHERE s.afacctid = P_AFACCTID
        )
        LOOP
            -- Khởi tạo nội dung email bằng template thô
            V_EMAIL_CONTENT := V_TEMPLATE_CLOB;

            -- Thay thế các placeholders (Sử dụng hàm REPLACE thay cho ||)
            -- Thay thế các placeholders tĩnh liên quan đến ngày tháng
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[NGAY_HEADER]', V_REPORT_DATE_TEXT_VN);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[REPORT_DATE_VI]', P_DATE);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[REPORT_DATE_EN]', P_DATE);

            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[LINK_URL]', v_LINK);

            -- Thay thế các placeholders động liên quan đến khách hàng (VC)
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[CUSTOMER_NAME]', VC.FULLNAME);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[CUSTOMER_NAME_EN]', VC.FULLNAME);
            -- V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[USER_AFACCTNO]', VC.AFACCTNO);

            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[BANK_ADDRESS]', v_bank_address);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[BANK_PHONE]', v_bank_phone);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[BANK_FAX]', v_bank_fax);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[BANK_SWIFT]', v_bank_swift);
            V_EMAIL_CONTENT := REPLACE(V_EMAIL_CONTENT, '[BANK_WEBSITE]', v_bank_website);

            -- Tạo tiêu đề email
            V_EMAIL_TITLE := 'Position report date ' || P_DATE;

            -- Vòng lặp gửi đến từng email (nếu có nhiều email phân cách bằng ;)
            FOR EMAIL IN (
                SELECT
                    REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL
            )
            LOOP
                IF EMAIL.email IS NOT NULL AND TRIM(EMAIL.email) IS NOT NULL THEN
                    select SEQ_EMAIL_CUSTOMER.NEXTVAL into v_ts_email_customer_id from dual;
                    -- Ghi vào bảng gửi email
                    INSERT INTO TS_EMAIL_CUSTOMER (
                        ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE,
                        MSGCONTENT, STATUS, SENDLOG, TITLE, AFACCTID
                    )
                    VALUES(
                        v_ts_email_customer_id, P_AFACCTID, VC.cifno, NULL, TRIM(EMAIL.email),
                        TRUNC(SYSDATE), C_EMAIL_TYPE, V_EMAIL_CONTENT, 'N', NULL, V_EMAIL_TITLE, VC.afacctid
                    );
                    update email_position_trans a set a.afacctid = P_AFACCTID, a.link_download = v_link, a.status = 'C', a.ts_email_customer_id = v_ts_email_customer_id where a.deleted = 0 and a.id = P_LOG_TRANID;
                END IF;
            END LOOP;
        END LOOP;

        COMMIT;
        PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);

    EXCEPTION
        WHEN OTHERS THEN
            P_RETURN := -1;
            PKG_LOG.LOGMSG(' TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:' || SQLCODE);
            RAISE;
    END;

PROCEDURE PROC_REPORT_POSITION_CKNY

(
 P_AFACCTID IN NUMBER,
 P_DATE IN VARCHAR2,
 P_LINKBC IN VARCHAR2,
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_USER_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

V_TRANID VARCHAR2(100);
v_LINK VARCHAR(200);
v_month_en VARCHAR(200);
v_month varchar(5);


BEGIN
P_RETURN := 0;
    select TO_CHAR(f_busdate, 'MM') into v_month from dual;
    if v_month = '01' then v_month_en := 'January';
    elsif v_month = '02'then v_month_en := 'February';
    elsif v_month = '03'then  v_month_en := 'March';
    elsif v_month = '04'then  v_month_en := 'April';
    elsif v_month = '05'then  v_month_en := 'May';
    elsif v_month = '06'then  v_month_en := 'June';
    elsif v_month = '07'then  v_month_en := 'July';
    elsif v_month = '08'then  v_month_en := 'August';
    elsif v_month = '09'then  v_month_en := 'September';
    elsif v_month = '10'then  v_month_en := 'October';
    elsif v_month = '11'then  v_month_en := 'November';
    elsif v_month = '12'then  v_month_en := 'December';
    end if;

   v_LINK := f_getvalues_sysparam('ONLINE', 'API_LOCAL' )||'//home/download_allfileV3?filename=%2FFILE_BC_CLIENT%2F'||P_LINKBC;

    V_TRANID := P_AFACCTID || '-' || P_DATE;
 FOR VC IN (
 select s.AFACCTID,s.CIFNO,CFMAST.EMAIL,CFMAST.FULLNAME,s.AFACCTNO from afmast s
    INNER JOIN CFMAST ON CFMAST.CIFNO = s.CIFNO /*INNER JOIN AFMAST AFCTQLQ ON CFMAST.FMCIFNO = AFCTQLQ.CIFNO AND AFCTQLQ.CIFTYPE='003'*/
 where s.afacctid = P_AFACCTID
 )
LOOP
  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Subject : Afternoon Position report date '||TO_CHAR(f_busdate,'DD/MM/YYYY')||' </title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            font-size: 16px;
        }
        body {
            font-size: 14px;
            color: #000;
        }

        .container {
            max-width: 1440px;
            margin-left: auto;
            margin-right: auto;
            padding: 10px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        td {
            border: 1px solid #000;
            padding: 10px;
        }

        .table-dash td {
            border:none;
        }

        .table-title {
            background-color: #00B541;
            font-weight: bold;
        }


        .text-label {
            display: block;
        }
        .text-sub {
            font-style: italic;
            font-size: 14px;
        }
        .title {
            font-size: 20px;
            color: #000;
        }

        .title-sub {
            font-style: italic;
            font-size: 18px;
            color: #000;
        }



        .overflow-hidden {
            overflow: hidden;
        }

        .italic {
            font-style: italic;
        }

        .text_backgr{
            background:  #d6d6c2;
        }

        .block {
            display: block;
        }

        .bold {
            font-weight: bold;
        }

        .text-right {
            text-align: right;
        }

        .text-center {
            text-align: center;
        }

        .right {
            float: right;
            margin: 10px 0;
        }

        .left {
            float: left;
            margin: 10px 0;
            width: 50%;
        }

        .w-50 {
            width: 50%;
        }
        .HDB-header-date{
            padding-top: 20px; text-align: right
        }
        .margin_Range{
            margin: 10px 0;
        }
        .vp_notes{
            margin: 0 -25px;
            border: solid 2px green;
            background: #d6d6c2;
        }
        .vp_notes > div{
            padding: 10px 10px;
        }
        .vp_notes > div > div > strong,i {
            font-size: 12px;
        }
    </style>
</head>

<body>
    <div class="container" style="margin: 0px 80px;">
        <div class="HDB-content">
            <div style="overflow: auto;">
                    <p>Dear valued customers</p>
                    <br>
                     <p>We send you a Position report on '|| v_month_en || TO_CHAR(f_busdate, 'DD') ||',' || TO_CHAR(f_busdate, 'YYYY')||' updated after settlement with the following information</p>
                    <br>
                    <p>Full name: '||VC.fullname||'</p>
                    <br>
                    <p>Account nuber: '||VC.AFACCTNO||'</p>
                    <br>
                    <p>If you have any questions or concerns, do not hesitate to let me know</p>
                    <br>
                     <a href="'||v_LINK||'">Link report</a>
                </div>
                <br>
                <br>
                <p>Thanks and Best regards,</p>
        </div>
    </div>
</body>';
  V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
  FOR EMAIL IN (SELECT
        REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
        FROM dual
        CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
  LOOP
    V_EMAIL_TITLE :=  'Afternoon Position report date '||TO_CHAR(f_busdate,'DD/MM/YYYY');
     INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_AFACCTID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'REPORT_POSITION',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,vc.afacctid) ;
  END LOOP;
END LOOP;
commit;
PKG_LOG.LOGMSG('V_RETURN: ' || P_RETURN);
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
   raise;
END;

PROCEDURE PROC_MB21_CANCEL(
    P_CAID IN NUMBER,
    P_RETURN OUT NUMBER
)
IS
    V_EMAIL_CONTENT CLOB := '';
    V_EMAIL_TITLE VARCHAR2(500);
    V_USER_MAIL VARCHAR2(100);
    V_LOGOGILE VARCHAR2(200);
    V_COUNT NUMBER;
    V_LOGO_PATH VARCHAR2(200);
    V_PAYMENTRATE NUMBER;
    V_TRANSACTIONTYPE VARCHAR2(200);
    V_SUBSERCURITIESID VARCHAR2(100);
    V_SHARE VARCHAR2(200);
    V_SHAREEN VARCHAR2(100);
    V_TRANFER VARCHAR2(100);
    V_TRANFERDL VARCHAR2(100);

    V_REPORTDATE VARCHAR2(100);
    V_ACTIONDATE VARCHAR2(100);
    V_EXPIRE_DATE VARCHAR2(100);
    V_TRFFROMDATE VARCHAR2(100);
    V_TRFTODATE VARCHAR2(100);
    V_REGDUEDATE VARCHAR2(100);
    V_PAYMENTDUEDATE VARCHAR2(100);

    V_CHECKV1 number;
    V_CHECKV2 number;
    V_CHECKV3 number;
    V_SQL varchar2(500);

    V_IS_SENT_EMAIL_EVENT varchar2(1);
BEGIN
    P_RETURN := 0;
SELECT NVL(IS_SENT_EMAIL_EVENT, 'N') IS_SENT_EMAIL_EVENT INTO V_IS_SENT_EMAIL_EVENT FROM CAMAST WHERE CAID = P_CAID AND DELETED = 0;
SELECT count(0) into V_CHECKV1  from (select count(s.afacctid) from ts_email_customer s where s.tranid = P_CAID AND s.status = 'A' group by s.afacctid);
 select count(0) into V_CHECKV2 from v_distributeview_mb21 s where s.caid = P_CAID;

IF( V_CHECKV2 >= V_CHECKV1 /*AND V_CHECKV3 = 0*/ AND V_IS_SENT_EMAIL_EVENT = 'Y') THEN
        pkg_log.logmsg('### debug');
         FOR VC IN (SELECT T.*,ma.MARKET_CODE FROM v_distributeview_mb21 T
         inner join securities sec on sec.secid = t.secid
        inner join markets ma on ma.MARKET_ID = sec.MARKETID
         WHERE T.caid = P_CAID  AND t.catype not in (05) and ma.MARKET_CODE != 'OTC'
         AND t.cifno IN (
                SELECT DISTINCT cifno FROM (
                    SELECT t1.cifno, t1.trade_type, t1.tranid FROM ts_email_customer t1 WHERE t1.tranid = P_CAID
                    UNION ALL
                    SELECT t2.cifno, t2.trade_type, t2.tranid FROM ts_email_customer_hist t2 WHERE t2.tranid = P_CAID
                ) a WHERE a.tranid = p_caid AND a.trade_type = 'MB21'
            )
         AND t.afacctid NOT IN (
            SELECT DISTINCT afacctid FROM (
                    SELECT t1.cifno, t1.trade_type, t1.tranid, t1.afacctid FROM ts_email_customer t1 WHERE t1.tranid = P_CAID
                    UNION ALL
                    SELECT t2.cifno, t2.trade_type, t2.tranid, t2.afacctid FROM ts_email_customer_hist t2 WHERE t2.tranid = P_CAID
                ) a WHERE a.tranid = p_caid AND a.trade_type = 'MB21_CANCEL'
         )
         )
        /* SELECT * FROM CATRAN A WHERE A.TRANID = P_TRANID*/
        /*SELECT * FROM CAMAST A WHERE A.CAID = P_TRANID*/
        LOOP

          V_EMAIL_CONTENT := '<!DOCTYPE html>
          <html lang="en">
          <head>
          <meta charset="UTF-8">
            <title>MB21.QĐ-GDTC70.Thông báo huỷ đợt thực hiện quyền</title>
            <style>
                * {
                    box-sizing: border-box;
                    margin: 0;
                    font-size: 16px;
                }


                body {
                    font-size: 14px;
                    color: #000;
                }

                .container {
                    max-width: 1440px;
                    margin-left: auto;
                    margin-right: auto;
                    padding: 10px;
                }

                table {
                    width: 100%;
                    border-collapse: collapse;
                }

                td {
                    border: 1px solid #000;
                    padding: 10px;
                }

                .table-dash td {
                    border:none;
                }

                .table-title {
                    background-color: #00B541;
                    font-weight: bold;
                }


                .text-label {
                    display: block;
                }
                .text-sub {
                    font-style: italic;
                    font-size: 14px;
                }
                .title {
                    font-size: 20px;
                    color: #000;
                }

                .title-sub {
                    font-style: italic;
                    font-size: 18px;
                    color: #000;
                }



                .overflow-hidden {
                    overflow: hidden;
                }

                .italic {
                    font-style: italic;
                }

                .text_backgr{
                    background:  #d6d6c2;
                }

                .block {
                    display: block;
                }

                .bold {
                    font-weight: bold;
                }

                .text-right {
                    text-align: right;
                }

                .text-center {
                    text-align: center;
                }

                .right {
                    float: right;
                    margin: 10px 0;
                }

                .left {
                    float: left;
                    margin: 10px 0;
                    width: 50%;
                }

                .w-50 {
                    width: 50%;
                }
                .HDB-header-date{
                    padding-top: 20px; text-align: right
                }
                .margin_Range{
                    margin: 10px 0;
                }
                .vp_notes{
                    margin: 0 -25px;
                    border: solid 2px green;
                    background: #d6d6c2;
                }
                .vp_notes > div{
                    padding: 10px 10px;
                }
                .vp_notes > div > div > strong,i {
                    font-size: 12px;
                }

            </style>
        </head>
        <body>
            <div class="container" style="margin: 0px 80px;">
                <div class="HDB-header">
                    <div class="overflow-hidden" style="margin-bottom: 5px">
                        <div class="left">
                            <img src='||f_getvalues_sysparam('ONLINE', 'BANK_LOGO' )||' alt="" style="width: 30%;">
                        </div>
                        <div class="right">
                            <span class="block text-right"><b>Hội sở chính/ Headquarters</b></span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_PHONE' )||'  '||f_getvalues_sysparam('ONLINE', 'BANK_FAX' )||'</span>
                            <span class="block text-right">'||f_getvalues_sysparam('ONLINE', 'BANK_SWIFT')||'   '||f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' )||' </span>
                        </div>
                    </div>
                    <hr>
                    <div class="HDB-header-date">
                       <span class="block"><i>Hồ Chí Minh, ngày <span class="text_backgr">'||TO_CHAR(SYSDATE, 'DD')||'</span> tháng <span class="text_backgr">'||TO_CHAR(SYSDATE, 'MM')||'</span> năm <span class="text_backgr">'||TO_CHAR(SYSDATE, 'YYYY')||'</span> </i></span>
                   </div>
                </div>
                <div class="HDB-title">
                    <div>
                        <div style="display: block;margin: 10px;text-align: center;">
                            <h1 class="title" style="margin-top: 20px">THÔNG BÁO HUỶ ĐỢT THỰC HIỆN QUYỀN</h1>
                            <span class="title-sub">CORPORATE EVENT CANCELLATION</span>
                        </div>
                    </div>
                    <div style="margin-left: 50px;">
                        <p >Kính gửi Quý khách hàng,</p>
                        <p class="italic">Dear Mr/Mrs,</p>
                    </div>
                </div>
                <div class="margin_Range">
                    <span >HDBank xin trân trọng thông báo thông tin về việc huỷ thông tin đợt thực hiện quyền liên quan đến danh mục đầu tư Quý khách hàng nắm giữ, chi tiết như sau:</span>
                    <br>
                    <span class="italic">HDBank is pleased to notice the cancellation of the announced corporate event with details as below: </span>
                </div>
                <div class="HDB-content">
                <div>';
        IF (VC.catype = '01' OR VC.catype = '13' OR( VC.catype = '09' AND VC.iorp = 'I')) THEN
          IF VC.catype = '01' OR VC.catype = '13' THEN
            V_PAYMENTRATE := VC.rtocrate/100 * VC.parvalue;
          ELSE
            V_PAYMENTRATE := VC.intrate/100 * VC.parvalue;
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate (per share/bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(V_PAYMENTRATE,'999,999,999.9999999')||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '10' OR VC.catype = '11')) THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Exercise ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian thực hiện:</span>
                                        <span class="text-sub">Meeting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.executiontime||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Địa điểm thực hiện:</span>
                                        <span class="text-sub">Meeting place:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.executionvenue||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót gửi chỉ thị:</span>
                                        <span class="text-sub">Instruction deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.deadline_submission||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung họp/ lấy ý kiến:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.notes||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF ((VC.catype = '09')AND VC.iorp = 'B') THEN
            V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
            V_EXPIRE_DATE := TO_CHAR(VC.expire_date,'DD/MM/YYYY');
            V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thanh toán:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR((VC.intrate/100*VC.parvalue)+VC.parvalue,'999,999,999.9999999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_EXPIRE_DATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực thanh toán:</span>
                                        <span class="text-sub">Actual payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '06' OR VC.catype = '07') THEN
         V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
         V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
         V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
         V_REGDUEDATE := TO_CHAR(VC.regduedate,'DD/MM/YYYY');
         V_PAYMENTDUEDATE := TO_CHAR(VC.paymentduedate,'DD/MM/YYYY');
         V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');

          IF VC.catype = '06' THEN
            V_SUBSERCURITIESID := VC.symbol;
          ELSE
            V_SUBSERCURITIESID := VC.symbol_ref;
          END IF;
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          IF VC.transfer = 'N' THEN
            V_TRANFER := 'Không được chuyển nhượng';
            V_TRANFERDL := 'Không được chuyển nhượng';
          ELSE
            V_TRANFER := 'Từ ngày/From '||V_TRFFROMDATE||'  đến ngày/ to '||V_TRFTODATE;
            V_TRANFERDL := V_TRFTODATE;
          END IF;


           V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã quyền mua:</span>
                                        <span class="text-sub">Right code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.exsymbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN quyền mua:</span>
                                        <span class="text-sub">Right’s ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isinright||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">Subscription Securities ID:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_SUBSERCURITIESID||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ phân phối quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right distribution ratio:</span>
                                    </td>
                                    <td>1/1</td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Right exercise ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị </span>
                                         <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit </span>
                                    </td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được: '||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá phát hành:</span>
                                        <span class="text-sub">Subscription price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.roparvalue, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Right transfer period:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFER||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót chuyển nhượng quyền mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right transfer:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRANFERDL||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Right subscription period:</span>
                                    </td>
                                    <td>Từ ngày/From<span class="text_backgr">'||V_TRFFROMDATE||'</span>  đến ngày/ to<span class="text_backgr">.'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký mua cổ phiếu:</span>
                                        <span class="text-sub">Instruction deadline for right subscription:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REGDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời hạn chuyển tiền đặt mua cổ phiếu:</span>
                                        <span class="text-sub">Debit date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_PAYMENTDUEDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH).
                                            Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (**) In the absence of your instruction or you did not provide us the SI to automatically execute FX for right subscription and your cash account has insufficient VND balance to cover the subscription amount 01 working date before debit date, we will consider your rights to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng hoặc khách hàng không cung cấp cho chúng tôi Chỉ thị tự động để thực hiện FX cho đúng với số quyền mua khách hàng đăng ký và tài khoản thanh toán của khách hàng không đủ số dư VND để thực hiện chuyển tiền đăng ký trước hạn chót chuyển tiền đặt mua cổ phiếu cho VSD 01 ngày làm việc, chúng tôi sẽ coi như quyền mua của khách hàng bị mất hiệu lực.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '02' OR VC.catype = '03') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Payment rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*)This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền hoán đổi') THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, xử lý cổ phiếu lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be:'||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá thực hiện hoán đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hủy niêm yết:</span>
                                        <span class="text-sub">Effective delisting date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.DELISTING_DATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày giao dịch cuối cùng tại Sở Giao dịch Chứng khoán:</span>
                                        <span class="text-sub">Last trading date on Stock exchange:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.LASTTRADINGDATE_STOCKEXCHANGE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <br>
                                    <div>
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = '08' AND VC.convertcatype = 'Quyền chuyển đổi' ) THEN
          IF VC.retail = 'N' THEN
            V_SHARE := 'hủy bỏ';
            V_SHAREEN := 'dropped';
          ELSE
            V_SHARE := 'chi trả với mức giá ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' đồng/cổ phiếu';
            V_SHAREEN := 'paid at VND ' ||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')|| ' per share';
          END IF;
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán thực hiện quyền:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN thực hiện quyền:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã chứng khoán nhận quyền:</span>
                                        <span class="text-sub">New Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN nhận quyền:</span>
                                        <span class="text-sub">New ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode_ref||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ hoán đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.rtosrate||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Phương án làm tròn, phương án xử lý trái phiếu không chuyển đổi hết hoặc phần lẻ: làm tròn xuống đến hàng đơn vị</span>
                                        <span class="text-sub">Rounding method for resultant shares: rounded down to 1 unit</span>
                                    </td>
                                 </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label">Cổ phiếu lẻ sẽ được:'||V_SHARE||'</span>
                                        <span class="text-sub">Fractional shares will be: '||V_SHAREEN||'</span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá chuyển đổi:</span>
                                        <span class="text-sub">Conversion price (per share):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.coprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration period:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký chuyển đổi:</span>
                                        <span class="text-sub">Conversion registration deadline:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_TRFTODATE||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thực hiện quyền chuyển đổi:</span>
                                        <span class="text-sub">Conversion date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 1: Chọn thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 1: Choose to execute the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán dự kiến (*):</span>
                                        <span class="text-sub">Expected payment date (*):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td colspan="2">
                                        <span class="text-label"><strong>Lựa chọn 2: Chọn không thực hiện quyền chuyển đổi:</strong></span>
                                        <span class="text-sub"><strong>Options 2: Choose to lapse the conversion right:</strong></span>
                                    </td>

                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tiền thanh toán trên mỗi trái phiếu:</span>
                                        <span class="text-sub">Cash amount per bond:</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.exprice, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>
                            <div class="vp_notes">
                                <div>
                                    <div>
                                        <p><strong>Lưu ý </strong><i>(Notes): </i></p>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (*) Ngày thanh toán này chỉ là ngày thanh toán dự kiến do Trung tâm Lưu ký chứng khoán (VSD) không đề cập nội dung này trong thông báo do đang chờ thủ tục niêm yết và đăng ký của tổ chức phát hành (TCPH). Chúng tôi sẽ thông báo cho Quý khách về ngày thanh toán thực tế khi có thông báo xác nhận của VSD hoặc TCPH.
                                        </strong>
                                        <br>
                                        <i>
                                            (*) This payment date is just an expected day as VSD does not clearly mention it in the announcement due to awaiting listing and registration procedures. We will keep you posted on the payment date upon confirmation from VSD or issuing company.
                                        </i>
                                    </div>
                                    <div class="margin_Range">
                                        <strong>
                                            (**) In the absence of your instruction until conversion registration deadline, we will consider your rights of conversion registration to be lapsed.
                                        </strong>
                                        <br>
                                        <i>
                                            (**) Trong trường hợp không có chỉ thị của khách hàng cho đến hạn chót đăng ký chuyển đổi, chúng tôi sẽ coi như quyền đăng ký chuyển đổi của khách hàng đã hết hiệu lực.
                                        </i>
                                    </div>
                                    <div>
                                        <strong>
                                            (***) Convertible bonds are non-transferrable.
                                        </strong>
                                        <br>
                                        <i>
                                            (***) Trái phiếu chuyển đổi không được thực hiện chuyển nhượng.
                                        </i>
                                    </div>
                                </div>
                            </div>
                            <br>';
        END IF;
        IF (VC.catype = 12) THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_TRFFROMDATE := TO_CHAR(VC.trffromdate,'DD/MM/YYYY');
          V_TRFTODATE := TO_CHAR(VC.trftodate,'DD/MM/YYYY');
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REPORTDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ thực hiện:</span>
                                        <span class="text-sub">Execution rate:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Giá mua lại:</span>
                                        <span class="text-sub">Payment rate (per bond):</span>
                                    </td>
                                    <td>VND <span class="text_backgr">'||TO_CHAR(VC.BUYBACK_PRICE, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đáo hạn:</span>
                                        <span class="text-sub">Maturity date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.expire_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán tiền mua lại:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.ACTIONDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>

                                <tr>
                                    <td>
                                        <span class="text-label">Thời gian đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Time period of registration for sale back to Issuer:</span>
                                    </td>
                                    <td>Từ ngày/From <span class="text_backgr">'||TO_CHAR(VC.TRFFROMDATE,'DD/MM/YYYY')||'</span>  đến ngày/ to<span class="text_backgr">.'||TO_CHAR(VC.TRFTODATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Hạn chót đăng ký bán lại trái phiếu:</span>
                                        <span class="text-sub">Instruction deadline for registration:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.REGDUEDATE,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype in (15,16,17,18,19,20)) THEN
             V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày hiệu lực:</span>
                                        <span class="text-sub">Effective date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(vc.effective_date,'DD/MM/YYYY')||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Nội dung:</span>
                                        <span class="text-sub">Content:</span>
                                    </td>
                                    <td><span class="text_backgr">'||vc.content||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.CIFNO||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.::</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>
                            </table>
                            <br>';
        END IF;
        IF (VC.catype = '14') THEN
          V_REPORTDATE := TO_CHAR(VC.reportdate,'DD/MM/YYYY');
          V_ACTIONDATE := TO_CHAR(VC.actiondate,'DD/MM/YYYY');
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                            <table>
                                <tr>
                                    <td class="w-50">
                                        <span class="text-label">Mã chứng khoán:</span>
                                        <span class="text-sub">Securities code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.symbol||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã ISIN:</span>
                                        <span class="text-sub">ISIN code:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.isincode||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày đăng ký cuối cùng:</span>
                                        <span class="text-sub">Record date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_REPORTDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Loại quyền:</span>
                                        <span class="text-sub">Event type:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.catypename||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã đợt thực hiện quyền:</span>
                                        <span class="text-sub">Event Ref No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.caid||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tỷ lệ chuyển đổi:</span>
                                        <span class="text-sub">Conversion ratio:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.RTOSRATE||'</span> </td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Ngày thanh toán:</span>
                                        <span class="text-sub">Payment date:</span>
                                    </td>
                                    <td><span class="text_backgr">'||V_ACTIONDATE||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Mã Khách hàng:</span>
                                        <span class="text-sub">CIF:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.cifno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Tên Khách hàng:</span>
                                        <span class="text-sub">Customer name:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.fullname||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số tài khoản lưu ký:</span>
                                        <span class="text-sub">Securities Depository Account No.:</span>
                                    </td>
                                    <td><span class="text_backgr">'||VC.afacctno||'</span></td>
                                </tr>
                                <tr>
                                    <td>
                                        <span class="text-label">Số lượng chứng khoán nắm giữ hiện tại:</span>
                                        <span class="text-sub">Current holding:</span>
                                    </td>
                                    <td><span class="text_backgr">'||TO_CHAR(VC.reportqtty, 'fm999G999G999G999G999')||'</span></td>
                                </tr>

                            </table>
                            <br>';
        END IF;
            V_EMAIL_CONTENT := V_EMAIL_CONTENT || '
                        </div>
                        <p>Trân trọng!</p>
                        <br>
                        <i>Thanks and Best regards!</i>
                        <br><br>
                </div>
            </div>
        </body>';

          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || '....';*/
          /*V_EMAIL_CONTENT := V_EMAIL_CONTENT || f_getvalues_sysparam('ONLINE', 'BANK_LOGO' ) || f_getvalues_sysparam('ONLINE', 'BANK_ADDRESS' )
          || f_getvalues_sysparam('ONLINE', 'BANK_PHONE' ) || f_getvalues_sysparam('ONLINE', 'BANK_FAX' ) ||
           f_getvalues_sysparam('ONLINE', 'BANK_SWIFT') || f_getvalues_sysparam('ONLINE', 'BANK_WEBSITE' );*/
          V_EMAIL_CONTENT := V_EMAIL_CONTENT || '</htnml>';
          V_EMAIL_TITLE :=  'CANCEL EVENT ANNOUNCEMENT_' || VC.symbol || '_' || VC.catypename_eng;

          FOR EMAIL IN (SELECT
                REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) AS email
                FROM dual
                CONNECT BY REGEXP_SUBSTR(vc.email, '[^;]+', 1, level) IS NOT NULL)
          LOOP
             INSERT INTO TS_EMAIL_CUSTOMER (ID, TRANID, CIFNO, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE,AFACCTID)
              VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL, P_CAID, VC.cifno , NULL, EMAIL.email, TRUNC(SYSDATE), 'MB21_CANCEL',V_EMAIL_CONTENT, 'N' ,NULL, V_EMAIL_TITLE,VC.AFACCTID) ;
          END LOOP;
        END LOOP;
end if;
        commit;
EXCEPTION WHEN OTHERS THEN
    P_RETURN := -1;
    PKG_LOG.LOGMSG('MB21_CANCEL TRACE:' || SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE, 0, 500) || ' CODE:' ||SQLCODE) ;
END PROC_MB21_CANCEL;

PROCEDURE PROC_REPORT_PAYAMT

(

/* P_DATE IN VARCHAR2,
 P_LINKBC IN VARCHAR2,*/
 P_RETURN OUT NUMBER
)
IS
V_EMAIL_CONTENT CLOB := '';
V_EMAIL_TITLE VARCHAR2(500);
V_MAIL VARCHAR2(100);
V_LOGOGILE VARCHAR2(200);
V_COUNT NUMBER;
V_LOGO_PATH VARCHAR2(200);
V_PAYMENTRATE NUMBER;
V_DATEMODIFIED DATE;
v_CAS_QTTY VARCHAR2(100);
V_REPORTDATE VARCHAR2(100);

V_TRANID VARCHAR2(100);
v_LINK VARCHAR(200);
v_month_en VARCHAR(200);
v_month varchar(5);
V_EMAIL_CONTENT_TABLE CLOB := '';
V_EMAIL_CONTENT_FOOTER CLOB := '';
V_TOTAL_SHOFTAMT NUMBER := 0;


BEGIN
P_RETURN := 0;

  V_EMAIL_CONTENT := '<!DOCTYPE html>
<html lang="vi">
<head>
  <meta charset="UTF-8">
  <title>Thông báo tình trạng tiền thanh toán</title>
  <style>
    body {
      font-family: Arial, sans-serif;
      margin: 40px;
      line-height: 1.5;
    }
    .title {
      text-align: center;
      margin-top: 20px;
    }
    .title h2 {
      margin: 0;
      font-size: 18px;
      font-weight: bold;
      text-transform: uppercase;
    }
    .title p {
      margin: 0;
      font-size: 14px;
      font-style: italic;
    }
    .date-line {
      text-align: right;
      margin: 20px 0;
    }
    .notice {
      margin: 10px 0;
      font-size: 14px;
    }
    table {
      width: 100%;
      border-collapse: collapse;
      margin-top: 20px;
      font-size: 13px;
    }
    table, th, td {
      border: 1px solid #000;
    }
    th, td {
      padding: 6px;
      text-align: center;
      vertical-align: middle;
    }
    th {
      background: #f2f2f2;
      font-weight: bold;
    }
    .footer-note {
      margin-top: 10px;
      font-size: 12px;
      font-style: italic;
    }
    .signature {
      margin-top: 40px;
      margin-right: 60px;
      text-align: right;
      font-size: 13px;
    }
  </style>
</head>
<body>
  <div class="date-line">........, ngày ... tháng ... năm ...</div>

  <div class="title">
    <h2>THÔNG BÁO TÌNH TRẠNG TIỀN THANH TOÁN GIAO DỊCH CHỨNG KHOÁN</h2>
    <p>NOTICE OF SUFFICIENT PAYMENT STATUS FOR SECURITIES TRANSACTIONS</p>
  </div>

  <div class="notice">
    <strong>Kính gửi:</strong><br>
    Chúng tôi xin thông báo tình trạng tiền thanh toán giao dịch chứng khoán ngày xx/xx/xxxx như sau:<br>
    <em>We would like to inform you about the payment status for securities transactions on xx/xx/xxxx as follows:</em>
  </div>

  <table>
    <thead>
      <tr>
        <th>STT<br><em>No.</em></th>
        <th>Số hiệu lệnh<br><em>Order number</em></th>
        <th>Số tài khoản<br><em>Account number</em></th>
        <th>CTCK đặt lệnh<br><em>Brokerage firm</em></th>
        <th>Mã TVLK đặt lệnh<br><em>Brokerage firm code</em></th>
        <th>Mã chứng khoán<br><em>Ticker</em></th>
        <th>Số lượng khớp lệnh<br><em>Matched quantity</em></th>
        <th>Giá khớp lệnh<br><em>Matched price</em></th>
        <th>Giá trị khớp lệnh<br><em>Matched value</em></th>
        <th>Phí môi giới<br><em>Brokerage fee</em></th>
        <th>Giá trị ròng<br><em>Net value</em></th>
        <th>Số tiền đã phong toả<br><em>Amount blocked</em></th>
        <th>Số tiền thiếu hụt<br><em>Shortfall amount</em></th>
      </tr>
    </thead>
    <tbody>
    ';
FOR VC IN (SELECT ROWNUM AS STT, B.* FROM (  SELECT A.*
        FROM (
            SELECT

                O.TXDATE,
                O.AFACCTNO,
                F.FIRMNAME,
                F.DEPOCODE,
                O.SYMBOL,
                O.EXECQTTY,
                O.ORDERPRICE,
                O.EXECAMT,
                O.FEEAMT,
                (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT AS TOTAL,
                NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0) AS HOLDAMT,
                C.TRADEAMT + (SUM(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0)) OVER (
                    PARTITION BY O.TXDATE, O.AFACCTNO
                   ORDER BY
                        NVL(AF.NPFID, 0) DESC,
                        NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                        O.EXECAMT ASC,
                        F.DEPOCODE ASC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) - (SUM((O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT) OVER (
                    PARTITION BY O.TXDATE, O.AFACCTNO
                    ORDER BY
                        NVL(AF.NPFID, 0) DESC,
                        NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                        O.EXECAMT ASC,
                        F.DEPOCODE ASC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)) As shoftamt
            FROM
                ODMAST O
                INNER JOIN AFMAST A ON O.afacctno = A.afacctno
                INNER JOIN cimast C ON C.AFACCTID = O.afacctid
                INNER JOIN af_firms AF ON A.afacctid = Af.afacctid AND AF.firmid = O.firmid
                INNER JOIN firms F ON F.FIRMID = O.FIRMID
                INNER JOIN securities S ON O.secid = S.secid --anhvth: join them sec de chi lay them cac ma cp
            WHERE
                o.deleted = 0
                AND A.DORF = 'F'  AND  A.CIFTYPE <> '001'
                AND (SELECT COUNT(*) FROM AFMAST AF  WHERE AF.REFAFACCTID = A.afacctid AND DELETED = 0 ) = 0
                AND o.status = 2
                AND O.reforderid is null
                AND O.ODTYPE = 'B'
                and (O.ORDERPRICE * O.ORDERQTTY) + O.FEEAMT > NVL(NVL(O.HOLDAMOUNTT0,0) + NVL(O.HOLDAMOUNTT1,0), 0)
                and S.TYPE in ('001','002','003','004') --anhvth: join them sec de chi lay them cac ma cp
            AND O.txdate IN (
              SELECT CLDRDATE
              FROM (
                  SELECT MAX (CLDRDATE) AS CLDRDATE
                  FROM calendars
                  WHERE CLDRTYPE = '01'
                    AND BUSDAY = 'Y'
                    AND DELETED = 0
                    AND CLDRDATE < f_busdate
              )
              WHERE ROWNUM <= 1
          )
            ORDER BY
                 -- Sắp xếp theo NPFID trước
                NVL(AF.NPFID, 0) DESC,

                -- Nếu không có NPFID, sắp xếp theo HOLDAMT (HOLDAMOUNTT0 + HOLDAMOUNTT1)
                NVL(NVL(O.HOLDAMOUNTT0, 0) + NVL(O.HOLDAMOUNTT1, 0), 0) DESC,
                 SHOFTAMT DESC,
                -- Cuối cùng sắp xếp theo giá trị lệnh (EXECAMT)
                O.EXECAMT ASC


        ) A
        ORDER BY
              A.AFACCTNO ASC,
              A.SHOFTAMT DESC) B)
 LOOP
    V_EMAIL_CONTENT_TABLE :=V_EMAIL_CONTENT_TABLE || '
      <tr>
        <td>'|| VC.STT ||'</td>
        <td></td>
        <td>'||VC.AFACCTNO ||'</td>
        <td>'||VC.FIRMNAME ||'</td>
        <td>'||VC.DEPOCODE ||'</td>
        <td>'||VC.SYMBOL ||'</td>
        <td>'||TO_CHAR(VC.EXECQTTY,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.ORDERPRICE,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.EXECAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.FEEAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.TOTAL,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.HOLDAMT,'999G999G999G999G999') ||'</td>
        <td>'||TO_CHAR(VC.SHOFTAMT,'999G999G999G999G999') ||'</td>
      </tr>

    ';
    V_TOTAL_SHOFTAMT := V_TOTAL_SHOFTAMT + NVL(VC.SHOFTAMT,0);
 END LOOP;

  V_EMAIL_CONTENT_FOOTER := '</tbody>
    <tfoot>
      <tr>
        <td colspan="12" style="text-align:right;font-weight:bold">Tổng cộng:</td>
        <td>'||TO_CHAR(V_TOTAL_SHOFTAMT,'999G999G999G999G999') ||'</td>
      </tr>
    </tfoot>
  </table>
  <div class="footer-note">
    (*) Lệnh thanh toán được ưu tiên thanh toán theo chỉ thị sẵn của Khách hàng, Lệnh thanh toán được sắp xếp theo thứ tự giá trị tăng dần.<br>'
    ||'<em>Payment orders are prioritized based on the customer''s pre-defined instructions, and payment orders are arranged in ascending order of payment value.</em>
  </div>

  <div class="signature">
    <b>Người kiểm soát</b><br>
    <em>(Approved by)</em>
  </div>
</body>
</html>';

V_EMAIL_CONTENT := V_EMAIL_CONTENT || V_EMAIL_CONTENT_TABLE || V_EMAIL_CONTENT_FOOTER;
pkg_log.LOG_CLOB('V_EMAIL_CONTENT' || V_EMAIL_CONTENT);
  SELECT PARAMVALUE INTO V_MAIL FROM sysparams where PARAMGRP = 'SENTPAY' AND PARAMNAME = 'EMAIL';
     INSERT INTO TS_EMAIL_CUSTOMER (ID,TRANID, SEACCTID, EMAIL, DATECREATE, TRADE_TYPE, MSGCONTENT, STATUS, SENDLOG, TITLE)
      VALUES(SEQ_EMAIL_CUSTOMER.NEXTVAL ,0, NULL,V_MAIL , TRUNC(SYSDATE), 'REPORT_PAY',V_EMAIL_CONTENT, 'N' ,NULL, 'BAO CAO KHA NANG THANH TOAN TIEN GIAO DICH CO PHIEU') ;
pkg_log.LOGMSG('PAYAMT2');
P_RETURN := 0;
commit;
   EXCEPTION
    WHEN OTHERS THEN
    P_RETURN := -1;
   PKG_LOG.LOGMSG(' TRACE:' ||  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE  || ' SQLERRM:' ||SUBSTR(SQLERRM,1,500)) ;
   /*raise;*/
END;
END;
/
