/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_RV_FCT_POST_CHRG_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_RV_FCT_POST_CHRG_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.RV_FCT_POST_CHRG_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.RV_FCT_POST_CHRG_M
(
    TM_KEY_MTH
    ,PROD_KEY
    ,RESOURCE_NBR
    ,CUST_ACCT_NBR
    ,SUBS_ACTIVATE_TM_KEY_DAY
    ,SUBS_DEACT_TM_KEY_DAY
    ,FIRST_ACTIVE_PP_CD
    ,CUR_PP_NM
    ,CUR_PPS_NM
    ,PARTNER_CD
    ,TDS_SUB_CHNL_CD
    ,BU_SUB_CHNL_CD
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,BILL_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,ACCT_TYPE
    ,CUST_CTGRY
    ,CUST_SIZE
    ,SUBS_NEW_FLAG
    ,SUBS_ACTV_FLAG
    ,SUBS_FULL_SUSPEND_FLAG
    ,SUBS_DEACT_FLAG
    ,CVG_FLAG
    ,SUBS_BILL_FLAG
    ,PP_RATE
    ,CYCLE_CD
    ,ACTUAL_AMT
    ,EST_AMT
    ,ACTV_VALUE_RC
    ,PPN_TM
    ,UPD_TM
    ,ORIG_SL_CCAATT_CD
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    TM_KEY_MTH
    ,PROD_KEY
    ,RESOURCE_NBR
    ,CUST_ACCT_NBR
    ,SUBS_ACTIVATE_TM_KEY_DAY
    ,SUBS_DEACT_TM_KEY_DAY
    ,FIRST_ACTIVE_PP_CD
    ,CUR_PP_NM
    ,CUR_PPS_NM
    ,PARTNER_CD
    ,TDS_SUB_CHNL_CD
    ,BU_SUB_CHNL_CD
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,BILL_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,ACCT_TYPE
    ,CUST_CTGRY
    ,CUST_SIZE
    ,SUBS_NEW_FLAG
    ,SUBS_ACTV_FLAG
    ,SUBS_FULL_SUSPEND_FLAG
    ,SUBS_DEACT_FLAG
    ,CVG_FLAG
    ,SUBS_BILL_FLAG
    ,PP_RATE
    ,CYCLE_CD
    ,ACTUAL_AMT
    ,EST_AMT
    ,ACTV_VALUE_RC
    ,PPN_TM
    ,UPD_TM
    ,ORIG_SL_CCAATT_CD
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_FCT_POST_CHRG_M
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.RV_FCT_POST_CHRG_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '1 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.RV_FCT_POST_CHRG_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.RV_FCT_POST_CHRG_M;
