/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_SAP_PAYMENT_CASHFLOW_001.sql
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
 --TRUNCATE => DWR_SAP_PAYMENT_CASHFLOW
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_SAP_PAYMENT_CASHFLOW 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	COMPANY_CODE,
	PAYMENT_DOC,
	DOCUMENT_TYPE,
	PAYMENT_AMOUNT,
	PAYMENT_GL,
	PAYMENT_DATE,
	PAYMENT_PERIOD,
	PAYMENT_YEAR,
	TRADING_PARTNER,
	PAYMENT_TYPE,
	INVOICE_DOC,
	SHORT_TEXT,
	AMOUNT_IN_DOCUMENT,
	DOCUMENT_CURRENCY,
	REAL_GL,
	INV_AMOUNT_PAID,
	VAT_AMOUNT,
	WHT_AMOUNT,
	NET_PAID,
	PAYMENT_FOR,
	FUND_CENTER,
	FUND_CODE,
	COMMITMENT_ITEMS,
	GL_ACCOUNT,
	PO_NUMBER,
	PO_AMOUNT,
	DOWN_PAYMENT,
	GR_AMOUNT,
	PO_OUTSTANDING,
	PO_CURRENCY,
	BUDGET_TYPE,
	VENDOR_CODE,
	VENDOR_NAME,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	COMPANY_CODE,
	PAYMENT_DOC,
	DOCUMENT_TYPE,
	PAYMENT_AMOUNT,
	PAYMENT_GL,
	PAYMENT_DATE,
	PAYMENT_PERIOD,
	PAYMENT_YEAR,
	TRADING_PARTNER,
	PAYMENT_TYPE,
	INVOICE_DOC,
	SHORT_TEXT,
	AMOUNT_IN_DOCUMENT,
	DOCUMENT_CURRENCY,
	REAL_GL,
	INV_AMOUNT_PAID,
	VAT_AMOUNT,
	WHT_AMOUNT,
	NET_PAID,
	PAYMENT_FOR,
	FUND_CENTER,
	FUND_CODE,
	COMMITMENT_ITEMS,
	GL_ACCOUNT,
	PO_NUMBER,
	PO_AMOUNT,
	DOWN_PAYMENT,
	GR_AMOUNT,
	PO_OUTSTANDING,
	PO_CURRENCY,
	BUDGET_TYPE,
	VENDOR_CODE,
	VENDOR_NAME,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_SAP_PAYMENT_CASHFLOW
WHERE FILE_DATE = '${DATE_DATE}'::date ;

