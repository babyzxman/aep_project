/* #######################################################################
#  Script        :  Transform_OLAP_IIC_TEMP_IC_USAGE_DAILY_PRVC_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Chutima K.
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IC_USAGE_DAILY_PRVC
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
#  ---------------------------------------------------------------------
######################################################################## */
SET MEM_LIMIT=10gb;

DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_PRVC;
CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_PRVC (
 NTWK_ACTY_START_DTTM  STRING
, NTWK_ACTY_START_DT STRING
, SRVC_TYPE_CD  INT
, AIRTM_TYPE_CD STRING
, SBSCRPN_ID    DECIMAL(38,0)
, ACCT_ID       DECIMAL(38,0)
, TRNST_INTRCONN_NTWK_CD        STRING
, TRNST_GEOG_AREA_ID    STRING
, NTWK_ACTY_DIRCTN_CD   INT
, ORIGNG_SRVC_NUM_VAL   STRING     
, ORIGNG_OPTR_ID        STRING
, TRMNTNG_NMBR  STRING     
, TRMNG_OPTR_ID STRING
, NTWK_ACTY_INTRCONN_TYPE_CD    INT
, NET_ACTY_DUR_TM       INT
, NO_OF_EVENTS INT
)
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;


/*######################################################################################
  Interconnection Usage Daily
#######################################################################################*/

REFRESH ${DB_STAGE}.IC_USAGE_DAILY_PRVC;
REFRESH ${DB_TRG}.IC_USAGE_DAILY;
REFRESH dtpv2htb.EXCLUDE_IC_MSISDN;

--INSERT INTO ${DB_STAGE}.IC_USAGE_DAILY_PRVC
INSERT INTO ${DB_STAGE}.IC_USAGE_DAILY_PRVC
(
 NTWK_ACTY_START_DTTM
, NTWK_ACTY_START_DT
, SRVC_TYPE_CD
, AIRTM_TYPE_CD
, SBSCRPN_ID
, ACCT_ID
, TRNST_INTRCONN_NTWK_CD
, TRNST_GEOG_AREA_ID
, NTWK_ACTY_DIRCTN_CD
, ORIGNG_SRVC_NUM_VAL
, ORIGNG_OPTR_ID
, TRMNTNG_NMBR
, TRMNG_OPTR_ID
, NTWK_ACTY_INTRCONN_TYPE_CD
, NET_ACTY_DUR_TM
, NO_OF_EVENTS
)
SELECT  
 CAST(MAX(NAIU.NTWK_ACTY_START_DTTM) AS VARCHAR(20))
, MAX(NAIU.NTWK_ACTY_START_DT)
, NAIU.SRVC_TYPE_CD
, CAST(NAIU.AIRTM_TYPE_CD AS VARCHAR(10)) AS AIRTM_TYPE_CD
, NAIU.SBSCRPN_ID
, NAIU.ACCT_ID
, NAIU.TRNST_INTRCONN_NTWK_CD
, NAIU.TRNST_GEOG_AREA_ID
, NAIU.NTWK_ACTY_DIRCTN_CD
, NAIU.ORIGNG_SRVC_NUM_VAL
, NAIU.ORIGNG_OPTR_ID
, CAST(NAIU.TRMNTNG_NMBR AS VARCHAR(11))
, NAIU.TRMNG_OPTR_ID
, NAIU.NTWK_ACTY_INTRCONN_TYPE_CD
, CAST(SUM(NAIU.NET_ACTY_DUR_TM) AS INT)
, CAST(SUM(NAIU.NO_OF_EVENTS) AS INT)
FROM ${DB_TRG}.IC_USAGE_DAILY NAIU
LEFT JOIN dtpv2htb.EXCLUDE_IC_MSISDN EX
ON EX.MSISDN =  NAIU.ORIGNG_SRVC_NUM_VAL
WHERE NTWK_ACTY_START_DT >= TO_DATE(CAST('${DATE_DATE}' AS TIMESTAMP) - INTERVAL 6 DAY)
AND NTWK_ACTY_START_DT <= '${DATE_DATE}'
AND   NAIU.SRVC_TYPE_CD = 0
AND   NAIU.SBSCRPN_ID IS NOT NULL
AND EX.MSISDN IS NULL
GROUP BY  3,4,5,6,7,8,9,10,11,12,13,14
---- Add filter out weird TM number
-- AND   NAIU.ORIGNG_SRVC_NUM_VAL NOT IN ('66953699120','66953699121','66953699122','66953699123','66953699124','66638046142','66638430753')
-- AND   NAIU.TRMNTNG_NMBR  NOT IN ('66953699120','66953699121','66953699122','66953699123','66953699124','66638046142','66638430753');

REFRESH ${DB_STAGE}.IC_USAGE_DAILY_PRVC;

