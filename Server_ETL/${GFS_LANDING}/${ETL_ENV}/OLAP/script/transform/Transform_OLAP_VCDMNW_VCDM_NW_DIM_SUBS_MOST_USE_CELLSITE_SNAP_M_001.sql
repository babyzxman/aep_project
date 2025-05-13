-- ======================================================================================================================
-- Script Name    : Transform_OLAP_VCDMNW_VCDM_NW_DIM_SUBS_MOST_USE_CELLSITE_SNAP_M_001.sql
-- Project        :
-- Area           : VCDM
-- Source table   : EDWOACS.AGG_MOST_USE_CELLSITE_30D
-- Target table   : ${DB_TRG}.AGG_MOST_USE_CELLSITE_SNAP_M
--  DATABASE VARIABLES AND SUBSTITUTE VALUES
--     ${DB_TRG}      =  EDWACS
--     ${DB_COMMON}   =  EDWACS
--  
-- Author         :    Krailas S.
-- Change History :
-- Change Date  Changed By                  Change Description
-- -----------  ------------------------------------------------------------------------------------------------------
-- 01-09-2024   Krailas S.                  Create Version 1.0 for CSITE_MTH
-- 2025-03-24   Naruebej H.                 Add 3 columns: ROOT_PROD_KEY, ROOT_IND and SUBS_IND
-- =====================================================================================================================

SELECT DROP_PARTITION('${DB_AGG}.NW_DIM_SUBS_MOST_USE_CELLSITE_SNAP_M','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE,TRUE);

Insert into ${DB_AGG}.NW_DIM_SUBS_MOST_USE_CELLSITE_SNAP_M(
CUSTOMER_OWNER
,KEY_MTH
,KEY_DAY
,ROOT_PROD_KEY
,PROD_KEY
,ROOT_IND
,SUBS_IND
,MOST_USE_CELL_ID
,MOST_USE_CELL_NM
,MOST_USE_STD_SITE_NM
,MOST_USE_STD_SITE_REF
,CCAATT_CD
,PROVINCE_NM
,AMPHUR_NM
,TUMBON_NM
,SRC_LOADDATE_TIME
,LOADDATE_TIME
)
select 
CUSTOMER_OWNER
,KEY_MTH
,KEY_DAY
,ROOT_PROD_KEY
,PROD_KEY
,ROOT_IND
,SUBS_IND
,MOST_USE_CELL_ID
,MOST_USE_CELL_NM
,MOST_USE_STD_SITE_NM
,MOST_USE_STD_SITE_REF
,CCAATT_CD
,PROVINCE_NM
,AMPHUR_NM
,TUMBON_NM
,SRC_LOADDATE_TIME
,LOADDATE_TIME
from  ${DB_AGG}.NW_DIM_SUBS_MOST_USE_CELLSITE_30D
where KEY_DAY = '${DATE_DATE}'::DATE
;
