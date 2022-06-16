CREATE TABLE ${DB_AGG}.MNTH_BILL_BNPL_DETL
(
    INV_MNTH int NOT NULL,
    BILL_STMT_ID varchar(20),
    BILL_DAY_INSTC_ID varchar(120),
    BILL_CYC_ID int,
    SBSCRPN_ID int,
    ACCT_ID int,
    MSISDN varchar(15),
    SBSCRPN_CLASS_CD varchar(1),
    ACCT_CLASS_CD varchar(1),
    BILL_TYPE_CD varchar(6),
    SALE_ORDER_ID varchar(50),
    BNPL_COLOR varchar(10),
    USG_SRVC_PROD_ID varchar(255),
    CALL_TYPE_GRP varchar(200),
    USG_SRVC_PROD_NM varchar(2124),
    SRVC_PROD_CD varchar(100),
    INSTLMNT_CYCL_NMBR int,
    CHRG_AMNT numeric(18,4),
    BUSINESS_DATE date NOT NULL,
    PROCESS_NAME varchar(250),
    EXECUTION_ID int,
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MNTH_BILL_BNPL_DETL.BUSINESS_DATE);
