
-- DROP TABLE DTPVTA_MN.BNIC_MOST_USE_CSITE_MNTH;

CREATE TABLE DTPVTA_MN.BNIC_MOST_USE_CSITE_MNTH
(
    ROOT_SBSCRPN_ID int,
    CURR_SBSCRPN_ID int,
    KEY_MNTH int NOT NULL,
    DAY_ID date,
    CELL_SITE_ID varchar(20),
    NTWK_SITE_ID varchar(100),
    CELL_SITE_DESC varchar(2000),
    CELL_NM varchar(100),
    STD_SITE_NM  varchar(200),
    STD_SITE_REF  varchar(200),
    PROVINCE_CD varchar(20),
    PROVINCE_NM_EN varchar(400),
    PROVINCE_NM_TH varchar(400),
    AMPHUR_CD varchar(20),
    AMPHUR_NM_EN varchar(400),
    AMPHUR_NM_TH varchar(400),
    TUMBON_CD varchar(20),
    TUMBON_NM_EN varchar(400),
    TUMBON_NM_TH varchar(400),
    CCAATT_CD varchar(20),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
SEGMENTED BY HASH(ROOT_SBSCRPN_ID, CURR_SBSCRPN_ID) ALL NODES
PARTITION BY (KEY_MNTH);
