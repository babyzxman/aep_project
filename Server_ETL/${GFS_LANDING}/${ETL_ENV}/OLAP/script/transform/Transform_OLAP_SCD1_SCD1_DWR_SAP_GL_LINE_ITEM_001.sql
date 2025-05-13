/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_SAP_GL_LINE_ITEM_001.sql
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
#  1.0  Phuwasit C.           	 27-04-2025    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_SAP_GL_LINE_ITEM
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_SAP_GL_LINE_ITEM 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	COMPANY_CODE,
	ACCOUNTING_DOCUMENT_NUMBER,
	FISCAL_YEAR,
	DOCUMENT_TYPE,
	DOCUMENT_DATE_IN_DOCUMENT,
	POSTING_DATE_IN_THE_DOCUMENT,
	ENTER_DATE,
	FISCAL_PERIOD,
	REVERSE_DOCUMENT_NUMBER,
	LINE_ITEM_NO,
	GL,
	COST_CENTER,
	FUNDS_CENTER,
	FUND,
	IDENTIFICATION_OF_LINE_ITEM,
	ACCOUNT_TYPE,
	DR_CR_INDICATOR,
	POSTING_KEY,
	AMOUNT_IN_LOCAL_CURRENCY,
	ASSIGNMENT,
	VENDOR_CODE,
	PO_NO,
	PAYMENT_METHOD,
	PAYMENT_TERM,
	BLOCK_FOR_PAYMENT,
	TRADING_PARTNER,
	CLEARING_DATE,
	DOCUMENT_TYPE_GROUP,
	MATERIAL_CODE,
	DOCUMENT_CURRENCY,
	AMOUNT_IN_DOCUMENT_CURRENCY,
	USER_NAME,
	HEADER_TEXT,
	LINE_ITEM_TEXT,
	REFERENCE_DOC,
	REFERENCE_KEY,
	TAX_BASE_AMNT_IN_LOCAL_CURR,
	CUSTOMER_CODE,
	BASELINE_DATE,
	CLEARING_DOC,
	CLEARING_ENTRY_DATE,
	PO_ITEM,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	COMPANY_CODE,
	ACCOUNTING_DOCUMENT_NUMBER,
	FISCAL_YEAR,
	DOCUMENT_TYPE,
	DOCUMENT_DATE_IN_DOCUMENT,
	POSTING_DATE_IN_THE_DOCUMENT,
	ENTER_DATE,
	FISCAL_PERIOD,
	REVERSE_DOCUMENT_NUMBER,
	LINE_ITEM_NO,
	GL,
	COST_CENTER,
	FUNDS_CENTER,
	FUND,
	IDENTIFICATION_OF_LINE_ITEM,
	ACCOUNT_TYPE,
	DR_CR_INDICATOR,
	POSTING_KEY,
	AMOUNT_IN_LOCAL_CURRENCY,
	ASSIGNMENT,
	VENDOR_CODE,
	PO_NO,
	PAYMENT_METHOD,
	PAYMENT_TERM,
	BLOCK_FOR_PAYMENT,
	TRADING_PARTNER,
	CLEARING_DATE,
	DOCUMENT_TYPE_GROUP,
	MATERIAL_CODE,
	DOCUMENT_CURRENCY,
	AMOUNT_IN_DOCUMENT_CURRENCY,
	USER_NAME,
	HEADER_TEXT,
	LINE_ITEM_TEXT,
	REFERENCE_DOC,
	REFERENCE_KEY,
	TAX_BASE_AMNT_IN_LOCAL_CURR,
	CUSTOMER_CODE,
	BASELINE_DATE,
	CLEARING_DOC,
	CLEARING_ENTRY_DATE,
	PO_ITEM,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_SAP_GL_LINE_ITEM
WHERE FILE_DATE = '${DATE_DATE}'::date ;

