/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_FCT_REDEEM_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_FCT_REDEEM_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_FCT_REDEEM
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
 SELECT DROP_PARTITIONS ('EDWACS.LY_FCT_REDEEM','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_FCT_REDEEM
(
    TRANS_ID,
    REQ_DT,
    REF_RESRE_NBR,
    PROD_KEY,
    IDNT_NBR,
    CUST_KEY,
    TRUEID_ID,
    SSOID_NBR,
    TRUECARD_ID,
    TRANS_STAT,
    TRANS_CHNG_DT,
    RETURN_CD,
    RETURN_DESC,
    CMPGN_CD,
    REDEEM_CHNL,
    MRCHNT_ID,
    MRCHNT_CD,
    OUTLET_CD,
    TERMINAL_CD,
    OPERATOR,
    COUPON_CD,
    CMPGN_ID,
    POINT_REDEEM,
    POINT_ACT,
    VALUE_AMT,
    USER_LAT,
    USER_LONG,
    BRANCH_USER_DISTANCE,
    HD_LOADDATE,
    SOURCE,
    PAR_KEY,
    SRC_CTGRY_IND,
    VC_PAR_KEY,
    VC_SYN_DATE
)
SELECT    
    TRANS_ID,
    REQ_DT,
    REF_RESRE_NBR,
    PROD_KEY,
    IDNT_NBR,
    CUST_KEY,
    TRUEID_ID,
    SSOID_NBR,
    TRUECARD_ID,
    TRANS_STAT,
    TRANS_CHNG_DT,
    RETURN_CD,
    RETURN_DESC,
    CMPGN_CD,
    REDEEM_CHNL,
    MRCHNT_ID,
    MRCHNT_CD,
    OUTLET_CD,
    TERMINAL_CD,
    OPERATOR,
    COUPON_CD,
    CMPGN_ID,
    POINT_REDEEM,
    POINT_ACT,
    VALUE_AMT,
    USER_LAT,
    USER_LONG,
    BRANCH_USER_DISTANCE,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    SRC_CTGRY_IND,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_FCT_TRUEYOU_REDEEM

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






