	-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_MAPP_BRAND_MODEL_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTO.DIM_DIM_DEVICE_CAPABILITIES
-- Target table   : DTPVTA.MAPP_BRAND_MODEL
--                
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 22-01-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 
       IMEI_RNG
      ,BRAND_MODEL_NM
      ,MODEL_NM
      ,BRAND_NM
      ,BUSINESS_DATE
)
SELECT TAC AS IMEI_RNG
      ,UPPER(TRIM(DEVICE_MAKE)) || ' ' ||UPPER(TRIM(DEVICE_MODEL)) AS BRAND_MODEL_NM
      ,UPPER(TRIM(DEVICE_MODEL)) AS MODEL_NM
      ,UPPER(TRIM(DEVICE_MAKE)) AS BRAND_NM
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM  ${DB_ODS}.DIM_DIM_DEVICE_CAPABILITIES
WHERE FILE_DATE = DATE '${DATE_DATE}';

