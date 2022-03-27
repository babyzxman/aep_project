/* #######################################################################
#  Script        :  Transform_OLAP_IIC_IIC_IC_FCT_IC_USG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Chutima K.
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IC_USAGE_DAILY_CDR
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
#  1.0       Chutima K.       2020-10-27         Initial Version
#  2.0       Watcharin Ko.    2021-10-11         Add REFRESH Statement
#  3.0       Naruebej H.      2022-01-24         Change from Spark
#  ---------------------------------------------------------------------
######################################################################## */
/*SET MEM_LIMIT=10gb;*/

DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_CDR;
CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_CDR (
DATA_DATE       STRING
, NTWK_ACTY_START_DTTM  STRING
, NTWK_ACTY_START_DT  STRING
, SRVC_TYPE_CD  INT
, AIRTM_TYPE_CD STRING
, SBSCRPN_ID    DECIMAL(38,0)
, INCMNG_OUTGNG_IND     VARCHAR(8)
, PEAK_OFF_PEAK_PERIOD  VARCHAR(8)
, ORIGNG_OPTR_ID       STRING 
, TRMNG_OPTR_ID STRING
, POI_OPTR_ID   STRING
, CO_PARTY_ID  INT 
, NET_ACTY_PATH_TYPE_CD INT
, NO_OF_EVENTS  INT
, NET_ACTY_DUR_TM       INT
, SUM_OF_ACTL_DUR       DECIMAL(18,4)
, SUM_OF_MOU    INT
, NTWK_ACTY_RAW_QTY     INT
, NTWK_ACTY_ACTL_AMT    DECIMAL(30,4)
)
/*
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
*/
STORED AS PARQUET;


/*REFRESH ${DB_STAGE}.IC_USAGE_DAILY_CDR;
REFRESH ${DB_COMMON}.IC_USAGE_DAILY;*/

/*######################################################################################
  Interconnection Usage Daily
#######################################################################################*/

INSERT INTO ${DB_STAGE}.IC_USAGE_DAILY_CDR
(
DATA_DATE
, NTWK_ACTY_START_DTTM
, NTWK_ACTY_START_DT
, SRVC_TYPE_CD
, AIRTM_TYPE_CD
, SBSCRPN_ID
, INCMNG_OUTGNG_IND
, PEAK_OFF_PEAK_PERIOD
, ORIGNG_OPTR_ID
, TRMNG_OPTR_ID
, POI_OPTR_ID
, CO_PARTY_ID
, NET_ACTY_PATH_TYPE_CD
, NO_OF_EVENTS
, NET_ACTY_DUR_TM
, SUM_OF_ACTL_DUR
, SUM_OF_MOU
, NTWK_ACTY_RAW_QTY
, NTWK_ACTY_ACTL_AMT
)
SELECT NAIU.DATA_DATE
, cast(NAIU.NTWK_ACTY_START_DTTM  AS VARCHAR(20)) AS NTWK_ACTY_START_DTTM
, NAIU.NTWK_ACTY_START_DT
, NAIU.SRVC_TYPE_CD
, CAST(NAIU.AIRTM_TYPE_CD AS VARCHAR(10)) AS AIRTM_TYPE_CD
, NAIU.SBSCRPN_ID
, NAIU.INCMNG_OUTGNG_IND
, NAIU.PEAK_OFF_PEAK_PERIOD
, NAIU.ORIGNG_OPTR_ID
, NAIU.TRMNG_OPTR_ID
, NAIU.POI_OPTR_ID
, NAIU.CO_PARTY_ID
, NAIU.NET_ACTY_PATH_TYPE_CD
, NAIU.NO_OF_EVENTS
, NAIU.NET_ACTY_DUR_TM
, NAIU.SUM_OF_ACTL_DUR
, NAIU.SUM_OF_MOU
, NAIU.NTWK_ACTY_RAW_QTY
, NAIU.NTWK_ACTY_ACTL_AMT
FROM ${DB_COMMON}.IC_USAGE_DAILY NAIU
WHERE    NAIU.DATA_DATE = '${DATE_DATE}';

/*REFRESH ${DB_STAGE}.IC_USAGE_DAILY_CDR;*/

