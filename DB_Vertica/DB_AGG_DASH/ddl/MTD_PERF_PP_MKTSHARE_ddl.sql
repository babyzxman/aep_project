CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_MKTSHARE
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    MKTSHARE_FLG varchar(100),
    REGION_NM varchar(15),
    DTAC_GA_NSUBR numeric(18,0),
    AIS_GA_NSUBR numeric(18,0),
    TM_GA_NSUBR numeric(18,0),

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_MKTSHARE.BUSINESS_DATE);



