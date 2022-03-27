

/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_LOG_TRX_DETAIL .sql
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
#  1.0  	Sasipin S.          24-08-2020    		Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_LOG_TRX_DETAIL 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_LOG_TRX_DETAIL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        LOG_ID,
	LOG_TRX_DETAIL_ID,
	COMP_CD,
	TRANS_TYPE,
	CREDIT_ID,
	INVOICE_NO,
	INVOICE_ID,
	INVOICE_DETAIL_ID,
	INVOICE_TRANS_TYPE,
	INVOICE_SERVICE_TYPE,
	TRX_AMT,
	TAX_AMT,
	ENTRY_DATE,
	SRC_TRANS_ID,
	PRI_IDENTITY,
	WITH_TAX1,
	WITH_TAX3,
	WITH_TAX5,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)
SELECT
       LOG_ID,
	LOG_TRX_DETAIL_ID,
	COMP_CD,
	TRANS_TYPE,
	CREDIT_ID,
	INVOICE_NO,
	INVOICE_ID,
	INVOICE_DETAIL_ID,
	INVOICE_TRANS_TYPE,
	INVOICE_SERVICE_TYPE,
	TRX_AMT,
	TAX_AMT,
	ENTRY_DATE,
	SRC_TRANS_ID,
	PRI_IDENTITY,
	WITH_TAX1,
	WITH_TAX3,
	WITH_TAX5,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_LOG_TRX_DETAIL 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;

