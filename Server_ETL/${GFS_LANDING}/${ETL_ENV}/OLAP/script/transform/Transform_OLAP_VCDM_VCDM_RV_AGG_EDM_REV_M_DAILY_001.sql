/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_RV_AGG_EDM_REV_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_RV_AGG_EDM_REV_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.RV_AGG_EDM_REV_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.RV_AGG_EDM_REV_M
(
    PROD_TYPE
    ,TM_KEY_MTH
    ,NEW_EXIST
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,PARTNER_CD
    ,TDS_SUB_CHNL_CD
    ,CUST_TYPE
    ,RC
    ,NEW_SL
    ,ACTV_SUBS
    ,AMT
    ,EST_AMT
    ,BF_SHRE_AMT
    ,BF_SHRE_EST_AMT
    ,PP_NM
    ,PROD_GRP
    ,CUST_CTGRY
    ,ACTV_MTH
    ,REV_TYPE
    ,SCAB_CD
    ,FIRST_TDS_SUB_CHNL_CD
    ,AREA_CD
    ,USG_SUBS
    ,REV_SUBS
    ,BILL_SUBS_CCAATT_CD
    ,SOURCE
    ,SRC_CTGRY_IND
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    PROD_TYPE
    ,TM_KEY_MTH
    ,NEW_EXIST
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,PARTNER_CD
    ,TDS_SUB_CHNL_CD
    ,CUST_TYPE
    ,RC
    ,NEW_SL
    ,ACTV_SUBS
    ,AMT
    ,EST_AMT
    ,BF_SHRE_AMT
    ,BF_SHRE_EST_AMT
    ,PP_NM
    ,PROD_GRP
    ,CUST_CTGRY
    ,ACTV_MTH
    ,REV_TYPE
    ,SCAB_CD
    ,FIRST_TDS_SUB_CHNL_CD
    ,AREA_CD
    ,USG_SUBS
    ,REV_SUBS
    ,BILL_SUBS_CCAATT_CD
    ,SOURCE
    ,SRC_CTGRY_IND
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_AGG_EDM_REV
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.RV_AGG_EDM_REV_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '2 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.RV_AGG_EDM_REV_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.RV_AGG_EDM_REV_M;
