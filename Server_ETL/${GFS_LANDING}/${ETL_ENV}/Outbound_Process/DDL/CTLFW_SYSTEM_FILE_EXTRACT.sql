
DROP TABLE IF EXISTS DTDVTL.CTLFW_SYSTEM_FILE_EXTRACT CASCADE;

CREATE TABLE DTDVTL.CTLFW_SYSTEM_FILE_EXTRACT
    (
        CTL_ID         char(6) NOT NULL      ,
        FILE_ID        int NOT NULL          ,
        BUSINESSDATE   date NOT NULL         ,
        DATA_FILENAME  varchar(1000) NOT NULL,
        ROUND          binary(1)             ,
        CTL_FILENAME   varchar(1000)         ,
        EXTRACTIONDATE date                  ,
        DSSTARTTIME    int                   ,
        DSENDTIME      int                   ,
        LOADSTATUS     binary(1)             ,
        COUNTSOURCE    int                   ,
        COUNTTARGET    int                   ,
        DATECREATED    date                  ,
        UPDATE_DATE    date                  ,
        UPDATE_USER    varchar(30)           ,
        UPDATE_TIME    int
    )
;
