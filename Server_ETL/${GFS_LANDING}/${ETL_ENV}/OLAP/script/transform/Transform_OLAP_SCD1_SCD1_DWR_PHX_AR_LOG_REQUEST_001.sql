/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_AR_CUST_EXT_PRINT_SRC_001.sql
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
#  1.0  Varaporn L.           	 03-03-2025    Initial Version
#  1.1  Vorapoj P.           	 02-04-2025    Rename ODS Table
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_AR_LOG_REQUEST
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;


/*--------------------------------------------------------------
 --PREPARE ALL SOURCE "DWO_PHX_CBS_AR_LOG_REQUEST" AND "DWO_PHX_CBS_AR_LOG_REQUEST_DOB"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWO_CBS_AR_LOG_REQUEST ON COMMIT PRESERVE ROWS AS
(SELECT *,'REDAPPLE' AS SRC_FLAG, '20' AS COMP_CD
FROM ${DB_ODS}.dwo_phx_rabs_ar_log_request
WHERE FILE_DATE = '${DATE_DATE}'::DATE 
	UNION ALL
SELECT *,'DOB' AS SRC_FLAG, '20' AS COMP_CD
FROM ${DB_ODS}.dwo_phx_dob_ar_log_request
WHERE FILE_DATE = '${DATE_DATE}'::DATE);

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_AR_LOG_REQUEST 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
 	REQUEST_ID,
	CUSTOMER_NO,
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
	RECEIPT_NO,
	TRANS_ID,
	DOCUMENT_NO,
	EXT_PROPERTY,
	SRC_TRANS_DATE,
	COMP_CD,	
	SRC_FLAG,	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
)

SELECT
 	REQUEST_ID,
	CUSTOMER_NO,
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
	RECEIPT_NO,
	TRANS_ID,
	DOCUMENT_NO,
	EXT_PROPERTY,
	SRC_TRANS_DATE,
	COMP_CD, 
	SRC_FLAG,
	FILE_NAME,
    FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_DWO_CBS_AR_LOG_REQUEST;
