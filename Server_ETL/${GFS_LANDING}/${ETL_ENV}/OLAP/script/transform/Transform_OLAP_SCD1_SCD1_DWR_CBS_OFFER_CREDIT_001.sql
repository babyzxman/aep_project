/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_OFFER_CREDIT.sql
  Developer  : Sasipin S, 
  Create date: 02-SEP-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_OFFER_CREDIT 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_OFFER_CREDIT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        CREDITKEY,
	OFFERORDERKEY,
	ACCOUNTKEY,
	CREDITTYPE,
	APPLYTIME,
	EXPIRETIME,
	CREDITAMOUNT,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT 
	CREDITKEY,
	OFFERORDERKEY,
	ACCOUNTKEY,
	CREDITTYPE,
	APPLYTIME,
	EXPIRETIME,
	CREDITAMOUNT,
	COMP_CD,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_OFFER_CREDIT
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





