/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_CSAD_001.sql
  Developer  : Sasipin S.
  Create date: 28-08-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_CSAD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_CSAD
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       CUST_NUMB,
	ADDR_TYPE,
	ADR1,
	ADR2,
	CNTY_CODE,
	ADDR_POST_CODE,
	PSCD_SEQN_NUMB,
	ADDR_PCXT,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       CUST_NUMB,
	ADDR_TYPE,
	ADR1,
	ADR2,
	CNTY_CODE,
	ADDR_POST_CODE,
	PSCD_SEQN_NUMB,
	ADDR_PCXT,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CCB_CS_CSAD
WHERE FILE_DATE = '${DATE_DATE}'::date;

