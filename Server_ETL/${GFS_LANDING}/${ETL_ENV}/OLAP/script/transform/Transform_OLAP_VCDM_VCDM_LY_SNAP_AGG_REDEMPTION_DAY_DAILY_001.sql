/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_SNAP_AGG_REDEMPTION_DAY_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_SNAP_AGG_REDEMPTION_DAY_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_SNAP_AGG_REDEMPTION_DAY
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
 SELECT DROP_PARTITIONS ('EDWACS.LY_SNAP_AGG_REDEMPTION_DAY','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_SNAP_AGG_REDEMPTION_DAY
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
    CMPGN_CD,
    PROJ_NM,
    MRCHNT_NM_EN,
    REDEEM_IND,
    REDEEM_TRN,
    POINT_REDEEM,
    REDEEM_365D_IND,
    REDEEM_YTD_IND,
    REDEEM_30D_IND,
    REDEEM_MTD_IND,
    REDEEM_7D_IND,
    REDEEM_WTD_IND,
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
    CMPGN_CD,
    PROJ_NM,
    MRCHNT_NM_EN,
    REDEEM_IND,
    REDEEM_TRN,
    POINT_REDEEM,
    REDEEM_365D_IND,
    REDEEM_YTD_IND,
    REDEEM_30D_IND,
    REDEEM_MTD_IND,
    REDEEM_7D_IND,
    REDEEM_WTD_IND,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_SNAP_AGG_REDEMPTION_DAY

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






