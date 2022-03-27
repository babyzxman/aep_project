/* #######################################################################
#  Script        :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_CHRG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Chutima K.
#  SA            :  Ugrite H.
#  Description   :  -
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.USG_T_SUB_ACCT_USAGE_DAILY_CHRG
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


DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_SUB_ACCT_USAGE_DAILY_CHRG;
CREATE TABLE ${DB_STAGE}.USG_T_SUB_ACCT_USAGE_DAILY_CHRG (
	MAIN_OFFER_ID STRING
	, CHRGD_PROD_ID STRING
	, USG_SRVC_PROD_ID	STRING --INT
	, CHRGD_ACCT_ID STRING
	, SUB_ACCT_CHRG_UOM_CD STRING
	, SUB_ACCT_CHRG_AMT	DECIMAL(38,4)
	, NTWK_ACTY_ID STRING
	, DATA_DT STRING
	, PRE_PST_NOW_PMT_CD STRING
	, DEFND_VAL_CHRG_DUR_MEAS INT
	, DEFND_VAL_CHRG_DUR_UOM_CD STRING
	, NTWK_ACTY_START_DTTM STRING
	, DEFND_VAL_ID INTEGER
)
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

-----------------------------------------------------------------

INSERT INTO ${DB_STAGE}.USG_T_SUB_ACCT_USAGE_DAILY_CHRG
(
MAIN_OFFER_ID
	, CHRGD_PROD_ID
	, USG_SRVC_PROD_ID
	, CHRGD_ACCT_ID
	, SUB_ACCT_CHRG_UOM_CD
	, SUB_ACCT_CHRG_AMT
	, NTWK_ACTY_ID
	, DATA_DT
	, PRE_PST_NOW_PMT_CD
	, DEFND_VAL_CHRG_DUR_MEAS
	, DEFND_VAL_CHRG_DUR_UOM_CD
	, NTWK_ACTY_START_DTTM
	, DEFND_VAL_ID
)
SELECT MAIN_OFFER_ID
	, CHRGD_PROD_ID
	, CAST(USG_SRVC_PROD_ID AS VARCHAR(10)) AS USG_SRVC_PROD_ID
	, CHRGD_ACCT_ID
	, SUB_ACCT_CHRG_UOM_CD
	, SUB_ACCT_CHRG_AMT
	, NTWK_ACTY_ID
	, DATA_DT
	, PRE_PST_NOW_PMT_CD
	, DEFND_VAL_CHRG_DUR_MEAS
	, DEFND_VAL_CHRG_DUR_UOM_CD
	, CAST(NTWK_ACTY_START_DTTM AS VARCHAR(20)) AS NTWK_ACTY_START_DTTM
	, CAST(DEFND_VAL_ID AS INT) AS DEFND_VAL_ID
FROM ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY
WHERE DATA_DT = '${DATE_DATE}' ;

