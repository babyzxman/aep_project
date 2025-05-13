/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_BU_CHANNEL_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_BU_CHANNEL_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_BU_CHANNEL
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_BU_CHANNEL
DROP TABLE IF EXISTS EDMTMP.SL_DIM_BU_CHANNEL;

--2.CREATE TABLE EDMTMP.SL_DIM_BU_CHANNEL
CREATE TABLE EDMTMP.SL_DIM_BU_CHANNEL LIKE EDMACS.SL_DIM_BU_CHANNEL INCLUDING PROJECTIONS;


--3.insert TABLE EDMTMP.SL_DIM_BU_CHANNEL as select from EDWOACS.TRU_DIM_BU_CHANNEL
INSERT INTO EDMTMP.SL_DIM_BU_CHANNEL(
    BU_SUB_CHANNEL_CODE
    ,BU_SUB_CHANNEL
    ,BU_SUB_CHANNEL_SEQ
    ,BU_CHANNEL_CODE
    ,BU_CHANNEL
    ,BU_CHANNEL_SEQ
    ,BU_SUB_ID
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    BU_SUB_CHANNEL_CODE
    ,BU_SUB_CHANNEL
    ,BU_SUB_CHANNEL_SEQ
    ,BU_CHANNEL_CODE
    ,BU_CHANNEL
    ,BU_CHANNEL_SEQ
    ,BU_SUB_ID
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_BU_CHANNEL
WHERE VC_PAR_KEY = TO_DATE('${DATE_DATE}', 'YYYY-MM-DD');

TRUNCATE TABLE EDMACS.SL_DIM_BU_CHANNEL;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_BU_CHANNEL'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_BU_CHANNEL'
);

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_BU_CHANNEL
DROP TABLE IF EXISTS EDMTMP.SL_DIM_BU_CHANNEL;

--6.truncate EDWOACS.TRU_DIM_BU_CHANNEL
--TRUNCATE TABLE EDWOACS.TRU_DIM_BU_CHANNEL;
