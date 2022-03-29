/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_DIC_TRX_TYPE.sql
  Developer  : Sasipin S, 
  Create date: 25-08-2020
  Description:
*******************************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_DIC_TRX_TYPE 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_DIC_TRX_TYPE 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        TRANS_TYPE,
	COMP_CD,
	TRANS_CATG,
	DESCRIPTION,
	REMARK,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       TRANS_TYPE,
	COMP_CD,
	TRANS_CATG,
	DESCRIPTION,
	REMARK,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_AR_DIC_TRX_TYPE 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





