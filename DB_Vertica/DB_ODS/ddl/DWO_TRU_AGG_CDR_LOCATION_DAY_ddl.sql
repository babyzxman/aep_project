CREATE TABLE dtpvto.dwo_tru_agg_cdr_location_day
(
    FILE_ID int NOT NULL,
    FILE_NAME varchar(600) NOT NULL,
    CALL_ST_TM_KEY_DAY date,
    LOCATION_CD int,
    PROVINCE_TH varchar(255),
    DISTRICT_TH varchar(255),
    SUB_DISTRICT_TH varchar(255),
    TOTAL_SUBS int,
    VD_SUBS int,
    V_ONLY_SUBS int,
    D_ONLY_SUBS int,
    PROD_CTGRY varchar(255),
    AOU_30DAY_FLAG varchar(10)
    FILE_DATE date NOT NULL,
    EXECUTION_ID int NOT NULL,
    LOAD_DATE timestamp NOT NULL,
    LOAD_USER varchar(80) NOT NULL,
    PROCESS_NAME varchar(600) NOT NULL
)
PARTITION BY (dwo_tru_agg_cdr_location_day.FILE_DATE);

