-- DTPVTB.DWR_PHX_AR_LOG_REQUEST definition

CREATE TABLE DTPVTB.DWR_PHX_AR_LOG_REQUEST
(
    REQUEST_ID varchar(255) NOT NULL,
    CUSTOMER_NO varchar(23),
    PRI_IDENTITY varchar(64),
    CHANNEL_ID varchar(24),
    REASON_CODE varchar(16),
    TRANS_TYPE varchar(8),
    REQUEST_AMT numeric(20,0),
    STATUS varchar(1),
    ENTRY_DATE timestamp,
    OPER_ID varchar(64),
    DEPT_ID varchar(64),
    LAST_UPDATED_DATE timestamp,
    LAST_UPDATED_OPER_ID varchar(64),
    LAST_UPDATED_DEPT_ID varchar(64),
    REQUEST_DATE timestamp,
    REVERSAL_TRANS_ID varchar(255),
    RECEIPT_NO varchar(64),
    TRANS_ID varchar(255),
    DOCUMENT_NO varchar(64),
    EXT_PROPERTY varchar(4000),
    SRC_TRANS_DATE timestamp,
    COMP_CD varchar(23),
    SRC_FLAG varchar(23),
    FILE_NAME varchar(600) NOT NULL,
    FILE_DATE date NOT NULL,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
);