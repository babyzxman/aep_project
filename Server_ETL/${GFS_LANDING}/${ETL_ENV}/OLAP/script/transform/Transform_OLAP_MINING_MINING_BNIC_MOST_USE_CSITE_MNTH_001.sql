/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_MOST_USE_CSITE_MNTH_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.BNIC_MOST_USE_CSITE_MNTH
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.           2024-07-16        Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID,
 KEY_MNTH,
 DAY_ID,
 CELL_SITE_ID,
 NTWK_SITE_ID,
 CELL_SITE_DESC,
 CELL_NM,
 STD_SITE_NM,
 STD_SITE_REF,
 PROVINCE_CD,
 PROVINCE_NM_EN,
 PROVINCE_NM_TH,
 AMPHUR_CD,
 AMPHUR_NM_EN,
 AMPHUR_NM_TH,
 TUMBON_CD,
 TUMBON_NM_EN,
 TUMBON_NM_TH,
 CCAATT_CD,
 BUSINESS_DATE
)
SELECT
 ROOT_SBSCRPN_ID,
 KEY_MNTH,
 DAY_ID,
 CELL_SITE_ID,
 NTWK_SITE_ID,
 CELL_SITE_DESC,
 CELL_NM,
 STD_SITE_NM,
 STD_SITE_REF,
 PROVINCE_CD,
 PROVINCE_NM_EN,
 PROVINCE_NM_TH,
 AMPHUR_CD,
 AMPHUR_NM_EN,
 AMPHUR_NM_TH,
 TUMBON_CD,
 TUMBON_NM_EN,
 TUMBON_NM_TH,
 CCAATT_CD,
 BUSINESS_DATE
FROM ${DB_AGG}_MN.BNIC_MOST_USE_CSITE_30D
WHERE DAY_ID = '${DATE_DATE}'::DATE
;
