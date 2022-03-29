/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_DIC_BANK_INFO_001.sql
  Developer  : Sasipin S. 
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_DIC_BANK_INFO 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_DIC_BANK_INFO 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        BANK_CODE,
	BANK_NAME,
	COMP_CD,
	PARENT_BANK_CODE,
	STATUS,
	STATUS_TIME,
	CREATE_TIME,
	REMARK,
	BANK_NAME_CODE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
        BANK_CODE,
	BANK_NAME,
	COMP_CD,
	PARENT_BANK_CODE,
	STATUS,
	STATUS_TIME,
	CREATE_TIME,
	REMARK,
	BANK_NAME_CODE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_AR_DIC_BANK_INFO 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;

