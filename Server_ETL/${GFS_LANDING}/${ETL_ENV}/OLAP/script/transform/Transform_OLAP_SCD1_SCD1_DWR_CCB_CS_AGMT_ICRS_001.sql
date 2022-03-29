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
	REFN_SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	INCP_RESN,
	RNK,
	ACTV_FLAG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	ODS.REFN_SEQN,
        ODS.CUST_NUMB,
        ODS.SUBR_NUMB,
        ODS.INCP_RESN,
        ODS.RNK,
        ODS.ACTV_FLAG,
        ODS.CRTD_DTTM,
        ODS.CRTD_BY,
        ODS.LAST_CHNG_DTTM,
        ODS.LAST_CHNG_BY,
        ODS.SBSCRPN_ID,
        ODS.FILE_NAME,
        ODS.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CCB_CS_AGMT_ICRS AS ODS 

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_AGMT_ICRS AS SCD
	ON ODS.REFN_SEQN = SCD.REFN_SEQN
	AND ODS.CUST_NUMB = SCD.CUST_NUMB 
	AND ODS.SUBR_NUMB = SCD.SUBR_NUMB

WHERE 	ODS.FILE_DATE = '${DATE_DATE}'::date
	AND						--------for new record  
	((	SCD.REFN_SEQN IS NULL 
		OR SCD.CUST_NUMB IS NULL 
		OR SCD.SUBR_NUMB IS NULL )
	OR						--------for finding changed records
	(
        	ODS.INCP_RESN <> SCD.INCP_RESN OR
        	ODS.RNK <> SCD.RNK OR 
        	ODS.ACTV_FLAG <> SCD.ACTV_FLAG OR
        	ODS.CRTD_DTTM <> SCD.CRTD_DTTM OR 
        	ODS.CRTD_BY <> SCD.CRTD_BY OR
        	ODS.LAST_CHNG_DTTM <> SCD.LAST_CHNG_DTTM OR 
        	ODS.LAST_CHNG_BY <> SCD.LAST_CHNG_BY OR
        	ODS.SBSCRPN_ID <> SCD.SBSCRPN_ID
	))
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13;	

