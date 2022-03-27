/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DWT_REFILL_IVR_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DWT_REFILL_IVR.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTT.REFILL_T_IVR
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apicharn.L            2020-11-25      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--STEP 1 DROP AND CREATE EXTERNAL VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_REFILL_IVR ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWT_REFILL_IVR (
NTWK_ACTY_START_DTTM VARCHAR(16),
CHRGD_ACCS_METH_ID VARCHAR(66),
TRMNG_ACCS_METH_ID VARCHAR(66),
ORIGNG_CELL_SITE_ID VARCHAR(50),
DATE_ID VARCHAR(10)
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_refill_ivr/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_IVR_TMP ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_IVR_TMP(
NTWK_ACTY_START_DTTM VARCHAR(16),
CHRGD_ACCS_METH_ID VARCHAR(66),
TRMNG_ACCS_METH_ID VARCHAR(66),
ORIGNG_CELL_SITE_ID VARCHAR(50),
DATE_ID DATE);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_REFILL_IVR_TMP;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_REFILL_IVR_TMP
SELECT NTWK_ACTY_START_DTTM, CHRGD_ACCS_METH_ID, TRMNG_ACCS_METH_ID, ORIGNG_CELL_SITE_ID ,
CAST(TO_DATE(DATE_ID,'YYYY-MM-DD') AS DATE) AS  DATE_ID
FROM ${DB_STAGE}.EXT_DWT_REFILL_IVR;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_T_IVR
(NTWK_ACTY_START_DTTM TIMESTAMP(6),
CHRGD_ACCS_METH_ID VARCHAR(66),
TRMNG_ACCS_METH_ID VARCHAR(66),
ORIGNG_CELL_SITE_ID VARCHAR(50),
EXECUTION_ID INT,
PROCESS_NAME VARCHAR(600),
DW_LAST_UPDATE_TIME TIMESTAMP(0),
BUSINESS_DATE DATE
) SEGMENTED BY HASH (NTWK_ACTY_START_DTTM,CHRGD_ACCS_METH_ID) ALL NODES;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
SELECT DROP_PARTITIONS ('${DB_TRG}.REFILL_T_IVR','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(NTWK_ACTY_START_DTTM,
CHRGD_ACCS_METH_ID,
TRMNG_ACCS_METH_ID,
ORIGNG_CELL_SITE_ID,
BUSINESS_DATE
)
SELECT
       DWT_IVR.NTWK_ACTY_START_DTTM::TIMESTAMP(6),
       DWT_IVR.CHRGD_ACCS_METH_ID,
       DWT_IVR.TRMNG_ACCS_METH_ID,
       DWT_IVR.ORIGNG_CELL_SITE_ID,
      '${DATE_DATE}' :: DATE AS BUSINESS_DATE
FROM ${DB_STAGE}.DWT_REFILL_IVR_TMP DWT_IVR;

--Step 7 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_REFILL_IVR ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_IVR_TMP ;