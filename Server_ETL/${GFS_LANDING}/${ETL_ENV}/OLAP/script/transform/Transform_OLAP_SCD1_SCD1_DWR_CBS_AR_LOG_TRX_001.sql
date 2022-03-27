/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_LOG_TRX.sql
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
 --TRUNCATE => DWR_CBS_AR_LOG_TRX 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_LOG_TRX 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       LOG_ID,
	COMP_CD,
	ACCT_ID,
	PRI_IDENTITY,
	PAID_FLAG,
	TRANS_ID,
	TRANS_TYPE,
	BATCH_NO,
	CHANNEL_ID,
	EXT_TRANS_ID,
	EXT_TRANS_TYPE,
	TRX_AMT,
	TAX_AMT,
	UNAPPLIED_AMT,
	OPEN_AMT,
	DISPUTE_AMT,
	WRITEOFF_AMT,
	PENDING_CR_AMT,
	AR_BALANCE,
	RECEIPT_NO,
	SRC_TRANS_ID,
	REASON_CODE,
	REMARK,
	TRANS_DATE,
	ENTRY_DATE,
	STATUS,
	OPER_ID,
	DEPT_ID,
	RESERVEX,
	INVOICE_ID,
	INVOICE_NO,
	EXT_PROPERTY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       LOG_ID,
	COMP_CD,
	ACCT_ID,
	PRI_IDENTITY,
	PAID_FLAG,
	TRANS_ID,
	TRANS_TYPE,
	BATCH_NO,
	CHANNEL_ID,
	EXT_TRANS_ID,
	EXT_TRANS_TYPE,
	TRX_AMT,
	TAX_AMT,
	UNAPPLIED_AMT,
	OPEN_AMT,
	DISPUTE_AMT,
	WRITEOFF_AMT,
	PENDING_CR_AMT,
	AR_BALANCE,
	RECEIPT_NO,
	SRC_TRANS_ID,
	REASON_CODE,
	REMARK,
	TRANS_DATE,
	ENTRY_DATE,
	STATUS,
	OPER_ID,
	DEPT_ID,
	RESERVEX,
	INVOICE_ID,
	INVOICE_NO,
	EXT_PROPERTY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_LOG_TRX 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;

