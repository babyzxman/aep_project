-- DTPVTB.DWR_PHX_AR_CUST_ABB2COMP definition

CREATE TABLE DTPVTB.DWR_PHX_AR_CUST_ABB2COMP
(
    REQUEST_ID varchar(255),
    ORI_SERIAL_NO varchar(255),
    NEW_SERIAL_NO varchar(255),
    ORI_RECEIPT_NO varchar(32),
    NEW_RECEIPT_NO varchar(32),
    ORI_RECEIPT_TABLE varchar(32),
    NEW_RECEIPT_TABLE varchar(32),
    ORI_RECEIPT_DATE timestamp,
    NEW_RECEIPT_DATE timestamp,
    OPER_TYPE varchar(8),
    ACCT_CODE varchar(64),
    PRI_IDENTITY varchar(64),
    REQUEST_CHANNEL_ID varchar(24),
    REQUEST_AMT numeric(20,0),
    REQUEST_TAX_AMT numeric(20,0),
    ENTRY_DATE timestamp,
    OPER_ID varchar(64),
    DEPT_ID varchar(64),
    REMARK varchar(128),
    SRC_FLAG varchar(64),
    COMP_CD varchar(65),
    FILE_NAME varchar(600) NOT NULL,
    FILE_DATE date NOT NULL,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
);