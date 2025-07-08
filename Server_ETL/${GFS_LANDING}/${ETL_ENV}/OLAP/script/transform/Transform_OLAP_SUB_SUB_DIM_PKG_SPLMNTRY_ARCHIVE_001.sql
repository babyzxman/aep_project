/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DIM_PKG_SPLMNTRY_ARCHIVE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DIM_PKG_SPLMNTRY_ARCHIVE
#  Team            :  BI
#  Developer       :  Naruebej H.
#  SA              : 
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.SUB_DIM_PKG_SPLMNTRY_ARCHIVE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Naruebej H.              2025-07-01       Initial Version
#  ---------------------------------------------------------------------
*/


/* 
Archive package data that has expired for more than 2 years.
*/
INSERT INTO ${DB_AGG}.DIM_PKG_SPLMNTRY_ARCHIVE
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
SELECT PKG.PARTY_ID,
     PKG.ACCT_ID,
     PKG.SBSCRPN_ID,
     PKG.SEQN,
     PKG.PKG_ID,
     PKG.PKG_START_DT,
     PKG.PKG_END_DT,
     PKG.PKG_CD,
     PKG.PKG_SNRO_ID,
     PKG.PKG_NM,
     PKG.EXPR_FLAG,
     PKG.CREATE_DT,
     PKG.CREATE_BY,
     PKG.CREATE_BY_NM,
     PKG.LAST_CHNGD_BY,
     PKG.LAST_CHNGD_BY_NM,
     PKG.PKG_CLASS_CD,
     PKG.PKG_CLASS_NM,
     PKG.PKG_STAT_RSN_CD,
     PKG.PKG_STAT_RSN_NM,
     PKG.ACCT_TYPE_NM,
     PKG.PKG_GRP_CD,
     PKG.PKG_GRP_NM,
     PKG.OFFER_STAT_TYPE_CD,
     PKG.OFFER_STAT_TYPE_NM,
     PKG.CYCLE_START_DTTM,
     PKG.CYCLE_END_DTTM,
     PKG.SUSPEND_FLAG,
     PKG.SUSPEND_DT,
     PKG.UNSUSPEND_DT,
     PKG.SUBR_ID,
     PKG.REG_CHNL_ID,
     PKG.TRMTN_CHNL_CD,
     PKG.BUSINESS_DATE,
     PKG.EXECUTION_ID,
     PKG.PROCESS_NAME,
     PKG.DW_LAST_UPDATE_TIME
FROM ${DB_AGG}.DIM_PKG_SPLMNTRY PKG
JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
  ON PKG.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
WHERE SL.SBSCRPN_END_DT::date < ADD_MONTHS('${DATE_DATE}'::DATE, -24)
OR PKG.PKG_END_DT < ADD_MONTHS(
CASE WHEN SL.SBSCRPN_END_DT::date = '9999-12-31'::DATE
     THEN '${DATE_DATE}'::DATE ELSE SL.SBSCRPN_END_DT::date END, -24)
;

/* 
Clear package data that has expired for more than 2 years.
*/
DELETE FROM ${DB_AGG}.DIM_PKG_SPLMNTRY
WHERE (SBSCRPN_ID,PKG_START_DT,PKG_END_DT,PKG_CD,PKG_SNRO_ID) IN
(
SELECT PKG.SBSCRPN_ID,
PKG.PKG_START_DT,
PKG.PKG_END_DT,
PKG.PKG_CD,
PKG.PKG_SNRO_ID
FROM ${DB_AGG}.DIM_PKG_SPLMNTRY PKG
JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
  ON PKG.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
WHERE SL.SBSCRPN_END_DT::date < ADD_MONTHS('${DATE_DATE}'::DATE, -24)
OR PKG.PKG_END_DT < ADD_MONTHS(
CASE WHEN SL.SBSCRPN_END_DT::date = '9999-12-31'::DATE
     THEN '${DATE_DATE}'::DATE ELSE SL.SBSCRPN_END_DT::date END, -24)
);
