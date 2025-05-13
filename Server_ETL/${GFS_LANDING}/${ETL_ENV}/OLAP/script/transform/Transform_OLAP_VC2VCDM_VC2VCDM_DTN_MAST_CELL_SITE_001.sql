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

CREATE TABLE ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE AS
SELECT *,
'${DATE_DATE}'::DATE DAY_KEY
FROM ${DB_AGG}.MAST_CELL_SITE
limit 0;

INSERT INTO ${DB_STAGE}.VC2VCDM_DTN_MAST_CELL_SITE
(
 CELL_ID,
 SITE_ID,
 LAC,
 CI,
 SECTOR_NO,
 SITE_NAME_EN,
 SITE_NAME_TH,
 TUMBON_CD,
 TUMBON_EN,
 TUMBON_TH,
 AMPHUR_CD,
 AMPHUR_EN,
 AMPHUR_TH,
 PROVINCE_CD,
 PROVINCE_EN,
 PROVINCE_TH,
 REGION_EN,
 PCN_CODE,
 MSC,
 STATUS,
 SERVICE_LOC,
 ADDRESS_TH,
 BILL_LAC,
 SWITCH_TYPE,
 SRC_TYPE,
 ONROAD_FLAG,
 LATITUDE,
 LONGITUDE,
 REC_START_DT,
 REC_END_DT,
 BUSINESS_DATE,
 EXECUTION_ID,
 PROCESS_NAME,
 DW_LAST_UPDATE_TIME,
 SITE_OWNER,
 STD_SITE_NM,
 STD_SITE_REF,
 SITE_COMBINE_TYPE,
 SITE_PAIR_ID,
 CCAATT_CD,
 SYSTEM_TYPE,
 FREQUENCY,
 DAY_KEY
)
AS
 SELECT MAST_CELL_SITE.CELL_ID,
        MAST_CELL_SITE.SITE_ID,
        MAST_CELL_SITE.LAC,
        MAST_CELL_SITE.CI,
        MAST_CELL_SITE.SECTOR_NO,
        MAST_CELL_SITE.SITE_NAME_EN,
        MAST_CELL_SITE.SITE_NAME_TH,
        MAST_CELL_SITE.TUMBON_CD,
        MAST_CELL_SITE.TUMBON_EN,
        MAST_CELL_SITE.TUMBON_TH,
        MAST_CELL_SITE.AMPHUR_CD,
        MAST_CELL_SITE.AMPHUR_EN,
        MAST_CELL_SITE.AMPHUR_TH,
        MAST_CELL_SITE.PROVINCE_CD,
        MAST_CELL_SITE.PROVINCE_EN,
        MAST_CELL_SITE.PROVINCE_TH,
        MAST_CELL_SITE.REGION_EN,
        MAST_CELL_SITE.PCN_CODE,
        MAST_CELL_SITE.MSC,
        MAST_CELL_SITE.STATUS,
        MAST_CELL_SITE.SERVICE_LOC,
        MAST_CELL_SITE.ADDRESS_TH,
        MAST_CELL_SITE.BILL_LAC,
        MAST_CELL_SITE.SWITCH_TYPE,
        MAST_CELL_SITE.SRC_TYPE,
        MAST_CELL_SITE.ONROAD_FLAG,
        MAST_CELL_SITE.LATITUDE,
        MAST_CELL_SITE.LONGITUDE,
        MAST_CELL_SITE.REC_START_DT,
        MAST_CELL_SITE.REC_END_DT,
        MAST_CELL_SITE.BUSINESS_DATE,
        MAST_CELL_SITE.EXECUTION_ID,
        MAST_CELL_SITE.PROCESS_NAME,
        MAST_CELL_SITE.DW_LAST_UPDATE_TIME,
        MAST_CELL_SITE.SITE_OWNER,
        MAST_CELL_SITE.STD_SITE_NM,
        MAST_CELL_SITE.STD_SITE_REF,
        MAST_CELL_SITE.SITE_COMBINE_TYPE,
        MAST_CELL_SITE.SITE_PAIR_ID,
        MAST_CELL_SITE.CCAATT_CD,
        MAST_CELL_SITE.SYSTEM_TYPE,
        MAST_CELL_SITE.FREQUENCY,
        '${DATE_DATE}'::DATE DAY_KEY
 FROM ${DB_AGG}.MAST_CELL_SITE
 ;