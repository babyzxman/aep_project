-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SCD1_SCD1_DWR_DEF_TARGET_SUBR_001.sql
-- Project        : OLAP - SALES
-- Area           : SALES
-- Source table   : DTPVTO.DIM_DEF_MAP_PARTNER_LOCN
-- Target table   : DTPVTB.DWR_DEF_TARGET_SUBR
-- Author         : Sasipin S. 
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
--======================================================================================================================

----------delete target 
CREATE LOCAL TEMPORARY TABLE TEMP_DIM_DEF_TARGET_SUBR_0 ON COMMIT PRESERVE ROWS AS
SELECT 
	ID
	,GRUP_CODE 
FROM ${DB_ODS}.DIM_DEF_TARGET_SUBR
WHERE FILE_DATE = '${DATE_DATE}'::DATE
GROUP BY 1,2;

DELETE FROM ${DB_BASE}.DWR_DEF_TARGET_SUBR
WHERE EXISTS (
		SELECT ODS.ID, ODS.GRUP_CODE
		FROM TEMP_DIM_DEF_TARGET_SUBR_0 AS ODS 
		WHERE ${DB_BASE}.DWR_DEF_TARGET_SUBR.ID = ODS.ID
		AND ${DB_BASE}.DWR_DEF_TARGET_SUBR.GRUP_CODE = ODS.GRUP_CODE
		);

-----------insert into staging table

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
        ID
        ,CUST_NUMB
        ,SUBR_NUMB
        ,GRUP_CODE
        ,SBSCRPN_ID
        ,ORIGINAL_FILENAME
        ,FILE_NAME
        ,FILE_DATE
        ,BUSINESS_DATE
)
SELECT DISTINCT
        ODS.ID
        ,ODS.CUST_NUMB
        ,ODS.SUBR_NUMB
        ,ODS.GRUP_CODE
        ,ODS.SBSCRPN_ID
        ,ODS.ORIGINAL_FILENAME
        ,ODS.FILE_NAME
	,ODS.FILE_DATE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_DEF_TARGET_SUBR ODS
WHERE FILE_DATE = '${DATE_DATE}'::DATE;
