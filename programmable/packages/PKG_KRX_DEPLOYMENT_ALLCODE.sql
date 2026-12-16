CREATE OR REPLACE PACKAGE                                                                     pkg_krx_deployment_allcode
  IS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '');

END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_deployment_allcode
IS
 PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN

    PKG_LOG.LOG_DEPLOY(' PKG_DEPLOYMENT_ALLCODE.PROC_DEPLOY');


delete from allcode where CDTYPE = 'NDTNN' AND CDNAME = 'TRANSTYPETOCHUC';
INSERT INTO allcode
VALUES('NDTNN','TRANSTYPETOCHUC','210','Register To Issue Code Of Foreign Investors','Đăng ký cấp mã NĐT NN tổ chức',2,'N');
INSERT INTO allcode
VALUES('NDTNN','TRANSTYPETOCHUC','220','Register to issue SID codes for institutional foreign investors
','Đăng ký cấp mã SID cho NĐT NN tổ chức',1,'N');

delete from allcode where CDTYPE = 'NDTNN' AND CDNAME = 'FTYPE';
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FCSB','Custodian bank','Ngân hàng lưu ký',9,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FFEI','ETF Fund/Index Fund','Quỹ ETF/Quỹ index',10,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FFMF','Closed fund/open fund','Quỹ đóng/quỹ mở',8,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FFOT','Ordinary organization','Tổ chức thông thường',6,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FFTF','Commission fund','Quỹ ủy thác',7,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FNAM','Fund management company','Công ty quản lý quỹ',3,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FNCB','Commercial Bank','Ngân hàng thương mại',5,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FNIB','Investment Bank','Ngân hàng đầu tư',1,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FNIC','Insurance company','Công ty bảo hiểm',2,'N');
INSERT INTO allcode
VALUES('NDTNN','FTYPE','FNOT','Other organizations','Tổ chức khác',4,'N');

delete from allcode WHERE CDTYPE = 'NDTNN' AND CDNAME = 'TRANSTYPECANHAN';

INSERT INTO allcode
VALUES('NDTNN','TRANSTYPECANHAN','198','Register to issue SID codes for individual foreign investors','Đăng ký cấp mã SID cho NĐT NN cá nhân ',1,'N');
INSERT INTO allcode
VALUES('NDTNN','TRANSTYPECANHAN','200','Register To Issue Transaction Code For Individual Foreign Investors','Đăng ký cấp mã số giao dịch cho NĐT NN cá nhân',2,'N');

delete from  allcode a where a.cdtype = 'ACCOUNTLINKREQ' and a.cdname = 'MARKET';
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','MARKET','CBND','Corporate bond domain','Trái phiếu doanh nghiệp',1,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','MARKET','DERV','Derivatives, physical delivery domain','Phái sinh',3,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','MARKET','GBND','Government bond domain','Trái phiếu Chính phủ',2,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','MARKET','STCK','Stock domain','Chứng khoán',0,'N');

delete FROM  allcode a where a.cdtype = 'ACCOUNTLINKREQ' and a.cdname = 'STATUS';
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','STATUS','A','Linked','Đã liên kết',3,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','STATUS','C','Unlinked','Đã hủy liên kết',2,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','STATUS','D','Reject','Bị từ chối',5,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','STATUS','N','Not link','Chờ liên kết',1,'N');
INSERT INTO allcode
VALUES('ACCOUNTLINKREQ','STATUS','P','Not Unlink','Chờ hủy',4,'N');

delete FROM ALLCODE WHERE CDTYPE = 'STPTRANS' AND CDNAME = 'MTCODE';
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','103','103','103',12,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','198','198','198',13,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','508','508','508',1,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','518_TPRL','518_TPRL','518_TPRL',17,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','524','524','524',2,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','540','540','540',3,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','542','542','542',4,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','544','544','544',5,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','546','546','546',6,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','548','548','548',7,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','564','564','564',8,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','565','565','565',9,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','567','567','567',10,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','598','598','598',11,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','900','900','900',14,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','MT598/564','MT598/564','MT598/564',15,NULL);
INSERT INTO ALLCODE
VALUES('STPTRANS','MTCODE','MT598/903','MT598/903','MT598/903',16,NULL);

delete from allcode s where s.cdname = 'CSMAST';
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDO','HOSE corporate bond market','HOSE thị trường trái phiếu công ty',22,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDX','HNX bond market (KTX)','HNX thị trường trái phiếu (KTX)',20,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','CBX','HNX corporate bond market (EBTS)','HNX thị trường trái phiếu công ty (EBTS)',23,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DEPOX','Unlisted stock exchange (Unlist market)','Sàn Đại chứng chưa niêm yết (Unlist market)',18,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DVX','Derivatives market (HNX Derivatives market)','Thị trường phát sinh (HNX Derivatives market)',24,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','GBX','HNX government bond market (EBTS)','HNX thị trường trái phiếu chính phủ (EBTS)',25,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','HCX','HNX is the corporate bond market','HNX thị trường trái phiếu công ty',26,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STO','HOSE stock market','HOSE thị trường cổ phiếu',21,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STX','HNX stock market','HNX thị trường cổ phiếu',19,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','TBX','HNX bond market (EBTS)','HNX thị trường tin phiếu (EBTS)',27,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UCX','HNX USD corporate bond market (EBTS)','HNX USD thị trường trái phiếu công ty (EBTS)',28,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UGX','HNX USD Government bond market (EBTS)','HNX USD Thị trường trái phiếu chính phủ (EBTS)',29,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UPX','HNX UPCOM market','HNX thị trường UPCOM',30,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UTX','HNX USD bond market (EBTS)','HNX USD thị trường tin phiếu (EBTS)',31,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','CM','Domestic brokerage margin account - VSDVPBXX.CM','TK ký quỹ môi giới trong nước - VSDVPBXX.CM',13,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','FM','Foreign brokerage margin account - VSDVPBXX.FM','TK ký quỹ môi giới nước ngoài - VSDVPBXX.FM',14,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','PM','Self-trading margin account - VSDVPBXX.PM','TK ký quỹ tự doanh - VSDVPBXX.PM',12,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CD','Domestic brokerage margin account - VSDVPBXX.CD','TK ký quỹ môi giới trong nước - VSDVPBXX.CD',8,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CM','Domestic brokerage deposit account - VSDVPBXX.CM','TK tiền gửi môi giới trong nước - VSDVPBXX.CM',2,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CS','Domestic brokerage deposit account - VSDVPBXX.CS','TK tiền gửi môi giới trong nước - VSDVPBXX.CS',5,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FD','Foreign brokerage margin account - VSDVPBXX.FD','TK ký quỹ môi giới nước ngoài - VSDVPBXX.FD',9,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FM','Foreign brokerage deposit account - VSDVPBXX.FM','TK tiền gửi môi giới nước ngoài - VSDVPBXX.FM',3,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FS','Foreign brokerage deposit account - VSDVPBXX.FS','TK tiền gửi môi giới nước ngoài - VSDVPBXX.FS',6,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PD','Self-trading margin account - VSDVPBXX.PD','TK ký quỹ tự doanh - VSDVPBXX.PD',7,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PM','Self-trading deposit account - VSDVPBXX.PM','TK tiền gửi tự doanh - VSDVPBXX.PM',1,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PS','Self-trading deposit account - VSDVPBXX.PS','TK tiền gửi tự doanh - VSDVPBXX.PS',4,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','CS','Domestic brokerage payment account - VSDVPBXX.CS','TK thanh toán môi giới trong nước - VSDVPBXX.CS',16,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','FS','Foreign brokerage payment account - VSDVPBXX.FS','TK thanh toán môi giới nước ngoài - VSDVPBXX.FS',17,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','PS','Self-trading payment account - VSDVPBXX.PS','TK thanh toán tự doanh - VSDVPBXX.PS',15,'N');
INSERT INTO allcode
VALUES('CURRENCY','CSMAST','USD','USD','USD',11,'N');
INSERT INTO allcode
VALUES('CURRENCY','CSMAST','VND','VND','VND',10,'N');

delete FROM  allcode a where a.cdtype = 'OBLIGATIONCONFIRM';
INSERT INTO allcode
VALUES('OBLIGATIONCONFIRM','NOTICE_TYPE','OBLIADJUST','Notice of additional margin obligations','Thông báo bổ xung nghĩa vụ ký quỹ ',2,'N');
INSERT INTO allcode
VALUES('OBLIGATIONCONFIRM','NOTICE_TYPE','OBLINOTICE','Notice of margin obligations','Thông báo nghĩa vụ ký quỹ',1,'N');
INSERT INTO allcode
VALUES('OBLIGATIONCONFIRM','OB_TYPE','MRCB','Corporate bond obligations','Nghĩa vụ TPDN',1,'N');
INSERT INTO allcode
VALUES('OBLIGATIONCONFIRM','OB_TYPE','MREE','Obligation of stock','Nghĩa vụ CP/CCQ/CQ',2,'N');

 delete from allcode where CDTYPE = 'NDTNN' AND CDNAME = 'CARDTYPE';
 INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','1','ID card','Chứng minh nhân dân/ Căn cước công dân',1,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','2','Trading code for foreign investors','Mã số giao dịch cho NĐTNN ',2,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','3','Business registration certificate','Giấy đăng ký kinh doanh',3,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','4','Others','Khác',4,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','5','Passport','Hộ chiếu',5,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','BSLS','Business license','Giấy phép kinh doanh',7,'N');
INSERT INTO allcode
VALUES('NDTNN','CARDTYPE','LICE','Operating license','Giấy phép hoạt động',6,'N');

delete from allcode where CDNAME = 'CSMAST';
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDO','HOSE corporate bond market','HOSE thị trường trái phiếu công ty',22,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDX','HNX bond market (KTX)','HNX thị trường trái phiếu (KTX)',20,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','CBX','HNX corporate bond market (EBTS)','HNX thị trường trái phiếu công ty (EBTS)',23,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DEPOX','Unlisted stock exchange (Unlist market)','Sàn Đại chứng chưa niêm yết (Unlist market)',18,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DVX','Derivatives market (HNX Derivatives market)','Thị trường phát sinh (HNX Derivatives market)',24,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','GBX','HNX government bond market (EBTS)','HNX thị trường trái phiếu chính phủ (EBTS)',25,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','HCX','HNX is the corporate bond market','HNX thị trường trái phiếu công ty',26,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STO','HOSE stock market','HOSE thị trường cổ phiếu',21,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STX','HNX stock market','HNX thị trường cổ phiếu',19,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','TBX','HNX bond market (EBTS)','HNX thị trường tin phiếu (EBTS)',27,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UCX','HNX USD corporate bond market (EBTS)','HNX USD thị trường trái phiếu công ty (EBTS)',28,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UGX','HNX USD Government bond market (EBTS)','HNX USD Thị trường trái phiếu chính phủ (EBTS)',29,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UPX','HNX UPCOM market','HNX thị trường UPCOM',30,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UTX','HNX USD bond market (EBTS)','HNX USD thị trường tin phiếu (EBTS)',31,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','CM','Domestic brokerage margin account - VSDVPBXX.CM','TK ký quỹ môi giới trong nước - VSDVPBXX.CM',13,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','FM','Foreign brokerage margin account - VSDVPBXX.FM','TK ký quỹ môi giới nước ngoài - VSDVPBXX.FM',14,'N');
INSERT INTO allcode
VALUES('CODE_KQ_CKQ','CSMAST','PM','Self-trading margin account - VSDVPBXX.PM','TK ký quỹ tự doanh - VSDVPBXX.PM',12,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CD','Domestic brokerage margin account - VSDVPBXX.CD','TK ký quỹ môi giới trong nước - VSDVPBXX.CD',8,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CM','Domestic brokerage deposit account - VSDVPBXX.CM','TK tiền gửi môi giới trong nước - VSDVPBXX.CM',2,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','CS','Domestic brokerage deposit account - VSDVPBXX.CS','TK tiền gửi môi giới trong nước - VSDVPBXX.CS',5,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FD','Foreign brokerage margin account - VSDVPBXX.FD','TK ký quỹ môi giới nước ngoài - VSDVPBXX.FD',9,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FM','Foreign brokerage deposit account - VSDVPBXX.FM','TK tiền gửi môi giới nước ngoài - VSDVPBXX.FM',3,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','FS','Foreign brokerage deposit account - VSDVPBXX.FS','TK tiền gửi môi giới nước ngoài - VSDVPBXX.FS',6,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PD','Self-trading margin account - VSDVPBXX.PD','TK ký quỹ tự doanh - VSDVPBXX.PD',7,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PM','Self-trading deposit account - VSDVPBXX.PM','TK tiền gửi tự doanh - VSDVPBXX.PM',1,'N');
INSERT INTO allcode
VALUES('CODE_KQ_RKQ','CSMAST','PS','Self-trading deposit account - VSDVPBXX.PS','TK tiền gửi tự doanh - VSDVPBXX.PS',4,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','CS','Domestic brokerage payment account - VSDVPBXX.CS','TK thanh toán môi giới trong nước - VSDVPBXX.CS',16,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','FS','Foreign brokerage payment account - VSDVPBXX.FS','TK thanh toán môi giới nước ngoài - VSDVPBXX.FS',17,'N');
INSERT INTO allcode
VALUES('CODE_TT_CKQ','CSMAST','PS','Self-trading payment account - VSDVPBXX.PS','TK thanh toán tự doanh - VSDVPBXX.PS',15,'N');
INSERT INTO allcode
VALUES('CURRENCY','CSMAST','USD','USD','USD',11,'N');
INSERT INTO allcode
VALUES('CURRENCY','CSMAST','VND','VND','VND',10,'N');

delete FROM  ALLCODE WHERE CDTYPE = 'NDTNN' AND CDNAME = 'TRANSTYPE';
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','198','Register to issue SID codes for individual foreign investors','Đăng ký cấp mã SID cho NĐT NN cá nhân ',1,'N');
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','200','Register To Issue Transaction Code For Individual Foreign Investors','Đăng ký cấp mã số giao dịch cho NĐT NN cá nhân',2,'N');
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','202','Adjust personal foreign employee information','Điều chỉnh thông tin nhà NDT NN cá nhân',3,'N');
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','210','Register To Issue Code Of Foreign Investors','Đăng ký cấp mã GDNĐT NN tổ chức',4,'N');
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','212','Adjust the information of the organization NNDT','Điều chỉnh thông tin NDT NN tổ chức',5,'N');
INSERT INTO ALLCODE
VALUES('NDTNN','TRANSTYPE','220','Register to issue SID codes for institutional foreign investors
','Đăng ký cấp mã SID cho NĐT NN tổ chức',6,'N');

delete FROM allcode WHERE CDTYPE = 'SETRAN' AND CDNAME = 'TRFREASON';
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','01','CK tất toán tài khoản','CK tất toán tài khoản',2,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','02','CK cho, biếu, tặng','CK cho, biếu, tặng',3,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','03','CK do TVLK đình chỉ hoạt động','CK do TVLK đình chỉ hoạt động',2,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','04','CK góp vốn bằng chứng khoán','CK góp vốn bằng chứng khoán',3,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','05','CK thừa kế, ly hôn','CK thừa kế, ly hôn',4,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','06','CK hỗ trợ thanh toán','CK hỗ trợ thanh toán',5,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','07','CK chia, tách, sáp nhập doanh nghiệp','CK chia, tách, sáp nhập doanh nghiệp',6,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','08','CK nhận ủy thác bằng tài sản','CK nhận ủy thác bằng tài sản',7,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','09','CK khác','CK khác',8,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','14','Hoàn trả ủy thác bằng chứng khoán','Hoàn trả ủy thác bằng chứng khoán',9,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','15','Chuyển khoản chào mua công khai','Chuyển khoản chào mua công khai',10,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','16','Chuyển khoản theo cơ chế SBL','Chuyển khoản theo cơ chế SBL',11,'N');
INSERT INTO allcode
VALUES('SETRAN','TRFREASON','17','Chuyển nhượng','Chuyển nhượng',1,'N');

delete FROM  allcode where  CDTYPE = 'CAMAST' AND CDNAME = 'CONVERT_TYPE';
INSERT INTO allcode
VALUES('CAMAST','CONVERT_TYPE','C','Money','Tiền',1,'N');
INSERT INTO allcode
VALUES('CAMAST','CONVERT_TYPE','O','Money or shares','Tiền hoặc cổ phiếu',2,'N');
INSERT INTO allcode
VALUES('CAMAST','CONVERT_TYPE','S','Share','Cổ phiếu',0,'N');

delete FROM  allcode a where a.cdtype= 'CAMAST' and a.cdname = 'ROUNDUORD' ;
INSERT INTO allcode
VALUES('CAMAST','ROUNDUORD','001','Keep stable','Thông thường',1,'N');
INSERT INTO allcode
VALUES('CAMAST','ROUNDUORD','002','Roundup','Làm tròn lên',2,'N');
INSERT INTO allcode
VALUES('CAMAST','ROUNDUORD','003','Rounddown','Làm tròn xuống',3,'N');
INSERT INTO allcode
VALUES('CAMAST','ROUNDUORD','004','No rounding','Không làm tròn',4,'N');

delete  from allcode s where s.CDTYPE = 'CODE_EXCODE';
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDO','HOSE corporate bond market','HOSE thị trường trái phiếu công ty',22,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','BDX','HNX bond market (KTX)','HNX thị trường trái phiếu (KTX)',20,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','CBX','HNX corporate bond market (EBTS)','HNX thị trường trái phiếu công ty (EBTS)',23,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DEPOX','Unlisted stock exchange (Unlist market)','Sàn Đại chứng chưa niêm yết (Unlist market)',18,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','DVX','Derivatives market (HNX Derivatives market)','Thị trường phát sinh (HNX Derivatives market)',24,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','GBX','HNX government bond market (EBTS)','HNX thị trường trái phiếu chính phủ (EBTS)',25,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','HCX','HNX is the corporate bond market','HNX thị trường trái phiếu công ty',26,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STO','HOSE stock market','HOSE thị trường cổ phiếu',21,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','STX','HNX stock market','HNX thị trường cổ phiếu',19,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','TBX','HNX bond market (EBTS)','HNX thị trường tin phiếu (EBTS)',27,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UCX','HNX USD corporate bond market (EBTS)','HNX USD thị trường trái phiếu công ty (EBTS)',28,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UGX','HNX USD Government bond market (EBTS)','HNX USD Thị trường trái phiếu chính phủ (EBTS)',29,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UPX','HNX UPCOM market','HNX thị trường UPCOM',30,'N');
INSERT INTO allcode
VALUES('CODE_EXCODE','CSMAST','UTX','HNX USD bond market (EBTS)','HNX USD thị trường tin phiếu (EBTS)',31,'N');

delete from ALLCODE WHERE CDTYPE = 'CAMAST' AND  CDNAME = 'CATYPE';
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','01','Cash Dividend','Cổ tức bằng tiền mặt',0,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','02','Stock Dividend','Cổ tức bằng cổ phiếu',1,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','03','Bonus Issue ','Cổ phiếu thưởng',2,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','04','Share Split','Tách cổ phiếu',3,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','05','Share Merge','Gộp cổ phiếu',4,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','06','Right issue ','Quyền mua CP phát hành thêm',5,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','07','Right to buy other securities','Quyền mua chứng khoán khác',6,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','08','Share conversion','Chuyển đổi trái phiếu chuyển đổi/Hoán đổi chứng khoán',7,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','09','Bond coupon and redemption','Thanh toán lãi, vốn gốc trái phiếu',8,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','10','Postal Ballot','Xin ý kiến cổ đông bằng văn bản',9,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','11','Proxy voting','Quyền tham dự họp ĐHCĐ',10,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','12','Bond buy-back ','Quyền mua lại trái phiếu',11,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','13','Liquidation','Thanh toán tiền cho cổ đông khi DN giải thể/ Thanh toán phần vốn góp bằng tiền do đóng quỹ',12,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','14','Covered warrant payment','Chi trả lợi tức chứng quyền',13,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','15','Information change-Securities','Thay đổi thông tin - chứng khoán',14,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','16','Information change-Stock Exchange','Thay đổi thông tin-sàn giao dịch',15,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','17','General information','Thông tin chung',16,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','18','New listing','Niêm yết mới',17,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','19','Additional listing','Niêm yết bổ sung',18,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','20','Delisting','Hủy niêm yết',19,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','21','Giảm vốn bắt buộc theo tỷ lệ THQ','Giảm vốn bắt buộc theo tỷ lệ THQ',21,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','22','Giảm vốn tự nguyện theo nhu cầu của NĐT','Giảm vốn tự nguyện theo nhu cầu của NĐT',22,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','23','Chuyển đổi cổ phiếu ưu đãi sang cổ phiếu phổ thông bắt buộc','Chuyển đổi cổ phiếu ưu đãi sang cổ phiếu phổ thông bắt buộc',23,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','24','Chuyển đổi cổ phiếu ưu đãi sang cổ phiếu phổ thông theo nhu cầu của TCPH','Chuyển đổi cổ phiếu ưu đãi sang cổ phiếu phổ thông theo nhu cầu của TCPH',24,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','25','Hủy đăng ký','Hủy đăng ký',25,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','26','Giải thể','Giải thể',26,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','27','Chuyển đổi trái phiếu chuyển đổi','Chuyển đổi trái phiếu chuyển đổi',27,'N');
INSERT INTO ALLCODE
VALUES('CAMAST','CATYPE','28','CW Principal Payment','Đáo hạn chứng quyền',28,'N');

delete FROM  ALLCODE WHERE CDTYPE = 'VCB' AND CDNAME = 'STATUS_VCB_T24';
INSERT INTO ALLCODE
VALUES('VCB','STATUS_VCB_T24','A','Thành Công','Thành Công',0,'N');
INSERT INTO ALLCODE
VALUES('VCB','STATUS_VCB_T24','C','VCB Thành Công, T24 Thất Bại','VCB Thành Công, T24 Thất Bại',2,'N');
INSERT INTO ALLCODE
VALUES('VCB','STATUS_VCB_T24','N','Mới Tạo','Mới Tạo',3,'N');
INSERT INTO ALLCODE
VALUES('VCB','STATUS_VCB_T24','P','VCB Thành Công, T24 Call Lại','VCB Thành Công, T24 Call Lại',1,'N');
INSERT INTO ALLCODE
VALUES('VCB','STATUS_VCB_T24','R','Giao Dịch Lỗi','Giao Dịch Lỗi',4,'N');

delete FROM  allcode where CDTYPE = 'AFMAST' and CDNAME = 'FEE_COLLECTION_DAY';
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','01','01','01',1,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','02','02','02',2,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','03','03','03',3,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','04','04','04',4,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','05','05','05',5,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','06','06','06',6,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','07','07','07',7,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','08','08','08',8,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','09','09','09',9,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','10','10','10',10,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','11','11','11',11,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','12','12','12',12,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','13','13','13',13,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','14','14','14',14,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','15','15','15',15,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','16','16','16',16,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','17','17','17',17,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','18','18','18',18,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','19','19','19',19,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','20','20','20',20,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','21','21','21',21,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','22','22','22',22,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','23','23','23',23,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','24','24','24',24,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','25','25','25',25,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','26','26','26',26,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','27','27','27',27,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','28','28','28',28,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','29','29','29',29,'N');
INSERT INTO allcode
VALUES('AFMAST','FEE_COLLECTION_DAY','30','30','30',30,'N');

delete FROM allcode s WHERE s.CDTYPE = 'VSDKQTT_CF_RS';
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_ACCOUNT','CS','CS','CS',4,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_ACCOUNT','FS','FS','FS',5,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_ACCOUNT','PS','PS','PS',3,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_STATUS','0','Lack','Thiếu',7,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_STATUS','1','Enough','Đủ',6,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_TYPE','CB','Bonds','Trái phiếu',2,'N');
INSERT INTO allcode
VALUES('VSDKQTT_CF_RS','TTGDCK_TYPE','EE','Share','Cổ phiếu',1,'N');

delete  FROM allcode a WHERE a.CDTYPE = 'CAMAST' AND a.CDNAME = 'CATYPE' AND a.CDVAL = '28';
INSERT INTO allcode
VALUES('CAMAST','CATYPE','28','CW Principal Payment','Đáo hạn chứng quyền',28,'N');


    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END;
/
