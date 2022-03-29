/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_MAST_USSD_001.sql
  Developer  : Sasipin S.
  Create date: 17-JUL-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_MAST_USSD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_MAST_USSD
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	USSD_CODE,
	USSD_SUB_CODE,
	USSD_DESC,
	USSD_SUB_DESC,
	BLPD_GRUP_DESC,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
	USSD_CODE,
	USSD_SUB_CODE,
	USSD_DESC,
	USSD_SUB_DESC,
	BLPD_GRUP_DESC,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_USSD_USSD
WHERE FILE_DATE = '${DATE_DATE}'::date ;
