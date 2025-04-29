/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TDS_PROPOSITION_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_DIM_TDS_PROPOSITION
#  Developer       :  Pannawit P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_DIM_TDS_PROPOSITION
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Pannawit P.          2025-03-19     Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
DROP TABLE IF EXISTS EDMTMP.TRU_DIM_TDS_PROPOSITION;
CREATE TABLE EDMTMP.TRU_DIM_TDS_PROPOSITION LIKE EDMACS.SL_DIM_TDS_PROPOSITION INCLUDING PROJECTIONS;

--2.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE EDMTMP.TRU_DIM_TDS_PROPOSITION;
INSERT INTO EDMTMP.TRU_DIM_TDS_PROPOSITION
(
  PPS_SID,
  PPS_CODE,
  PPS_DESC,
  PROJECT_GP,
  GP_SEGMENT,
  GP_SUB_SEGMENT,
  GP_SPECIAL_1,
  GP_SPECIAL_2,
  VERSION,
  BEG_EFF_DATE,
  END_EFF_DATE,
  VC_LOAD_DT,
  VC_DATA_DT,
  SOURCE
)
SELECT
  PPS_SID,
  PPS_CODE,
  PPS_DESC,
  PROJECT_GP,
  GP_SEGMENT,
  GP_SUB_SEGMENT,
  GP_SPECIAL_1,
  GP_SPECIAL_2,
  VERSION,
  BEG_EFF_DATE,
  END_EFF_DATE,
  CURRENT_TIMESTAMP AS VC_LOAD_DT,
  CAST(TO_CHAR(VC_PAR_KEY,'YYYYMMDD') AS INT) AS VC_DATA_DT,
  'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TDS_PROPOSITION ;

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TDS_PROPOSITION ;

--3.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.TRU_DIM_TDS_PROPOSITION'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TDS_PROPOSITION'
);

COMMIT;

--4.DROP TABLE EDMTMP.table_name
DROP TABLE EDMTMP.TRU_DIM_TDS_PROPOSITION;

--5.truncate EDWOACS.table_name
-- TRUNCATE TABLE EDWOACS.TRU_DIM_TDS_PROPOSITION;
