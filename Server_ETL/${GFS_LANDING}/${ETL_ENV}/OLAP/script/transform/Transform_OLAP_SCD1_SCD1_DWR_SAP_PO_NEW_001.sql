/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_SAP_PO_NEW_001.sql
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
 --TRUNCATE => DWR_SAP_PO_NEW
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_SAP_PO_NEW 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	COMPANY_NAME,
	COMPANY_CODE,
	PURCH_ORG,
	PO_CREATE_DATE,
	PLAN_DEL,
	PO_NUMBER,
	ITEM,
	PO_QUANTITY,
	PER,
	NET_PRICE,
	PRICE_PER_UNIT_LIN,
	PO_AMOUNT_LINE_ITEM,
	OVERALL_LIMIT,
	EXPECTED_VALUE,
	ACTUAL_VALUE,
	OUTSTANDING_VALUE,
	OUT_STD_VAL,
	OUTSTD_ADV_PYMNT,
	CASH_PROJECTION_AM,
	SUGGEST,
	QTY_DELIVERED,
	OUTSTAND_DELI_QTY,
	UNI,
	ORDER_TY,
	VENDOR_COD,
	VENDOR_NAME,
	PAYM,
	CURRE,
	FIXED_EXCH,
	VARIABLY_E,
	PUR,
	TRACKING_N,
	PLANT,
	SLOC,
	ACK_PURCHASER,
	FUND_CODE,
	COMMITMENT_ITE,
	ACC_A,
	GL_ACC,
	LAST_GR_NO,
	LAST_GR_DA,
	GR_VALUE,
	LASTIRDATE,
	LASTIRVALUE,
	LASTINVNO,
	COST_CENTER,
	FUND_CENTER,
	REQ_NAME,
	TELEPHONE_NO,
	MAT_GRP,
	PO_OUTS_DAY,
	MAT_NO,
	SHORT_DESC_TEXT,
	HEADERNOTE,
	PROJECT_MANAGER_ID,
	PROJECT_MANAGER_NM,
	FLGCLIENTLEVEL,
	FLGPLANTLEVEL,
	NAME_OF_REQUESTER,
	CREATE_BY,
	PO_LONG_TEXT,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	COMPANY_NAME,
	COMPANY_CODE,
	PURCH_ORG,
	PO_CREATE_DATE,
	PLAN_DEL,
	PO_NUMBER,
	ITEM,
	PO_QUANTITY,
	PER,
	NET_PRICE,
	PRICE_PER_UNIT_LIN,
	PO_AMOUNT_LINE_ITEM,
	OVERALL_LIMIT,
	EXPECTED_VALUE,
	ACTUAL_VALUE,
	OUTSTANDING_VALUE,
	OUT_STD_VAL,
	OUTSTD_ADV_PYMNT,
	CASH_PROJECTION_AM,
	SUGGEST,
	QTY_DELIVERED,
	OUTSTAND_DELI_QTY,
	UNI,
	ORDER_TY,
	VENDOR_COD,
	VENDOR_NAME,
	PAYM,
	CURRE,
	FIXED_EXCH,
	VARIABLY_E,
	PUR,
	TRACKING_N,
	PLANT,
	SLOC,
	ACK_PURCHASER,
	FUND_CODE,
	COMMITMENT_ITE,
	ACC_A,
	GL_ACC,
	LAST_GR_NO,
	LAST_GR_DA,
	GR_VALUE,
	LASTIRDATE,
	LASTIRVALUE,
	LASTINVNO,
	COST_CENTER,
	FUND_CENTER,
	REQ_NAME,
	TELEPHONE_NO,
	MAT_GRP,
	PO_OUTS_DAY,
	MAT_NO,
	SHORT_DESC_TEXT,
	HEADERNOTE,
	PROJECT_MANAGER_ID,
	PROJECT_MANAGER_NM,
	FLGCLIENTLEVEL,
	FLGPLANTLEVEL,
	NAME_OF_REQUESTER,
	CREATE_BY,
	PO_LONG_TEXT,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_SAP_PO_NEW
WHERE FILE_DATE = '${DATE_DATE}'::date ;

