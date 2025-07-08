/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_DIM_PKG_SPLMNTRY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_DTN_DIM_PKG_SPLMNTRY
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : DTPVTT.VC2VCDM_DTN_DIM_PKG_SPLMNTRY
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apipa.k           2024-06-13      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE TABLE IF NOT EXISTS DTPVTT.VC2VCDM_DTN_DIM_PKG_SPLMNTRY
(
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    SEQN int,
    PKG_ID varchar(34),
    PKG_START_DT timestamp NOT NULL,
    PKG_END_DT timestamp,
    PKG_CD varchar(32),
    PKG_SNRO_ID int,
    PKG_NM varchar(200),
    EXPR_FLAG varchar(8),
    CREATE_DT timestamp,
    CREATE_BY varchar(48),
    CREATE_BY_NM varchar(640),
    LAST_CHNGD_BY varchar(48),
    LAST_CHNGD_BY_NM varchar(640),
    PKG_CLASS_CD varchar(8),
    PKG_CLASS_NM varchar(200),
    PKG_STAT_RSN_CD varchar(16),
    PKG_STAT_RSN_NM varchar(200),
    ACCT_TYPE_NM varchar(8),
    PKG_GRP_CD varchar(32),
    PKG_GRP_NM varchar(400),
    OFFER_STAT_TYPE_CD varchar(6),
    OFFER_STAT_TYPE_NM varchar(999),
    CYCLE_START_DTTM timestamp,
    CYCLE_END_DTTM timestamp,
    SUSPEND_FLAG varchar(20),
    SUSPEND_DT date,
    UNSUSPEND_DT date,
    SUBR_ID int,
    REG_CHNL_ID varchar(20),
    TRMTN_CHNL_CD varchar(20),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
);

TRUNCATE TABLE DTPVTT.VC2VCDM_DTN_DIM_PKG_SPLMNTRY;

INSERT INTO DTPVTT.VC2VCDM_DTN_DIM_PKG_SPLMNTRY
(
     PARTY_ID,
     ACCT_ID,
     SBSCRPN_ID,
     SEQN,
     PKG_ID,
     PKG_START_DT,
     PKG_END_DT,
     PKG_CD,
     PKG_SNRO_ID,
     PKG_NM,
     EXPR_FLAG,
     CREATE_DT,
     CREATE_BY,
     CREATE_BY_NM,
     LAST_CHNGD_BY,
     LAST_CHNGD_BY_NM,
     PKG_CLASS_CD,
     PKG_CLASS_NM,
     PKG_STAT_RSN_CD,
     PKG_STAT_RSN_NM,
     ACCT_TYPE_NM,
     PKG_GRP_CD,
     PKG_GRP_NM,
     OFFER_STAT_TYPE_CD,
     OFFER_STAT_TYPE_NM,
     CYCLE_START_DTTM,
     CYCLE_END_DTTM,
     SUSPEND_FLAG,
     SUSPEND_DT,
     UNSUSPEND_DT,
     SUBR_ID,
     REG_CHNL_ID,
     TRMTN_CHNL_CD,
     BUSINESS_DATE,
     EXECUTION_ID,
     PROCESS_NAME,
     DW_LAST_UPDATE_TIME

)
     SELECT PARTY_ID,
     ACCT_ID,
     SBSCRPN_ID,
     SEQN,
     PKG_ID,
     PKG_START_DT,
     PKG_END_DT,
     PKG_CD,
     PKG_SNRO_ID,
     PKG_NM,
     EXPR_FLAG,
     CREATE_DT,
     CREATE_BY,
     CREATE_BY_NM,
     LAST_CHNGD_BY,
     LAST_CHNGD_BY_NM,
     PKG_CLASS_CD,
     PKG_CLASS_NM,
     PKG_STAT_RSN_CD,
     PKG_STAT_RSN_NM,
     ACCT_TYPE_NM,
     PKG_GRP_CD,
     PKG_GRP_NM,
     OFFER_STAT_TYPE_CD,
     OFFER_STAT_TYPE_NM,
     CYCLE_START_DTTM,
     CYCLE_END_DTTM,
     SUSPEND_FLAG,
     SUSPEND_DT,
     UNSUSPEND_DT,
     SUBR_ID,
     REG_CHNL_ID,
     TRMTN_CHNL_CD,
     BUSINESS_DATE,
     EXECUTION_ID,
     PROCESS_NAME,
     DW_LAST_UPDATE_TIME
FROM DTPVTA.DIM_PKG_SPLMNTRY
WHERE DW_LAST_UPDATE_TIME::DATE >=  CAST('${DATE_DATE}' AS DATE);
