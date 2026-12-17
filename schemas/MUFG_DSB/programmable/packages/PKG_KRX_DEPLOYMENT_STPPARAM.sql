CREATE OR REPLACE PACKAGE                                                       pkg_krx_deployment_stpparam
  IS
  PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT ''); 
END;
/

CREATE OR REPLACE PACKAGE BODY pkg_krx_deployment_stpparam
IS
 PROCEDURE PROC_DEPLOY(p_env IN VARCHAR2 DEFAULT '') IS
  BEGIN

    PKG_LOG.LOG_DEPLOY( 'pkg_krx_deployment_stpparam') ;
 DELETE FROM krx_stpparams;

INSERT INTO krx_stpparams
VALUES('MT506','14','TNR','DÙNG CHO GIẢI TOẢ 1 PHẦN LINK VỚI ĐIỆN 548 CONFIRM 505',14,'C');
INSERT INTO krx_stpparams
VALUES('MT506','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT506','12','RELA504','Mã điện 504',12,'C');
INSERT INTO krx_stpparams
VALUES('MT506','05','TYPE','Giải tỏa cầm cố hay tạm giữu',5,'D');
INSERT INTO krx_stpparams
VALUES('MT506','10','MATCHCODE','so tham chieu chung',10,'C');
INSERT INTO krx_stpparams
VALUES('MT506','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT506','07','REFNUM','SHL tham chieu',7,'C');
INSERT INTO krx_stpparams
VALUES('MT506','06','QUANTITY','Khoi luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT506','11','RELA540','Mã điện 540',11,'C');
INSERT INTO krx_stpparams
VALUES('MT508','14','SECFORM','Loai chung khoan',11,'C');
INSERT INTO krx_stpparams
VALUES('MT508','13','TOBALANCE','Den loai so du',10,'C');
INSERT INTO krx_stpparams
VALUES('MT508','12','FROMBALANCE','Tu loai so du ',9,'C');
INSERT INTO krx_stpparams
VALUES('MT508','11','DESC','Mo ta',8,'C');
INSERT INTO krx_stpparams
VALUES('MT508','10','SETDATE','Ngay hach toan',7,'D');
INSERT INTO krx_stpparams
VALUES('MT508','09','TYPESYMBOL','Loai chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT508','08','SYMBOL','Chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT508','07','QUANTITY','Khoi luong',4,'C');
INSERT INTO krx_stpparams
VALUES('MT508','06','CLIENTACCOUNT','Tai khoan luu ky NDT',3,'C');
INSERT INTO krx_stpparams
VALUES('MT508','05','MEMBICCODE','Biccode cua TVLK',2,'C');
INSERT INTO krx_stpparams
VALUES('MT508','40','FILENAME','Ten file .fin',12,'C');
INSERT INTO krx_stpparams
VALUES('MT508','04','REFNUM','SHL tham chieu lien quan den CK cho GD',1,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','31','MORTGAGE','TK dich',10,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','41','CHECKBICODE','Check ref bicode vsd',27,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','24','SECTYPE','Kieu chung khoan',26,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','36','CREATEDATE','Ngay hop dong cam co',25,'D');
INSERT INTO krx_stpparams
VALUES('MT524CA','35','ORDERID','So hop dong cam co',24,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT524CA','15','MTDESC','Dien giai',12,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','29','REFORGTRANSNUM','Ma BIGCODE dich',11,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','16','REFBICCODE','Ma TV dich',9,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','27','BICCODE','Ma BIGGCODE',8,'D');
INSERT INTO krx_stpparams
VALUES('MT524CA','26','QTTY','So luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT524CA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT524CA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT524NE','37','VSDMORGAGEID','id giao dich cam co, phong toa ben vsd',27,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','24','SECTYPE','Kieu chung khoan',26,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','36','CREATEDATE','Ngay hop dong cam co',25,'D');
INSERT INTO krx_stpparams
VALUES('MT524NE','35','ORDERID','So hop dong cam co',24,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT524NE','15','MTDESC','Dien giai',11,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','31','MORTGAGE','TK dich',10,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','16','REFBICCODE','Ma TV dich',9,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','27','BICCODE','Ma BIGGCODE',8,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','26','QTTY','So luong',7,'N');
INSERT INTO krx_stpparams
VALUES('MT524NE','21','SYMBOL','Ma chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT524NE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT524NE','41','CHECKBICODE','Check ref bicode vsd',28,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','06','TXDATE','Ngày nhận thông báo',6,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','07','BICCODE','Ma BIGGCODE',7,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','08','FUNCIONOFMESSAGE','Chức năng thông báo ',8,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','09','VSDREFNUM','SHL tham chieu',9,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','10','NOTE','Đánh dấu là điện xác nhận hay huỷ',10,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT530TSCF','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT540CA','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','18','DOB','Ngay sinh',11,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','19','POB','Noi sinh',12,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','20','NATIONAL','Quoc tich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','21','SYMBOL','Ma chung khoan',14,'D');
INSERT INTO krx_stpparams
VALUES('MT540CA','23','SECKIND','Loai chung khoan',16,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','24','SECTYPE','Kieu chung khoan',17,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','26','QTTY','So luong',19,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','27','BICCODE','Ma BIGGCODE',20,'D');
INSERT INTO krx_stpparams
VALUES('MT540CA','16','REFBICCODE','Ma TV dich',21,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','28','PDELIVER','Ma BIGCODE dich',22,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','29','REFORGTRANSNUM','Ma BIGCODE dich',23,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','15','MTDESC','Dien giai',24,'C');
INSERT INTO krx_stpparams
VALUES('MT540CA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT540CA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598CHAN','05','PLACE','San giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598DLST','04','SYMBOL','ma chung khoan',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598DLST','40','FILENAME','Ten file .fin',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598DLST','06','FULLNAME','Ten day du',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598ESET','05','TXDATE','Ngay giao dich',1,'D');
INSERT INTO krx_stpparams
VALUES('MT598ESET','40','FILENAME','Ten file .fin',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598ESET','07','DESCRIPTION','Mo ta',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598ESET','06','PERIOD','Chu ky thanh toan',2,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISIN','04','SYMBOL','ma chung khoan',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISIN','06','FULLNAME','Ten day du',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISIN','40','FILENAME','Ten file .fin',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISIN','07','RATE','Ti le room nuoc ngoai',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISIN','05','PLACE','San giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','08','QUANTITY','Ten day du',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','05','SYMBOL','ma chung khoan',2,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','06','INDICATOR','Kieu thong bao',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','04','TRADDATE','Ngay giao dich',1,'D');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','40','FILENAME','Ten file .fin',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','07','PROPRIETARY','Loai thong bao',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598ISSU','09','SECFORM','Loai chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','05','PREPDATE','PREPDATE',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','06','PROPRIETARY_MSG','PROPRIETARY_MSG',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','07','FUNC_MSG','FUNC_MSG',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','12','ACCOUNT_MARGIN','ACCOUNT_MARGIN',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','09','TEXA','TEXA',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','10','MRKT','MRKT',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','11','CSVFILE','CSVFILE',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598NT_CS','08','VALUES','VALUES',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598O','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','07','IDTY','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','08','IDSN','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','09','IDDT','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598O','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','50','MAIL','Email',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','14','CITY','Thanh Pho',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','20','COUR','Quoc tich',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','41','CHECKBICODE','Bicode VSD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','42','VSDONCE','Thể loại giao dịch',18,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','48','ITYP','Loại hình Doanh nghiệp',19,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','44','SID','SID',20,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','45','PCOD','PCOD',21,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','43','MODE','Them moi hoac cap nhat',22,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','47','DAAS','Dich vu luu ky tai khoan',23,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','56','INFO','Lĩnh vực hoạt đông',24,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','55','TYPE','Loại cổ đông',25,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','49','STAT','Trang thai',27,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','51','BIRD','Ngay sinh/ ngay thanh lap',28,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','13','ADRF','Dia chi',29,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','53','LNAM','Ten day du',30,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','46','ACTNO','Số tài khoản lưu ký',31,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','16','TEMPLATE','Mau dang ky tai khoan',32,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','17','PHNM','So dien thoai',33,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','18','PTYP','Loai ndt',34,'C');
INSERT INTO krx_stpparams
VALUES('MT598O','19','TAXN','Mã số thuế',35,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598RPT','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','10','PAR5','PAR5',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','06','PAR1','PAR1',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','07','PAR2','PAR2',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','08','PAR3','PAR3',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','09','PAR4','PAR4',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598RPT','05','CORERPT_CODE','Ma bao cao Core',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598TB','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','16','REFBICCODE','Ma TV dich',11,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','41','CHECKBICODE','Check ref bicode vsd',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','15','MTDESC','Dien giai',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','09','IDDATE     ','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598TB','08','IDNO       ','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','07','IDTYPE     ','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598TB','17','REFACCOUNTNO','TK dich',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598TW','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','41','CHECKBICODE','Check ref bicode vsd',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','20','NATIONAL','Quoc tich',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','15','MTDESC','Dien giai',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','17','REFACCOUNTNO','TK dich',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','16','REFBICCODE','Ma TV dich',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','08','IDNO       ','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','07','IDTYPE     ','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598TW','09','IDDATE     ','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT900_INTCRED','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGCLOS','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT900_MARGSETL','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT900_OTHER','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLIMPL','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT900_SETLTRNF','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910INTCRED','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGCLOS','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910MARGSETL','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910OTHER','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLIMPL','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','08','VALUE','Ngay giao dich/Loai tien/So tien',8,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','07','ACCOUNT_INDENTIFY','Gia tri phan hoi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','06','RELATE_REFERENCE','Tham chieu den so hieu yeu cau',6,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','05','REFNUM','Tham chieu toi dien MT103',5,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','09','BITCODE_TVBT','Biccode',9,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT910SETLTRNF','04','KEY','Loai thong bao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT544','04','SETDATE','Ngay hieu luc',1,'D');
INSERT INTO krx_stpparams
VALUES('MT544','05','SYMBOL','Ma chung khoan',2,'C');
INSERT INTO krx_stpparams
VALUES('MT544','06','DESC','Mo ta',3,'C');
INSERT INTO krx_stpparams
VALUES('MT544','07','QUANTITY','Khoi luong',4,'C');
INSERT INTO krx_stpparams
VALUES('MT544','08','CLIENTACCOUNT','Tai khoan luu ky NDT',5,'C');
INSERT INTO krx_stpparams
VALUES('MT544','09','VSDBICCODE','Biccode cua VSD',6,'C');
INSERT INTO krx_stpparams
VALUES('MT544','10','MEMBICCODE','Biccode cua VSD hoac ten TCPH',7,'C');
INSERT INTO krx_stpparams
VALUES('MT544','11','TYPESYMBOL','Phan loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT544','12','SECFORM','Loai chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT544','13','REFNUM','SHL tham chieu',10,'C');
INSERT INTO krx_stpparams
VALUES('MT544','14','TYPE','Loai chuyen khoan',11,'C');
INSERT INTO krx_stpparams
VALUES('MT544','15','FROMACCOUNT','Tai khoan luu ky chuyen',12,'C');
INSERT INTO krx_stpparams
VALUES('MT544','16','REFMTCODE','REFMTCODE',13,'C');
INSERT INTO krx_stpparams
VALUES('MT544','17','AFACCTNO','AFACCTNO',17,'C');
INSERT INTO krx_stpparams
VALUES('MT544','40','FILENAME','Ten file .fin',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','04','REFNUM','SHL tham chieu lien quan den CK cho GD',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','06','CUSTODYCD','Tai khoan luu ky NDT',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','07','QUANTITY','So luong chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','08','SYMBOL','Chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','09','TYPESYMBOL','Loai chung khoan (NORM , PEND - Cho)',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','10','PREPDATE','Ngay hach toan',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542MOST','11','REASON','Mo ta',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','12','BLOCKPLACE','BLOCKPLACE',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','13','SECFORM','Loai chung khoan (AVAI - Tu do, RSTR - Han che)',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','14','VALUE','Gia tri = QTTY * PARVALUE',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','15','REPO','REPO',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','16','RELA','Link đến điện tạm giữ',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','17','PCOD','PCOD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','18','RECEIVER_DEAG','RECEIVER_DEAG',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542MOST','19','RECEIVER_REAG','RECEIVER_REAG',19,'C');
INSERT INTO krx_stpparams
VALUES('MT548','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT548','06','REASON','Ly do',6,'C');
INSERT INTO krx_stpparams
VALUES('MT548','07','REFNUM','SHL tham chieu',7,'C');
INSERT INTO krx_stpparams
VALUES('MT548','08','REPONUM','REPONUM',7,'C');
INSERT INTO krx_stpparams
VALUES('MT548','09','AFACCTNO','Stk',9,'C');
INSERT INTO krx_stpparams
VALUES('MT548','10','IPRC','IPRC',10,'C');
INSERT INTO krx_stpparams
VALUES('MT548','11','TRRF','ID dien 540',11,'C');
INSERT INTO krx_stpparams
VALUES('MT548','12','COLA','phan biet camco/tamgiu',12,'C');
INSERT INTO krx_stpparams
VALUES('MT548','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT548','15','RECOMM','RECOMM',15,'C');
INSERT INTO krx_stpparams
VALUES('MT548','16','PPNC','PPNC',16,'C');
INSERT INTO krx_stpparams
VALUES('MT548','14','SPRO','SPRO',12,'C');
INSERT INTO krx_stpparams
VALUES('MT548','17','QUANTITY','QUANTITY',17,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','05','VINSTR','VINSTR',5,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','06','COMM','COMM',6,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','07','DEAG','DEAG',7,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','08','REAG','REAG',8,'C');
INSERT INTO krx_stpparams
VALUES('MT596/NOTI','09','BUYR','BUYR',9,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','37','RIGHTPERIODTO','Thoi gian duoc phep chuyen nhuong cua CK trung gian (tu ngay den ngay)',34,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','38','RIGHTSECFORM','Loai chung khoan (quyen mua)',35,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','40','FILENAME','Ten file .fin',36,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','41','ACTIONDATE','Actiondate',41,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','43','ODDPRICE','ODDPRICE',43,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','44','CASHGROSSDIV','CASHGROSSDIV',44,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','51','CAON','CAON',51,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','52','CAOP','CAOP',52,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','53','NRFRDATE','NRFRDATE',53,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','60','ISCACAPITAL','ISCACAPITAL',60,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT565CA','24','SECTYPE','Ma BIGGCODE',8,'D');
INSERT INTO krx_stpparams
VALUES('MT565CA','15','MTDESC','Dien giai',10,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','33','REFTXNUMTHQ','So tham chieu THQ',20,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT565CA','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT565CA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT565CA','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','26','QTTY','So luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT565CA','29','REFORGTRANSNUM','Ma BIGCODE dich',9,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT565NE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','06','ACCOUNTNAME','Ten TK',26,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT565NE','15','MTDESC','Dien giai',10,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT565NE','24','SECTYPE','Ma BIGGCODE',8,'D');
INSERT INTO krx_stpparams
VALUES('MT565NE','26','QTTY','So luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','33','REFTXNUMTHQ','So tham chieu THQ',20,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT565NE','41','CHECKBICODE','check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','47','VSDREFNUM','Vsdrefnum cua dien',26,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','48','ISINRIGHT','Ma CK (quyen mua)',27,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','49','TYPEACTION','Loai THQ',28,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','50','NUMBERCA','So quyen chot duoc',29,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','51','CAON','CAON',51,'C');
INSERT INTO krx_stpparams
VALUES('MT565NE','52','CAOP','CAOP',52,'C');
INSERT INTO krx_stpparams
VALUES('MT566','04','REFNUM','So hieu tham chieu dot THQ',1,'C');
INSERT INTO krx_stpparams
VALUES('MT566','05','FUNCTIONOFMESSAGE','Loai thong bao',2,'C');
INSERT INTO krx_stpparams
VALUES('MT566','06','TYPEACTION','Loai THQ',3,'C');
INSERT INTO krx_stpparams
VALUES('MT566','07','RELATEDNUM','So hieu tham chieu thong bao truoc do',4,'C');
INSERT INTO krx_stpparams
VALUES('MT566','08','SYMBOL','Ma chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT566','09','TYPEACCOUNT','Loai tai khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT566','40','FILENAME','Ten file .fin',13,'C');
INSERT INTO krx_stpparams
VALUES('MT566','11','CONVDATE','Ngay chuyen doi',8,'D');
INSERT INTO krx_stpparams
VALUES('MT566','12','REPORTEDBALANCE','So du huong quyen',9,'C');
INSERT INTO krx_stpparams
VALUES('MT566','13','IDENTIFY','Gia tri ngau nhien 001-999',10,'C');
INSERT INTO krx_stpparams
VALUES('MT566','14','INDICATOR','Quy tac lam tron',11,'C');
INSERT INTO krx_stpparams
VALUES('MT566','15','DESC','Mo ta',12,'C');
INSERT INTO krx_stpparams
VALUES('MT566','10','TYPESYMBOL','Loai chung khoan',7,'C');
INSERT INTO krx_stpparams
VALUES('MT578','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT578','44','ATTACHCA','Kèm quyền hay không',44,'C');
INSERT INTO krx_stpparams
VALUES('MT578','06','MATCHCODE','MatchinG code',6,'C');
INSERT INTO krx_stpparams
VALUES('MT578','07','SYMBOL','Ma chung khoan',7,'C');
INSERT INTO krx_stpparams
VALUES('MT578','08','AFACCTNO','Stk chuyen',8,'C');
INSERT INTO krx_stpparams
VALUES('MT578','09','REFAFACCTNO','Stk nhan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT578','10','QUANTITY','SO LUONG',10,'C');
INSERT INTO krx_stpparams
VALUES('MT578','11','DENOMINATION','Mệnh giá',11,'C');
INSERT INTO krx_stpparams
VALUES('MT578','12','AMOUNT','Số tiền',12,'C');
INSERT INTO krx_stpparams
VALUES('MT578','13','BICCODE','BICCODE BEN CHUYEN',13,'C');
INSERT INTO krx_stpparams
VALUES('MT578','14','REFBICCODE','BICCODE BEN NHAN',14,'C');
INSERT INTO krx_stpparams
VALUES('MT578','15','PCOD','PCOD bên gửi',16,'C');
INSERT INTO krx_stpparams
VALUES('MT578','16','PCODRE','PCOD bên nhân',17,'C');
INSERT INTO krx_stpparams
VALUES('MT578','40','FILENAME','Ten file .fin',40,'C');
INSERT INTO krx_stpparams
VALUES('MT578','41','REASON','REASON',41,'C');
INSERT INTO krx_stpparams
VALUES('MT578','17','TXTYPE_TICK','TXTYPE_TICK',17,'C');
INSERT INTO krx_stpparams
VALUES('MT578','05','VSDREFNUM','SHL tham chieu',5,'C');
INSERT INTO krx_stpparams
VALUES('MT586','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT586','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT586','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT586','04','FUNCIONOFMESSAGE','FUNCIONOFMESSAGE',4,'C');
INSERT INTO krx_stpparams
VALUES('MT586','05','BICCODE','BICCODE',5,'C');
INSERT INTO krx_stpparams
VALUES('MT586','06','ACCOUNT','ACCOUNT',6,'C');
INSERT INTO krx_stpparams
VALUES('MT586','39','FILENAME','FILENAME',39,'C');
INSERT INTO krx_stpparams
VALUES('MT586','08','QUANTITY','QUANTITY',8,'C');
INSERT INTO krx_stpparams
VALUES('MT586','09','PRICE','PRICE',9,'C');
INSERT INTO krx_stpparams
VALUES('MT586','10','TOTALAMT','TOTALAMT',10,'C');
INSERT INTO krx_stpparams
VALUES('MT586','11','SYMBOL','SYMBOL',11,'C');
INSERT INTO krx_stpparams
VALUES('MT586','12','REDE','REDE',12,'C');
INSERT INTO krx_stpparams
VALUES('MT586','13','TRANID','TRANID',13,'C');
INSERT INTO krx_stpparams
VALUES('MT586','07','EXCODE','EXCODE',7,'C');
INSERT INTO krx_stpparams
VALUES('MT592','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT592','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT592','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT592','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT592','05','RELATEDREF','ID giao dịch cần hủy',5,'C');
INSERT INTO krx_stpparams
VALUES('MT592','06','RELATEDDATE','Ngày gửi giao dịch cần hủy',6,'C');
INSERT INTO krx_stpparams
VALUES('MT592','07','NOTE','Ghi chú',7,'C');
INSERT INTO krx_stpparams
VALUES('MT592','08','SESSIONSEQ','Số SEQ giao dịch cần hủy',8,'C');
INSERT INTO krx_stpparams
VALUES('MT592','09','MTCODEREF','Mtcode điện gửi lên',9,'C');
INSERT INTO krx_stpparams
VALUES('MT592','40','FILENAME','Tên điện',40,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT595CF','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','05','REFTXNUM','Ma dot chot So du',5,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','10','TXDESC','Mo ta',10,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','07','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','08','FILENAME','Ten file csv',8,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','09','TRANDATE','Ngay giao dich',9,'D');
INSERT INTO krx_stpparams
VALUES('MT595CF','41','CHECKBICODE','check ref bicode vsd',11,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','11','TRN','TRN',12,'C');
INSERT INTO krx_stpparams
VALUES('MT595CF','06','RPTID','Ma bao cao so du',6,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','08','PAR3','PAR3',7,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','07','PAR2','PAR2',6,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','06','PAR1','PAR1',6,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','05','CORERPT_CODE','Ma bao cao Core',5,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT595RPT','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','09','PAR4','PAR4',8,'C');
INSERT INTO krx_stpparams
VALUES('MT595RPT','10','PAR5','PAR5',9,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','09','PAR4','PAR4',8,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','08','PAR3','PAR3',7,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','07','PAR2','PAR2',6,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','06','PAR1','PAR1',6,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','10','PAR5','PAR5',9,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT595_AUTH','05','CORERPT_CODE','Ma bao cao Core',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/564','04','CANUM','So thuc hien quyen',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/564','06','SYMBOL','Ma chung khoan',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/564','05','TRN','Tham chieu thong bao',2,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','17','PHNM','So dien thoai',33,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','56','INFO','Lĩnh vực hoạt đông',24,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','19','TAXN','Mã số thuế',35,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','20','COUR','Quoc tich',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','41','CHECKBICODE','Bicode VSD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','42','VSDONCE','Thể loại giao dịch',18,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','43','MODE','Them moi hoac cap nhat',22,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','44','SID','SID',20,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','18','PTYP','Loai ndt',34,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','55','TYPE','Loại cổ đông',25,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','53','LNAM','Ten day du',30,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','51','BIRD','Ngay sinh/ ngay thanh lap',28,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','50','MAIL','Email',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','49','STAT','Trang thai',27,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','48','ITYP','Loại hình Doanh nghiệp',19,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','47','DAAS','Dich vu luu ky tai khoan',23,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','46','ACTNO','Số tài khoản lưu ký',31,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','45','PCOD','PCOD',21,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','16','TEMPLATE','Mau dang ky tai khoan',32,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','14','CITY','Thanh Pho',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','13','ADRF','Dia chi',29,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','09','IDDT','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598/700','08','IDSN','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','07','IDTY','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/700','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/700','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','47','DAAS','Dich vu luu ky tai khoan',23,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','49','STAT','Trang thai',27,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','50','MAIL','Email',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','51','BIRD','Ngay sinh/ ngay thanh lap',28,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','53','LNAM','Ten day du',30,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','55','TYPE','Loại cổ đông',25,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','56','INFO','Lĩnh vực hoạt đông',24,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','46','ACTNO','Số tài khoản lưu ký',31,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','45','PCOD','PCOD',21,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','44','SID','SID',20,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','43','MODE','Them moi hoac cap nhat',22,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','42','VSDONCE','Thể loại giao dịch',18,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','41','CHECKBICODE','Bicode VSD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','20','COUR','Quoc tich',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','19','TAXN','Mã số thuế',35,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','18','PTYP','Loai ndt',34,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','17','PHNM','So dien thoai',33,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','16','TEMPLATE','Mau dang ky tai khoan',32,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','14','CITY','Thanh Pho',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','13','ADRF','Dia chi',29,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','09','IDDT','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598/701','08','IDSN','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','07','IDTY','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/701','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/701','48','ITYP','Loại hình Doanh nghiệp',19,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','06','CODE','So tai khoan luu ky',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','07','TCOD','So tai khoan giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','08','CCOD','So tai khoan bu tru',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','09','PCOD','SID',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598/702','10','CDOM','Thi truong',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','11','RESU','Nguyen nhan',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/702','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/702','05','RGST','Hoat dong',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','80','TXDESC','TXDESC',80,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','05','TRCC','Trading code',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','06','SIDN','SID code',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','07','OWNR','Chu so huu',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','08','PCOD','Mã nđt',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','09','LNAM','Full name investor',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','10','IDTYPE','ID TYPE',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','11','IDSN','ID NUMBER',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','12','IDDT','ID DATE',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','13','BDAY','Bussiness date',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','15','NOTE','ghi chu',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598/703','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/704','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','05','PCOD','Pcod',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','06','SIDN','SID code',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','07','COWN','Chu so huu hien tai',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','08','NOWN','Chu so huu mới',8,'C');
INSERT INTO krx_stpparams
VALUES('CA001','18','ADDRESS','Dia chi',15,'C');
INSERT INTO krx_stpparams
VALUES('CA001','26','CODETRADE','Ma chung tu',23,'C');
INSERT INTO krx_stpparams
VALUES('CA001','16','IDNO','So DKSH',13,'C');
INSERT INTO krx_stpparams
VALUES('CA001','15','NAME','Ho ten',12,'C');
INSERT INTO krx_stpparams
VALUES('CA001','14','DESC','Ghi chu',11,'C');
INSERT INTO krx_stpparams
VALUES('CA001','13','QTTCA','So luong quyen phan bo',10,'C');
INSERT INTO krx_stpparams
VALUES('CA001','12','QUANTITY','Khoi luong',9,'C');
INSERT INTO krx_stpparams
VALUES('CA001','11','SYMBOL','Ma CK',8,'C');
INSERT INTO krx_stpparams
VALUES('CA001','19','TYPEMG','loai hinh tk',16,'C');
INSERT INTO krx_stpparams
VALUES('CA001','20','CNTC','Ca nhan/To chuc',17,'C');
INSERT INTO krx_stpparams
VALUES('CA001','21','NATIONAL','Quoc tich',18,'C');
INSERT INTO krx_stpparams
VALUES('CA001','22','TYPEACCOUNT','Loai hinh NDT',19,'C');
INSERT INTO krx_stpparams
VALUES('CA001','23','ACCTNO','So tk giao dich',20,'C');
INSERT INTO krx_stpparams
VALUES('CA001','24','NAMETVLK','Ten TVLK',21,'C');
INSERT INTO krx_stpparams
VALUES('CA001','25','CODETVLK','Ma TVLK',22,'C');
INSERT INTO krx_stpparams
VALUES('CA001','17','IDDATE','Ngay cap',14,'C');
INSERT INTO krx_stpparams
VALUES('CA005','18','ADDRESS','Dia chi',15,'C');
INSERT INTO krx_stpparams
VALUES('CA005','17','IDDATE','Ngay cap',14,'C');
INSERT INTO krx_stpparams
VALUES('CA005','16','IDNO','So DKSH',13,'C');
INSERT INTO krx_stpparams
VALUES('CA005','15','NAME','Ho ten',12,'C');
INSERT INTO krx_stpparams
VALUES('CA005','14','DESC','Ghi chu',11,'C');
INSERT INTO krx_stpparams
VALUES('CA005','13','QTTCA','So luong quyen phan bo',10,'C');
INSERT INTO krx_stpparams
VALUES('CA005','12','QUANTITY','Khoi luong',9,'C');
INSERT INTO krx_stpparams
VALUES('CA005','11','SYMBOL','Ma CK',8,'C');
INSERT INTO krx_stpparams
VALUES('CA005','19','TYPEMG','loai hinh tk',16,'C');
INSERT INTO krx_stpparams
VALUES('CA005','26','CODETRADE','Ma chung tu',23,'C');
INSERT INTO krx_stpparams
VALUES('CA005','25','CODETVLK','Ma TVLK',22,'C');
INSERT INTO krx_stpparams
VALUES('CA005','24','NAMETVLK','Ten TVLK',21,'C');
INSERT INTO krx_stpparams
VALUES('CA005','23','ACCTNO','So tk giao dich',20,'C');
INSERT INTO krx_stpparams
VALUES('CA005','22','TYPEACCOUNT','Loai hinh NDT',19,'C');
INSERT INTO krx_stpparams
VALUES('CA005','21','NATIONAL','Quoc tich',18,'C');
INSERT INTO krx_stpparams
VALUES('CA005','20','CNTC','Ca nhan/To chuc',17,'C');
INSERT INTO krx_stpparams
VALUES('CA009','11','SYMBOL','Ma CK',8,'C');
INSERT INTO krx_stpparams
VALUES('CA009','28','CODETRADE','Ma chung tu',25,'C');
INSERT INTO krx_stpparams
VALUES('CA009','13','QUANTITY','Khoi luong',10,'C');
INSERT INTO krx_stpparams
VALUES('CA009','14','MONEY','Tien thanh toan co tuc truoc thue',11,'C');
INSERT INTO krx_stpparams
VALUES('CA009','15','DESC','Ghi chu',12,'C');
INSERT INTO krx_stpparams
VALUES('CA009','16','NAME','Ho ten',13,'C');
INSERT INTO krx_stpparams
VALUES('CA009','17','IDNO','So DKSH',14,'C');
INSERT INTO krx_stpparams
VALUES('CA009','18','IDDATE','Ngay cap',15,'C');
INSERT INTO krx_stpparams
VALUES('CA009','19','ADDRESS','Dia chi',16,'C');
INSERT INTO krx_stpparams
VALUES('CA009','20','TYPEMG','loai hinh tk',17,'C');
INSERT INTO krx_stpparams
VALUES('CA009','27','REALMONEY','Thuc nhan',24,'C');
INSERT INTO krx_stpparams
VALUES('CA009','26','TAX','Thue',23,'C');
INSERT INTO krx_stpparams
VALUES('CA009','25','NAMETVLK','Ten TVLK',22,'C');
INSERT INTO krx_stpparams
VALUES('CA009','24','ACCTNO','So tk giao dich',21,'C');
INSERT INTO krx_stpparams
VALUES('CA009','23','TYPEACCOUNT','Loai hinh NDT',20,'C');
INSERT INTO krx_stpparams
VALUES('CA009','22','NATIONAL','Quoc tich',19,'C');
INSERT INTO krx_stpparams
VALUES('CA009','21','CNTC','Ca nhan/To chuc',18,'C');
INSERT INTO krx_stpparams
VALUES('CA009','12','CODETVLK','Ma TVLK',9,'C');
INSERT INTO krx_stpparams
VALUES('CA012','25','MONEYCHANGE','Tien quy doi',22,'C');
INSERT INTO krx_stpparams
VALUES('CA012','26','NAMETVLK','Ten TVLK',23,'C');
INSERT INTO krx_stpparams
VALUES('CA012','27','CODETRADE','Ma chung tu',24,'C');
INSERT INTO krx_stpparams
VALUES('CA012','11','SYMBOL','Ma CK',8,'C');
INSERT INTO krx_stpparams
VALUES('CA012','12','CODETVLK','Ma TVLK',9,'C');
INSERT INTO krx_stpparams
VALUES('CA012','13','QUANTITY','Khoi luong',10,'C');
INSERT INTO krx_stpparams
VALUES('CA012','14','REALQTTY','So luong CK thuc nhan',11,'C');
INSERT INTO krx_stpparams
VALUES('CA012','15','ODD','Phan le',12,'C');
INSERT INTO krx_stpparams
VALUES('CA012','16','DESC','Ghi chu',13,'C');
INSERT INTO krx_stpparams
VALUES('CA012','17','NAME','Ho ten',14,'C');
INSERT INTO krx_stpparams
VALUES('CA012','18','IDNO','So DKSH',15,'C');
INSERT INTO krx_stpparams
VALUES('CA012','19','IDDATE','Ngay cap',16,'C');
INSERT INTO krx_stpparams
VALUES('CA012','20','ADDRESS','Dia chi',17,'C');
INSERT INTO krx_stpparams
VALUES('CA012','21','TYPEMG','loai hinh tk',18,'C');
INSERT INTO krx_stpparams
VALUES('CA012','22','CNTC','Ca nhan/To chuc',19,'C');
INSERT INTO krx_stpparams
VALUES('CA012','23','NATIONAL','Quoc tich',20,'C');
INSERT INTO krx_stpparams
VALUES('CA012','24','ACCTNO','So tk giao dich',21,'C');
INSERT INTO krx_stpparams
VALUES('CA014','11','SYMBOL','Ma CK',8,'C');
INSERT INTO krx_stpparams
VALUES('CA014','12','CODETVLK','Ma TVLK',9,'C');
INSERT INTO krx_stpparams
VALUES('CA014','27','CODETRADE','Ma chung tu',24,'C');
INSERT INTO krx_stpparams
VALUES('CA014','26','MONEYCHANGE','Tien quy doi',23,'C');
INSERT INTO krx_stpparams
VALUES('CA014','25','NAMETVLK','Ten TVLK',22,'C');
INSERT INTO krx_stpparams
VALUES('CA014','24','ACCTNO','So tk giao dich',21,'C');
INSERT INTO krx_stpparams
VALUES('CA014','23','NATIONAL','Quoc tich',20,'C');
INSERT INTO krx_stpparams
VALUES('CA014','22','CNTC','Ca nhan/To chuc',19,'C');
INSERT INTO krx_stpparams
VALUES('CA014','21','TYPEMG','loai hinh tk',18,'C');
INSERT INTO krx_stpparams
VALUES('CA014','20','ADDRESS','Dia chi',17,'C');
INSERT INTO krx_stpparams
VALUES('CA014','19','IDDATE','Ngay cap',16,'C');
INSERT INTO krx_stpparams
VALUES('CA014','18','IDNO','So DKSH',15,'C');
INSERT INTO krx_stpparams
VALUES('CA014','17','NAME','Ho ten',14,'C');
INSERT INTO krx_stpparams
VALUES('CA014','16','DESC','Ghi chu',13,'C');
INSERT INTO krx_stpparams
VALUES('CA014','15','ODD','Phan le',12,'C');
INSERT INTO krx_stpparams
VALUES('CA014','13','QUANTITY','Khoi luong',10,'C');
INSERT INTO krx_stpparams
VALUES('CA014','14','REALQTTY','So luong CK thuc nhan',11,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','42','PCOD','PCOD',11,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','41','SIDC','SID',10,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','40','FILENAME','Ten file .fin',9,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','39','MT','Mtcode file dien ve',8,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','34','SECFORM','Loai chung khoan',7,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','09','DATEM','Ti le room nuoc ngoai',4,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','45','IPRC','PHÂN BIỆT PHẢN HỒI CỦA ĐIỆN 548',45,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','08','QUANTITY','Ten day du',3,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','06','DATEO','Ten day du',3,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','05','QUANTITYO','San giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('CONFIRM','04','SYMBOLO','ma chung khoan',1,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','44','REPONUM','REPO PHẢN HỒI CỦA ĐIỆN 548 CHO 505',44,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','43','TRAC','TRAC',43,'C');
INSERT INTO krx_stpparams
VALUES('CONFIRM','07','SYMBOL','Ti le room nuoc ngoai',4,'C');
INSERT INTO krx_stpparams
VALUES('DE013','16','QTTTRADE','So luong CK giao dich',13,'C');
INSERT INTO krx_stpparams
VALUES('DE013','15','TYPEMG','Loai hinh tk',12,'C');
INSERT INTO krx_stpparams
VALUES('DE013','14','SYMBOL','Ma CK',11,'C');
INSERT INTO krx_stpparams
VALUES('DE013','13','CODETVLK','Ma TVLK',10,'C');
INSERT INTO krx_stpparams
VALUES('DE013','12','DENOMINATIONS','Menh gia',9,'C');
INSERT INTO krx_stpparams
VALUES('DE013','11','NAMETVLK','Ten TVLK',8,'C');
INSERT INTO krx_stpparams
VALUES('DE013','24','TOTAL','Tong',21,'C');
INSERT INTO krx_stpparams
VALUES('DE013','18','QTTMORT','So luong CK cam co',15,'C');
INSERT INTO krx_stpparams
VALUES('DE013','19','QTTPENDWD','So luong CK cho rut',16,'C');
INSERT INTO krx_stpparams
VALUES('DE013','20','QTTPENDTT','So luong CK cho TT',17,'C');
INSERT INTO krx_stpparams
VALUES('DE013','21','QTTPENDFREE','So luong CK cho giao dich tu do',18,'C');
INSERT INTO krx_stpparams
VALUES('DE013','22','QTTPENDNOTFREE','So luong CK cho giao dich han che chuyen nhuong',19,'C');
INSERT INTO krx_stpparams
VALUES('DE013','23','QTTPEND','So luong CK tam giu',20,'C');
INSERT INTO krx_stpparams
VALUES('DE013','17','QTTNOTTRADE','So luong CK tam dung giao dich',14,'C');
INSERT INTO krx_stpparams
VALUES('DE065','16','NAMETVLK','Ten TVLK',13,'C');
INSERT INTO krx_stpparams
VALUES('DE065','15','CODETVLK','Ma TVLK',12,'C');
INSERT INTO krx_stpparams
VALUES('DE065','14','IDNO','So DKSH',11,'C');
INSERT INTO krx_stpparams
VALUES('DE065','13','FULLNAME','Ho va ten',10,'C');
INSERT INTO krx_stpparams
VALUES('DE065','12','NAME','Ho ten',9,'C');
INSERT INTO krx_stpparams
VALUES('DE065','11','PIN','Ma PIN NDT',8,'C');
INSERT INTO krx_stpparams
VALUES('DE065','17','SYMBOL','Ma chung khoan',14,'C');
INSERT INTO krx_stpparams
VALUES('DE065','24','DESC','Ghi chu',21,'C');
INSERT INTO krx_stpparams
VALUES('DE065','23','QUANTITY','So luong',20,'C');
INSERT INTO krx_stpparams
VALUES('DE065','22','TYPEMG','Loai hinh TK',19,'C');
INSERT INTO krx_stpparams
VALUES('DE065','21','ACCTNO','So tk giao dich',18,'C');
INSERT INTO krx_stpparams
VALUES('DE065','20','NATIONAL','Quoc tich',17,'C');
INSERT INTO krx_stpparams
VALUES('DE065','19','IDDATE','Ngay cap',16,'C');
INSERT INTO krx_stpparams
VALUES('DE065','18','NAMESYMBOL','Ten ma CK',15,'C');
INSERT INTO krx_stpparams
VALUES('DE078','11','CODETVLK','Ma TVLK',8,'C');
INSERT INTO krx_stpparams
VALUES('DE078','12','NAMETVLK','Ten TVLK',9,'C');
INSERT INTO krx_stpparams
VALUES('DE078','13','ACCTNO','So tk giao dich',10,'C');
INSERT INTO krx_stpparams
VALUES('DE078','14','PIN','Ma PIN NDT',11,'C');
INSERT INTO krx_stpparams
VALUES('DE078','15','NAME','Ho ten',12,'C');
INSERT INTO krx_stpparams
VALUES('DE078','16','TYPEMG','Loai hinh TK',13,'C');
INSERT INTO krx_stpparams
VALUES('DE078','24','DESC','Ghi chu',21,'C');
INSERT INTO krx_stpparams
VALUES('DE078','22','PHONE','Dien thoai',19,'C');
INSERT INTO krx_stpparams
VALUES('DE078','21','ADDRESS','Dia chi',18,'C');
INSERT INTO krx_stpparams
VALUES('DE078','20','NATIONAL','Quoc tich',17,'C');
INSERT INTO krx_stpparams
VALUES('DE078','19','IDPLACE','Noi cap',16,'C');
INSERT INTO krx_stpparams
VALUES('DE078','18','IDDATE','Ngay cap',15,'C');
INSERT INTO krx_stpparams
VALUES('DE078','17','IDNO','So DKSH',14,'C');
INSERT INTO krx_stpparams
VALUES('DE078','23','EMAIL','Email',20,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT103CS','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','05','EFFECT_DATE','Ngay hieu luc',5,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','11','NOTE','ghi chu',11,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','07','AMOUNT','So tien',7,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','08','OD_CUSTOMER','Ordering Customer',8,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','09','BENEFI_CUSTOMER','Beneficiary Customer',9,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','10','REMITTANCE_INFOR','Remittance information',10,'C');
INSERT INTO krx_stpparams
VALUES('MT103CS','06','CURRENCY','Loai tien',6,'C');
INSERT INTO krx_stpparams
VALUES('MT504','41','RELAMESSAGE','VSDREFNUM dien truoc do(540)',41,'C');
INSERT INTO krx_stpparams
VALUES('MT504','40','FILENAME','Ten file .fin',40,'C');
INSERT INTO krx_stpparams
VALUES('MT504','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT504','09','BLOCKPLACE','Noi tam giu',9,'C');
INSERT INTO krx_stpparams
VALUES('MT504','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT504','07','QUANTITY','Khoi luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT504','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT504','01','YORN','result',1,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','07','REFBICCODE','Ma TV dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','22','BUSDATE','Ngày hệ thống',22,'D');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','21','TXDATE','Ngày thực hiện giao dịch',21,'D');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','20','SID','SID',20,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','19','VIA','Kết nối với hệ thống DR hay CS của VSD',19,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','18','CHECKBICODE','Check ref bicode vsd',18,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','17','MORGAGEID','với điện 504 thì là id giao dịch điện cầm cố gửi lên VSD 540MORNE (STPLOGOUT.AUTOID)',17,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','16','CREATEDATE','Ngay hop dong cam co',16,'D');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','15','ORDERID','So hop dong cam co',15,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','14','SECFORM','SEC FORM',14,'N');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','13','MORTGAGE','TK dich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','12','BICCODE','Ma BICCODE',12,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','11','QTTY','So luong',11,'N');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','10','SECTYPE','Kieu chung khoan',10,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','09','PARVALUE','Menh gia CK',9,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','06','MTDESC','Dien giai',6,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT504MORNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT504NE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','36','CREATEDATE','Ngay hop dong cam co',25,'D');
INSERT INTO krx_stpparams
VALUES('MT504NE','24','SECTYPE','Kieu chung khoan',26,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','37','VSDMORGAGEID','id giao dich cam co, phong toa ben vsd',27,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','41','CHECKBICODE','Check ref bicode vsd',28,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','21','SYMBOL','Ma chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','26','QTTY','So luong',7,'N');
INSERT INTO krx_stpparams
VALUES('MT504NE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT504NE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','15','MTDESC','Dien giai',11,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','31','MORTGAGE','TK dich',10,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','35','ORDERID','So hop dong cam co',24,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','16','REFBICCODE','Ma TV dich',9,'C');
INSERT INTO krx_stpparams
VALUES('MT504NE','27','BICCODE','Ma BIGGCODE',8,'C');
INSERT INTO krx_stpparams
VALUES('MT505','42','RELAMESSAGE504','VSDREFNUM dien truoc do(504)',42,'C');
INSERT INTO krx_stpparams
VALUES('MT505','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT505','07','QUANTITY','Khoi luong',7,'C');
INSERT INTO krx_stpparams
VALUES('MT505','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT505','01','YORN','result',1,'C');
INSERT INTO krx_stpparams
VALUES('MT505','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT505','40','FILENAME','Ten file .fin',40,'C');
INSERT INTO krx_stpparams
VALUES('MT505','41','RELAMESSAGE','VSDREFNUM dien truoc do(542)',41,'C');
INSERT INTO krx_stpparams
VALUES('MT505','09','BLOCKPLACE','Noi tam giu',9,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','18','SECKIND','Loai chung khoan',18,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','19','SECTYPE','Kieu chung khoan',19,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','20','QTTY','So luong',20,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','21','BICCODE','Ma BIGGCODE',21,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','22','PDELIVER','Ma BIGCODE dich',22,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','23','SECFORM','SEC FORM',23,'N');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','24','VSDREFID','Ma dien VSD',24,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','25','CREATEDATE','Ngay hop dong cam co',25,'D');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','26','VSDMORGAGEID','id giao dich cam co, phong toa ben vsd',26,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','27','TYPEACQ','Loại giải tỏa( 0:toàn bộ/ 1: 1 phần )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','28','CHECKBICODE','Check bicode ref vsd',28,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','29','VIA','Kết nối với hệ thống DR hay CS của VSD',29,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','30','SID','SID',30,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','31','ORDERID','VSDREFNUM dien truoc do(504)',31,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','32','BUSDATE','Ngày hệ thống',32,'D');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','33','MORGAGEID','VSDREFNUM dien truoc do(542)',33,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','11','MTDESC','Dien giai',11,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','12','REFBICCODE','Ma TV dich',12,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','13','DOB','Ngay sinh',13,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','14','POB','Noi sinh',14,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','15','NATIONAL','Quoc tich',15,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','16','SYMBOL','Ma chung khoan',16,'C');
INSERT INTO krx_stpparams
VALUES('MT505ACQNE','17','PARVALUE','Menh gia CK',17,'C');
INSERT INTO krx_stpparams
VALUES('MT506','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT598/907','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/907','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/907','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/907','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/907','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/907','06','SPRO','SPRO',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/908','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','06','RELA','Link đến điện tạm giữ',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','07','IPRC','Phân biệt các điện MT548 phản hồi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/908','08','REAS','REAS',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/909','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/909','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/909','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/909','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/909','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/909','06','SPRO','SPRO',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/910','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','06','RELA','Link đến điện tạm giữ',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','07','IPRC','Phân biệt các điện MT548 phản hồi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/910','08','REAS','REAS',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/911','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/911','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/911','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/911','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/911','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/911','06','SPRO','SPRO',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/912','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','06','RELA','Link đến điện tạm giữ',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','07','IPRC','Phân biệt các điện MT548 phản hồi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/912','08','REAS','REAS',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','06','MTDESC','Dien giai',6,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','07','REFBICCODE','Ma TV dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','09','PARVALUE','Menh gia CK',9,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','10','SECTYPE','Kieu chung khoan',10,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','11','QTTY','So luong',11,'N');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','12','BICCODE','Ma BICCODE',12,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','13','MORTGAGE','TK dich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','14','SECFORM','SEC FORM',14,'N');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','15','ORDERID','So hop dong cam co',15,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','16','CREATEDATE','Ngay hop dong cam co',16,'D');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','17','VSDMORGAGEID','id giao dich cam co, phong toa ben vsd',17,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','18','CHECKBICODE','Check ref bicode vsd',18,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','19','VIA','Kết nối với hệ thống DR hay CS của VSD',19,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','20','SID','SID',20,'C');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','21','TXDATE','Ngày thực hiện giao dịch',21,'D');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','22','BUSDATE','Ngày hệ thống',22,'D');
INSERT INTO krx_stpparams
VALUES('MT540MORNE','23','BUSDATEFORMAT','Ngày hệ thống',23,'D');
INSERT INTO krx_stpparams
VALUES('MT540NE','28','PDELIVER','Ma BIGCODE dich',22,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','33','ACCOUNTTYPE','Loại tài khoản',29,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','34','SECFORM','SEC FORM',24,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','35','VSDREFID','Ma dien VSD',25,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','41','CHECKBICODE','Check bicode ref vsd',26,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','42','PCOD','Mã nhà đầu tư( VSD gửi xác nhận lúc đk tài khoản )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','43','SID','SID( Mã định danh ) NĐT',28,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','44','MATCHCODE','Mã chung giữa 2 bên nhận và chuyển khoản',44,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','45','SECR_TYPE','Loại CK',45,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','46','REFSID','SID NHẬN( Mã định danh ) NĐT',28,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','47','ISIN','Ma ISIN',30,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT540NE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT540NE','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','15','MTDESC','Dien giai',23,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','16','REFBICCODE','Ma TV dich',21,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','17','REFACCOUNTNO','TK doi ung(nhan/chuyen)',15,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','18','DOB','Ngay sinh',11,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','19','POB','Noi sinh',12,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','20','NATIONAL','Quoc tich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','21','SYMBOL','Ma chung khoan',14,'D');
INSERT INTO krx_stpparams
VALUES('MT540NE','22','CUMCATRANSFER','Chuyen khoan ck kem quyen SE CA',15,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','23','SECKIND','Loai chung khoan',16,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','24','SECTYPE','Kieu chung khoan',17,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','26','QTTY','So luong',19,'C');
INSERT INTO krx_stpparams
VALUES('MT540NE','27','BICCODE','Ma BICODE',20,'D');
INSERT INTO krx_stpparams
VALUES('MT540NER','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT540NER','44','MATCHCODE','Mã chung giữa 2 bên nhận và chuyển khoản',44,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','49','ISIN','Mã Isin',49,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','48','SECVALUE','Đơn giá',48,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','47','SECR_TYPE','Loai CK',45,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','46','REFSID','SID NHẬN( Mã định danh ) NĐT',28,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','45','REFPCOD','Mã nhà đầu tư NHẬN( VSD gửi xác nhận lúc đk tài khoản )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT540NER','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','15','MTDESC','Dien giai',23,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','16','REFBICCODE','Ma TV dich',21,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','17','REFACCOUNTNO','TK doi ung(nhan/chuyen)',15,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','18','DOB','Ngay sinh',11,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','19','POB','Noi sinh',12,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','20','NATIONAL','Quoc tich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','21','SYMBOL','Ma chung khoan',14,'D');
INSERT INTO krx_stpparams
VALUES('MT540NER','22','CUMCATRANSFER','Chuyen khoan ck kem quyen SE CA',15,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','23','SECKIND','Loai chung khoan',16,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','24','SECTYPE','Kieu chung khoan',17,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','26','QTTY','So luong',19,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','27','BICCODE','Ma BICODE',20,'D');
INSERT INTO krx_stpparams
VALUES('MT540NER','28','PDELIVER','Ma BIGCODE dich',22,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT540NER','35','VSDREFID','Ma dien VSD',25,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','41','CHECKBICODE','Check bicode ref vsd',26,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','42','PCOD','Mã nhà đầu tư( VSD gửi xác nhận lúc đk tài khoản )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','43','SID','SID( Mã định danh ) NĐT',28,'C');
INSERT INTO krx_stpparams
VALUES('MT540NER','01','MTCODE','MT CODE nhan ckhoan CK',1,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','40','FILENAME','Ten file .fin',40,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','01','YORN','result',1,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','05','CUSTODYCD','Tai khoan luu ky NDT',5,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','09','BLOCKPLACE','Noi tam giu',9,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT540NOTI','06','VALUE','Gia tri = QTTY * PARVALUE',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','13','DOB','Ngay sinh',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','14','POB','Noi sinh',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','15','NATIONAL','Quoc tich',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','16','SYMBOL','Ma chung khoan',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','17','PARVALUE','Menh gia CK',17,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','18','SECKIND','Loai chung khoan',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','19','SECTYPE','Kieu chung khoan',19,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','20','QTTY','So luong',20,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','21','BICCODE','Ma BIGGCODE',21,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','22','PDELIVER','Ma BIGCODE dich',22,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','23','SECFORM','SEC FORM',23,'N');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','24','VSDREFID','Ma dien VSD',24,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','25','CREATEDATE','Ngay hop dong cam co',25,'D');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','26','VSDMORGAGEID','id giao dich cam co, phong toa ben vsd',26,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','27','TYPEACQ','Loại giải tỏa( 0:toàn bộ/ 1: 1 phần )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','28','CHECKBICODE','Check bicode ref vsd',28,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','29','VIA','Kết nối với hệ thống DR hay CS của VSD',29,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','30','SID','SID',30,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','31','ORDERID','So hop dong cam co',31,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','32','BUSDATE','Ngày hệ thống',32,'D');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','11','MTDESC','Dien giai',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542ACQNE','12','REFBICCODE','Ma TV dich',12,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','04','REFNUM','SHL tham chieu lien quan den CK cho GD',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','06','CUSTODYCD','Tai khoan luu ky NDT',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','07','QUANTITY','So luong chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','08','SYMBOL','Chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','09','TYPESYMBOL','Loai chung khoan (NORM , PEND - Cho)',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','10','PREPDATE','Ngay hach toan',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542CORE','40','FILENAME','Ten file .fin',12,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','12','BLOCKPLACE','BLOCKPLACE',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','13','SECFORM','Loai chung khoan (AVAI - Tu do, RSTR - Han che)',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','14','VALUE','Gia tri = QTTY * PARVALUE',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','15','REPO','REPO',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','16','RELA','Link đến điện tạm giữ',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','17','PCOD','PCOD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT542CORE','11','REASON','Mo ta',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','05','PREPDATE','PREPDATE',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','06','CUSTODYCD','CUSTODYCD',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','07','SYMBOL','SYMBOL',7,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','08','QUANTITY','QUANTITY',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','40','FILENAME','FILENAME',40,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','10','SECFORM','SECFORM',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','11','BLOCKPLACE','BLOCKPLACE',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','09','TRCD','Trading code',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','10','LNAME','Ten nha dau tu',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','11','IDTY','ID TYPE',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','12','IDSN','ID SERI NUMBER',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','13','IDDT','ID DATE',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','14','BDAY','Bussiness date',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','15','NOTE','ghi chu',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','16','TRADINGDATE','Trading date',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/704','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/704','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','01','MTCODE','MTCODE',37,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','02','IDNO','So DKSH',2,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','23','IDDT','Ngay cap',23,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','22','IDSN','So DKSH',22,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','21','IDTY','Loai DKSH',21,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','20','ADRF','Dia chi',20,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','19','BIRD','Ngay sinh/ ngay thanh lap',19,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','18','MAIL','Email',18,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','17','PHNM','sdt',17,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','16','TAXN','Ma so thue',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','80','TXDESC','TXDESC',80,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','39','TRANSDATE','Ngày hệ thống',39,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','38','IDST',NULL,38,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','37','ORGTRANSNUM','So giao dich Core',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','36','CMNT','Diễn giải',36,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','35','DLDT','Ngày kết thúc',35,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','34','RGDT','Ngày bắt đầu',34,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','33','ACNM','Tên chủ tài khoản',33,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','03','ACCOUNTNO','So tai khoan',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','04','MODE','Them moi hoac cap nhap',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','05','TEMPLATE','Mau dang ky tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','06','SID','SID( Mã định danh ) NĐT',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','07','TRAC','Ma tai khoan giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','08','SSAC','BIC code cua SSA',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','09','DAAS','Dich vu lu ky tai khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','10','LEGL','Thuc the hop phap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','11','PTYP','Loai ndt',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','12','ITYP','Loai to chuc',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','13','COUR','Quôc tịch',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','14','COUN','Quoc Gia',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','15','STAT','Trang thai tai khoan',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','24','LNAM','Tên đầy đủ',24,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','25','CITY','Thanh pho',25,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','26','PCOD','Mã nhà đầu tư( VSD gửi xác nhận lúc đk tài khoản )',26,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','27','JOBT','Chuc Danh',27,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','28','BBIC','BBIC của ngân hàng đầu tư',28,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','29','BNAM','Tên của ngân hàng đầu tư',29,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','30','BRNU','số ngân hàng',30,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','31','BRNM','Tên chi nhánh',31,'C');
INSERT INTO krx_stpparams
VALUES('MT598/707','32','ACNU','Số tài khoản',32,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','10','DEPOSIT_AMOUNT','So tien luu ky',11,'D');
INSERT INTO krx_stpparams
VALUES('MT598/903','09','ACCNUMBER','So tai khoan',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/903','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','04','MODE','Loai thong bao',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','05','TYPE','Loai nghia vu',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','06','PREPDATE','Ngay tao',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598/903','08','ACCOUNT_BALANCE','So du tai khoan',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598/903','07','ADDITIONAL_AMOUNT','So tien phai nop them/ co the rut',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','04','PREPDATE','Ngay tao',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','05','RELA','Tham chieu den so hieu yeu cau',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','06','IPRC','Gia tri phan hoi',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598/904','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598/904','07','REAS','Nguyen nhan tu choi',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','41','CHECKBICODE','Check ref bicode vsd',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','10','TXDESC','Mo ta',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','09','TRANDATE','Ngay giao dich',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598A1','08','FILENAME','Ten file csv',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','07','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','05','REFTXNUM','Ma dot chot So du',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598A1','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598A1','06','RPTID','Ma bao cao so du',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','11','VSDTXNUM','SHL truoc do cua VSD',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','10','TXDESC','Mo ta',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','09','TRANDATE','Ngay giao dich',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598A2','08','FILENAME','Ten file csv',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','07','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','06','RPTID','Ma bao cao so du',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','05','REFTXNUM','Ma dot chot So du',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598A2','41','CHECKBICODE','Check ref bicode vsd',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598A2','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','41','CHECKBICODE','check ref bicode vsd',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','10','TXDESC','Mo ta',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','09','TRANDATE','Ngay giao dich',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598B1','08','FILENAME','Ten file csv',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','07','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','05','REFTXNUM','Ma dot chot So du',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598B1','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598B1','06','RPTID','Ma bao cao so du',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','11','VSDTXNUM','SHL truoc do cua VSD',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','10','TXDESC','Mo ta',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','09','TRANDATE','Ngay giao dich',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598B2','08','FILENAME','Ten file csv',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','07','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','06','RPTID','Ma bao cao so du',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','05','REFTXNUM','Ma dot chot So du',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598B2','41','CHECKBICODE','check ref bicode vsd',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598B2','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','02','TRANSDATE  ','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598C','03','TRANSTIME  ','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','05','ACCOUNTNO  ','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','07','IDTYPE     ','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','08','IDNO       ','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','09','IDDATE     ','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT598C','10','IDISSU','Noi cap',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','11','EMAIL','Email',11,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','12','PHONE','So dien thoai',12,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','13','ADDRESS','Dia chi',13,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','14','CITY','Thanh Pho',14,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','20','NATIONAL','Quoc tich',16,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','41','CHECKBICODE','Check ref bicode vsd',17,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','44','SID','SID',18,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','45','PCOD','PCOD',19,'C');
INSERT INTO krx_stpparams
VALUES('MT598C','01','MTCODE     ','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598C1','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','41','CHECKBICODE','check ref bicode vsd',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','06','FILENAME','Ten file csv',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','07','TXDESC','Mo ta',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','08','BRID','Ma san giao dich',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','09','CODRPT','Ma bao cao',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598C1','05','VSDTXNUM','SHL tep tin bao cao cua VSD',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT598C2','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','05','VSDTXNUM','SHL tep tin bao cao cua VSD',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','41','CHECKBICODE','Check ref bicode vsd',10,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','09','CODRPT','Ma bao cao',9,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','08','BRID','Ma san giao dich',8,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','07','TXDESC','Mo ta',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598C2','06','FILENAME','Ten file csv',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','09','SECFORM','Loai chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','07','PROPRIETARY','Loai thong bao',6,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','06','INDICATOR','Kieu thong bao',3,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','08','QUANTITY','Ten day du',4,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','04','TRADDATE','Ngay giao dich',1,'D');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','05','SYMBOL','ma chung khoan',2,'C');
INSERT INTO krx_stpparams
VALUES('MT598CAPT','40','FILENAME','Ten file .fin',7,'C');
INSERT INTO krx_stpparams
VALUES('MT598CHAN','04','SYMBOL','ma chung khoan',1,'C');
INSERT INTO krx_stpparams
VALUES('MT598CHAN','40','FILENAME','Ten file .fin',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','12','REASON','REASON',12,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','13','REPO','REPO',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542NOTI','09','TYPESYMBOL','TYPESYMBOL',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','04','REFNUM','SHL tham chieu lien quan den CK cho GD',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','06','CUSTODYCD','Tai khoan luu ky NDT',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','07','QUANTITY','So luong chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','08','SYMBOL','Chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','09','TYPESYMBOL','Loai chung khoan (NORM , PEND - Cho)',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','10','PREPDATE','Ngay hach toan',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542PARE','40','FILENAME','Ten file .fin',12,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','12','BLOCKPLACE','BLOCKPLACE',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','13','SECFORM','Loai chung khoan (AVAI - Tu do, RSTR - Han che)',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','14','VALUE','Gia tri = QTTY * PARVALUE',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','15','REPO','REPO',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','16','RELA','Link đến điện tạm giữ',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','17','PCOD','PCOD',17,'C');
INSERT INTO krx_stpparams
VALUES('MT542PARE','11','REASON','Mo ta',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542RNTE','49','ISIN','Ma ISIN',27,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','33','REFTXNUMTHQ','So tham chieu THQ',20,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','32','BICCODEVSD','BICCODE VSD',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','29','REFORGTRANSNUM','Ma BIGCODE dich',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','17','REFACCOUNTNO','TK dich',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','30','TYPETRANSFER','loai chuyen khoan',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','16','REFBICCODE','Ma TV dich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTCA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','45','GRINVESTORRE','Loai tk nha dt nhan',30,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','46','SID','Ma SID ben gui',31,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','47','SIDRE','Ma SID ben nhan',32,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','48','PCOD','PCOD ben gui',33,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','49','PCODRE','PCOD ben nhan',34,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','50','ISIN','ISIN ma chung khoan',35,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','44','GRINVESTOR','Loai tk nha dt gui',29,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','43','ACTU','Menh gia',28,'N');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','42','Address','Dia chi ',27,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','41','REFBICCODE','Ma biccode ben nhan',26,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','90','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','33','REFTXNUMTHQ','So tham chieu THQ',20,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','32','BICCODEVSD','BICCODE VSD',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','15','MTDESC','Dien giai',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','30','TYPETRANSFER','loai chuyen khoan',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','09','IDDATE','Ngay chung thuc',9,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','08','IDNO','So chung thuc',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','07','IDTYPE','Loai chung thuc',7,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','06','ACCOUNTNAME','Ten TK',6,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','28','REFACCOUNTNO','So tai khoan ben nhan',36,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542RTNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542STCA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542STCA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT542STCA','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542STCA','30','TYPETRANSFER','loai chuyen khoan',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','16','REFBICCODE','Ma TV dich',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','17','REFACCOUNTNO','TK dich',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','15','MTDESC','Dien giai',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','29','REFORGTRANSNUM','Ma BIGCODE dich',17,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','32','BICCODEVSD','BICCODE VSD',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542STCA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542STCA','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','22','CUMCATRANSFER','Chuyển khoản kèm quyền hay không kèm quyền',22,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542STNE','30','TYPETRANSFER','loai chuyen khoan',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','16','REFBICCODE','Ma TV dich',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','17','REFACCOUNTNO','TK dich',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','15','MTDESC','Dien giai',16,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','32','BICCODEVSD','BICCODE VSD',18,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','21','SYMBOL','Ma chung khoan',19,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542STNE','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','35','REFTXNUMPEND','Ma dot phat hanh CK cho GD',26,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','49','ISIN','Ma ISIN',27,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','45','SIDN','Ma SID ben gui',28,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','46','SIDRE','Ma SID ben nhan',29,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','47','PCOD','PCOD ben gui',30,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','48','PCODRE','PCOD ben nhan',31,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','18','REAS','Ghi chu',32,'C');
INSERT INTO krx_stpparams
VALUES('MT542STNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','16','REFBICCODE','Ma TV dich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','15','MTDESC','Dien giai',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','29','REFORGTRANSNUM','Ma BIGCODE dich',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSCA','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','05','ACCOUNTNO','So tai khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','26','QTTY','So luong',11,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','03','TRANSTIME','Thoi gian',3,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','02','TRANSDATE','Ngay giao dich',2,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','01','MTCODE','MT CODE',1,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','06','BRID','Ma san giao dich',7,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','07','CLAS','Loai tai khoan',10,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','08','ISIN','Ma ISIN',15,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','15','MTDESC','Dien giai',14,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','16','REFBICCODE','Ma TV dich',13,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','21','SYMBOL','Ma chung khoan',6,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','23','SECKIND','Loai chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','24','SECTYPE','Kieu chung khoan',9,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','45','SECR_TYPE','Loai CK',29,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','43','SID','SID( Mã định danh ) NĐT',28,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','42','PCOD','Mã nhà đầu tư( VSD gửi xác nhận lúc đk tài khoản )',27,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','41','CHECKBICODE','Check ref bicode vsd',25,'C');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','34','SECFORM','SEC FORM',24,'N');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','27','BICCODE','Ma BIGGCODE',12,'D');
INSERT INTO krx_stpparams
VALUES('MT542WSNE','04','ORGTRANSNUM','So giao dich Core',4,'C');
INSERT INTO krx_stpparams
VALUES('MT546','08','SYMBOL','Ma chung khoan',8,'C');
INSERT INTO krx_stpparams
VALUES('MT546','04','PREPDATE','Ngay hieu luc',4,'D');
INSERT INTO krx_stpparams
VALUES('MT546','06','VALUE','VALUE',6,'C');
INSERT INTO krx_stpparams
VALUES('MT546','07','REFNUM','SHL tham chieu',7,'C');
INSERT INTO krx_stpparams
VALUES('MT546','09','AFACCTNO','Stk',9,'C');
INSERT INTO krx_stpparams
VALUES('MT546','10','MATCHCODE','so tham chieu chung',10,'C');
INSERT INTO krx_stpparams
VALUES('MT546','13','VSDREFNUM','SHL tham chieu',13,'C');
INSERT INTO krx_stpparams
VALUES('MT564','14','FROMDATE','Thoi gian dang ky dat mua',11,'C');
INSERT INTO krx_stpparams
VALUES('MT564','15','TODATE','Thoi gian dang ky dat mua',12,'C');
INSERT INTO krx_stpparams
VALUES('MT564','16','MEETINGPLACE','Dia chi hop DHCD',13,'C');
INSERT INTO krx_stpparams
VALUES('MT564','17','WEB','Thong tin bo sung(url)',14,'C');
INSERT INTO krx_stpparams
VALUES('MT564','18','INDICATOR','Chi dan thong tin',15,'C');
INSERT INTO krx_stpparams
VALUES('MT564','19','QDEADLINEDATE','Loai deadline date',16,'C');
INSERT INTO krx_stpparams
VALUES('MT564','20','DEADLINEDATE','Deadline Date',17,'D');
INSERT INTO krx_stpparams
VALUES('MT564','21','QRATE','Loai ti le THQ',18,'C');
INSERT INTO krx_stpparams
VALUES('MT564','22','RATE','Ti le THQ',19,'C');
INSERT INTO krx_stpparams
VALUES('MT564','23','PRICE','Ti le thanh toan cho CP le',20,'C');
INSERT INTO krx_stpparams
VALUES('MT564','24','QUANTITY','Khoi luong duoc huong quyen',21,'C');
INSERT INTO krx_stpparams
VALUES('MT564','25','SUBRATE','Thong tin bo sung cho ti le',22,'C');
INSERT INTO krx_stpparams
VALUES('MT564','26','SECFORM','Loai chung khoan',23,'C');
INSERT INTO krx_stpparams
VALUES('MT564','27','DESC','Mo ta',24,'C');
INSERT INTO krx_stpparams
VALUES('MT564','40','FILENAME','Ten file .fin',25,'C');
INSERT INTO krx_stpparams
VALUES('MT564','04','PAGE','So trang',1,'C');
INSERT INTO krx_stpparams
VALUES('MT564','05','FUNCTIONOFMESSAGE','Kieu thong bao',2,'C');
INSERT INTO krx_stpparams
VALUES('MT564','06','TYPEACTION','Loai THQ',3,'C');
INSERT INTO krx_stpparams
VALUES('MT564','07','REFNUM','SHL tham chieu',4,'C');
INSERT INTO krx_stpparams
VALUES('MT564','08','SYMBOL','Ma chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT564','09','TYPESYMBOL','Loai chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT564','10','CONVDATE','Ngay hoan doi chung khoan',7,'C');
INSERT INTO krx_stpparams
VALUES('MT564','11','MEMBICCODE','Biccode cua VSD',8,'C');
INSERT INTO krx_stpparams
VALUES('MT564','12','QEFFECTDATE','Loai ngay hieu luc',9,'C');
INSERT INTO krx_stpparams
VALUES('MT564','13','EFFECTDATE','Ngay hieu luc',10,'D');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','56','LASTBUYDATE','LASTBUYDATE',56,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','54','NRTODATE','NRTODATE',54,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','61','CATP','CATP',61,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','63','QCASHGROSSDIV','QCASHGROSSDIV',63,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','64','QODDPRICE','QODDPRICE',64,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','65','QINTRATE','QINTRATE',65,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','66','INTRATE','INTRATE',65,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','67','QCONVERRATE','QCONVERRATE',66,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','68','CONVERRATE','CONVERRATE',67,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','62','OFFR','OFFR',62,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','69','QOFFR','QOFFR',69,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','70','TXBS','TXBS',70,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','04','PAGE','So trang',1,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','05','FUNCTIONOFMESSAGE','Kieu thong bao',2,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','06','TYPEACTION','Loai THQ',3,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','07','REFNUM','SHL tham chieu',4,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','08','SYMBOL','Ma chung khoan',5,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','09','TYPESYMBOL','Loai chung khoan',6,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','10','CONVDATE','Ngay hoan doi chung khoan',7,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','11','MEMBICCODE','Biccode cua VSD',8,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','12','QEFFECTDATE','Loai ngay hieu luc',9,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','13','EFFECTDATE','Ngay hieu luc',10,'D');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','14','FROMDATE','Thoi gian dang ky dat mua',11,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','15','TODATE','Thoi gian dang ky dat mua',12,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','16','MEETINGPLACE','Dia chi hop DHCD',13,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','17','WEB','Thong tin bo sung(url)',14,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','18','INDICATOR','Chi dan thong tin',15,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','19','QDEADLINEDATE','Loai deadline date',16,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','20','DEADLINEDATE','Deadline Date',17,'D');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','21','QRATE','Loai ti le THQ',18,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','22','RATE','Ti le THQ',19,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','23','PRICE','Ti le thanh toan cho CP le',20,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','24','QUANTITY','Khoi luong duoc huong quyen',21,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','25','SUBRATE','Thong tin bo sung cho ti le',22,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','26','SECFORM','Loai chung khoan',23,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','27','DESC','Mo ta',24,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','28','RIGHTSYMBOL','Ma CK (quyen mua)',25,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','29','RIGHTQUANTITY','Khoi luong (quyen mua)',26,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','30','RIGHTBALANCE','Balance (quyen mua)',27,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','31','RIGHTRULE','Quy tac lam tron (quyen mua)',28,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','32','RIGHTRATE','Ti le chuyen doi (quyen mua)',29,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','33','RIGHTMARKETPRICE','Gia (quyen mua)',30,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','34','RIGHTQDATE','Loai ngay (quyen mua)',31,'C');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','35','RIGHTDATE','Ngay (quyen mua)',32,'D');
INSERT INTO krx_stpparams
VALUES('MT564RIGHT','36','RIGHTPERIODFROM','Thoi gian duoc phep chuyen nhuong cua CK trung gian (tu ngay den ngay)',33,'D');

    EXCEPTION WHEN OTHERS THEN
    PKG_LOG.LOG_DEPLOY(  SUBSTR(DBMS_UTILITY.FORMAT_ERROR_BACKTRACE ,0,500) || ' CODE:'    ||SQLCODE) ;
    RAISE;
  END PROC_DEPLOY;
END;
/
