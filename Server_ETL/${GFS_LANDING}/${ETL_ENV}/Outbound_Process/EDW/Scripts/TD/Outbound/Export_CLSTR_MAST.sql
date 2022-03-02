/*------------------------------------------------------------------------------
-- Script Name    : Export_CLSTR_MAST.sql
-- Description    : 
-- Script Author  : Nattawut K.
-- Created Date   : 2021-05-13
------------------------------------------------------------------------------*/

SELECT COALESCE(CAST(PP_CLSTR_CD AS VARCHAR(255)),''),
       COALESCE(CAST(PP_CLSTR_NM AS VARCHAR(255)),''),
       COALESCE(CAST(PP_REGION_EN AS VARCHAR(255)),''),
       COALESCE(CAST(PROVINCE_CD AS VARCHAR(255)),''),
       COALESCE(CAST(PROVINCE_EN AS VARCHAR(255)),''),
       COALESCE(CAST(PROVINCE_TH AS VARCHAR(255)),''),
       COALESCE(CAST(AMPHUR_CD AS VARCHAR(255)),''),
       COALESCE(CAST(AMPHUR_EN AS VARCHAR(255)),''),
       COALESCE(CAST(AMPHUR_TH AS VARCHAR(255)),''),
       COALESCE(CAST(TUMBON_CD AS VARCHAR(255)),''),
       COALESCE(CAST(TUMBON_EN AS VARCHAR(255)),''),
       COALESCE(CAST(TUMBON_TH AS VARCHAR(255)),''),
	   COALESCE(CAST(PO_CLSTR_CD AS VARCHAR(255)),''),
       COALESCE(CAST(PO_CLSTR_NM AS VARCHAR(255)),''),
       COALESCE(CAST(PO_REGION_EN AS VARCHAR(255)),''),
       COALESCE(CAST(PP_ZONE_EN AS VARCHAR(255)),''),
       COALESCE(CAST(PO_ZONE_EN AS VARCHAR(255)),'')
FROM ${TGTVDB}.CLSTR_MAST;
