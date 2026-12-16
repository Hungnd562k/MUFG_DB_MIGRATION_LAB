CREATE OR REPLACE FORCE VIEW "V_RECEIVE_ESCROW_ACCOUNT" AS
SELECT T.AUTOID, T.VSDREFNUM, T.MTCODE, T.TXDATE, T.TXTIME, T.TYPE_TEXT, T.ACCOUNT_INDENTIFY, T.BITCODE_TVBT,T.VALUE,
REGEXP_SUBSTR(TO_CHAR(T.VALUE), '\d+') AS TRACDATE,
REGEXP_SUBSTR(TO_CHAR(T.VALUE), '[A-Z]+') AS SECURITIES,
REGEXP_SUBSTR(TO_CHAR(T.VALUE), '\d+$') AS AMOUNT  
 FROM 
(
SELECT A.AUTOID, A.VSDREFNUM, A.MTCODE, A.TXDATE, A.TXTIME,
CASE WHEN A.MTCODE = '900_MARGSETL' THEN 'Thông báo sử dụng tiền ký quỹ để thanh toán'
WHEN A.MTCODE = '910MARGSETL' THEN 'Thông báo ghi tăng tiền trên tài khoản thanh toán'
WHEN A.MTCODE = '900_INTCRED' THEN 'Thông báo sử dụng tiền ký quỹ để thanh toán'
WHEN A.MTCODE = '910INTCRED' THEN 'NHTT trả lãi về tài khoản tiền gửi của TVBT'
WHEN A.MTCODE = '900_SETLTRNF' THEN 'Thông báo sử dụng tiền ký quỹ để thanh toán'
WHEN A.MTCODE = '910SETLTRNF' THEN 'Thông báo ghi tăng tiền trên tài khoản thanh toán'
WHEN A.MTCODE = '900_MARGCLOS' THEN 'Thông báo giảm số dư tài khoản ký quỹ của thành viên bị đình chỉ, chấm dứt tư cách TVBT'
WHEN A.MTCODE = '910MARGCLOS' THEN 'Thông báo ghi tăng số dư tài khoản ký quỹ của TVBT thay thế'
WHEN A.MTCODE = '900_SETLIMPL' THEN 'Thông báo ghi giảm số dư TK thanh toán thực hiện thanh toán bù trừ'
WHEN A.MTCODE = '910SETLIMPL' THEN 'Thông báo ghi nhận tăng tiền trên tài khoản thanh toán'
WHEN A.MTCODE = '900_OTHER' THEN 'Thông báo ghi giảm số dư TK thanh toán'
WHEN A.MTCODE = '910OTHER' THEN 'Thông báo ghi nhận tăng tiền trên tài khoản thanh toán' END AS TYPE_TEXT,
A.FLD07 ACCOUNT_INDENTIFY, REPLACE(A.FLD08, ',', '') AS  VALUE, A.FLD09 BITCODE_TVBT FROM KRX_STPLOGIN A WHERE A.TXSTATUS = '3' AND A.MTCODE IN ('900_INTCRED','900_MARGCLOS','900_MARGSETL','900_OTHER','900_SETLIMPL','900_SETLTRNF','910INTCRED','910MARGCLOS','910MARGSETL','910OTHER','910SETLIMPL','910SETLTRNF')
) T
;
