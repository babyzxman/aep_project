/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_BNIC_MOST_USE_CSITE_30D_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.VC2VCDM_DTN_BNIC_MOST_USE_CSITE_30D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  ${DB_STAGE}
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTA
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.           2024-12-09        Initial Version
#  2.0       Naruebej H.            2025-03-01         Add 3 column: ROOT_PROD_KEY, ROOT_IND and SUBS_IND
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VC2VCDM_DTN_BNIC_MOST_USE_CSITE_30D;

CREATE TABLE ${DB_STAGE}.VC2VCDM_DTN_BNIC_MOST_USE_CSITE_30D LIKE ${DB_AGG}_MN.BNIC_MOST_USE_CSITE_30D;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_BNIC_MOST_USE_CSITE_30D
(
 ROOT_SBSCRPN_ID,
 SBSCRPN_ID,
 ROOT_IND,
 SUBS_IND,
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
 BUSINESS_DATE,
 EXECUTION_ID,
 PROCESS_NAME,
 DW_LAST_UPDATE_TIME
)
 SELECT BNIC_MOST_USE_CSITE_30D.ROOT_SBSCRPN_ID,
        BNIC_MOST_USE_CSITE_30D.SBSCRPN_ID,
        BNIC_MOST_USE_CSITE_30D.ROOT_IND,
        BNIC_MOST_USE_CSITE_30D.SUBS_IND,
        BNIC_MOST_USE_CSITE_30D.KEY_MNTH,
        BNIC_MOST_USE_CSITE_30D.DAY_ID,
        BNIC_MOST_USE_CSITE_30D.CELL_SITE_ID,
        BNIC_MOST_USE_CSITE_30D.NTWK_SITE_ID,
        BNIC_MOST_USE_CSITE_30D.CELL_SITE_DESC,
        BNIC_MOST_USE_CSITE_30D.CELL_NM,
        BNIC_MOST_USE_CSITE_30D.STD_SITE_NM,
        BNIC_MOST_USE_CSITE_30D.STD_SITE_REF,
        BNIC_MOST_USE_CSITE_30D.PROVINCE_CD,
        BNIC_MOST_USE_CSITE_30D.PROVINCE_NM_EN,
        BNIC_MOST_USE_CSITE_30D.PROVINCE_NM_TH,
        BNIC_MOST_USE_CSITE_30D.AMPHUR_CD,
        BNIC_MOST_USE_CSITE_30D.AMPHUR_NM_EN,
        BNIC_MOST_USE_CSITE_30D.AMPHUR_NM_TH,
        BNIC_MOST_USE_CSITE_30D.TUMBON_CD,
        BNIC_MOST_USE_CSITE_30D.TUMBON_NM_EN,
        BNIC_MOST_USE_CSITE_30D.TUMBON_NM_TH,
        BNIC_MOST_USE_CSITE_30D.CCAATT_CD,
        BNIC_MOST_USE_CSITE_30D.BUSINESS_DATE,
        BNIC_MOST_USE_CSITE_30D.EXECUTION_ID,
        BNIC_MOST_USE_CSITE_30D.PROCESS_NAME,
        BNIC_MOST_USE_CSITE_30D.DW_LAST_UPDATE_TIME
 FROM ${DB_AGG}_MN.BNIC_MOST_USE_CSITE_30D
 WHERE DAY_ID = '${DATE_DATE}'
 ;
 