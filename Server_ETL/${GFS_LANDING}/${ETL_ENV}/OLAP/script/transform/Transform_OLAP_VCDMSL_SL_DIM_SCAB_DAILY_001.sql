/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_SCAB_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_SCAB_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_SCAB
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_SCAB
DROP TABLE IF EXISTS EDMTMP.SL_DIM_SCAB;

--2.CREATE TABLE EDMTMP.SL_DIM_SCAB
CREATE TABLE EDMTMP.SL_DIM_SCAB LIKE EDMACS.SL_DIM_SCAB INCLUDING PROJECTIONS;


--3.insert TABLE EDMTMP.SL_DIM_SCAB as select from EDWOACS.TRU_DIM_SCAB
INSERT INTO EDMTMP.SL_DIM_SCAB (
    SCAB_AREA
    ,TEAM_CODE
    ,SCAB_CODE
    ,SCAB_AREANAME
    ,SCAB_NAME
    ,SUB_SCAB_NAME
    ,SCAB_KEY
    ,SCAB_CCAATT
    ,PROVINCE
    ,DISTRICT_NAME
    ,SUBDISTRICT_NAME
    ,TACODE
    ,OM_REGION_NEW
    ,OM_ZONE_NEW
    ,OM_AREA_NEW
    ,AGN
    ,AGN_NAMING
    ,AN
    ,AN_NAMING
    ,POPULATION
    ,HOUSEHOLD
    ,HOUSE_BLOCK
    ,GRADE
    ,GRADE_COMBINE
    ,GRADE_TYPE
    ,TDS_REGION
    ,TDS_PROVINCE
    ,TDS_GMD
    ,TOTAL_PORT
    ,TOTAL_USE
    ,TOTAL_AVAILABLE
    ,NEW_TEAM
    ,CENTROID_LATITUDE
    ,CENTROID_LONGITUDE
    ,TDS_SGMD
    ,TDS_RGM_CODE
    ,PPN_TM
    ,UPD_TM
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    SCAB_AREA
    ,TEAM_CODE
    ,SCAB_CODE
    ,SCAB_AREANAME
    ,SCAB_NAME
    ,SUB_SCAB_NAME
    ,SCAB_KEY
    ,SCAB_CCAATT
    ,PROVINCE
    ,DISTRICT_NAME
    ,SUBDISTRICT_NAME
    ,TACODE
    ,OM_REGION_NEW
    ,OM_ZONE_NEW
    ,OM_AREA_NEW
    ,AGN
    ,AGN_NAMING
    ,AN
    ,AN_NAMING
    ,POPULATION
    ,HOUSEHOLD
    ,HOUSE_BLOCK
    ,GRADE
    ,GRADE_COMBINE
    ,GRADE_TYPE
    ,TDS_REGION
    ,TDS_PROVINCE
    ,TDS_GMD
    ,TOTAL_PORT
    ,TOTAL_USE
    ,TOTAL_AVAILABLE
    ,NEW_TEAM
    ,CENTROID_LATITUDE
    ,CENTROID_LONGITUDE
    ,TDS_SGMD
    ,TDS_RGM_CODE
    ,PPN_TM
    ,UPD_TM
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_SCAB

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_SCAB;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_SCAB'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_SCAB'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_SCAB
DROP TABLE IF EXISTS EDMTMP.SL_DIM_SCAB;

--6.truncate EDWOACS.TRU_DIM_SCAB
--TRUNCATE TABLE EDWOACS.TRU_DIM_SCAB;
