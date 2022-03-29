/*-------------------------------------------------------------
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_DAIL_IC_LATEST_CALL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load semantic table *DAIL_IC_LATEST_CALL*
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#        DB_RUNNING="VERTICA";
#        DB_STAGE="DTPVTT";
#        DB_FROMH="DTPH2VTT";
#        DB_ODS="DTPVTO";
#        DB_AGG="DTPVTA";
#        DB_TRG="DTPVTC";
#        DB_COMMON="DTPVTC";
#        DB_BASE="DTPHTB";
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Owat               22-09-2020    Initial Version
#  2.0  Sasipin S.         15-09-2021    Checnge script name and add external table
########################################################################
-------------------------------------------------------------*/
/* -------------------------------------------------------------
 --STEP 0 CREATE EXTERNAL TABLE
----------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.DAIL_IC_LATEST_CALL_IMP;
CREATE EXTERNAL TABLE ${DB_STAGE}.DAIL_IC_LATEST_CALL_IMP
(
	MSISDN VARCHAR(250),
	OPTR VARCHAR(250),
	FIRST_ACTIVE_DT VARCHAR(250),
	LAST_ACTIVE_DT VARCHAR(250),
	DTAC_AIS_FIRST_ACTIVE_DT VARCHAR(250),
	DTAC_AIS_LAST_ACTIVE_DT VARCHAR(250),
	DTAC_TM_FIRST_ACTIVE_DT VARCHAR(250),
	DTAC_TM_LAST_ACTIVE_DT VARCHAR(250)
	)
AS
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/DAIL_IC_LATEST_CALL_IMP/*.parq'
PARQUET (allow_no_match='true')
;

/* -------------------------------------------------------------
 --STEP 1 Insert data to table => IC_USAGE_DAILY
----------------------------------------------------------------*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DAIL_IC_LATEST_CALL ;
CREATE TABLE ${DB_STAGE}.TEMP_DAIL_IC_LATEST_CALL
(
    MSISDN VARCHAR(30),
    OPTR VARCHAR(4),
    FIRST_ACTIVE_DT DATE,
    LAST_ACTIVE_DT DATE,
    DTAC_AIS_FIRST_ACTIVE_DT DATE,
    DTAC_AIS_LAST_ACTIVE_DT DATE,
    DTAC_TM_FIRST_ACTIVE_DT DATE,
    DTAC_TM_LAST_ACTIVE_DT DATE
)
SEGMENTED BY hash( MSISDN, OPTR) ALL NODES KSAFE 1;

INSERT INTO ${DB_STAGE}.TEMP_DAIL_IC_LATEST_CALL
SELECT 
	MSISDN
	,OPTR
    ,FIRST_ACTIVE_DT
    ,LAST_ACTIVE_DT
    ,DTAC_AIS_FIRST_ACTIVE_DT
    ,DTAC_AIS_LAST_ACTIVE_DT
    ,DTAC_TM_FIRST_ACTIVE_DT
    ,DTAC_TM_LAST_ACTIVE_DT
FROM ${DB_TRG}.DAIL_IC_LATEST_CALL
WHERE DAY_ID = DATE  '${DATE_DATE}' - INTERVAL '2' DAY ;

/* -------------------------------------------------------------
 --STEP 2 INSERT INTO TARGET TABLE 
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
    ,MSISDN
    ,OPTR
    ,FIRST_ACTIVE_DT
    ,LAST_ACTIVE_DT
    ,DTAC_AIS_FIRST_ACTIVE_DT
    ,DTAC_AIS_LAST_ACTIVE_DT
    ,DTAC_TM_FIRST_ACTIVE_DT
    ,DTAC_TM_LAST_ACTIVE_DT
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,BUSINESS_DATE
)
SELECT
     DATE '${DATE_DATE}' - INTERVAL '1' DAY
    ,COALESCE(PREV.MSISDN,CURR.MSISDN)
    ,COALESCE(PREV.OPTR,CURR.OPTR)
    ,COALESCE(PREV.FIRST_ACTIVE_DT,CAST(CURR.FIRST_ACTIVE_DT AS DATE)) 
    ,COALESCE(CAST(CURR.LAST_ACTIVE_DT AS DATE),PREV.LAST_ACTIVE_DT) 
    ,COALESCE(PREV.DTAC_AIS_FIRST_ACTIVE_DT,CAST(CURR.DTAC_AIS_FIRST_ACTIVE_DT AS DATE)) 
    ,COALESCE(CAST(CURR.DTAC_AIS_LAST_ACTIVE_DT AS DATE),PREV.DTAC_AIS_LAST_ACTIVE_DT) 
    ,COALESCE(PREV.DTAC_AIS_FIRST_ACTIVE_DT,CAST(CURR.DTAC_AIS_FIRST_ACTIVE_DT AS DATE)) 
    ,COALESCE(CAST(CURR.DTAC_TM_LAST_ACTIVE_DT AS DATE), PREV.DTAC_TM_LAST_ACTIVE_DT) 
    ,'${DATE_DATE} 00:00:00'
    ,'9999-12-31 23:59:59'
    ,0
    ,0
    ,NULL
    ,NULL
    ,NULL
    ,NULL
    ,DATE '${DATE_DATE}'
FROM ${DB_STAGE}.TEMP_DAIL_IC_LATEST_CALL AS PREV
FULL JOIN ${DB_STAGE}.DAIL_IC_LATEST_CALL_IMP AS CURR
ON CURR.MSISDN = PREV.MSISDN
AND CURR.OPTR = PREV.OPTR
;
