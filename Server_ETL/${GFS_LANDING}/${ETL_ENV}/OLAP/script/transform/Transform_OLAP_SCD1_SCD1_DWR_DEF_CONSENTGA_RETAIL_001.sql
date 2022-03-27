-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SCD1_SCD1_DWR_DEF_CONSENTGA_RETAIL_001.sql
-- Project        : OLAP - SALES
-- Area           : SALES
-- Source table   : DTPVTO.DIM_DEF_MAP_PARTNER_LOCN
-- Target table   : DTPVTB.DWR_DEF_CONSENTGA_RETAIL
-- Author         : Sasipin S. 
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
-- 05/10-2021 : ME10 : Add ID_NUMB
--======================================================================================================================

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	RTR_CD,
	MSISDN,
	MNTH_ID,
        ID_NUMB,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT  DISTINCT
	RTR_CD,
	MSISDN,
	MNTH_ID,
        ID_NUMB,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_DEF_CONSENTGA_RETAIL 
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

