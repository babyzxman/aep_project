/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DWT_REFILL_COUNT_SUBR_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DWT_REFILL_COUNT_SUBR.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTT.DWT_REFILL_COUNT_SUBR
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
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_REFILL_COUNT_SUBR ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWT_REFILL_COUNT_SUBR (
DAY_ID VARCHAR(10),
USG_SRVC_TYPE INT,
MSISDN VARCHAR(66),
ACCT_ID VARCHAR(20),
DATE_ID VARCHAR(10)
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_refill_count_subr/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP(
DAY_ID DATE,
USG_SRVC_TYPE INT,
MSISDN VARCHAR(66),
ACCT_ID VARCHAR(20),
DATE_ID DATE);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP
SELECT CAST(TO_DATE(DAY_ID,'YYYY-MM-DD') AS DATE) AS  DAY_ID,USG_SRVC_TYPE,MSISDN,ACCT_ID, 
CAST(TO_DATE(DATE_ID,'YYYY-MM-DD') AS DATE) AS  DATE_ID
FROM ${DB_STAGE}.EXT_DWT_REFILL_COUNT_SUBR;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_COUNT_SUBR
(DAY_ID DATE,
USG_SRVC_TYPE INT,
MSISDN VARCHAR(66),
ACCT_ID VARCHAR(20),
--FILE_NAME VARCHAR(600),
--FILE_DATE DATE,
EXECUTION_ID INT,
PROCESS_NAME VARCHAR(600),
DW_LAST_UPDATE_TIME TIMESTAMP(0),
BUSINESS_DATE DATE
) SEGMENTED BY HASH (DAY_ID,USG_SRVC_TYPE,MSISDN,ACCT_ID) ALL NODES;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
DELETE FROM ${DB_STAGE}.DWT_REFILL_COUNT_SUBR WHERE BUSINESS_DATE = DATE '${DATE_DATE}' AND PROCESS_NAME='${PROCESS_NAME}';

--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(DAY_ID,
USG_SRVC_TYPE,
MSISDN,
ACCT_ID,
BUSINESS_DATE
)
SELECT
      DWT_RCS.DAY_ID,
	  DWT_RCS.USG_SRVC_TYPE,
	  DWT_RCS.MSISDN,
      DWT_RCS.ACCT_ID,
      '${DATE_DATE}' :: DATE AS BUSINESS_DATE
FROM ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP DWT_RCS;

--Step 7 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_REFILL_COUNT_SUBR ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_COUNT_SUBR_TMP ;