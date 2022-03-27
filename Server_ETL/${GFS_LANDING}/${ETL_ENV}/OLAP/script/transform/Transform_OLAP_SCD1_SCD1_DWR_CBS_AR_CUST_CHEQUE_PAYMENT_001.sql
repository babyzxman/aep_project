/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_CUST_CHEQUE_PAYMENT.sql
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
#  Version   	Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  	Sasipin S.          09-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_CUST_CHEQUE_PAYMENT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_CUST_CHEQUE_PAYMENT
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PAYMENT_ID,
	COMP_CD,
	PAYMENT_METHOD_ID,
	PAYMENT_AMT,
	TRANS_ID,
	ACCT_ID,
	PRI_IDENTITY,
	CHANNEL_ID,
	BATCH_NO,
	BANK_CODE,
	BANK_BRANCH_CODE,
	CHECK_STATUS,
	CHECK_NO,
	ENTRY_DATE,
	CHECK_DATE,
	PAYMENT_DATE,
	RETURN_REASON_CODE,
	RETURN_TRANS_ID,
	RETURN_DATE,
	RETURN_OPER_ID,
	RETURN_DEPT_ID,
	RETURN_BANK_CODE,
	OPER_ID,
	DEPT_ID,
	LAST_STATUS_DATE,
	ORIGINAL_AMT,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
	PAYMENT_ID,
	COMP_CD,
	PAYMENT_METHOD_ID,
	PAYMENT_AMT,
	TRANS_ID,
	ACCT_ID,
	PRI_IDENTITY,
	CHANNEL_ID,
	BATCH_NO,
	BANK_CODE,
	BANK_BRANCH_CODE,
	CHECK_STATUS,
	CHECK_NO,
	ENTRY_DATE,
	CHECK_DATE,
	PAYMENT_DATE,
	RETURN_REASON_CODE,
	RETURN_TRANS_ID,
	RETURN_DATE,
	RETURN_OPER_ID,
	RETURN_DEPT_ID,
	RETURN_BANK_CODE,
	OPER_ID,
	DEPT_ID,
	LAST_STATUS_DATE,
	ORIGINAL_AMT,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	--,EXECUTION_ID AS EXECUTION_IDCCT_GRP_ID,
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.dwo_cbs_ar_cust_cheque_payment
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;


