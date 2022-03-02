DROP TABLE IF EXISTS DTPVTL.GEOG_CLDR CASCADE
;

CREATE TABLE DTPVTL.GEOG_CLDR
    (
        GREG_DT_DT       DATE         ,
        GREG_YR_ID       INTEGER      ,
        GREG_YR_DESC     CHAR(4)      ,
        GREG_MTH_ID      INTEGER      ,
        GREG_MTH_DESC    CHAR(20)     ,
        GREG_MTH_DESC_TH VARCHAR(50)  ,
        GREG_MTH_LG_DESC VARCHAR(50)  ,
        GREG_MTH_ABR_TH  VARCHAR(50)  ,
        GREG_MTH_ABR_EN  VARCHAR(20)  ,
        GREG_MTH_NUM     SMALLINT     ,
        GREG_QTR_ID      INTEGER      ,
        GREG_QTR_DESC    CHAR(20)     ,
        GREG_QTR_DESC_TH VARCHAR(50)  ,
        GREG_WK_ID       INTEGER      ,
        GREG_WK_DESC     VARCHAR(50)  ,
        GREG_WK_DESC_TH  VARCHAR(50)  ,
        DAY_OF_WK_NUM    SMALLINT     ,
        DAY_OF_WK_NM     VARCHAR(100) ,
        REC_START_DT     DATETIME     ,
        REC_END_DT       DATETIME     ,
        REC_DELETED_FLAG INTEGER      ,
        CTL_ID           CHAR(10)     ,
        INS_PROC_NAME    CHAR(30)     ,
        INS_TXF_BATCHID  INTEGER      ,
        UPD_PROC_NAME    CHAR(30)     ,
        UPD_TXF_BATCHID  INTEGER      ,
        CONSTRAINT GEOG_CLDR_PK PRIMARY KEY (GREG_DT_DT)
    )