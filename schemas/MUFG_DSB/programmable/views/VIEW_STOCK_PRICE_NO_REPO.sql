CREATE OR REPLACE FORCE VIEW "VIEW_STOCK_PRICE_NO_REPO" AS
SELECT  id, afacctno ,histdate ,symbol ,quantity ,price ,create_by, create_date ,stocktype FROM SV_STOCK_PRICE_TEMP A  
 WHERE A.ins_from <> 'REPO'
;
