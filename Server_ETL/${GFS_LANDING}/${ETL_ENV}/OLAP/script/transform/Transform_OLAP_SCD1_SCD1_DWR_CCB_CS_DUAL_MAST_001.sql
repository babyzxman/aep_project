/*******************************************************************************
  Script     : Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_DUAL_MAST_001.sql
  Developer  : Nut
  Create date: 09-AUG-2020
  Description:
*******************************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_DUAL_MAST 
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_DUAL_MAST 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        CUST_NUMB,
	SUBR_NUMB,
	SCND_CUST_NUMB,
	SCND_TITL,
	SCND_FRST_NAME,
	SCND_LAST_NAME,
	SCND_LANG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       CUST_NUMB,
	SUBR_NUMB,
	SCND_CUST_NUMB,
	SCND_TITL,
	SCND_FRST_NAME,
	SCND_LAST_NAME,
	SCND_LANG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CCB_CS_DUAL_MAST 
WHERE FILE_DATE = '${DATE_DATE}'::date ;


