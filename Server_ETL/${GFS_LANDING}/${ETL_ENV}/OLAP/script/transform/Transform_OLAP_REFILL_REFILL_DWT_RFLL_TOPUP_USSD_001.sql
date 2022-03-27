/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DWT_RFLL_TOPUP_USSD_001
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DWT_RFLL_TOPUP_USSD.sql
#  Team            :  BI
#  Developer       :  Parit T.
#  SA              :  Wilai P.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  REFILL_T_TOPUP_USSD
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTT
#      ${DB_COMMON}   =  DTPVTT
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Parit.T           2020-01-08      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--STEP 1 DROP AND CREATE EXTERNAL VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWO_USSD_CDR_TMP1 ;

CREATE EXTERNAL TABLE IF NOT EXISTS ${DB_STAGE}.EXT_DWO_USSD_CDR_TMP1 (
	SUBR_NUMB VARCHAR(12),
	ORGT_CELL_ID VARCHAR(52),
	CALL_STRT_DATE VARCHAR(10),
	CALL_STRT_TIME VARCHAR(6),
	DATE_ID VARCHAR(10)
) 
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/dwt_rfll_topup_ussd/*/*.parq' PARQUET(hive_partition_cols='date_id',allow_no_match='true')
;

--STEP 2 DROP AND CREATE VERTICA TABLE--
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1 ;

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1(
	SUBR_NUMB VARCHAR(12),
	ORGT_CELL_ID VARCHAR(52),
	CALL_STRT_DATE VARCHAR(10),
	CALL_STRT_TIME VARCHAR(6),
	DATE_ID VARCHAR(10)
);

--STEP 3 TRUNCATE VERTICA TABLE--
TRUNCATE TABLE ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1;

--STEP 4 INSERT DATA FROM EXTERNAL TABLE TO VERTICA TABLE--
INSERT INTO ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1
SELECT	SUBR_NUMB ,
		ORGT_CELL_ID ,
		CALL_STRT_DATE ,
		CALL_STRT_TIME 
FROM ${DB_STAGE}.EXT_DWO_USSD_CDR_TMP1;

--Step 5 : Create Table--
CREATE TABLE IF NOT EXISTS ${DB_TRG}.REFILL_T_TOPUP_USSD
(
	SUBR_NUMB VARCHAR(12),
	ORGT_CELL_ID VARCHAR(52),
	CALL_STRT_DATE VARCHAR(10),
	CALL_STRT_TIME INT,
	DATE_ID VARCHAR(10),
	EXECUTION_ID VARCHAR(6),
	PROCESS_NAME VARCHAR(600),
	DW_LAST_UPDATE_TIME TIMESTAMP(0),
	BUSINESS_DATE DATE

) SEGMENTED BY HASH (SUBR_NUMB,CALL_STRT_DATE) ALL NODES ;

--Step 6 : DELETE DATA BEFORE INSERT TO TARGET --
SELECT DROP_PARTITIONS ('${DB_TRG}.REFILL_T_TOPUP_USSD','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


--Step 7 : Insert Data To Table--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(	SUBR_NUMB ,
	ORGT_CELL_ID ,
	CALL_STRT_DATE ,
	CALL_STRT_TIME,
	BUSINESS_DATE 
)
SELECT
	SUBR_NUMB ,
	ORGT_CELL_ID ,
	CALL_STRT_DATE ,
	CALL_STRT_TIME,
	'${DATE_DATE}' :: DATE AS BUSINESS_DATE 

FROM ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1 ;

--Step 8 : DROP EXTERNAL AND TEMP TABLE --
DROP TABLE IF EXISTS ${DB_STAGE}.EXT_DWT_RFLL_TOPUP_USSD_TMP1 ;
DROP TABLE IF EXISTS ${DB_STAGE}.DWT_RFLL_TOPUP_USSD_TMP1 ;