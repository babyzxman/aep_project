/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TVS_PROMOTION_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_DIM_TVS_PROMOTION
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_DIM_TVS_PROMOTION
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
DROP TABLE IF EXISTS EDMTMP.TRU_DIM_TVS_PROMOTION;
CREATE TABLE EDMTMP.TRU_DIM_TVS_PROMOTION(
  TVS_PACK_CODE VARCHAR(10), 
  BUNDLE_ID VARCHAR(15), 
  PACK_ID VARCHAR(15), 
  GROUP_PACKAGE_SALE VARCHAR(50), 
  TYPE_BUNDLE VARCHAR(30), 
  GROUP_PRODUCT VARCHAR(30), 
  GROUP_TIER VARCHAR(30), 
  GROUP_MAIN_PACK VARCHAR(40), 
  RC_RATE_VAT FLOAT, 
  RC_RATE FLOAT, 
  BASENAME VARCHAR(256), 
  VC_LOAD_DT TIMESTAMP, 
 VC_DATA_DT INT, 
 SOURCE VARCHAR(10))
PARTITION BY (VC_DATA_DT)
;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE EDMTMP.TRU_DIM_TVS_PROMOTION;
INSERT INTO EDMTMP.TRU_DIM_TVS_PROMOTION
(
  TVS_PACK_CODE,
  BUNDLE_ID,
  PACK_ID,
  GROUP_PACKAGE_SALE,
  TYPE_BUNDLE,
  GROUP_PRODUCT,
  GROUP_TIER,
  GROUP_MAIN_PACK,
  RC_RATE_VAT,
  RC_RATE,
  BASENAME,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  TVS_PACK_CODE,
  BUNDLE_ID,
  PACK_ID,
  GROUP_PACKAGE_SALE,
  TYPE_BUNDLE,
  GROUP_PRODUCT,
  GROUP_TIER,
  GROUP_MAIN_PACK,
  RC_RATE_VAT,
  RC_RATE,
  BASENAME,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TVS_PROMOTION ;

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TVS_PROMOTION;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_DIM_TVS_PROMOTION'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TVS_PROMOTION'
);

COMMIT;

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_DIM_TVS_PROMOTION;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_DIM_TVS_PROMOTION;
