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
 --TRUNCATE => DWR_CBS_AR_CUST_EVC_PRINT_SRC
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_CUST_EVC_PRINT_SRC 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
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
	SRC_FLAG,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT
	*
FROM
(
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
		COALESCE('{"BANK_CODE":"'||TRIM(DWO_ER_AR_CUST_EVC_PRINT_SRC.BANK_CODE)||'",' ,'{"BANK_CODE":"",')
  ||COALESCE('"RETAILER_TAXID":"'||TRIM(DWO_ER_AR_CUST_EVC_PRINT_SRC.RETAILER_TAXID)||'",'  ,'"RETAILER_TAXID":"",')
  ||COALESCE('"LOCATION":"'||TRIM(DWO_ER_AR_CUST_EVC_PRINT_SRC.LOCATION)||'",'  ,'"LOCATION":"",')
  ||COALESCE('"ORIGINAL_RECEIPT_NO":"'||TRIM(DWO_ER_AR_CUST_EVC_PRINT_SRC.ORIGINAL_RECEIPT_NO)||'",'  ,'"ORIGINAL_RECEIPT_NO":"",')
  ||COALESCE('"RETAILER_NAME":"'||TRIM(DWO_ER_AR_CUST_EVC_PRINT_SRC.RETAILER_NAME)||'"}','"RETAILER_NAME":""}') AS EXT_ATTR
		,
		COMPANY_CODE,
		PRINT_TYPE_ID,
		'20'  AS COMP_CD,
		'E-REFILL' AS SRC_FLAG,
		FILE_NAME,
		FILE_DATE,
		'${DATE_DATE}'::DATE AS BUSINESS_DATE
	FROM ${DB_ODS}.DWO_ER_AR_CUST_EVC_PRINT_SRC
	WHERE SUBSTRING(RECEIPT_NO FROM  1 FOR  3 ) NOT IN ('REN' ,'REV','CNN','CNV')
	AND FILE_DATE = '${NEXT_DATE_DATE}'::date 

		UNION ALL 
		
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
		'CBS' AS SRC_FLAG,
		FILE_NAME,
		FILE_DATE,
		'${DATE_DATE}'::DATE AS BUSINESS_DATE
	FROM ${DB_ODS}.DWO_CBS_AR_CUST_EVC_PRINT_SRC
	WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date 
) AS MAIN

















































