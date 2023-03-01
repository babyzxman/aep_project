-- ======================================================================================================================
-- Script Name    : Transform_OLAP_USAGE_USAGE_MAST_CELL_SITE_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTO.DWR_MAST_CELL_SITE
-- Target table   : DTPVTA.MAST_CELL_SITE
--
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Naruebej
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 14-10-2022   Naruebej                Create Version 1.0
--======================================================================================================================

CREATE LOCAL TEMP TABLE TMP_MAST_CELL_SITE
ON COMMIT PRESERVE ROWS AS 
(
 SELECT lpad(btrim((PLMN)::varchar), 5, '0'::varchar(1)) || 
        lpad(btrim((LAC)::varchar), 5, '0'::varchar(1)) || 
        lpad(btrim((CI)::varchar), 5, '0'::varchar(1)) AS xCELL_ID,
        SITE_ID,
        LAC,
        CI,
        SECTOR_NO,
        SITE_NAME_TH,
        SITE_NAME_EN,
        TUMBON_ID,
        TUMBON_EN,
        TUMBON_TH,
        AMPHUR_ID,
        AMPHUR_EN,
        AMPHUR_TH,
        PROVINCE_ID,
        PROVINCE_EN,
        PROVINCE_TH,
        REGION_EN,
        PCN_CODE,
        DIRECTION,
        MSC,
        NO_OF_TRX,
        STATUS,
        SERVICE_LOC,
        LATITUDE,
        LONGITUDE,
        ONROAD_FLAG,
        ADDRESS_TH,
        lpad(btrim((LAC)::varchar), 11, '0'::varchar(1)) AS BILL_LAC,
        'ERICSSON'::varchar(8) AS SWITCH_TYPE,
        'CBS' SRC_TYPE,
        BUSINESS_DATE AS REC_START_DT
 FROM ${DB_BASE}.DWR_NW_MAST_CELL_SITE MAST  
 WHERE CI IS NOT NULL
 AND LAC IS NOT NULL
 AND BUSINESS_DATE = '${DATA_DATE}'::DATE
 LIMIT 1 OVER (PARTITION BY xCELL_ID ORDER BY BUSINESS_DATE DESC)
);


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
CELL_ID,
SITE_ID,
LAC,
CI,
SECTOR_NO,
SITE_NAME_EN,
SITE_NAME_TH,
TUMBON_CD,
TUMBON_EN,
TUMBON_TH,
AMPHUR_CD,
AMPHUR_EN,
AMPHUR_TH,
PROVINCE_CD,
PROVINCE_EN,
PROVINCE_TH,
REGION_EN,
PCN_CODE,
MSC,
STATUS,
SERVICE_LOC,
ADDRESS_TH,
BILL_LAC,
SWITCH_TYPE,
SRC_TYPE,
ONROAD_FLAG,
LATITUDE,
LONGITUDE,
REC_START_DT,
BUSINESS_DATE
)
SELECT xCELL_ID,
	SITE_ID,
	LAC,
	CI,
	SECTOR_NO,
	SITE_NAME_EN,
	SITE_NAME_TH,
	TUMBON_ID,
	TUMBON_EN,
	TUMBON_TH,
	AMPHUR_ID,
	AMPHUR_EN,
	AMPHUR_TH,
	PROVINCE_ID,
	PROVINCE_EN,
	PROVINCE_TH,
	REGION_EN,
	PCN_CODE,
	MSC,
	STATUS,
	SERVICE_LOC,
	ADDRESS_TH,
	BILL_LAC,
	SWITCH_TYPE,
	SRC_TYPE,
	ONROAD_FLAG,
	LATITUDE,
	LONGITUDE,
	REC_START_DT,
	'${DATA_DATE}'::DATE BUSINESS_DATE
FROM TMP_MAST_CELL_SITE
;
