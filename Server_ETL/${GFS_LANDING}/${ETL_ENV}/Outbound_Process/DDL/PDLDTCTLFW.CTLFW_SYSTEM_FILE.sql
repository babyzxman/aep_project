DROP TABLE IF EXISTS DTPVTL.CTLFW_SYSTEM_FILE CASCADE
;

CREATE TABLE DTPVTL.CTLFW_SYSTEM_FILE
    (
        CTL_ID          CHAR(6) NOT NULL ,
        FILE_ID         SMALLINT NOT NULL,
        DATA_FILENAME   VARCHAR(100)     ,
        CTL_FILENAME    VARCHAR(100)     ,
        QUEUENAME       VARCHAR(1000)    ,
        DESCRIPTION     VARCHAR(240)     ,
        DATAFILESUFFIX  CHAR(6)          ,
        CTLFILESUFFIX   CHAR(6)          ,
        EXPORTFILEFLAG  CHAR(1)          ,
        SOURCE_HOSTNAME VARCHAR(20)      ,
        SOURCE_DATFILE  VARCHAR(255)     ,
        DELIMETER_COUNT CHAR(1)          ,
        SPLITROWS       CHAR(1)          ,
        EXPORT_HOSTNAME VARCHAR(30)      ,
        EXPORT_PATHNAME VARCHAR(100)     ,
        DATECREATED     DATE             ,
        UPDATE_DATE     DATE             ,
        UPDATE_USER     VARCHAR(30)      ,
        UPDATE_TIME     VARCHAR(20)      ,
        BUSINESSDATEKEY SMALLINT         ,
        NO_OF_FILES     VARCHAR(5)       ,
        DELIMITER       CHAR(1)          ,
        HEADER_FLAG     CHAR(1)          ,
        CONSTRAINT CTLFW_SYSTEM_FILE_PK PRIMARY KEY (CTL_ID,FILE_ID)
    )
;