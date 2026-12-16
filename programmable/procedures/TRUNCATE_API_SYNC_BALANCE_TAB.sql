CREATE OR REPLACE procedure                             truncate_api_sync_balance_tab
as
begin
execute immediate 'truncate table dsb_msb.api_sync_balance';
end;
/
