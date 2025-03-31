/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_PREP_CAMPAIGN_CODE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_DIM_PREP_CAMPAIGN_CODE
#  Developer       :  Wachirawit C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_DIM_PREP_CAMPAIGN_CODE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wachirawit C.          2025-03-21     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
DROP TABLE IF EXISTS EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE;
CREATE TABLE EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE(
  CAMPAIGN_CODE VARCHAR(50), 
  CAMPAIGN_NAME VARCHAR(100), 
  GROUP_CAMPAIGN VARCHAR(50), 
  IND_BUNDLE VARCHAR(10), 
  LIST_PRIORITY NUMERIC(3,0), 
  GROUP_CAMPAIGN_SKU VARCHAR(100), 
  GP_BU_CAMPAIGN_SKU VARCHAR(50), 
  BASENAME VARCHAR(256),
  VC_LOAD_DT TIMESTAMP, 
 	 VC_DATA_DT INT, 
 	 SOURCE VARCHAR(10)) 
PARTITION BY (VC_DATA_DT)
;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE;
INSERT INTO EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE
(
  CAMPAIGN_CODE,
  CAMPAIGN_NAME,
  GROUP_CAMPAIGN,
  IND_BUNDLE,
  LIST_PRIORITY,
  GROUP_CAMPAIGN_SKU,
  GP_BU_CAMPAIGN_SKU,
  BASENAME,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  CAMPAIGN_CODE,
  CAMPAIGN_NAME,
  GROUP_CAMPAIGN,
  IND_BUNDLE,
  LIST_PRIORITY,
  GROUP_CAMPAIGN_SKU,
  GP_BU_CAMPAIGN_SKU,
  BASENAME,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_PREP_CAMPAIGN_CODE ;

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_PREP_CAMPAIGN_CODE;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_PREP_CAMPAIGN_CODE'
);

COMMIT;

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_DIM_PREP_CAMPAIGN_CODE;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_DIM_PREP_CAMPAIGN_CODE;
