/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDMPF_PF_DIM_ROOT_LIFESTYLE_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDMPF_PF_DIM_ROOT_LIFESTYLE_MONTHLY
#  Developer       :  Phuwasit C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.PF_DIM_ROOT_LIFESTYLE_SNAP_M
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Phuwasit C.           2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDMACS.PF_DIM_ROOT_LIFESTYLE_SNAP_M','${DATE_YEAR}${DATE_MONTH}'::INT,'${DATE_YEAR}${DATE_MONTH}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMACS.PF_DIM_ROOT_LIFESTYLE_SNAP_M (
        ROOT_ID,
        REF_PROD_KEY,
        POST_IND,
        APP_NM,
        APP_CTGRY_CD,
        APP_SUB_CTGRY_CD,
        NO_OF_DAY,
        TOT_DATA_MB,
        TOT_DATA_MOU,
        DATA_MB_SCORE,
        DATA_MOU_SCORE,
        NO_OF_DAY_SCORE,
        APP_SCORE,
        APP_CTGRY_NM,
        APP_SUB_CTGRY_NM,
        LOADDATE,
        SOURCE,
        VC_DATA_MTH,
        VC_LOAD_DT
    )
 
(SELECT
    ROOT_ID,
    REF_PROD_KEY,
    POST_IND,
    APP_NM,
    APP_CTGRY_CD,
    APP_SUB_CTGRY_CD,
    NO_OF_DAY,
    TOT_DATA_MB,
    TOT_DATA_MOU,
    DATA_MB_SCORE,
    DATA_MOU_SCORE,
    NO_OF_DAY_SCORE,
    APP_SCORE,
    APP_CTGRY_NM,
    APP_SUB_CTGRY_NM,
    LOADDATE,
    SRC AS SOURCE,
    PAR_KEY AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    EDWOACS.DTN_DIM_ROOT_LIFESTYLE D
WHERE
    D.PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT)
UNION ALL
(SELECT
    ROOT_ID,
    REF_PROD_KEY,
    POST_IND,
    APP_NM,
    APP_CTGRY_CD,
    APP_SUB_CTGRY_CD,
    NO_OF_DAY,
    TOT_DATA_MB,
    TOT_DATA_MOU,
    DATA_MB_SCORE,
    DATA_MOU_SCORE,
    NO_OF_DAY_SCORE,
    APP_SCORE,
    APP_CTGRY_NM,
    APP_SUB_CTGRY_NM,
    LOADDATE,
    SRC AS SOURCE,
    PAR_KEY AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    EDWOACS.TRU_DIM_ROOT_LIFESTYLE T
WHERE
    T.PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT);