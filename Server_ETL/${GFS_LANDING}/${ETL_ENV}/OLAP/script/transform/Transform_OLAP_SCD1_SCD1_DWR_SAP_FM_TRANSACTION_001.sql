/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_SAP_FM_TRANSACTION_001.sql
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
 --TRUNCATE => DWR_SAP_FM_TRANSACTION
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_SAP_FM_TRANSACTION 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	REF_DOCUMENT_NO,
	VALUE_TYPE,
	AMOUNT_TYPE,
	FM_POSTING_DATE,
	POSTING_DATE,
	REFERENCE_ITEM,
	FUND,
	FUND_CENTER,
	COMMITMENT_ITEM,
	AMOUNT_IN_LOCAL_CURRENCY,
	TEXT,
	COMPANY_CODE,
	POSTING_DAY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	REF_DOCUMENT_NO,
	VALUE_TYPE,
	AMOUNT_TYPE,
	FM_POSTING_DATE,
	POSTING_DATE,
	REFERENCE_ITEM,
	FUND,
	FUND_CENTER,
	COMMITMENT_ITEM,
	AMOUNT_IN_LOCAL_CURRENCY,
	TEXT,
	COMPANY_CODE,
	POSTING_DAY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_SAP_FM_TRANSACTION 
WHERE FILE_DATE = '${DATE_DATE}'::date ;

