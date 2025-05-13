/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_RV_AGG_POST_CHRG_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_RV_AGG_POST_CHRG_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.RV_AGG_POST_CHRG_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.RV_AGG_POST_CHRG_M
(
    TM_KEY_MTH
    ,PROD_KEY
    ,CUST_ACCT_NBR
    ,RESOURCE_NBR
    ,CYCLE_YR
    ,CYCLE_MTH
    ,CYCLE_CD
    ,ACTUAL_AMT
    ,EST_AMT
    ,PPN_TM
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    TM_KEY_MTH
    ,PROD_KEY
    ,CUST_ACCT_NBR
    ,RESOURCE_NBR
    ,CYCLE_YR
    ,CYCLE_MTH
    ,CYCLE_CD
    ,ACTUAL_AMT
    ,EST_AMT
    ,PPN_TM
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_AGG_POST_CHRG_M
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.RV_AGG_POST_CHRG_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '1 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.RV_AGG_POST_CHRG_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.RV_AGG_POST_CHRG_M;
