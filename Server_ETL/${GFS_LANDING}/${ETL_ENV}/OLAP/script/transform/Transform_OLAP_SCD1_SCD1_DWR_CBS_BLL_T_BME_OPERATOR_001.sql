/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_BLL_T_BME_OPERATOR_001.sql
  Developer  : Sasipin S. 
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_BLL_T_BME_OPERATOR 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_BLL_T_BME_OPERATOR 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        OPERID,
	COMP_CD,
	NAME,
	CREATEOPERID,
	CREATEDATE,
	UPDATEOPERID,
	UPDATEDATE,
	EFFECTIVETIME,
	EXPIREDTIME,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       OPERID,
	COMP_CD,
	NAME,
	CREATEOPERID,
	CREATEDATE,
	UPDATEOPERID,
	UPDATEDATE,
	EFFECTIVETIME,
	EXPIREDTIME,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_BLL_T_BME_OPERATOR 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;






