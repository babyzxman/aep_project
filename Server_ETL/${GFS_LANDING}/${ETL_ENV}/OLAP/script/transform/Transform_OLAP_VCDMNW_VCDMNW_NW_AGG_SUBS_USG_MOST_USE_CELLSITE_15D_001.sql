/*#######################################################################
#  Script          :  Transform_OLAP_VCDMNW_VCDMNW_NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D_001.sql
#  Project         :  Cust360
#  Process name    :  VCDMNW_NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D
#  Developer       :  Siriwan P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_ODS}      =  EDWOACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Siriwan P.          2025-05-09      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--1.insert TABLE EDMTMP.table_name as select from EDWOACS
TRUNCATE TABLE ${DB_STAGETMP}.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D;
INSERT INTO ${DB_STAGETMP}.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D
(
        KEY_DAY,
        DATA_DT,
        PROD_KEY,
        ROOT_PROD_KEY,
        MOST_USE_CELL_ID,
        COMPANY_CD,
        RESOURCE_NBR,
        CELL_NM,
        SITE_OWNER,
        STD_SITE_NM,
        STD_SITE_REF,
        SUB_DISTRICT_TH,
        DISTRICT_TH,
        PROVINCE_TH,
        CCAATT_CD,
        PROD_CTGRY,
        TOT_CDR_CNT,
        TOT_VOICE_DUR,
        TOT_VOICE_CNT,
        TOT_VOICE_IN_DUR,
        TOT_VOICE_IN_CNT,
        TOT_VOICE_OUT_DUR,
        TOT_VOICE_OUT_CNT,
        TOT_ONNET_VOICE_DUR,
        TOT_ONNET_VOICE_CNT,
        TOT_OFFNET_VOICE_DUR,
        TOT_OFFNET_VOICE_CNT,
        TOT_ONNET_VOICE_IN_DUR,
        TOT_ONNET_VOICE_IN_CNT,
        TOT_ONNET_VOICE_OUT_DUR,
        TOT_ONNET_VOICE_OUT_CNT,
        TOT_OFFNET_VOICE_IN_DUR,
        TOT_OFFNET_VOICE_IN_CNT,
        TOT_OFFNET_VOICE_OUT_DUR,
        TOT_OFFNET_VOICE_OUT_CNT,
        TOT_VOICE_IR_DUR,
        TOT_VOICE_IR_CNT,
        TOT_VOICE_IDD_DUR,
        TOT_VOICE_IDD_CNT,
        TOT_SMS_CNT,
        TOT_SMS_IN_CNT,
        TOT_SMS_OUT_CNT,
        TOT_ONNET_SMS_CNT,
        TOT_ONNET_SMS_IN_CNT,
        TOT_ONNET_SMS_OUT_CNT,
        TOT_OFFNET_SMS_CNT,
        TOT_OFFNET_SMS_IN_CNT,
        TOT_OFFNET_SMS_OUT_CNT,
        TOT_SMS_IR_CNT,
        TOT_SMS_IDD_CNT,
        TOT_DATA_DUR,
        TOT_DATA_VOL,
        TOT_DATA_5G_DUR,
        TOT_DATA_5G_VOL,
        TOT_DATA_UL_VOL,
        TOT_DATA_DL_VOL,
        TOT_DATA_IR_DUR,
        TOT_DATA_IR_VOL,
        TOT_ONNET_TOPPING_OUT_DUR,
        TOT_ONNET_TOPPING_OUT_CNT,
        TOT_ONNET_TOPPING_VOICE_OUT_DUR,
        TOT_ONNET_TOPPING_VOICE_OUT_CNT,
        TOT_OFFNET_TOPPING_OUT_DUR,
        TOT_OFFNET_TOPPING_OUT_CNT,
        TOT_OFFNET_TOPPING_VOICE_OUT_DUR,
        TOT_OFFNET_TOPPING_VOICE_OUT_CNT,
        TOT_ONNET_BONUS_OUT_DUR,
        TOT_ONNET_BONUS_OUT_CNT,
        TOT_OFFNET_BONUS_OUT_DUR,
        TOT_OFFNET_BONUS_OUT_CNT,
        SOURCE,
        VC_DATA_DT,
        VC_LOAD_DT

)

(
SELECT
        CAST(KEY_DAY AS INT) AS KEY_DAY,
        DATA_DT,
        CAST(PROD_KEY AS INT) AS PROD_KEY,
        CAST(ROOT_PROD_KEY AS INT) AS ROOT_PROD_KEY,
        MOST_USE_CELL_ID,
        COMPANY_CD,
        RESOURCE_NBR,
        CELL_NM,
        SITE_OWNER,
        STD_SITE_NM,
        STD_SITE_REF,
        SUB_DISTRICT_TH,
        DISTRICT_TH,
        PROVINCE_TH,
        CCAATT_CD,
        PROD_CTGRY,
        TOT_CDR_CNT,
        TOT_VOICE_DUR,
        TOT_VOICE_CNT,
        TOT_VOICE_IN_DUR,
        TOT_VOICE_IN_CNT,
        TOT_VOICE_OUT_DUR,
        TOT_VOICE_OUT_CNT,
        TOT_ONNET_VOICE_DUR,
        TOT_ONNET_VOICE_CNT,
        TOT_OFFNET_VOICE_DUR,
        TOT_OFFNET_VOICE_CNT,
        TOT_ONNET_VOICE_IN_DUR,
        TOT_ONNET_VOICE_IN_CNT,
        TOT_ONNET_VOICE_OUT_DUR,
        TOT_ONNET_VOICE_OUT_CNT,
        TOT_OFFNET_VOICE_IN_DUR,
        TOT_OFFNET_VOICE_IN_CNT,
        TOT_OFFNET_VOICE_OUT_DUR,
        TOT_OFFNET_VOICE_OUT_CNT,
        TOT_VOICE_IR_DUR,
        TOT_VOICE_IR_CNT,
        TOT_VOICE_IDD_DUR,
        TOT_VOICE_IDD_CNT,
        TOT_SMS_CNT,
        TOT_SMS_IN_CNT,
        TOT_SMS_OUT_CNT,
        TOT_ONNET_SMS_CNT,
        TOT_ONNET_SMS_IN_CNT,
        TOT_ONNET_SMS_OUT_CNT,
        TOT_OFFNET_SMS_CNT,
        TOT_OFFNET_SMS_IN_CNT,
        TOT_OFFNET_SMS_OUT_CNT,
        TOT_SMS_IR_CNT,
        TOT_SMS_IDD_CNT,
        TOT_DATA_DUR,
        TOT_DATA_VOL,
        TOT_DATA_5G_DUR,
        TOT_DATA_5G_VOL,
        TOT_DATA_UL_VOL,
        TOT_DATA_DL_VOL,
        TOT_DATA_IR_DUR,
        TOT_DATA_IR_VOL,
        TOT_ONNET_TOPPING_OUT_DUR,
        TOT_ONNET_TOPPING_OUT_CNT,
        TOT_ONNET_TOPPING_VOICE_OUT_DUR,
        TOT_ONNET_TOPPING_VOICE_OUT_CNT,
        TOT_OFFNET_TOPPING_OUT_DUR,
        TOT_OFFNET_TOPPING_OUT_CNT,
        TOT_OFFNET_TOPPING_VOICE_OUT_DUR,
        TOT_OFFNET_TOPPING_VOICE_OUT_CNT,
        TOT_ONNET_BONUS_OUT_DUR,
        TOT_ONNET_BONUS_OUT_CNT,
        TOT_OFFNET_BONUS_OUT_DUR,
        TOT_OFFNET_BONUS_OUT_CNT,
        SOURCE,
        VC_PAR_KEY AS VC_DATA_DT,
        CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM ${DB_ODS}.TRU_AGG_SUBS_USG_MOST_USE_CELLSITE_15D
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE
AND PROD_KEY IS NOT NULL

UNION ALL

SELECT
        KEY_DAY,
        DATA_DT,
        PROD_KEY,
        ROOT_PROD_KEY,
        MOST_USE_CELL_ID,
        COMPANY_CD,
        RESOURCE_NBR,
        CELL_NM,
        SITE_OWNER,
        STD_SITE_NM,
        STD_SITE_REF,
        SUB_DISTRICT_TH,
        DISTRICT_TH,
        PROVINCE_TH,
        CCAATT_CD,
        PROD_CTGRY,
        TOT_CDR_CNT,
        TOT_VOICE_DUR,
        TOT_VOICE_CNT,
        TOT_VOICE_IN_DUR,
        TOT_VOICE_IN_CNT,
        TOT_VOICE_OUT_DUR,
        TOT_VOICE_OUT_CNT,
        TOT_ONNET_VOICE_DUR,
        TOT_ONNET_VOICE_CNT,
        TOT_OFFNET_VOICE_DUR,
        TOT_OFFNET_VOICE_CNT,
        TOT_ONNET_VOICE_IN_DUR,
        TOT_ONNET_VOICE_IN_CNT,
        TOT_ONNET_VOICE_OUT_DUR,
        TOT_ONNET_VOICE_OUT_CNT,
        TOT_OFFNET_VOICE_IN_DUR,
        TOT_OFFNET_VOICE_IN_CNT,
        TOT_OFFNET_VOICE_OUT_DUR,
        TOT_OFFNET_VOICE_OUT_CNT,
        TOT_VOICE_IR_DUR,
        TOT_VOICE_IR_CNT,
        TOT_VOICE_IDD_DUR,
        TOT_VOICE_IDD_CNT,
        TOT_SMS_CNT,
        TOT_SMS_IN_CNT,
        TOT_SMS_OUT_CNT,
        TOT_ONNET_SMS_CNT,
        TOT_ONNET_SMS_IN_CNT,
        TOT_ONNET_SMS_OUT_CNT,
        TOT_OFFNET_SMS_CNT,
        TOT_OFFNET_SMS_IN_CNT,
        TOT_OFFNET_SMS_OUT_CNT,
        TOT_SMS_IR_CNT,
        TOT_SMS_IDD_CNT,
        TOT_DATA_DUR,
        TOT_DATA_VOL,
        TOT_DATA_5G_DUR,
        TOT_DATA_5G_VOL,
        TOT_DATA_UL_VOL,
        TOT_DATA_DL_VOL,
        TOT_DATA_IR_DUR,
        TOT_DATA_IR_VOL,
        TOT_ONNET_TOPPING_OUT_DUR,
        TOT_ONNET_TOPPING_OUT_CNT,
        TOT_ONNET_TOPPING_VOICE_OUT_DUR,
        TOT_ONNET_TOPPING_VOICE_OUT_CNT,
        TOT_OFFNET_TOPPING_OUT_DUR,
        TOT_OFFNET_TOPPING_OUT_CNT,
        TOT_OFFNET_TOPPING_VOICE_OUT_DUR,
        TOT_OFFNET_TOPPING_VOICE_OUT_CNT,
        TOT_ONNET_BONUS_OUT_DUR,
        TOT_ONNET_BONUS_OUT_CNT,
        TOT_OFFNET_BONUS_OUT_DUR,
        TOT_OFFNET_BONUS_OUT_CNT,
        SOURCE,
        VC_PAR_KEY AS VC_DATA_DT,
        CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM ${DB_ODS}.DTN_AGG_SUBS_USG_MOST_USE_CELLSITE_15D
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE
AND PROD_KEY IS NOT NULL
);

--2. swap partitions (EDMTMP.table_name , partitions1, partitions2, EDMACS.table_name)
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(
 '${DB_STAGETMP}.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D'
,'${DATE_DATE}'::DATE
,'${DATE_DATE}'::DATE
,'${DB_TRG}.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D'
);


--3.truncate EDMTMP.table_name
TRUNCATE TABLE ${DB_STAGETMP}.NW_AGG_SUBS_USG_MOST_USE_CELLSITE_15D;