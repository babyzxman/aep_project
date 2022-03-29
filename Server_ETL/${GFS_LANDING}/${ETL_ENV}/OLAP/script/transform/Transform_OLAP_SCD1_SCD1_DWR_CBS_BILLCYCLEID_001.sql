/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CBS_BILLCYCLEID_001.sql
  Developer  : Sasipin S.
  Create date: 17-JUL-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_BILLCYCLEID
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_BILLCYCLEID
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       BILL_CYCLE_ID,
	COMP_CD,
	BILL_CYCLE_MONTH,
	BILL_CYCLE_TYPE,
	OPEN_DATE,
	END_DT,
	NEXT_BILL_CYCLE_ID,
	DUE_DATE,
	EFFECTIVE,
	BILL_RUN_DATE,
	STATUS,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       BILL_CYCLE_ID,
	COMP_CD,
	BILL_CYCLE_MONTH,
	BILL_CYCLE_TYPE,
	OPEN_DATE,
	END_DT,
	NEXT_BILL_CYCLE_ID,
	DUE_DATE,
	EFFECTIVE,
	BILL_RUN_DATE,
	STATUS,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_BILLCYCLEID 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;
