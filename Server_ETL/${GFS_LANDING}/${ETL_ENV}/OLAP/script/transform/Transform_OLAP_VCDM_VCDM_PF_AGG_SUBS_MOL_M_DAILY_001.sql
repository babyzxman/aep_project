/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_PF_AGG_SUBS_MOL_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_PF_AGG_SUBS_MOL_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.PF_AGG_SUBS_MOL_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.PF_AGG_SUBS_MOL_M
(
    SNAP_TM_KEY_MTH
    ,SNAP_TM_KEY_DAY
    ,TRUE_TM_KEY_WK
    ,PROD_CTGRY
    ,RESOURCE_NBR_TYPE
    ,PROD_TYPE
    ,DWH_PROD_STAT
    ,PROD_KEY  
    ,RESOURCE_NBR
    ,CUST_ACCT_NBR
    ,DWH_ACTV_TM_KEY_DAY
    ,CUR_PP_KEY
    ,CUR_PP_NM
    ,PREV_PP_KEY
    ,PREV_PP_NM
    ,CUR_PPS_KEY
    ,CUR_PPS_NM
    ,PREV_PPS_KEY
    ,PREV_PPS_NM
    ,ACTV_IND
    ,MAIN_PROD_IND
    ,DWH_CCAATT_CD
    ,SCAB_CD
    ,SUBS_KEY
    ,MTH_FLAG
    ,WK_FLAG
    ,PPN_TM
    ,SYN_DT
    ,LOAD_DT
    ,SMS_LANG
    ,CUST_BAGG_KEY
    ,CUST_SIZE
    ,CUST_ACCT_KEY
    ,ACCT_TYPE
    ,SUBS_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,SL_CCAATT_CD
    ,BILL_CCAATT_CD
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    SNAP_TM_KEY_MTH
    ,SNAP_TM_KEY_DAY
    ,TRUE_TM_KEY_WK
    ,PROD_CTGRY
    ,RESOURCE_NBR_TYPE
    ,PROD_TYPE
    ,DWH_PROD_STAT
    ,PROD_KEY  
    ,RESOURCE_NBR
    ,CUST_ACCT_NBR
    ,DWH_ACTV_TM_KEY_DAY
    ,CUR_PP_KEY
    ,CUR_PP_NM
    ,PREV_PP_KEY
    ,PREV_PP_NM
    ,CUR_PPS_KEY
    ,CUR_PPS_NM
    ,PREV_PPS_KEY
    ,PREV_PPS_NM
    ,ACTV_IND
    ,MAIN_PROD_IND
    ,DWH_CCAATT_CD
    ,SCAB_CD
    ,SUBS_KEY
    ,MTH_FLAG
    ,WK_FLAG
    ,PPN_TM
    ,SYN_DT
    ,LOAD_DT
    ,SMS_LANG
    ,CUST_BAGG_KEY
    ,CUST_SIZE
    ,CUST_ACCT_KEY
    ,ACCT_TYPE
    ,SUBS_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,SL_CCAATT_CD
    ,BILL_CCAATT_CD
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_AGG_SUBS_MOL_M
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.PF_AGG_SUBS_MOL_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '1 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.PF_AGG_SUBS_MOL_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.PF_AGG_SUBS_MOL_M;
