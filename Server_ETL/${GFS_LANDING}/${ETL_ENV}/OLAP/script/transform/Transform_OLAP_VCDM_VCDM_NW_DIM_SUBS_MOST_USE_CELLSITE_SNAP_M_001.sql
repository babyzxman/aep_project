-- ======================================================================================================================
-- Script Name    : Transform_OLAP_VCDM_VCDM_AGG_MOST_USE_CELLSITE_MTH_001.sql
-- Project        :
-- Area           : VCDM
-- Source table   : EDWOACS.AGG_MOST_USE_CELLSITE_30D
-- Target table   : ${DB_TRG}.AGG_MOST_USE_CELLSITE_SNAP_M
--  DATABASE VARIABLES AND SUBSTITUTE VALUES
--     ${DB_TRG}      =  EDWACS
--     ${DB_COMMON}   =  EDWACS
--  
-- Author         : Watcharin KO.
-- Change History :
-- Change Date  Changed By                  Change Description
-- -----------  ------------------------------------------------------------------------------------------------------
-- 01-09-2024   Krailas S.                  Create Version 1.0 for CSITE_MTH
-- =====================================================================================================================

Insert into ${DB_STAGE}.${RTG_TABLE_NAME}(
CUSTOMER_OWNER
,KEY_MTH
,KEY_DAY
,PROD_KEY
,MOST_USE_CELL_ID
,MOST_USE_CELL_NM
,MOST_USE_STD_SITE_NM
,MOST_USE_STD_SITE_REF
,CCAATT_CD
,PROVINCE_NM
,AMPHUR_NM
,TUMBON_NM
,LOADDATE_TIME
)
select 
CUSTOMER_OWNER
,KEY_MTH
,KEY_DAY
,PROD_KEY
,MOST_USE_CELL_ID
,MOST_USE_CELL_NM
,MOST_USE_STD_SITE_NM
,MOST_USE_STD_SITE_REF
,CCAATT_CD
,PROVINCE_NM
,AMPHUR_NM
,TUMBON_NM
,LOADDATE_TIME
from  EDWACS.AGG_MOST_USE_CELLSITE_SNAP_30D
where KEY_DAY = '${DATE_DATE}'::DATE;