/*#######################################################################
#  Script          :  Transform_OLAP_VCDMRV_VCDMRV_RV_AGG_POST_KPI_D_CHURN_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VCDMRV_RV_AGG_POST_KPI_D_CHURN
#  Developer       :  Voraruethai C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.RV_AGG_POST_KPI_D
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  13-01-2025   Voraruethai C.      Create Version 1.0
#  ---------------------------------------------------------------------
#
# Description
# SRC_CTGRY_IND = 1 from DTN_AGG_POST_KPI_DAY_BILL
# SRC_CTGRY_IND = 2 from DTN_AGG_POST_KPI_DAY_REVN
# SRC_CTGRY_IND = 3 from DTN_AGG_POST_KPI_DAY_INFLOW
# SRC_CTGRY_IND = 4 from DTN_AGG_POST_KPI_DAY_CHURN
# SRC_CTGRY_IND = 5 from DTN_AGG_POST_KPI_DAY_CHANG_MAIN
# SRC_CTGRY_IND = 6 from DTN_AGG_POST_KPI_DAY_TOPPING
# SRC_CTGRY_IND = 7 from DTN_AGG_POST_KPI_DAY_USER
# SRC_CTGRY_IND = 8 from DTN_AGG_POST_KPI_DAY_CHURN
########################################################################*/   
	

-------------- Insert to Target (CHURN)  -----------------


--1.insert OVERWRITE TABLE EDMTMP.table_name as select some_column from EDWOACS
INSERT INTO EDMTMP.RV_AGG_POST_KPI_DAY_CHURN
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
    'DTN' AS SOURCE,
    MNTH_ID AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT 
FROM EDWOACS.DTN_AGG_POST_KPI_DAY
WHERE MNTH_ID = CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT)
AND SRC_CTGRY_IND = 8;


--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 'EDMTMP.RV_AGG_POST_KPI_DAY_CHURN'
,hash(CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT),'DTN',8)
,hash(CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT),'DTN',8)
,'EDMACS.RV_AGG_POST_KPI_D'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE EDMTMP.RV_AGG_POST_KPI_DAY_CHURN;

