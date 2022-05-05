

-- 2022-05-03 
-- Naruebej H. Add 2 Columns
--    GA_ACTVPORTIN_SUBR int
--    GA_USG1D_ACTVPORTIN_SUBR int
CREATE TABLE ${DB_AGG}.DAIL_SUM_NET_ADD
(
    DAY_ID date NOT NULL,
    COMP_CD varchar(2),
    ACCT_TYPE_CD int,
    ACCT_CLASS_CD varchar(1),
    CORP_M2M int,
    CORP_GRP_CD varchar(30),
    SGMT_CD varchar(10),
    OFFER_ID varchar(10),
    AOU_SEG varchar(20),
    TOURIST_SIM_CODE varchar(50),
    ACCS_METH_SPCL_TYPE_CD varchar(5),
    SIM_TYPE varchar(30),
    PROVNC_CD varchar(10),
    AMPHUR_CD varchar(10),
    TMBN_CD varchar(10),
    AOU_BAND varchar(20),
    GA_CHNL varchar(30),
    ARC_TYPE varchar(5),
    DVC_BUNDLED varchar(40),
    USER_TYPE varchar(30),
    AP_PRICE_RNG varchar(50),
    B2B_CHNL_ID varchar(50),
    AP_SUBR int,
    GA_SUBR_INCLD_PO2PP int,
    GA_SUBR int,
    GA_ACTVPORTIN_SUBR int, ----- Add this col on 20220504
    CHURN int,
    ACTVN int,
    PORT_IN int,
    PP2PO int,
    PO2PP int,
    CLSE_CHURN int,
    FRC_CHURN int,
    PORT_OUT int,
    ADJ_SALE int,
    ADJ_CHURN int,
    TRINET_PORT_IN int,
    TRINET_PORT_OUT int,
    INACT_SUB_PRE int,
    REACT_PRE int,
    INACT_OUT_PRE int,
    GA_USG1D_SUBR_INCLD_PO2PP int,
    GA_USG1D_SUBR int,
    GA_USG1D_ACTVPORTIN_SUBR int, ----- Add this col on 20220504
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    REC_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
PARTITION BY (DAY_ID);
