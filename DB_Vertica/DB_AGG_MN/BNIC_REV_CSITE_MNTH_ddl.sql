
 DROP TABLE DTPVTA_MN.BNIC_REV_CSITE_MNTH;
 DROP TABLE DTPVTT.BNIC_REV_CSITE_MNTH_MINING;

-- DTPVTA_MN.BNIC_REV_CSITE_MNTH definition

CREATE TABLE DTPVTA_MN.BNIC_REV_CSITE_MNTH
(
    ROOT_SBSCRPN_ID int,
    ACCOUNT_TYPE varchar(20),
    ACCT_CLASS_CD varchar(20),
    ACCT_CLASS_NM varchar(20),
    SIM_SEGMENT_NM varchar(100),
    CUSTOMER_GRP_NM varchar(50),
    KEY_MNTH int NOT NULL,
    FULL_MNTH_FLG int,
    CELL_SITE_ID varchar(20),
    NTWK_SITE_ID varchar(20),
    CELL_SITE_DESC varchar(200),
    CELL_NM varchar(100),
    STD_SITE_NM varchar(200),
    STD_SITE_REF varchar(200),
    CCAATT_CD varchar(20),
    PROVINCE_CD varchar(10),
    PROVINCE_NM_EN varchar(400),
    PROVINCE_NM_TH varchar(400),
    AMPHUR_CD varchar(10),
    AMPHUR_NM_EN varchar(400),
    AMPHUR_NM_TH varchar(400),
    TUMBON_CD varchar(10),
    TUMBON_NM_EN varchar(400),
    TUMBON_NM_TH varchar(400),
    LAT numeric(25,20),
    LONG numeric(25,20),
    USG int,
    VC_USG numeric(38,6),
    DATA_USG numeric(38,6),
    VC_MOU numeric(38,6),
    VC_DURN numeric(38,6),
    VC_MOU_INCOM numeric(38,6),
    VC_DURN_INCOM numeric(38,6),
    VC_MOU_OUTG numeric(38,6),
    VC_DURN_OUTG numeric(38,6),
    DATA_MOU numeric(38,6),
    DATA_DURN numeric(38,6),
    VOL_MB numeric(38,6),
    MIX_VC_DATA numeric(38,24),
    REVN_AMT numeric(38,6),
    ALC_REVN_AMT numeric(38,20),
    ALC_TYPE varchar(20),
    CSITE_RANK int,
    PCT_SITE_ACCUM numeric(38,24),
    PCT80_FLG varchar(1),
    START_TS timestamp(6),
    END_TS timestamp(6),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
SEGMENTED BY hash(ROOT_SBSCRPN_ID) ALL NODES KSAFE
PARTITION BY (KEY_MNTH);


/*
CREATE TABLE DTPVTT.BNIC_REV_CSITE_MNTH_MINING
AS SELECT *
FROM DTPVTA_MN.BNIC_REV_CSITE_MNTH
LIMIT 0
*/
