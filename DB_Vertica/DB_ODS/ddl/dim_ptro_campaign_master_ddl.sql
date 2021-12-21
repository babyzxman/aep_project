CREATE TABLE ${DB_ODS}.dim_ptro_campaign_master
(
    FILE_ID int NOT NULL,
    FILE_NAME varchar(600) NOT NULL,
    CAMPAIGN_ID int NOT NULL,
    CAMPAIGN_NAME varchar(512) NOT NULL,
    DESCRIPTION varchar(1024),
    START_DATE varchar(30),
    END_DATE varchar(30),
    CAMPAIGN_OWNER varchar(128),
    CAMPAIGN_TYPE varchar(64),
    CMAPAIGN_TEMPLATE varchar(1024),
    STATUS varchar(100),
    FILE_DATE date NOT NULL,
    EXECUTION_ID int NOT NULL,
    LOAD_DATE timestamp NOT NULL,
    LOAD_USER varchar(80) NOT NULL,
    PROCESS_NAME varchar(600) NOT NULL
)
PARTITION BY (dim_ptro_campaign_master.FILE_DATE);