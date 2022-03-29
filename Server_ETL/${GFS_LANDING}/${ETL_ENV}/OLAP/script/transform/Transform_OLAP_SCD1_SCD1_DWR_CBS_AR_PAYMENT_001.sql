/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_PAYMENT.sql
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
 --TRUNCATE => DWR_CBS_AR_PAYMENT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_PAYMENT
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        PAYMENT_ID,
	PAYMENT_METHOD_ID,
	PAYMENT_AMT,
	TRANS_ID,
	ACCT_ID,
	PRI_IDENTITY,
	PAID_FLAG,
	CHANNEL_ID,
	BATCH_NO,
	CHECK_NO,
	CHECK_DATE,
	CREDIT_CARD_NO,
	CREDIT_CARD_NAME,
	CC_EXPIRY_DATE,
	BANK_CODE,
	BANK_BRANCH_CODE,
	ACCT_NO,
	BANK_ACCT_NAME,
	BANK_POSTING_DATE,
	EXT_TRANS_TYPE,
	EXT_TRANS_ID,
	ENTRY_DATE,
	REVERSAL_TRANS_ID,
	REVERSAL_REASON_CODE,
	REVERSAL_OPER_ID,
	REVERSAL_DEPT_ID,
	REVERSAL_DATE,
	PAYMENT_DATE,
	STATUS,
	OPER_ID,
	DEPT_ID,
	REMARK,
	CREDIT_CARD_TYPE_ID,
	EXT_PROPERTY,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
        PAYMENT_ID,
	PAYMENT_METHOD_ID,
	PAYMENT_AMT,
	TRANS_ID,
	ACCT_ID,
	PRI_IDENTITY,
	PAID_FLAG,
	CHANNEL_ID,
	BATCH_NO,
	CHECK_NO,
	CHECK_DATE,
	CREDIT_CARD_NO,
	CREDIT_CARD_NAME,
	CC_EXPIRY_DATE,
	BANK_CODE,
	BANK_BRANCH_CODE,
	ACCT_NO,
	BANK_ACCT_NAME,
	BANK_POSTING_DATE,
	EXT_TRANS_TYPE,
	EXT_TRANS_ID,
	ENTRY_DATE,
	REVERSAL_TRANS_ID,
	REVERSAL_REASON_CODE,
	REVERSAL_OPER_ID,
	REVERSAL_DEPT_ID,
	REVERSAL_DATE,
	PAYMENT_DATE,
	STATUS,
	OPER_ID,
	DEPT_ID,
	REMARK,
	CREDIT_CARD_TYPE_ID,
	EXT_PROPERTY,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE 
	--,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_PAYMENT 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;
