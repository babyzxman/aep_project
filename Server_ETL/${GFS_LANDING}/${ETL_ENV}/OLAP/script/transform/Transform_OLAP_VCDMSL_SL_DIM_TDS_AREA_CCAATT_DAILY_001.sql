/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_TDS_AREA_CCAATT_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_TDS_AREA_CCAATT_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_TDS_AREA_CCAATT
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_AREA_CCAATT
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_AREA_CCAATT;

--2.CREATE TABLE EDMTMP.SL_DIM_TDS_AREA_CCAATT
CREATE TABLE EDMTMP.SL_DIM_TDS_AREA_CCAATT LIKE EDMACS.SL_DIM_TDS_AREA_CCAATT INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_DIM_TDS_AREA_CCAATT as select from EDWOACS.TRU_DIM_TDS_AREA_CCAATT
INSERT INTO EDMTMP.SL_DIM_TDS_AREA_CCAATT (
    GROUP_LK
    ,AREA_SID
    ,TDS_PROVINCE_SID
    ,TDS_PROVINCE_KEY
    ,TDS_PROVINCE
    ,TDS_PROVINCE_SHORT
    ,TDS_CLUSTER_KEY
    ,TDS_CLUSTER
    ,TDS_SUB_CLUSTER
    ,PROVINCE
    ,PROVINCE_TH
    ,PROVINCE_CLUSTER
    ,PROVINCE_SUB_CLUSTER
    ,HOP_NAME
    ,TDS_RGM_SID
    ,TDS_RGM
    ,VERSION
    ,BEG_EFF_DATE
    ,END_EFF_DATE
    ,TDS_GMD_SID
    ,TDS_GMD
    ,LATITUDE
    ,LONGITUDE
    ,IDEN_TYPE
    ,MALE_POPULAR
    ,FEMALE_POPULAR
    ,TOTAL_POPULAR
    ,HOUSEHOLD
    ,SHAPE_LENG
    ,SHAPE_AREA
    ,HOP_HINT
    ,TDS_SGMD
    ,GMD_CODE
    ,KEY_LOCATION
    ,ZONE_TYPE
    ,TDS_RGM_CODE
    ,CCAA
    ,ORG_ID
    ,ORG_NAME
    ,ORG_TYPE
    ,ORG_DESC
    ,FLAG_ORG
    ,INCOME
    ,AVG_INCOM
    ,SPECIAL_AA
    ,D_CLUSTER
    ,PPN_TM
    ,UPD_TM
    ,D_HOP_HINT
    ,HOP_HINT_TH
    ,HOP_HINT_EN
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    GROUP_LK
    ,AREA_SID
    ,TDS_PROVINCE_SID
    ,TDS_PROVINCE_KEY
    ,TDS_PROVINCE
    ,TDS_PROVINCE_SHORT
    ,TDS_CLUSTER_KEY
    ,TDS_CLUSTER
    ,TDS_SUB_CLUSTER
    ,PROVINCE
    ,PROVINCE_TH
    ,PROVINCE_CLUSTER
    ,PROVINCE_SUB_CLUSTER
    ,HOP_NAME
    ,TDS_RGM_SID
    ,TDS_RGM
    ,VERSION
    ,BEG_EFF_DATE
    ,END_EFF_DATE
    ,TDS_GMD_SID
    ,TDS_GMD
    ,LATITUDE
    ,LONGITUDE
    ,IDEN_TYPE
    ,MALE_POPULAR
    ,FEMALE_POPULAR
    ,TOTAL_POPULAR
    ,HOUSEHOLD
    ,SHAPE_LENG
    ,SHAPE_AREA
    ,HOP_HINT
    ,TDS_SGMD
    ,GMD_CODE
    ,KEY_LOCATION
    ,ZONE_TYPE
    ,TDS_RGM_CODE
    ,CCAA
    ,ORG_ID
    ,ORG_NAME
    ,ORG_TYPE
    ,ORG_DESC
    ,FLAG_ORG
    ,INCOME
    ,AVG_INCOM
    ,SPECIAL_AA
    ,D_CLUSTER
    ,PPN_TM
    ,UPD_TM
    ,D_HOP_HINT
    ,HOP_HINT_TH
    ,HOP_HINT_EN
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_TDS_AREA_CCAATT

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_TDS_AREA_CCAATT;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_TDS_AREA_CCAATT'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_TDS_AREA_CCAATT'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_AREA_CCAATT
DROP TABLE IF EXISTS EDMTMP.SL_DIM_TDS_AREA_CCAATT;

--6.truncate EDWOACS.TRU_DIM_TDS_AREA_CCAATT
--TRUNCATE TABLE EDWOACS.TRU_DIM_TDS_AREA_CCAATT;
