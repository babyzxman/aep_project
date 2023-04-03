CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_RFLL
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    SIM_TYPE varchar(15),
    CHANNEL varchar(30),
    REGION_NM varchar(50),
    RFLL_AMNT numeric(38,4),
    RFLL_CNT int,
    RFLL_NSUBR int,

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_RFLL.BUSINESS_DATE);

