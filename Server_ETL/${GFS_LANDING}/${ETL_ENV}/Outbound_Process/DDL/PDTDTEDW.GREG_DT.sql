DROP TABLE IF EXISTS DTPVTL.GREG_DT CASCADE
;

CREATE TABLE DTPVTL.GREG_DT
    (
        GREG_DT_DT             DATE         ,
        GREG_DT_JULN_DAY_NUM   VARCHAR(50)  ,
        GREG_DT_COMNT_TXT      VARCHAR(1000),
        GREG_DT_DAY_OF_MTH_NUM SMALLINT     ,
        GREG_DT_DAY_OF_YR_NUM  SMALLINT     ,
        GREG_DAY_OF_WK_NUM     SMALLINT     ,
        GREG_WK_ID             INTEGER      ,
        GREG_MTH_ID            INTEGER      ,
        REC_START_DT           TIMESTAMP(6) ,
        REC_END_DT             TIMESTAMP(6) ,
        REC_DELETED_FLAG       SMALLINT     ,
        CTL_ID                 CHAR(10)     ,
        INS_PROC_NAME          CHAR(30)     ,
        INS_TXF_BATCHID        INTEGER      ,
        UPD_PROC_NAME          CHAR(30)     ,
        UPD_TXF_BATCHID        INTEGER      ,
        CONSTRAINT GREG_DT_PK PRIMARY KEY (GREG_DT_DT)
    )