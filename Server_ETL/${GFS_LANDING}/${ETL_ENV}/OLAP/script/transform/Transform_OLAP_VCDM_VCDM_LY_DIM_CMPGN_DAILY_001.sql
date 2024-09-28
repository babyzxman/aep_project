/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_DIM_CMPGN_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_DIM_CMPGN_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_DIM_CMPGN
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

 --STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
 DELETE FROM EDWACS.LY_DIM_CMPGN;

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_DIM_CMPGN
(
    CMPGN_ID,
    CMPGN_CD,
    CMPGN_DESC_TH,
    CMPGN_DESC_EN,
    STRT_DT,
    END_DT,
    CMPGN_STAT,
    POINT_REDEEM,
    POINT_ACT,
    CMPGN_LMT,
    CMPGN_LMT_PERIOD,
    UNIT_CMPGN_LMT,
    PROMO_NM,
    AUTO_REDEEM_FLG,
    OPERATOR,
    NOTIFY_MSG_TH,
    NOTIFY_MSG_EN,
    CMPGN_ACTION,
    PROJ_NM,
    SRVC_CD,
    SEARCH_CD,
    CMPGN_TYPE,
    CMPGN_CTGRY,
    CMPGN_GRP,
    SUB_CMPGN_GRP,
    REWARD_CTGRY,
    CTGRY_NM,
    SUB_CTGRY_NM,
    SUB_CTGRY_NM2,
    CMPGN_THEME_NM_1,
    CMPGN_THEME_NM_2,
    CMPGN_THEME_NM_3,
    SRC_CHNL,
    MRCHN_CD,
    MRCHN_NM_EN,
    MRCHN_NM_TH,
    MRCHN_GRP,
    PROJ_OWN,
    OUTLET_NUM,
    VALUE,
    COST,
    INTER_FLAG,
    REV_AMT,
    SUB_FLAG,
    OUTLET_PARTICIPATE,
    COVERAGE_AREA,
    MRCHN_GRADE,
    PRVNC_NM,
    MRCHN_TYPE,
    BUTGET_SAVE,
    AVG_TRN,
    DEAL_ID,
    CMPGN_LOT,
    CHNL_NM,
    MRCHN_CHNL,
    FLAG_ACTIVE,
    UPD_DT,
    CHRM_GRP_ID,
    CHRM_GRP_NM,
    COUPON_TM_COUNTER,
    MRCHN_COMPANY_NM,
    HD_LOADDATE,
    SOURCE,
    PAR_KEY,
    VC_PAR_KEY,
    VC_SYN_DATE
)
SELECT    
    CMPGN_ID,
    CMPGN_CD,
    CMPGN_DESC_TH,
    CMPGN_DESC_EN,
    STRT_DT,
    END_DT,
    CMPGN_STAT,
    POINT_REDEEM,
    POINT_ACT,
    CMPGN_LMT,
    CMPGN_LMT_PERIOD,
    UNIT_CMPGN_LMT,
    PROMO_NM,
    AUTO_REDEEM_FLG,
    OPERATOR,
    NOTIFY_MSG_TH,
    NOTIFY_MSG_EN,
    CMPGN_ACTION,
    PROJ_NM,
    SRVC_CD,
    SEARCH_CD,
    CMPGN_TYPE,
    CMPGN_CTGRY,
    CMPGN_GRP,
    SUB_CMPGN_GRP,
    REWARD_CTGRY,
    CTGRY_NM,
    SUB_CTGRY_NM,
    SUB_CTGRY_NM2,
    CMPGN_THEME_NM_1,
    CMPGN_THEME_NM_2,
    CMPGN_THEME_NM_3,
    SRC_CHNL,
    MRCHN_CD,
    MRCHN_NM_EN,
    MRCHN_NM_TH,
    MRCHN_GRP,
    PROJ_OWN,
    OUTLET_NUM,
    VALUE,
    COST,
    INTER_FLAG,
    REV_AMT,
    SUB_FLAG,
    OUTLET_PARTICIPATE,
    COVERAGE_AREA,
    MRCHN_GRADE,
    PRVNC_NM,
    MRCHN_TYPE,
    BUTGET_SAVE,
    AVG_TRN,
    DEAL_ID,
    CMPGN_LOT,
    CHNL_NM,
    MRCHN_CHNL,
    FLAG_ACTIVE,
    UPD_DT,
    CHRM_GRP_ID,
    CHRM_GRP_NM,
    COUPON_TM_COUNTER,
    MRCHN_COMPANY_NM,
    HD_LOADDATE ,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_DIM_TRUEYOU_CMPGN

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






