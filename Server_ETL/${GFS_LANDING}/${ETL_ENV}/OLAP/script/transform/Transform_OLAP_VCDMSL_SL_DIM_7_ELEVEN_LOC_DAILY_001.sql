/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_7_ELEVEN_LOC_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_7_ELEVEN_LOC_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_7_ELEVEN_LOC
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-04-02         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_7_ELEVEN_LOC
DROP TABLE IF EXISTS EDMTMP.SL_DIM_7_ELEVEN_LOC;

--2.CREATE TABLE EDMTMP.SL_DIM_7_ELEVEN_LOC
CREATE TABLE EDMTMP.SL_DIM_7_ELEVEN_LOC LIKE EDMACS.SL_DIM_7_ELEVEN_LOC INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_DIM_7_ELEVEN_LOC as select from EDWOACS.TRU_DIM_7_ELEVEN_LOC
INSERT INTO EDMTMP.SL_DIM_7_ELEVEN_LOC (
    STORE_ID
    ,CHANGWAT
    ,AMPHUR
    ,TAMBOL
    ,PARTNER_CODE
    ,UPDATED_DATE
    ,CCAATT_LK
    ,CHANGWAT_LK
    ,AMPHUR_LK
    ,TAMBOL_LK
    ,CLEAN_TYPE
    ,BRANCH_FOCUS_IND
    ,BRANCH_NAME
    ,REF_CODE
    ,REF_DESC
    ,M_SCAB_CODE
    ,TEAM_CODE
    ,REF_CODE1
    ,STATUS_DMS
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    STORE_ID
    ,CHANGWAT
    ,AMPHUR
    ,TAMBOL
    ,PARTNER_CODE
    ,UPDATED_DATE
    ,CCAATT_LK
    ,CHANGWAT_LK
    ,AMPHUR_LK
    ,TAMBOL_LK
    ,CLEAN_TYPE
    ,BRANCH_FOCUS_IND
    ,BRANCH_NAME
    ,REF_CODE
    ,REF_DESC
    ,M_SCAB_CODE
    ,TEAM_CODE
    ,REF_CODE1
    ,STATUS_DMS
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_7_ELEVEN_LOC;

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_7_ELEVEN_LOC;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_7_ELEVEN_LOC'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_7_ELEVEN_LOC'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_7_ELEVEN_LOC
DROP TABLE IF EXISTS EDMTMP.SL_DIM_7_ELEVEN_LOC;

--6.truncate EDWOACS.TRU_DIM_7_ELEVEN_LOC
--TRUNCATE TABLE EDWOACS.TRU_DIM_7_ELEVEN_LOC;
