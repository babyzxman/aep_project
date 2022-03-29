-- ======================================================================================================================
-- Script Name    : Transform_OLAP_BILLING_DWR_ER_PMNT_CHNL_001.sql
-- Project        : OLAP - BILLING
-- Area           : BILLING
-- Source table   : DTPVTO.DIM_ER_PMNT_CHNL
-- Target table   : DTPVTB.DWR_ER_PMNT_CHNL
-- Author         : Naruebej H.
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
--======================================================================================================================

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	APPL_CODE,
	PYMT_CHNL,
	PMNT_CHNL_ID,
	CHNL_DESC,
	CHNL_DESC_THAI,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	APPL_CODE,
	PYMT_CHNL,
	'ERF_PAY_'||APPL_CODE||'_'||PYMT_CHNL AS PMNT_CHNL_ID,
	CHNL_DESC,
	CHNL_DESC_THAI,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_ER_PMNT_CHNL
WHERE FILE_DATE = '${DATE_DATE}'::date;

