/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD_001.sql
  Developer  : Sasipin S, 
  Create date: 25-AUG-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_DIC_PAYMENT_METHOD 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_DIC_PAYMENT_METHOD 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        PAYMENT_METHOD_ID,
	COMP_CD,
	PAYMENT_METHOD_TYPE,
	DESCRIPTION,
	STATUS,
	OPER_ID,
	DEPT_ID,
	ENTRY_DATE,
	STATUS_TIME,
	REMARK,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       PAYMENT_METHOD_ID,
	COMP_CD,
	PAYMENT_METHOD_TYPE,
	DESCRIPTION,
	STATUS,
	OPER_ID,
	DEPT_ID,
	ENTRY_DATE,
	STATUS_TIME,
	REMARK,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_AR_DIC_PAYMENT_METHOD 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





