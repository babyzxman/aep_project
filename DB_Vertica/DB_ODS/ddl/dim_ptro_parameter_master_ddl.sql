CREATE TABLE ${DB_ODS}.dim_ptro_parameter_master
(
    FILE_ID int NOT NULL,
    FILE_NAME varchar(600) NOT NULL,
    REPORT_PARAM_ID int NOT NULL,
    REPORT_PARAM_NAME varchar(512),
    FILE_DATE date NOT NULL,
    EXECUTION_ID int NOT NULL,
    LOAD_DATE timestamp NOT NULL,
    LOAD_USER varchar(80) NOT NULL,
    PROCESS_NAME varchar(600) NOT NULL
)
PARTITION BY (dim_ptro_parameter_master.FILE_DATE);