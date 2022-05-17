CREATE TABLE ${DB_CONTROL}.CTLFW_ERROR_LOG
(
    BUSINESSDATE date,
    RUNDATE date,
    RUNTIME time,
    TXF_PROC_NAME varchar(30),
    TXF_BATCHID int DEFAULT 0,
    TD_SESSION_ID varchar(64),
    TRG_DBNAME varchar(30),
    TXF_STEP_NAME varchar(30),
    ERROR_CODE int,
    TRANSFORMTYPE int DEFAULT 0
);
