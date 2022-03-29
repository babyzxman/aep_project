/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_REFILL_T_PARE_HAI_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DWT_REFILL_PARE_HAI.sql (VERTICA)
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTT.DWT_REFILL_PARE_HAI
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
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_DWT_REFILL_PARE_HAI ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWT_REFILL_PARE_HAI (
START_DATE VARCHAR(10),
SBSCRPN_ID DECIMAL(38,4),
ACCT_ID VARCHAR(50),
ACCS_METH_ID VARCHAR(66),
CO_TYPE_CD VARCHAR(2),
PARE_HAI_CNT INTEGER,
PARE_HAI_AMT DECIMAL(18,4),
DATE_ID VARCHAR(10)
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_refill_pare_hai/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP(
START_DATE DATE,
SBSCRPN_ID DECIMAL(38,4),
ACCT_ID VARCHAR(50),
ACCS_METH_ID VARCHAR(66),
CO_TYPE_CD VARCHAR(2),
PARE_HAI_CNT INTEGER,
PARE_HAI_AMT DECIMAL(18,4),
DATE_ID DATE);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP
SELECT CAST(TO_DATE(START_DATE,'YYYY-MM-DD') AS DATE) AS  START_DATE,SBSCRPN_ID,ACCT_ID,ACCS_METH_ID,CO_TYPE_CD,PARE_HAI_CNT,PARE_HAI_AMT, 
CAST(TO_DATE(DATE_ID,'YYYY-MM-DD') AS DATE) AS  DATE_ID
FROM ${DB_STAGE}.EXT_DWT_REFILL_PARE_HAI;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_T_PARE_HAI
(START_DATE DATE,
SBSCRPN_ID VARCHAR(30),
ACCT_ID VARCHAR(20),
ACCS_METH_ID VARCHAR(66),
CO_TYPE_CD VARCHAR(2),
PARE_HAI_CNT INTEGER,
PARE_HAI_AMT DECIMAL(18,4),
EXECUTION_ID INT,
PROCESS_NAME VARCHAR(600),
DW_LAST_UPDATE_TIME TIMESTAMP(0),
BUSINESS_DATE DATE
) SEGMENTED BY HASH (START_DATE,ACCS_METH_ID) ALL NODES;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
DELETE FROM ${DB_TRG}.REFILL_T_PARE_HAI WHERE BUSINESS_DATE = DATE '${DATE_DATE}' AND PROCESS_NAME='${PROCESS_NAME}';

--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(START_DATE,
SBSCRPN_ID,
ACCT_ID,
ACCS_METH_ID,
CO_TYPE_CD,
PARE_HAI_CNT,
PARE_HAI_AMT,
BUSINESS_DATE
)
SELECT
       DWT_RPH.START_DATE,
       DWT_RPH.SBSCRPN_ID,
       DWT_RPH.ACCT_ID,
       DWT_RPH.ACCS_METH_ID,
       DWT_RPH.CO_TYPE_CD,
       DWT_RPH.PARE_HAI_CNT,
       DWT_RPH.PARE_HAI_AMT,
      '${DATE_DATE}' :: DATE AS BUSINESS_DATE
FROM ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP DWT_RPH;

--Step 7 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_REFILL_PARE_HAI ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_REFILL_PARE_HAI_TMP ;