/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TOL_PROMOTION_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_DIM_TOL_PROMOTION
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_DIM_TOL_PROMOTION
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.          2025-03-20     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
DROP TABLE IF EXISTS EDMTMP.TRU_DIM_TOL_PROMOTION;
CREATE TABLE EDMTMP.TRU_DIM_TOL_PROMOTION LIKE EDMACS.SL_DIM_TOL_PROMOTION INCLUDING PROJECTIONS;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.TRU_DIM_TOL_PROMOTION
(
  PROMOTION_CODE,
  SERVICE_CODE,
  PROMOTION_DESC,
  SUBS_TYPE,
  CAMPAIGN,
  CAMPAIGN_GROUP,
  BUNDLE,
  PACKAGE_TYPE_CODE,
  PRICE,
  DISCOUNT,
  PERIOD,
  RC_PRICE,
  TOL_REVENUE,
  PRICE_GROUP,
  PROPOSITION,
  TVG_PACKAGE,
  SPEED_DOWNLOAD,
  SPEED_UPLOAD,
  ETL_DATE,
  ETL_CODE,
  PROMO_FEATURE,
  TOL_CVG_RC,
  GROUP_PACK_PRICE,
  GROUP_PACK_SPEED,
  PROJECTS,
  FLAG_FOCUS,
  TOL_RC,
  TVS_SHARE_PRICE,
  TMH_SHARE_PRICE,
  TVS_SERV_FEE,
  TOL_AFT_SHARE,
  TOL_SHARE_OTT,
  TMH_SERV_FEE,
  SPEED_NAME,
  TOL_ADJ_RC,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  PROMOTION_CODE,
  SERVICE_CODE,
  PROMOTION_DESC,
  SUBS_TYPE,
  CAMPAIGN,
  CAMPAIGN_GROUP,
  BUNDLE,
  PACKAGE_TYPE_CODE,
  PRICE,
  DISCOUNT,
  PERIOD,
  RC_PRICE,
  TOL_REVENUE,
  PRICE_GROUP,
  PROPOSITION,
  TVG_PACKAGE,
  SPEED_DOWNLOAD,
  SPEED_UPLOAD,
  ETL_DATE,
  ETL_CODE,
  PROMO_FEATURE,
  TOL_CVG_RC,
  GROUP_PACK_PRICE,
  GROUP_PACK_SPEED,
  PROJECTS,
  FLAG_FOCUS,
  TOL_RC,
  TVS_SHARE_PRICE,
  TMH_SHARE_PRICE,
  TVS_SERV_FEE,
  TOL_AFT_SHARE,
  TOL_SHARE_OTT,
  TMH_SERV_FEE,
  SPEED_NAME,
  TOL_ADJ_RC,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TOL_PROMOTION ;

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TOL_PROMOTION;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_DIM_TOL_PROMOTION'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TOL_PROMOTION'
);

COMMIT;

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_DIM_TOL_PROMOTION;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_DIM_TOL_PROMOTION;
