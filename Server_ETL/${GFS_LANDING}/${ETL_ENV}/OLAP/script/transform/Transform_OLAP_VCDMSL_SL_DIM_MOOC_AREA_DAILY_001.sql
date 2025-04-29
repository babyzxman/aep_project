/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_MOOC_AREA_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_MOOC_AREA_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_MOOC_AREA
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_MOOC_AREA
DROP TABLE IF EXISTS EDMTMP.SL_DIM_MOOC_AREA;

--2.CREATE TABLE EDMTMP.SL_DIM_MOOC_AREA
CREATE TABLE EDMTMP.SL_DIM_MOOC_AREA LIKE EDMACS.SL_DIM_MOOC_AREA INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_DIM_MOOC_AREA as select from EDWOACS.TRU_DIM_MOOC_AREA
INSERT INTO EDMTMP.SL_DIM_MOOC_AREA (
    ZONE_TYPE
    ,TEAM_CODE
    ,SCAB_CODE
    ,CCAATT
    ,PROVINCE_KEY
    ,PROVINCE_TH
    ,DISTRICT_TH
    ,SUB_DISTRICT_TH
    ,PROVINCE_ENG
    ,DISTRICT_EN
    ,SUB_DISTRICT_EN
    ,TDS_RGM
    ,TDS_PROVINCE
    ,TDS_SGMD
    ,ORGID_P
    ,ORG_LEVEL_P
    ,ORGID_G
    ,ORG_LEVEL_G
    ,ORGID_R
    ,ORG_LEVEL_R
    ,ORGID_H
    ,ORG_LEVEL_H
    ,ORGID_AA
    ,ORG_LEVEL_AA
    ,ORG_LEVEL_AA_NAME
    ,ORG_LEVEL_AA_DESC
    ,ORG_ID_A
    ,ORG_LEVEL_A
    ,PPN_TM
    ,UPD_TM
    ,TDS_RGM_CODE
    ,HOP_HINT
    ,REMARK
    ,SPECIAL_AA
    ,ORG_GRAD
    ,D_CLUSTER
    ,D_HOP_HINT
    ,HOP_HINT_TH
    ,HOP_HINT_EN
    ,TDS_GMD
    ,ORGID_HH
    ,ORG_LEVEL_HH
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    ZONE_TYPE
    ,TEAM_CODE
    ,SCAB_CODE
    ,CCAATT
    ,PROVINCE_KEY
    ,PROVINCE_TH
    ,DISTRICT_TH
    ,SUB_DISTRICT_TH
    ,PROVINCE_ENG
    ,DISTRICT_EN
    ,SUB_DISTRICT_EN
    ,TDS_RGM
    ,TDS_PROVINCE
    ,TDS_SGMD
    ,ORGID_P
    ,ORG_LEVEL_P
    ,ORGID_G
    ,ORG_LEVEL_G
    ,ORGID_R
    ,ORG_LEVEL_R
    ,ORGID_H
    ,ORG_LEVEL_H
    ,ORGID_AA
    ,ORG_LEVEL_AA
    ,ORG_LEVEL_AA_NAME
    ,ORG_LEVEL_AA_DESC
    ,ORG_ID_A
    ,ORG_LEVEL_A
    ,PPN_TM
    ,UPD_TM
    ,TDS_RGM_CODE
    ,HOP_HINT
    ,REMARK
    ,SPECIAL_AA
    ,ORG_GRAD
    ,D_CLUSTER
    ,D_HOP_HINT
    ,HOP_HINT_TH
    ,HOP_HINT_EN
    ,TDS_GMD
    ,ORGID_HH
    ,ORG_LEVEL_HH
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_MOOC_AREA

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_MOOC_AREA;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_MOOC_AREA'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_MOOC_AREA'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_MOOC_AREA
DROP TABLE IF EXISTS EDMTMP.SL_DIM_MOOC_AREA;

--6.truncate EDWOACS.TRU_DIM_MOOC_AREA
--TRUNCATE TABLE EDWOACS.TRU_DIM_MOOC_AREA;
