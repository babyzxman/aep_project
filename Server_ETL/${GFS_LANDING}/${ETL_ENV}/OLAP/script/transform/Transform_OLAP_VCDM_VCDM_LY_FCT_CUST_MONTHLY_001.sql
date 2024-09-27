/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_FCT_CUST_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_FCT_CUST_MONTHLY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_FCT_CUST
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
 SELECT DROP_PARTITIONS ('EDWACS.LY_FCT_CUST','${DATE_YEAR}${DATE_MONTH}'::INT,'${DATE_YEAR}${DATE_MONTH}'::INT);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_FCT_CUST

(
    AS_OF_DT
    ,AS_OF_MTH
    ,IDNT_NBR
    ,IDNT_TYPE
    ,CUST_NM
    ,GENDER
    ,BIRTHDATE
    ,CUST_AGE
    ,DSTRCT_NM
    ,PRVNC_NM
    ,ZIP_CD
    ,CRM_REGION_KEY
    ,TRUECARD_GRADE
    ,TRUECARD_STAT
    ,CRM_CUST_TYPE
    ,RSN_CD
    ,GRADE_STAT
    ,CUST_AGING
    ,CUR_INV_AMT
    ,AVG_REV_AMT
    ,EMP_IND
    ,GRACE_PERIOD
    ,MULTIPLIER
    ,CALC_TRUECARD_MTH
    ,CALC_TRUECARD_TYPE
    ,CALC_TRUECARD_DESC
    ,CALC_CRM_CUST_TYPE
    ,CALC_TRUECARD_RSN
    ,CALC_EXP_TM_KEY_DAY
    ,POST_TMH_TOT_SUBS
    ,PRE_TMH_TOT_SUBS
    ,TMH_TOT_SUBS
    ,INTERNET_TOT_SUBS
    ,TVS_TOT_SUBS
    ,FL_TOT_SUBS
    ,POST_TMH_AMT_AVG
    ,PRE_TMH_AMT_AVG
    ,TMH_AMT_AVG
    ,INTERNET_AMT_AVG
    ,TVS_AMT_AVG
    ,FL_AMT_AVG
    ,POST_IND
    ,PRE_IND
    ,TMH_IND
    ,TOL_IND
    ,TVS_IND
    ,FL_IND
    ,PROD_COMBINE
    ,NUM_TVS_PLATINUM
    ,NUM_TVS_GOLD
    ,NUM_TVS_OTH
    ,REV_TVS_PLATINUM
    ,REV_TVS_GOLD
    ,REV_TVS_OTH
    ,CERT_TYPE_CD
    ,CERT_TYPE_DESC
    ,EMP_COMPANY_NM
    ,VIP_IND
    ,TRUEID_FLAG
    ,HD_LOADDATE
    ,SOURCE
    ,PAR_KEY
    ,VC_PAR_KEY
    ,VC_SYN_DATE
)
SELECT    
    AS_OF_DT,
    AS_OF_MTH,
    IDNT_NBR,
    IDNT_TYPE,
    CUST_NM,
    GENDER,
    BIRTHDATE,
    CUST_AGE,
    DSTRCT_NM,
    PRVNC_NM,
    ZIP_CD,
    CRM_REGION_KEY,
    TRUECARD_GRADE,
    TRUECARD_STAT,
    CRM_CUST_TYPE,
    RSN_CD,
    GRADE_STAT,
    CUST_AGING,
    CUR_INV_AMT,
    AVG_REV_AMT,
    EMP_IND,
    GRACE_PERIOD,
    MULTIPLIER,
    CALC_TRUECARD_MTH,
    CALC_TRUECARD_TYPE,
    CALC_TRUECARD_DESC,
    CALC_CRM_CUST_TYPE,
    CALC_TRUECARD_RSN,
    CALC_EXP_TM_KEY_DAY,
    POST_TMH_TOT_SUBS,
    PRE_TMH_TOT_SUBS,
    TMH_TOT_SUBS,
    INTERNET_TOT_SUBS,
    TVS_TOT_SUBS,
    FL_TOT_SUBS,
    POST_TMH_AMT_AVG,
    PRE_TMH_AMT_AVG,
    TMH_AMT_AVG,
    INTERNET_AMT_AVG,
    TVS_AMT_AVG,
    FL_AMT_AVG,
    POST_IND,
    PRE_IND,
    TMH_IND,
    TOL_IND,
    TVS_IND,
    FL_IND,
    PROD_COMBINE,
    NUM_TVS_PLATINUM,
    NUM_TVS_GOLD,
    NUM_TVS_OTH,
    REV_TVS_PLATINUM,
    REV_TVS_GOLD,
    REV_TVS_OTH,
    CERT_TYPE_CD,
    CERT_TYPE_DESC,
    EMP_COMPANY_NM,
    VIP_IND,
    TRUEID_FLAG,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_FCT_TRUECARD_CUST

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






