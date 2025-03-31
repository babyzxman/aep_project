/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TDS_ACTIVITY_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_TDS_ACTIVITY_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_TDS_ACTIVITY
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_ACTIVITY
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_ACTIVITY;

--2.CREATE TABLE EDMTMP.SL_DIM_TDS_ACTIVITY
CREATE TABLE EDMTMP.SL_DIM_TDS_ACTIVITY (
    ACTIVITY_TYPE_CODE VARCHAR(20)
    ,ACTIVITY_TYPE VARCHAR(50)
    ,ACTIVITY_GRP_CODE VARCHAR(20)
    ,ACTIVITY_GRP VARCHAR(50)
    ,BASENAME VARCHAR(256)
    ,VC_LOAD_DT TIMESTAMP
    ,VC_DATA_DT INT
    ,SOURCE VARCHAR(10)
)  PARTITION BY (SL_DIM_TDS_ACTIVITY.VC_DATA_DT);

--3.insert TABLE EDMTMP.SL_DIM_TDS_ACTIVITY as select from EDWOACS.TRU_DIM_TDS_ACTIVITY
INSERT INTO EDMTMP.SL_DIM_TDS_ACTIVITY (
    ACTIVITY_TYPE_CODE
    ,ACTIVITY_TYPE
    ,ACTIVITY_GRP_CODE
    ,ACTIVITY_GRP
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    ACTIVITY_TYPE_CODE
    ,ACTIVITY_TYPE
    ,ACTIVITY_GRP_CODE
    ,ACTIVITY_GRP
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TDS_ACTIVITY

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TDS_ACTIVITY;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_TDS_ACTIVITY'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TDS_ACTIVITY'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_ACTIVITY
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_ACTIVITY;

--6.truncate EDWOACS.TRU_DIM_TDS_ACTIVITY
--TRUNCATE TABLE EDWOACS.TRU_DIM_TDS_ACTIVITY;
