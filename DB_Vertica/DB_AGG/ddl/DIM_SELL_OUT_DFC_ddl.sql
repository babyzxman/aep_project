CREATE TABLE ${DB_AGG}.DIM_SELL_OUT_DFC
(
    SALE_ORDER_ID varchar(50),
    SALE_ORDER_DATE timestamp,
    SALE_DOCUMENT_NUMB varchar(50),
    ACCT_ID int,
    MSISDN varchar(30),
    BILL_CYC_ID int,
    IMEI_NUMBER varchar(30),
    BRAND varchar(400),
    MODEL varchar(400),
    PRODUCT_CODE varchar(128),
    PRODUCT_NAME varchar(1020),
    CAMPAIGN_NAME varchar(255),
    COLOR varchar(20),
    DISC_AMT numeric(38,2),
    SALE_RETURN_ID varchar(50),
    SALE_RETURN_DATE timestamp,
    RETURN_DOCUMENT_NUMB varchar(200),
    COMP_CD varchar(2),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (DIM_SELL_OUT_DFC.BUSINESS_DATE);
