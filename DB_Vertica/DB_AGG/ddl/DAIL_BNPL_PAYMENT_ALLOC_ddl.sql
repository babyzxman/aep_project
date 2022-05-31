CREATE TABLE ${DB_AGG}.DAIL_BNPL_PAYMENT_ALLOC
(
    ALLC_DTTM timestamp,
    PMT_ID varchar(150),
    INV_ID varchar(100),
	PMT_DTTM timestamp,
	PMT_TRANS_TYPE varchar(10),
    HOST_INV_NUM varchar(100),
    RCPT_HOST_NUM varchar(100),
	CNCL_DOC_NUM varchar(100),
    PMT_REFN_LN_ID int,
    USG_SRVC_TYPE_CD varchar(10),
    STAT_TYPE_CD varchar(10),
    STAT_TYPE_DESC varchar(10),
    ALLC_AMT numeric(39,15),
    ALLC_TAX_AMT numeric(39,15),
    BUSINESS_DATE date NOT NULL,
    PROCESS_NAME varchar(600),
    EXECUTION_ID int,
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (DAIL_BNPL_PAYMENT_ALLOC.ALLC_DTTM::DATE) ;