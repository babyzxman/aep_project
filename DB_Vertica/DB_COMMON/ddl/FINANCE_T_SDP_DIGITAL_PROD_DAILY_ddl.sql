CREATE TABLE ${DB_COMMON}.FINANCE_T_SDP_DIGITAL_PROD_DAILY
( 
    DAY_ID date NOT NULL,
    TRNS_DTTM  timestamp,
    TRNS_ID varchar(200),
    SUBR_ID int,
    SBSCRPN_ID int,
    ACCT_ID int,
    MSISDN varchar(20),
    ACCT_TYPE_NM varchar(10),
    DIGITAL_PROD varchar(50),
    DIGITAL_MWB_GRP	varchar(50),
    DIGITAL_PROD_GRP varchar(50),
    DIGITAL_PROD_CAT varchar(50),
    DIGITAL_PRTNR_NM varchar(255),
    DIGITAL_SRVC_NM	varchar(255),
    DIGITAL_SRVC_ID	varchar(255),
    DIGITAL_PROD_ID	varchar(255),
    BILLING_TARIFF_CD varchar(255),
    SRVC_TYPE varchar(255),
    TRNS_TYPE varchar(128),
    CHRG_TRNS_TYPE varchar(20),
    CHRG_TYPE varchar(20),
    TRNS_STAT varchar(20),
    --ERR_DESC	
    NO_OF_TRNS int,
    PROD_PRICE numeric(38,4),
    CHRG_AMT numeric(38,4),
	GROSS_REVN_AMT numeric(38,4),
    SRVC_FEE_AMT numeric(38,4),
    T2P_SHRE_AMT numeric(38,4),
    BUSINESS_DATE date NOT NULL,
    PROCESS_NAME varchar(600),
    EXECUTION_ID int,
    DW_LAST_UPDATE_TIME timestamp,
	REC_DELETED_FLAG int
)
PARTITION BY (FINANCE_T_SDP_DIGITAL_PROD_DAILY.DAY_ID) 
;