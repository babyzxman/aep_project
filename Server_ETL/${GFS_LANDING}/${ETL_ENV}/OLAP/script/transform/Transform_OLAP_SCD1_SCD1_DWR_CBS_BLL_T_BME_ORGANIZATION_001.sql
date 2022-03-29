/*******************************************************************************
  Script     : Transform_OLAP_SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION_001.sql
  Developer  : Sasipin S.
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_BLL_T_BME_ORGANIZATION 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_BLL_T_BME_ORGANIZATION 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        ORGID,
	COMP_CD,
	ORGDESC,
	ORGNAME,
	CREATEOPERID,
	CREATEDATE,
	UPDATEOPERID,
	UPDATEDATE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       ORGID,
	COMP_CD,
	ORGDESC,
	ORGNAME,
	CREATEOPERID,
	CREATEDATE,
	UPDATEOPERID,
	UPDATEDATE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_BLL_T_BME_ORGANIZATION 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





