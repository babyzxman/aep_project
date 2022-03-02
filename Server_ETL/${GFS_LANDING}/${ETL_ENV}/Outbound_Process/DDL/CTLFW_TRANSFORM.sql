
DROP TABLE IF EXISTS DTDVTL.CTLFW_TRANSFORM CASCADE;

CREATE TABLE DTDVTL.CTLFW_TRANSFORM
    (
        PROCESS_NAME  varchar(30) NOT NULL,
        BUSINESSDATE  date NOT NULL       ,
        ROUND         binary(1)           ,
        PROC_BATCHID  int                 ,
        TD_SESSION_ID int                 ,
        T_TBLNAME     varchar(30) NOT NULL,
        T_DBNAME      varchar(30) NOT NULL,
        ROWS_INPUT    int                 ,
        ROWS_INSERTED int                 ,
        ROWS_UPDATED  int                 ,
        ROWS_DELETED  int                 ,
        ROWS_MERGE    int                 ,
        RUNDATE       date                ,
        RUNTIME       int                 ,
        TRANSFORMTYPE binary(1)
    )
;
