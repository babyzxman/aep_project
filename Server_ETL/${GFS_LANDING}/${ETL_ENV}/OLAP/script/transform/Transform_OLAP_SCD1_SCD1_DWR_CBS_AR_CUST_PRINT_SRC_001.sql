/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_CUST_PRINT_SRC.sql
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
#  1.0  	Sasipin S.            24-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_CUST_PRINT_SRC
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_CUST_PRINT_SRC
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        PRINT_REQ_SERIAL_NO,
	BATCH_NO,
	CHANNEL_ID,
	BILL_CYCLE_ID,
	TRANS_TYPE,
	PAYMENT_METHOD,
	INNER_SERIAL_NO,
	SRC_TRANS_DATE,
	SRC_TRANS_OPER_ID,
	SRC_TRANS_DEPT_ID,
	RECEIPT_NO,
	REQUEST_TYPE,
	CUST_ID,
	ACCT_ID,
	MSISDN,
	LANGUAGE_TYPE,
	CREATE_DATE,
	EXT_TRANS_TIME,
	STATUS,
	PRINT_STATUS,
	PRINT_COUNT,
	PRINT_FLAG,
	LAST_PRINT_DATE,
	CANCEL_FLAG,
	TRX_AMT,
	TAX_AMT,
	PRINT_OPER_ID,
	PRINT_DEPT_ID,
	DOCUMENT_TYPE,
	EXT_ATTR,
	COMPANY_CODE,
	PRINT_TYPE_ID,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
        FILE_ID,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       PRINT_REQ_SERIAL_NO,
	BATCH_NO,
	CHANNEL_ID,
	BILL_CYCLE_ID,
	TRANS_TYPE,
	PAYMENT_METHOD,
	INNER_SERIAL_NO,
	SRC_TRANS_DATE,
	SRC_TRANS_OPER_ID,
	SRC_TRANS_DEPT_ID,
	RECEIPT_NO,
	REQUEST_TYPE,
	CUST_ID,
	ACCT_ID,
	MSISDN,
	LANGUAGE_TYPE,
	CREATE_DATE,
	EXT_TRANS_TIME,
	STATUS,
	PRINT_STATUS,
	PRINT_COUNT,
	PRINT_FLAG,
	LAST_PRINT_DATE,
	CANCEL_FLAG,
	TRX_AMT,
	TAX_AMT,
	PRINT_OPER_ID,
	PRINT_DEPT_ID,
	DOCUMENT_TYPE,
	EXT_ATTR,
	COMPANY_CODE,
	PRINT_TYPE_ID,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
        FILE_ID,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_CUST_PRINT_SRC 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;







