/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_AGG_REDEMPTION_DAY_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_AGG_REDEMPTION_DAY_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_AGG_REDEMPTION_DAY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
(
#  ---------------------------------------------------------------------
#  1.0       Win W.             2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE PARTITION BEFORE INSERT DATA TO TABLE--
 SELECT DROP_PARTITIONS ('EDWACS.LY_AGG_REDEMPTION_DAY','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_AGG_REDEMPTION_DAY
(
    AGG_TM_KEY_DAY,
    CUST_KEY,
    PROD_KEY,
    RESOURCE_NBR,
    SSOID_NBR,
    IDNT_NBR,
    PROD_SUB_TYPE,
    CUST_TYPE,
    REDEEM_CHNL,
    REWARD_SEGMENT,
    REWARD_SEGMENT_STAT,
    REGION_NM,
    CCAATT_CD,
    HOP_HINT,
    PRVNC_NM_EN,
    PRVNC_NM_TH,
    SRVC_AGE,
    DATA_USG_RNG,
    ARPU_RNG,
    ARPA_RNG,
    GENDER,
    CUST_AGE,
    CUST_AGING,
    CUST_LIFESTAGE,
    CUST_LIFESTYLE,
    USER_STAT,
    CMPGN_CD,
    PROJ_NM,
    CTGRY_NM,
    CMPGN_GRP,
    FOOD_NOFOOD_CTGRY,
    MRCHNT_NM_EN,
    MRCHNT_NM_TH,
    ARPU_AMT,
    ARPA_AMT,
    REDEEM_STAT,
    REDEEM_IND,
    REV_AMT,
    REDEEM_TRN,
    POINT_REDEEM,
    HD_LOADDATE,
    SOURCE,
    PAR_KEY,
    VC_PAR_KEY,
    VC_SYN_DATE
)
SELECT    
    AGG_TM_KEY_DAY,
    CUST_KEY,
    PROD_KEY,
    RESOURCE_NBR,
    SSOID_NBR,
    IDNT_NBR,
    PROD_SUB_TYPE,
    CUST_TYPE,
    REDEEM_CHNL,
    REWARD_SEGMENT,
    REWARD_SEGMENT_STAT,
    REGION_NM,
    CCAATT_CD,
    HOP_HINT,
    PRVNC_NM_EN,
    PRVNC_NM_TH,
    SRVC_AGE,
    DATA_USG_RNG,
    ARPU_RNG,
    ARPA_RNG,
    GENDER,
    CUST_AGE,
    CUST_AGING,
    CUST_LIFESTAGE,
    CUST_LIFESTYLE,
    USER_STAT,
    CMPGN_CD,
    PROJ_NM,
    CTGRY_NM,
    CMPGN_GRP,
    FOOD_NOFOOD_CTGRY,
    MRCHNT_NM_EN,
    MRCHNT_NM_TH,
    ARPU_AMT,
    ARPA_AMT,
    REDEEM_STAT,
    REDEEM_IND,
    REV_AMT,
    REDEEM_TRN,
    POINT_REDEEM,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_AGG_REDEMPTION_DAY

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






