-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SCD1_SCD1_DWR_DEF_MAP_PARTNER_LOCN_001.sql
-- Project        : OLAP - SALES
-- Area           : SALES
-- Source table   : DTPVTO.DIM_DEF_MAP_PARTNER_LOCN
-- Target table   : DTPVTB.DWR_DEF_MAP_PARTNER_LOCN
-- Author         : Sasipin S. 
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
--======================================================================================================================

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	PRTNR_ID,
	PRTNR_NM,
	LOCN_CD,
	CHNL_TYPE_NM,
	DLR_CD,
	ZONE_NM,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	PRTNR_ID,
        PRTNR_NM,
        LOCN_CD,
        CHNL_TYPE_NM,
        DLR_CD,
        ZONE_NM,
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_DEF_MAP_PARTNER_LOCN
WHERE FILE_DATE = '${DATE_DATE}'::date;

