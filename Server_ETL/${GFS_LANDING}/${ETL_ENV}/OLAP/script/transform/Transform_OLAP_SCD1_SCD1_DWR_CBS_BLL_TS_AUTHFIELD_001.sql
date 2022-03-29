-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SCD1_SCD1_DWR_CBS_BLL_TS_AUTHFIELD_001.sql
-- Project        : OLAP - BILLING
-- Area           : BILLING
-- Source table   : DTPVTO.DWR_CBS_BLL_TS_AUTHFIELD
-- Target table   : DTPVTB.DWR_CBS_BLL_TS_AUTHFIELD
-- Author         : Naruebej H.
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
--======================================================================================================================

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_BLL_TS_AUTHFIELD 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_BLL_TS_AUTHFIELD 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
       TABLENAME,
	TABLEKEY,
	FIELDNAME,
	COMP_CD,
	FIELDVALUE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       TABLENAME,
	TABLEKEY,
	FIELDNAME,
	COMP_CD,
	FIELDVALUE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_BLL_TS_AUTHFIELD 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;

