-- CR22004[20220407] :	Refer SR59342 Retail Sales Dashboard
CREATE TABLE ${DB_AGG_DASH}.SALE_PERF_PP_RPRT_AUTO_RETAIL
(
    DAY_ID date NOT NULL,
    REPORT_CATG varchar(255),
    CHANNEL varchar(20),
    ZONE_EN varchar(100),
    CLSTR_NM varchar(50),
    REPORT_TYPE varchar(20),
    REPORT_VAL numeric(22,4),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (SALE_PERF_PP_RPRT_AUTO_RETAIL.DAY_ID);
