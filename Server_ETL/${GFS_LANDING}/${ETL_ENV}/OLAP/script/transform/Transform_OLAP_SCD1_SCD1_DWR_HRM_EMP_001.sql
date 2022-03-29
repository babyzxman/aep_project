/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_HRM_EMP_001.sql
  Developer  : Sasipin S. 
  Create date: 01-SEP-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_HRM_EMP 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_HRM_EMP 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	EMP_CODE,
	TITL_NAME,
	EMP_NAME,
	POSITION,
	DEPARTMENT,
	DIVISION,
	SECTION,
	SUBR_NUMB,
	LAST_CHNG_DTTM,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
        EMP_CODE,
	TITL_NAME,
	EMP_NAME,
	POSITION,
	DEPARTMENT,
	DIVISION,
	SECTION,
	SUBR_NUMB,
	LAST_CHNG_DTTM,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	--,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_HRM_EMP
WHERE FILE_DATE = '${DATE_DATE}'::date ;






