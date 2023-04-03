CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_ACTV
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    SIM_TYPE varchar(15),
    REGION_NM varchar(100),
    GROSSADD int,
    SALE_GROSSADD int,
    PORTIN_GROSSADD int,
    CHURN int,
    CLSE_CHURN_CNT int,
    FRC_CHURN_CNT int,
    PORT_OUT_CNT int,
    PO2PP_CNT int,
    SLNT90D_CNT int,
    REJOINER_CNT int,
    ACTL_DUR_MOU int,
    DATA_MB int,
    ACTV_TELENOR_NSUBR int,
    MTD_ACTIVE_CALLER int,
    ACTIVE_CALLER int,
    VOICE_CALLER int,
    DATA_CALLER int,

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_ACTV.BUSINESS_DATE);
