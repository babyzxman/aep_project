CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_TOPPING
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    SIM_TYPE varchar(15),
    REGION_NM varchar(100),
    CHNL_GRP varchar(100),
    CHNL_CAT varchar(100),
    SUB_CHNL varchar(15),
    REVN_AMNT numeric(38,4),
    REVN_AFTR_AMNT numeric(38,4),
    TXN_CNT int,

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_TOPPING.BUSINESS_DATE);
