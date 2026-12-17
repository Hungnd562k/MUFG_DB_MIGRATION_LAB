CREATE OR REPLACE FUNCTION get_secu_trade_result
RETURN SYS_REFCURSOR
IS
    v_cur SYS_REFCURSOR;
BEGIN
    OPEN v_cur FOR
        SELECT x.Message_Sequence,
               x.Trade_Date,
               x.Trade_Time,
               x.Market_Identification,
               x.Board_Identification,
               x.Order_Identification,
               x.Issue_Code,
               x.Buy_sell_Type,
               x.Deal_Number,
               x.Participant_No,
               x.Account_Number,
               x.Account_Type,
               x.Trading_Participant_No,
               x.Trading_Account_No,
               x.Product_Code,
               x.Settlement_Date,
               x.Settle_Domain_Code,
               x.DVP_Model_Type_Code,
               x.Contract_Price,
               x.Contract_Quantity,
               x.Contract_Amount
        FROM rptvsd r,
             XMLTABLE(
                '/NewDataSet/SECU_TRADE_RESULT'
                PASSING XMLTYPE(r.noidung)
                COLUMNS
                    Message_Sequence        VARCHAR2(50) PATH 'Message_Sequence',
                    Trade_Date              VARCHAR2(20) PATH 'Trade_Date',
                    Trade_Time              VARCHAR2(20) PATH 'Trade_Time',
                    Market_Identification   VARCHAR2(10) PATH 'Market_Identification',
                    Board_Identification    VARCHAR2(10) PATH 'Board_Identification',
                    Order_Identification    VARCHAR2(50) PATH 'Order_Identification',
                    Issue_Code              VARCHAR2(50) PATH 'Issue_Code',
                    Buy_sell_Type           VARCHAR2(5)  PATH 'Buy_sell_Type',
                    Deal_Number             VARCHAR2(20) PATH 'Deal_Number',
                    Participant_No          VARCHAR2(20) PATH 'Participant_No',
                    Account_Number          VARCHAR2(50) PATH 'Account_Number',
                    Account_Type            VARCHAR2(5)  PATH 'Account_Type',
                    Trading_Participant_No  VARCHAR2(20) PATH 'Trading_Participant_No',
                    Trading_Account_No      VARCHAR2(50) PATH 'Trading_Account_No',
                    Product_Code            VARCHAR2(20) PATH 'Product_Code',
                    Settlement_Date         VARCHAR2(20) PATH 'Settlement_Date',
                    Settle_Domain_Code      VARCHAR2(10) PATH 'Settle_Domain_Code',
                    DVP_Model_Type_Code     VARCHAR2(5)  PATH 'DVP_Model_Type_Code',
                    Contract_Price          NUMBER       PATH 'Contract_Price',
                    Contract_Quantity       NUMBER       PATH 'Contract_Quantity',
                    Contract_Amount         NUMBER       PATH 'Contract_Amount'
             ) x
        WHERE r.mabc = 'SECU_TRADE_RESULT';
    RETURN v_cur;
END;
/
