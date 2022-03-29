/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_LOG_REQUEST
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;


/*--------------------------------------------------------------
 --PREPARE ALL SOURCE "dwo_cbs_ar_log_request_dob" AND "dwo_cbs_ar_log_request"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWO_CBS_AR_LOG_REQUEST ON COMMIT PRESERVE ROWS AS
(SELECT *,'CBS' AS SRC_FLAG
FROM ${DB_ODS}.DWO_CBS_AR_LOG_REQUEST
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE 
	UNION ALL
SELECT *,'DOB' AS SRC_FLAG
FROM ${DB_ODS}.DWO_CBS_AR_LOG_REQUEST_DOB
WHERE FILE_DATE = '${DATE_DATE}'::DATE);

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_LOG_REQUEST 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	REQUEST_ID,
	ACCT_ID,
	PRI_IDENTITY,
	CHANNEL_ID,
	REASON_CODE,
	TRANS_TYPE,
	REQUEST_AMT,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	LAST_UPDATED_DATE,
	LAST_UPDATED_OPER_ID,
	LAST_UPDATED_DEPT_ID,
	REQUEST_DATE,
	REVERSAL_TRANS_ID,
	TRANS_ID,
	EXT_PROPERTY,
	COMP_CD,	
	SRC_FLAG,	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	REQUEST_ID,
	ACCT_ID,
	PRI_IDENTITY,
	CHANNEL_ID,
	REASON_CODE,
	TRANS_TYPE,
	REQUEST_AMT,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	LAST_UPDATED_DATE,
	LAST_UPDATED_OPER_ID,
	LAST_UPDATED_DEPT_ID,
	REQUEST_DATE,
	REVERSAL_TRANS_ID,
	TRANS_ID,
	EXT_PROPERTY,
	COMP_CD, 
	SRC_FLAG,
	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM TEMP_DWO_CBS_AR_LOG_REQUEST;

