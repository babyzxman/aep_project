/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_DIM_SP_TDS_CHANNEL_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMSL_SL_DIM_SP_TDS_CHANNEL_DAILY
#  Developer       :  Pavich S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  SL_DIM_SP_TDS_CHANNEL
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Pavich S.    2025-03-19         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--1.DROP TABLE IF EXISTS EDMTMP.SL_DIM_SP_TDS_CHANNEL
DROP TABLE IF EXISTS EDMTMP.SL_DIM_SP_TDS_CHANNEL;

--2.CREATE TABLE EDMTMP.SL_DIM_SP_TDS_CHANNEL
CREATE TABLE EDMTMP.SL_DIM_SP_TDS_CHANNEL LIKE EDMACS.SL_DIM_SP_TDS_CHANNEL INCLUDING PROJECTIONS;


--3.insert TABLE EDMTMP.SL_DIM_SP_TDS_CHANNEL as select from EDWOACS.TRU_DIM_SP_TDS_CHANNEL
INSERT INTO EDMTMP.SL_DIM_SP_TDS_CHANNEL (
    TDS_SP_CHANNEL_CODE
    ,PARTNER_TYPE
    ,TDS_SUB_CHANNEL_CODE
    ,TDS_SUB_CHANNEL
    ,TDS_CHANNEL
    ,GROUP_TDS_SPECIAL
    ,TDS_SPECIAL_CHANNEL
    ,FLAG_TARGET
    ,FLAG_SP_CHANNEL
    ,SALES_TYPE
    ,T_GRP_SP_CH
    ,T_GRP_CH
    ,T_CH
    ,BASENAME
    ,VC_LOAD_DT
    ,VC_DATA_DT
    ,SOURCE
)
SELECT
    TDS_SP_CHANNEL_CODE
    ,PARTNER_TYPE
    ,TDS_SUB_CHANNEL_CODE
    ,TDS_SUB_CHANNEL
    ,TDS_CHANNEL
    ,GROUP_TDS_SPECIAL
    ,TDS_SPECIAL_CHANNEL
    ,FLAG_TARGET
    ,FLAG_SP_CHANNEL
    ,SALES_TYPE
    ,T_GRP_SP_CH
    ,T_GRP_CH
    ,T_CH
    ,BASENAME
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    ,CAST(TO_CHAR(VC_PAR_KEY, 'YYYYMMDD') AS INT) AS VC_DATA_DT
    ,'TRUE' AS SOURCE
FROM EDWOACS.TRU_DIM_SP_TDS_CHANNEL

BEGIN;

TRUNCATE TABLE EDMACS.SL_DIM_SP_TDS_CHANNEL;

--4.swap partitions (EDMTMP.table_name , min-range-partitions, max-range-partitions, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
'EDMTMP.SL_DIM_SP_TDS_CHANNEL'
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,CAST(TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYY-MM-DD'), 'YYYYMMDD') AS INT)
,'EDMACS.SL_DIM_SP_TDS_CHANNEL'
);

COMMIT;

--5.DROP TABLE IF EXISTS EDMTMP.SL_DIM_SP_TDS_CHANNEL
DROP TABLE IF EXISTS EDMTMP.SL_DIM_SP_TDS_CHANNEL;

--6.truncate EDWOACS.TRU_DIM_SP_TDS_CHANNEL
--TRUNCATE TABLE EDWOACS.TRU_DIM_SP_TDS_CHANNEL;
