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
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 DAY_ID,
 CELL_SITE_ID,
 NTWK_SITE_ID,
 CELL_SITE_DESC,
 STD_SITE_NM,
 STD_SITE_REF,
 PROVINCE_CD,
 PROVINCE_NM,
 AMPHUR_CD,
 AMPHUR_NM,
 TUMBON_CD,
 TUMBON_NM,
 BUSINESS_DATE
)
SELECT
 ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 DAY_ID,
 CELL_SITE_ID,
 NTWK_SITE_ID,
 CELL_SITE_DESC,
 STD_SITE_NM,
 STD_SITE_REF,
 PROVINCE_CD,
 PROVINCE_NM,
 AMPHUR_CD,
 AMPHUR_NM,
 TUMBON_CD,
 TUMBON_NM,
 BUSINESS_DATE
FROM ${DB_AGG}_MN.BNIC_MOST_USE_CSITE_30D
WHERE DAY_ID = '${DATE_DATE}'::DATE
;
