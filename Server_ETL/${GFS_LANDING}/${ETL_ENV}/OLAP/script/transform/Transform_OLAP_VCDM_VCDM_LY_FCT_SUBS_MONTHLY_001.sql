/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_FCT_SUBS_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_FCT_SUBS_MONTHLY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_FCT_SUBS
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
SELECT DROP_PARTITIONS ('EDWACS.LY_FCT_SUBS','${DATE_YEAR}${DATE_MONTH}'::INT,'${DATE_YEAR}${DATE_MONTH}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_FCT_SUBS

(
    AS_OF_DT,
    AS_OF_MTH,
    PROD_KEY,
    RESOURCE_NBR,
    CUST_KEY,
    IDNT_NBR,
    IDNT_TYPE,
    ACCT_NBR,
    PROD_TYPE,
    TRUECARD_PROD_CTGRY,
    PROD_ACTVTN_TM_KEY_DAY,
    PROD_AGING,
    AVG_AMT,
    CUR_INV_AMT,
    PP_CD,
    DSTRCT_NM,
    PRVNC_NM,
    TRUEID_FLAG,
    SSOID_NBR,
    PROD_CTGRY,
    CONTACT_LANG,
    CRM_CUST_TYPE,
    RSN_CD,
    PROD_GRP,
    CCAATT_CD,
    HD_LOADDATE,
    SOURCE,
    PAR_KEY,
    VC_PAR_KEY,
    VC_SYN_DATE
)
SELECT    
    AS_OF_DT,
    AS_OF_MTH,
    PROD_KEY,
    RESOURCE_NBR,
    CUST_KEY,
    IDNT_NBR,
    IDNT_TYPE,
    ACCT_NBR,
    PROD_TYPE,
    TRUECARD_PROD_CTGRY,
    PROD_ACTVTN_TM_KEY_DAY,
    PROD_AGING,
    AVG_AMT,
    CUR_INV_AMT,
    PP_CD,
    DSTRCT_NM,
    PRVNC_NM,
    TRUEID_FLAG,
    SSOID_NBR,
    PROD_CTGRY,
    CONTACT_LANG,
    CRM_CUST_TYPE,
    RSN_CD,
    PROD_GRP,
    CCAATT_CD,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_FCT_TRUECARD_SUBS

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






