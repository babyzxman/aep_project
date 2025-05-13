/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_PF_AGG_SUBS_BB_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_PF_AGG_SUBS_BB_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.PF_AGG_SUBS_BB_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.PF_AGG_SUBS_BB_M
(
    SUBS_MTH
    ,PROD_KEY
    ,CUST_BAGG_KEY
    ,ACTV_IND
    ,CUR_SUBS_STAT_KEY
    ,SUBS_STAT_CD
    ,PROD_STAT
    ,STAT_DESC
    ,CCBS_ACCT_NBR
    ,PROD_ID
    ,ASSET_NBR
    ,PROD_TYPE_CD
    ,PROD_GRP
    ,SUBS_ACTV_DAY
    ,SUBS_FIRST_ACTV_DAY
    ,COMPANY_CD
    ,KPI_FLAG
    ,BU_SUB_CHNL_CD
    ,TDS_SUB_CHNL_CD
    ,FIRST_TDS_SUB_CHNL_CD
    ,PARTNER_CD
    ,SUBS_CCAATT_CD
    ,PARTNER_CCAATT_CD
    ,SRVC_CD
    ,MKT_CD
    ,CUR_PP_NM
    ,SCAB_CD
    ,LATITUDE
    ,LONGITUDE
    ,BLOCK_ID
    ,DPD
    ,CUST_SIZE
    ,ACCT_TYPE_KEY
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    SUBS_MTH
    ,PROD_KEY
    ,CUST_BAGG_KEY
    ,ACTV_IND
    ,CUR_SUBS_STAT_KEY
    ,SUBS_STAT_CD
    ,PROD_STAT
    ,STAT_DESC
    ,CCBS_ACCT_NBR
    ,PROD_ID
    ,ASSET_NBR
    ,PROD_TYPE_CD
    ,PROD_GRP
    ,SUBS_ACTV_DAY
    ,SUBS_FIRST_ACTV_DAY
    ,COMPANY_CD
    ,KPI_FLAG
    ,BU_SUB_CHNL_CD
    ,TDS_SUB_CHNL_CD
    ,FIRST_TDS_SUB_CHNL_CD
    ,PARTNER_CD
    ,SUBS_CCAATT_CD
    ,PARTNER_CCAATT_CD
    ,SRVC_CD
    ,MKT_CD
    ,CUR_PP_NM
    ,SCAB_CD
    ,LATITUDE
    ,LONGITUDE
    ,BLOCK_ID
    ,DPD
    ,CUST_SIZE
    ,ACCT_TYPE_KEY
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_AGG_SUBS_BB
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.PF_AGG_SUBS_BB_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '2 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.PF_AGG_SUBS_BB_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.PF_AGG_SUBS_BB_M;
