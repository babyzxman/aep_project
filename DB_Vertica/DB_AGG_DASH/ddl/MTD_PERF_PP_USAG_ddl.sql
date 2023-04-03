CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_USAG
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    SIM_TYPE varchar(15),
    REGION_NM varchar(100),
    CHRG_TYPE varchar(15),
    VC_USER int,
    DATA_USER int,
    MOU numeric(38,4),
    DATA_MB numeric(38,4)

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_USAG.BUSINESS_DATE);

