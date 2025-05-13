/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_RV_FCT_BB_CHRG_M_DAILY_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDM_RV_FCT_BB_CHRG_M_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.RV_FCT_BB_CHRG_M
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Sasipin S.    20-02-2025         Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.RV_FCT_BB_CHRG_M
(
    BILL_MTH 
    ,ACTIVATE_TM_KEY_DAY 
    ,ACTIVATE_TM_KEY_MTH 
    ,NEW_ACTV_FLAG 
    ,COMPANY_CD
    ,CYCLE_CD
    ,PROD_KEY
    ,ACCT_NBR
    ,ASSET_NBR
    ,PROD_TYPE_CD
    ,ACCT_TYPE_KEY
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,SCAB_CD
    ,AREA_CD
    ,MKT_CD
    ,CUR_PP_NM
    ,CVG_TYPE
    ,PARTNER_CD
    ,BU_SUB_CHNL_CD
    ,TDS_SUB_CHNL_CD
    ,CUST_SIZE
    ,REV_TYPE
    ,CUST_CTGRY
    ,PKG_NM
    ,RC_PRICE
    ,BILL_AMT
    ,TOL_AMT
    ,TVS_AMT
    ,TMH_AMT
    ,VIA_TMH_AMT
    ,TMH_TO_TVS_AMT
    ,NET_TMH_AMT
    ,BILL_MTH_AMT
    ,TOL_MTH_AMT
    ,TVG_MTH_AMT
    ,TMH_MTH_AMT
    ,VIA_TMH_LAST_MTH_AMT
    ,TMH_TO_TVS_LAST_MTH_AMT
    ,NET_TMH_LAST_MTH_AMT
    ,BILL_NEW_AMT
    ,TOL_NEW_AMT
    ,TVG_NEW_AMT
    ,TMH_NEW_AMT
    ,VIA_TMH_NEW_AMT
    ,TMH_TO_TVS_NEW_AMT
    ,NET_TMH_NEW_AMT
    ,BILL_EST_AMT
    ,TOL_EST_AMT
    ,TVG_EST_AMT
    ,TMH_EST_AMT
    ,VIA_TMH_EST_AMT
    ,TMH_TO_TVS_EST_AMT
    ,NET_TMH_EST_AMT
    ,UPD_DT
    ,NEW_EXIST 
    ,SOURCE
    ,VC_DATA_DT
    ,VC_LOAD_DT
)
SELECT    
    BILL_MTH 
    ,ACTIVATE_TM_KEY_DAY 
    ,ACTIVATE_TM_KEY_MTH 
    ,NEW_ACTV_FLAG 
    ,COMPANY_CD
    ,CYCLE_CD
    ,PROD_KEY
    ,ACCT_NBR
    ,ASSET_NBR
    ,PROD_TYPE_CD
    ,ACCT_TYPE_KEY
    ,SUBS_CCAATT_CD
    ,SL_CCAATT_CD
    ,SCAB_CD
    ,AREA_CD
    ,MKT_CD
    ,CUR_PP_NM
    ,CVG_TYPE
    ,PARTNER_CD
    ,BU_SUB_CHNL_CD
    ,TDS_SUB_CHNL_CD
    ,CUST_SIZE
    ,REV_TYPE
    ,CUST_CTGRY
    ,PKG_NM
    ,RC_PRICE
    ,BILL_AMT
    ,TOL_AMT
    ,TVS_AMT
    ,TMH_AMT
    ,VIA_TMH_AMT
    ,TMH_TO_TVS_AMT
    ,NET_TMH_AMT
    ,BILL_MTH_AMT
    ,TOL_MTH_AMT
    ,TVG_MTH_AMT
    ,TMH_MTH_AMT
    ,VIA_TMH_LAST_MTH_AMT
    ,TMH_TO_TVS_LAST_MTH_AMT
    ,NET_TMH_LAST_MTH_AMT
    ,BILL_NEW_AMT
    ,TOL_NEW_AMT
    ,TVG_NEW_AMT
    ,TMH_NEW_AMT
    ,VIA_TMH_NEW_AMT
    ,TMH_TO_TVS_NEW_AMT
    ,NET_TMH_NEW_AMT
    ,BILL_EST_AMT
    ,TOL_EST_AMT
    ,TVG_EST_AMT
    ,TMH_EST_AMT
    ,VIA_TMH_EST_AMT
    ,TMH_TO_TVS_EST_AMT
    ,NET_TMH_EST_AMT
    ,UPD_DT
    ,NEW_EXIST 
    ,'TRUE' AS SOURCE
    ,'${DATE_DATE}'::DATE AS VC_DATA_DT
    ,CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.TRU_FCT_BB_CHRG
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.RV_FCT_BB_CHRG_M'
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD') - INTERVAL '2 month', 'YYYYMM')
,TO_CHAR(TO_DATE('${DATE_DATE}', 'YYYYMMDD'), 'YYYYMM')
,'EDMACS.RV_FCT_BB_CHRG_M'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.RV_FCT_BB_CHRG_M;
