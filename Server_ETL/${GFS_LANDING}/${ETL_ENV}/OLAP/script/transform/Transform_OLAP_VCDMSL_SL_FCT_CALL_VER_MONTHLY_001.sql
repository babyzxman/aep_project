/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_CALL_VER_MONTHLY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_FCT_CALL_VER_MONTHLY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_FCT_CALL_VER
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_FCT_CALL_VER
DROP TABLE IF EXISTS EDMTMP.SL_FCT_CALL_VER;

--2.CREATE TABLE EDMTMP.SL_FCT_CALL_VER
CREATE TABLE EDMTMP.SL_FCT_CALL_VER LIKE EDMACS.SL_FCT_CALL_VER INCLUDING PROJECTIONS;

--3.insert TABLE EDMTMP.SL_FCT_CALL_VER as select from EDWOACS.TRU_FCT_CALL_VER
INSERT INTO EDMTMP.SL_FCT_CALL_VER (
    PRODUCT
    ,SUI_ORDER_ID
    ,REF_PROD_NBR
    ,CNTCT_MOL_NBR
    ,ORDER_TYPE
    ,REASON
    ,SUB_REASON
    ,ACTIVITY_DAY
    ,ACTIVITY_TM
    ,CALL_CONDITION
    ,LATITUDE
    ,LONGITUDE
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    PRODUCT
    ,SUI_ORDER_ID
    ,REF_PROD_NBR
    ,CNTCT_MOL_NBR
    ,ORDER_TYPE
    ,REASON
    ,SUB_REASON
    ,ACTIVITY_DAY
    ,ACTIVITY_TM
    ,CALL_CONDITION
    ,LATITUDE
    ,LONGITUDE
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_FCT_CALL_VER;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_FCT_CALL_VER'
,CAST(TO_CHAR(ADD_MONTHS(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), -2), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_FCT_CALL_VER'
);

--5.DROP TABLE IF EXISTS EDMTMP.SL_FCT_CALL_VER
DROP TABLE IF EXISTS EDMTMP.SL_FCT_CALL_VER;

--6.truncate EDWOACS.TRU_FCT_CALL_VER
--TRUNCATE TABLE EDWOACS.TRU_FCT_CALL_VER;
