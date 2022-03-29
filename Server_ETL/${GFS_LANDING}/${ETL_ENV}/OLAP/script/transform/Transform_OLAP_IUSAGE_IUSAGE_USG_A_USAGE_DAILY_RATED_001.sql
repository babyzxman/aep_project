/* #######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_RATED_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Chutima K.
#  SA            :  Ugrite H.
#  Description   :  -
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.USG_A_USAGE_DAILY_RATED
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0      Chutima K.        2020-12-03         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */
SET MEM_LIMIT=10gb;


DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_RATED;
CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_RATED (
NTWRK_ACTVTY_ID	VARCHAR(100)
     , NTWK_ACTY_START_DTTM	VARCHAR(20)
     , ORIGNG_SRVC_NUM_VAL	VARCHAR(100)      
     , CALLD_TO_HM_CNTRY_ID	VARCHAR(50)
     , TRMNG_ROAMG_NTWK_OPR_ID	DECIMAL(38,4)
     , CALLD_TO_ROAMG_CNTRY_ID	VARCHAR(100)
     , ORIGNG_CELL_SITE_ID	VARCHAR(50)
     , TRMNG_HM_NTWK_OPR_ID	VARCHAR(50)
     , CHRGD_SBSCRPN_ID	DECIMAL(38,4)
     , DUR_MEAS	DECIMAL(18,4)
     , DUR_UOM_CD	VARCHAR(50)
     , CHRG_DUR_MEAS	DECIMAL(18,4)
     , CHRG_DUR_UOM_CD	VARCHAR(50)
     , COMP_CD	VARCHAR(50)
     , DATA_DT	VARCHAR(100)
     , PRE_PST_NOW_PMT_CD	VARCHAR(50)
	 , CALL_TYPE_GRP VARCHAR(200)
	 , CALL_NATION	VARCHAR(200)
)
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

-----------------------------------------------------------------

INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_RATED
(
NTWRK_ACTVTY_ID
     , NTWK_ACTY_START_DTTM
     , ORIGNG_SRVC_NUM_VAL
     , CALLD_TO_HM_CNTRY_ID
     , TRMNG_ROAMG_NTWK_OPR_ID
     , CALLD_TO_ROAMG_CNTRY_ID
     , ORIGNG_CELL_SITE_ID
     , TRMNG_HM_NTWK_OPR_ID
     , CHRGD_SBSCRPN_ID
     , DUR_MEAS
     , DUR_UOM_CD
     , CHRG_DUR_MEAS
     , CHRG_DUR_UOM_CD
     , COMP_CD
     , DATA_DT
     , PRE_PST_NOW_PMT_CD
	 , CALL_TYPE_GRP
	 , CALL_NATION
)
SELECT NTWRK_ACTVTY_ID
     , NTWK_ACTY_START_DTTM
     , ORIGNG_SRVC_NUM_VAL
     , CALLD_TO_HM_CNTRY_ID
     , TRMNG_ROAMG_NTWK_OPR_ID
     , CALLD_TO_ROAMG_CNTRY_ID
     , ORIGNG_CELL_SITE_ID
     , TRMNG_HM_NTWK_OPR_ID
     , CHRGD_SBSCRPN_ID
     , DUR_MEAS
     , DUR_UOM_CD
     , CHRG_DUR_MEAS
     , CHRG_DUR_UOM_CD
     , COMP_CD
     , DATA_DT
     , PRE_PST_NOW_PMT_CD
	 , CALL_TYPE_GRP
	 , CALL_NATION
FROM ${DB_COMMON}.USG_A_USAGE_DAILY NAIU
WHERE DATA_DT = '${DATE_DATE}';

