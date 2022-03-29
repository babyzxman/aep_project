/*#######################################################################
#  Script          :  Transform_OLAP_IREFILL_IREFILL_DWT_REFILL_IVR_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  IREFILL_DWT_REFILL_IVR.sql (IMPALA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPHTT.DWT_REFILL_IVR
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#      [Fix Schema]   =  dtpv2htb 
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-11-25      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
--Step 1 : Set Memory and Drop Temp Table--
SET MEM_LIMIT=20gb;

REFRESH ${DB_COMMON}.usg_a_usage_daily;

DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_IVR ;

--Step 2 : Create Temp Table--
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_IVR
(
NTWK_ACTY_START_DTTM STRING,
CHRGD_ACCS_METH_ID VARCHAR(66),
TRMNG_ACCS_METH_ID VARCHAR(66),
ORIGNG_CELL_SITE_ID VARCHAR(50)
)PARTITIONED BY ( DATE_ID STRING )
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.DWT_REFILL_IVR;

--Step 3 : Insert Data To Table--
REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT UUD.NTWK_ACTY_START_DT,
       CAST(UUD.CHRGD_ACCS_METH_ID AS VARCHAR(66)),
       CAST(UUD.TRMNG_ACCS_METH_ID AS VARCHAR(66)),
       UUD.ORIGNG_CELL_SITE_ID,
       '${DATE_DATE}' AS DATE_ID
FROM   ${DB_COMMON}.usg_a_usage_daily  UUD
WHERE USG_SRVC_PROD_ID = '1108' -- VOICE FREE CALL 
and NTWK_ACTY_START_DTTM BETWEEN CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AND CAST('${DATE_DATE} 23:59:59' AS TIMESTAMP)
AND UUD.TRMNG_ACCS_METH_ID LIKE '*1000%'
GROUP BY 1,2,3,4;

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};

