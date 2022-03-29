/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_REFUND .sql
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
 --TRUNCATE => DWR_CBS_AR_REFUND 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_REFUND 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        REFUND_ID,
	COMP_CD,
	PARTITION_ID,
	ACCT_ID,
	CUST_ID,
	SUB_ID,
	PRI_IDENTITY,
	BATCH_NO,
	ACCT_BALANCE_ID,
	REQUEST_CHANNEL_ID,
	REQUEST_REASON_CODE,
	LINK_CREDIT_ID,
	REQUEST_AMT,
	REQUEST_DATE,
	REFUND_METHOD_CODE,
	PAYMENT_METHOD_ID,
	EXT_TRANS_ID,
	BANK_CODE,
	BANK_BRANCH_CODE,
	REFUND_TRANS_ID,
	REFUND_AMT,
	REFUND_DATE,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	EXT_PROPERTY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       REFUND_ID,
	COMP_CD,
	PARTITION_ID,
	ACCT_ID,
	CUST_ID,
	SUB_ID,
	PRI_IDENTITY,
	BATCH_NO,
	ACCT_BALANCE_ID,
	REQUEST_CHANNEL_ID,
	REQUEST_REASON_CODE,
	LINK_CREDIT_ID,
	REQUEST_AMT,
	REQUEST_DATE,
	REFUND_METHOD_CODE,
	PAYMENT_METHOD_ID,
	EXT_TRANS_ID,
	BANK_CODE,
	BANK_BRANCH_CODE,
	REFUND_TRANS_ID,
	REFUND_AMT,
	REFUND_DATE,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	EXT_PROPERTY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_REFUND 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;






