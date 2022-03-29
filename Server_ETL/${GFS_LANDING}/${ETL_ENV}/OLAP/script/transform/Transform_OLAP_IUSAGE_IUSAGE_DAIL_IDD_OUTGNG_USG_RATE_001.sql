/*#######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_IDD_OUTGNG_USG_RATE_001.sql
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

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_IDD_OUTGNG_USG_RATE;
CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_IDD_OUTGNG_USG_RATE (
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
     , DATA_DT	VARCHAR(10)
     , PRE_PST_NOW_PMT_CD	VARCHAR(5)
	 , CALL_TYPE_GRP VARCHAR(200)
	 , CALL_NATION	VARCHAR(200)
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|' LINES TERMINATED BY '\n'
WITH SERDEPROPERTIES ('field.delim'='|', 'line.delim'='\n', 'serialization.format'='|')
STORED AS PARQUET;

--------------------------------------

INSERT INTO ${DB_STAGE}.IUSAGE_DAIL_IDD_OUTGNG_USG_RATE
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
     , CAST(NTWK_ACTY_START_DTTM AS VARCHAR(20)) AS NTWK_ACTY_START_DTTM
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
     , CAST(DATA_DT AS VARCHAR(10)) AS DATA_DT
     , CAST(PRE_PST_NOW_PMT_CD AS VARCHAR(5)) AS PRE_PST_NOW_PMT_CD
     , CALL_TYPE_GRP
     , CALL_NATION
FROM ${DB_COMMON}.USG_A_USAGE_DAILY 
WHERE DATA_DT = '${DATE_DATE}';

