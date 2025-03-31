/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_PREPAY_CAMPAIGN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_DIM_PREPAY_CAMPAIGN
#  Developer       :  Wachirawit C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_DIM_PREPAY_CAMPAIGN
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
DROP TABLE IF EXISTS EDMTMP.TRU_DIM_PREPAY_CAMPAIGN;
CREATE TABLE EDMTMP.TRU_DIM_PREPAY_CAMPAIGN(
  GROUP_SP_CHANNEL VARCHAR(50), 
  TDS_SPECIAL_CHANNEL VARCHAR(150), 
  PARTNER_CODE VARCHAR(10), 
  CAMPAIGN_CODE VARCHAR(10), 
  PRICEPLAN_CODE VARCHAR(20), 
  BU_CAMPAIGN VARCHAR(200), 
  BEG_TM_KEY_DAY BIGINT, 
  END_TM_KEY_DAY BIGINT, 
  AEC VARCHAR(50), 
  LOAD_DATE TIMESTAMP, 
  FILE_NAME VARCHAR(300), 
  CHECK_KEY VARCHAR(100), 
  FLAG_CHECK VARCHAR(256), 
  VC_LOAD_DT TIMESTAMP, 
 	 VC_DATA_DT INT, 
 	 SOURCE VARCHAR(10)) 
PARTITION BY (VC_DATA_DT)
;


--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE EDMTMP.TRU_DIM_PREPAY_CAMPAIGN;
INSERT INTO EDMTMP.TRU_DIM_PREPAY_CAMPAIGN
(
  GROUP_SP_CHANNEL,
  TDS_SPECIAL_CHANNEL,
  PARTNER_CODE,
  CAMPAIGN_CODE,
  PRICEPLAN_CODE,
  BU_CAMPAIGN,
  BEG_TM_KEY_DAY,
  END_TM_KEY_DAY,
  AEC,
  LOAD_DATE,
  FILE_NAME,
  CHECK_KEY,
  FLAG_CHECK,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  GROUP_SP_CHANNEL,
  TDS_SPECIAL_CHANNEL,
  PARTNER_CODE,
  CAMPAIGN_CODE,
  PRICEPLAN_CODE,
  BU_CAMPAIGN,
  BEG_TM_KEY_DAY,
  END_TM_KEY_DAY,
  AEC,
  LOAD_DATE,
  FILE_NAME,
  CHECK_KEY,
  FLAG_CHECK,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_PREPAY_CAMPAIGN ;

--3. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name) 
BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_PREPAY_CAMPAIGN;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_DIM_PREPAY_CAMPAIGN'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_PREPAY_CAMPAIGN'
);

COMMIT;

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_DIM_PREPAY_CAMPAIGN;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_DIM_PREPAY_CAMPAIGN;
