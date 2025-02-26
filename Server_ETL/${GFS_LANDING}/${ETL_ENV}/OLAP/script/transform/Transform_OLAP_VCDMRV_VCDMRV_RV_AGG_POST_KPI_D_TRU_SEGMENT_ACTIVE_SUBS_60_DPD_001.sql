/*#######################################################################
#  Script          :  Transform_OLAP_VCDMRV_VCDMRV_RV_AGG_POST_KPI_D_TRU_SEGMENT_ACTIVE_SUBS_60_DPD_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMRV_RV_AGG_POST_KPI_D_TRU_SEGMENT_ACTIVE_SUBS_60_DPD
#  Developer       :  Voraruethai C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.RV_AGG_POST_KPI_D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_ODS}      =  EDWOACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------

#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  31-01-2025   Voraruethai C.      Create Version 1.0
#  ---------------------------------------------------------------------
#
# Description
# SRC_CTGRY_IND = 1 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_1 (REVENUE)
# SRC_CTGRY_IND = 3 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_3 (INFLOW_GROSS_ADD)
# SRC_CTGRY_IND = 4 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_4 (OUTFLOW)
# SRC_CTGRY_IND = 5 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_5 (DOB_CPA)
# SRC_CTGRY_IND = 6 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_6 (TOPPING)
# SRC_CTGRY_IND = 7 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_7 (SUBS_BASE)
# SRC_CTGRY_IND = 8 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_8 (SEGMENT_ACTIVE_SUBS_60_DPD)
# SRC_CTGRY_IND = 9 from HDP2VCDM_TRU_AGG_POST_KPI_DAY_9 (UPSELL_DOWNSELL)
########################################################################*/   
	

-------------- Insert to Target (SEGMENT_ACTIVE_SUBS_60_DPD)  -----------------


--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
TRUNCATE TABLE ${DB_STAGETMP}.TRU_RV_AGG_POST_KPI_D_SEGMENT_ACTIVE_SUBS_60_DPD;
INSERT INTO ${DB_STAGETMP}.TRU_RV_AGG_POST_KPI_D_SEGMENT_ACTIVE_SUBS_60_DPD
(
    KPI_GRP,
    KPI_TM_KEY_DAY,
    KPI_DATA_DT,
    BILL_CYCLE_MTH_KEY,
    BILL_CYCLE_CD,
    COMPANY_NM,
    PROD_CTGRY,
    SRC_CTGRY,
    GRP_SPECIAL_CHNL,
    GRP_CHNL,
    GRP_TDS_SPECIAL_CHNL,
    TDS_SPECIAL_CHNL,
    PARTNER_TYPE,
    CCAATT_CD,
    KPI_GRP_CTGRY_SEQ,
    KPI_GRP_CTGRY,
    KPI_CTGRY_L1_SEQ,
    KPI_CTGRY_L1,
    KPI_CTGRY_L2_SEQ,
    KPI_CTGRY_L2,
    KPI_CTGRY_L3_SEQ,
    KPI_CTGRY_L3,
    KPI_CTGRY_L4_SEQ,
    KPI_CTGRY_L4,
    KPI_TYPE,
    TOTAL_AMT,
    UOM,
    TOTAL_SUB,
    KPI_GRP_IND,
    SRC_CTGRY_IND,
    SOURCE,
    VC_DATA_MTH,
    VC_LOAD_DT
)
SELECT    
    KPI_GRP,
    KPI_TM_KEY_DAY,
    KPI_DATA_DT,
    BILL_CYCLE_MTH_KEY,
    BILL_CYCLE_CD,
    COMPANY_NM,
    PROD_CTGRY,
    SRC_CTGRY,
    GRP_SPECIAL_CHNL,
    GRP_CHNL,
    GRP_TDS_SPECIAL_CHNL,
    TDS_SPECIAL_CHNL,
    PARTNER_TYPE,
    CCAATT_CD,
    KPI_GRP_CTGRY_SEQ,
    KPI_GRP_CTGRY,
    KPI_CTGRY_L1_SEQ,
    KPI_CTGRY_L1,
    KPI_CTGRY_L2_SEQ,
    KPI_CTGRY_L2,
    KPI_CTGRY_L3_SEQ,
    KPI_CTGRY_L3,
    KPI_CTGRY_L4_SEQ,
    KPI_CTGRY_L4,
    KPI_TYPE,
    TOTAL_AMT,
    UOM,
    TOTAL_SUB, 
    KPI_GRP_IND,
    SRC_CTGRY_IND,
    'TRU' AS SOURCE,
    CAST(TO_CHAR(KPI_DATA_DT, 'YYYYMM') AS INT) AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT  
FROM ${DB_ODS}.TRU_AGG_POST_KPI_DAY
WHERE CAST(TO_CHAR(KPI_DATA_DT, 'YYYYMM') AS INT) = CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT)
AND SRC_CTGRY_IND = 8;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 '${DB_STAGETMP}.TRU_RV_AGG_POST_KPI_D_SEGMENT_ACTIVE_SUBS_60_DPD'
,hash(CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT),'TRU',8)
,hash(CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT),'TRU',8)
,'${DB_TRG}.RV_AGG_POST_KPI_D'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE ${DB_STAGETMP}.TRU_RV_AGG_POST_KPI_D_SEGMENT_ACTIVE_SUBS_60_DPD;