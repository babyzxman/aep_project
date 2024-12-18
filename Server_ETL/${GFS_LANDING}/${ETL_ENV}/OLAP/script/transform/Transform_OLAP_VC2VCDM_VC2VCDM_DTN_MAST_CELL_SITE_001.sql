/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_MAST_CELL_SITE_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE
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
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE;

CREATE TABLE ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE LIKE ${DB_AGG}.MAST_CELL_SITE;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE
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
 BUSINESS_DATE,
 EXECUTION_ID,
 PROCESS_NAME,
 DW_LAST_UPDATE_TIME
)
 SELECT MAST_CELL_SITE.ROOT_SBSCRPN_ID,
        MAST_CELL_SITE.KEY_MNTH,
        MAST_CELL_SITE.DAY_ID,
        MAST_CELL_SITE.CELL_SITE_ID,
        MAST_CELL_SITE.NTWK_SITE_ID,
        MAST_CELL_SITE.CELL_SITE_DESC,
        MAST_CELL_SITE.CELL_NM,
        MAST_CELL_SITE.STD_SITE_NM,
        MAST_CELL_SITE.STD_SITE_REF,
        MAST_CELL_SITE.PROVINCE_CD,
        MAST_CELL_SITE.PROVINCE_NM_EN,
        MAST_CELL_SITE.PROVINCE_NM_TH,
        MAST_CELL_SITE.AMPHUR_CD,
        MAST_CELL_SITE.AMPHUR_NM_EN,
        MAST_CELL_SITE.AMPHUR_NM_TH,
        MAST_CELL_SITE.TUMBON_CD,
        MAST_CELL_SITE.TUMBON_NM_EN,
        MAST_CELL_SITE.TUMBON_NM_TH,
        MAST_CELL_SITE.CCAATT_CD,
        MAST_CELL_SITE.BUSINESS_DATE,
        MAST_CELL_SITE.EXECUTION_ID,
        MAST_CELL_SITE.PROCESS_NAME,
        MAST_CELL_SITE.DW_LAST_UPDATE_TIME
 FROM ${DB_AGG}.MAST_CELL_SITE
 ;
 