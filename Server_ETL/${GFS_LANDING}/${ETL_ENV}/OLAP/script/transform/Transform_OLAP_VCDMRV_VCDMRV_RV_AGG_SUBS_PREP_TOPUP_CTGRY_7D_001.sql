/*#######################################################################
#  Script          :  Transform_OLAP_VCDMRV_VCDMRV_RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D_001.sql
#  Project         :  Cust360
#  Process name    :  VCDMRV_RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D
#  Developer       :  Natthamon R.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_ODS}      =  EDWOACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Natthamon R.          2025-05-07      Initial Version
#  2.0       Natthamon R.          2025-07-08      Added DTAC source
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert TABLE EDMTMP.table_name as select from EDWOACS
TRUNCATE TABLE ${DB_STAGETMP}.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D;
INSERT INTO ${DB_STAGETMP}.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D 
(
        KEY_DAY,
        DATA_DT,
        PROD_KEY,
        ROOT_PROD_KEY,
        MOST_TOPUP_CHNL,
        MOST_TOPUP_SUB_CHNL,
        TOT_TOPUP_TRN,
        TOT_TOPUP_AMT,
        LAST_TOPUP_KEY_DAY,
        MOST_TOPPING_CASH_CHNL,
        TOT_TOPPING_CASH_TRN,
        TOT_TOPPING_CASH_AMT,
        LAST_TOPPING_CASH_KEY_DAY,
        SOURCE,
        VC_DATA_DT,
        VC_LOAD_DT
)

(
SELECT
         KEY_DAY
        ,DATA_DT
        ,CAST(PROD_KEY AS INT) AS PROD_KEY
        ,CAST(ROOT_PROD_KEY AS INT) AS ROOT_PROD_KEY
        ,MOST_TOPUP_CHNL
        ,MOST_TOPUP_SUB_CHNL
        ,TOT_TOPUP_TRN
        ,TOT_TOPUP_AMT
        ,LAST_TOPUP_KEY_DAY
        ,MOST_TOPPING_CASH_CHNL
        ,TOT_TOPPING_CASH_TRN
        ,TOT_TOPPING_CASH_AMT
        ,LAST_TOPPING_CASH_KEY_DAY
        ,SOURCE
        ,VC_PAR_KEY AS VC_DATA_DT
        ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM ${DB_ODS}.TRU_AGG_SUBS_PREP_TOPUP_CTGRY_7D
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE
AND PROD_KEY IS NOT NULL

UNION ALL

SELECT
         KEY_DAY
        ,DATA_DT
        ,CAST(PROD_KEY AS INT) AS PROD_KEY
        ,CAST(ROOT_PROD_KEY AS INT) AS ROOT_PROD_KEY
        ,MOST_TOPUP_CHNL
        ,MOST_TOPUP_SUB_CHNL
        ,TOT_TOPUP_TRN
        ,TOT_TOPUP_AMT
        ,LAST_TOPUP_KEY_DAY
        ,MOST_TOPPING_CASH_CHNL
        ,TOT_TOPPING_CASH_TRN
        ,TOT_TOPPING_CASH_AMT
        ,LAST_TOPPING_CASH_KEY_DAY
        ,SOURCE
        ,VC_PAR_KEY AS VC_DATA_DT
        ,CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM ${DB_ODS}.DTN_AGG_SUBS_PREP_TOPUP_CTGRY_7D
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE
AND PROD_KEY IS NOT NULL
);

--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 '${DB_STAGETMP}.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D'
,'${DATE_DATE}'::DATE
,'${DATE_DATE}'::DATE
,'${DB_TRG}.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE ${DB_STAGETMP}.RV_AGG_SUBS_PREP_TOPUP_CTGRY_7D;