--*******************************************************************************
--   Script         : Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_INVOICE_001.sql
--   Developer      : Nattpon Boonpetch
--   SA             : Gun Thep-injai
--   Create date    : 2020-08-09
--   Description    : Transaction Pospaid payment
--  
--   ------------------------------------------------------------------------------
--   DEPENDENTCY :
--     ${DB_BASE}   = DTPVTB
--     ${DB_STAGE}  = DTPVTT
--     ${DB_COMMON} = DTPVTC
--     ${DB_ODS}    = DTPVTO
--   ------------------------------------------------------------------------------
--    Version   Changed By            Dated            Descriptions
--    1.0       Sasipin S.          2020-08-25       Initail Version
--   
-- *******************************************************************************
--TRUNCATE => DWR_CBS_AR_INVOICE  
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_INVOICE 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       INVOICE_ID,
	COMP_CD,
	INVOICE_NO,
	PARENT_INVOICE_ID,
	TRANS_TYPE,
	CHANNEL_ID,
	ACCT_ID,
	PRI_IDENTITY,
	INVOICE_AMT,
	OPEN_AMT,
	INVOICE_DATE,
	DUE_DATE,
	INVOICE_STATUS,
	BILL_CYCLE_ID,
	TRANS_ID,
	TAX_AMT,
	DISPUTE_AMT,
	DISPUTE_TAX_AMT,
	PENDING_CR_AMT,
	AOD_STATUS,
	CLOSE_DATE,
	REASON_CODE,
	REMARK,
	OPER_ID,
	DEPT_ID,
	LAST_UPDATE_DATE,
	ENTRY_DATE,
	OPEN_TAX_AMT,
	INVOICE_TYPE,
	EXT_PROPERTY,
	WHTINVOICEFLAG,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       INVOICE_ID,
	COMP_CD,
	INVOICE_NO,
	PARENT_INVOICE_ID,
	TRANS_TYPE,
	CHANNEL_ID,
	ACCT_ID,
	PRI_IDENTITY,
	INVOICE_AMT,
	OPEN_AMT,
	INVOICE_DATE,
	DUE_DATE,
	INVOICE_STATUS,
	BILL_CYCLE_ID,
	TRANS_ID,
	TAX_AMT,
	DISPUTE_AMT,
	DISPUTE_TAX_AMT,
	PENDING_CR_AMT,
	AOD_STATUS,
	CLOSE_DATE,
	REASON_CODE,
	REMARK,
	OPER_ID,
	DEPT_ID,
	LAST_UPDATE_DATE,
	ENTRY_DATE,
	OPEN_TAX_AMT,
	INVOICE_TYPE,
	EXT_PROPERTY,
	WHTINVOICEFLAG,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_AR_INVOICE 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





