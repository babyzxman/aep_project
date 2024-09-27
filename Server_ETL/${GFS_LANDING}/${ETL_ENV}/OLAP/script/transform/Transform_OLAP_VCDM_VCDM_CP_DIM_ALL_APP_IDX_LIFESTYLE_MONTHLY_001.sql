/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_CP_DIM_ALL_APP_IDX_LIFESTYLE_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_CP_DIM_ALL_APP_IDX_LIFESTYLE_MONTHLY
#  Developer       :  Phuwasit C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDWACS.CP_DIM_ALL_APP_IDX_LIFESTYLE_SNAP_MTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Phuwasit C.           2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDWACS.CP_DIM_ALL_APP_IDX_LIFESTYLE_SNAP_MTH','${DATE_YEAR}${DATE_MONTH}'::INT,'${DATE_YEAR}${DATE_MONTH}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.CP_DIM_ALL_APP_IDX_LIFESTYLE_SNAP_MTH (
        SUBR_ID,
        ACCT_TYPE_CD,
        APP_NM,
        APP_CATE_ID,
        APP_SUBCATE_ID,
        NDAYS,
        DATA_MB,
        DATA_MOU,
        DATA_MB_IDX,
        DATA_MOU_IDX,
        NDAYS_IDX,
        IDX,
        APP_CATE,
        APP_SUBCATE,
        LOADDATE,
        SOURCE,
        DATA_MNTH,
        VC_SYN_DT
    )
 
(SELECT
    SUBR_ID,
    ACCT_TYPE_CD,
    APP_NM,
    APP_CATE_ID,
    APP_SUBCATE_ID,
    NDAYS,
    DATA_MB,
    DATA_MOU,
    DATA_MB_IDX,
    DATA_MOU_IDX,
    NDAYS_IDX,
    IDX,
    APP_CATE,
    APP_SUBCATE,
    LOADDATE,
    SOURCE,
    VC_PAR_KEY AS DATA_MNTH,
    CURRENT_TIMESTAMP AS VC_SYN_DT
FROM
    EDWOACS.DTN_ALL_APP_IDX_LIFESTYLE D
WHERE
    D.VC_PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT)
UNION ALL
(SELECT
    SUBR_ID,
    ACCT_TYPE_CD,
    APP_NM,
    APP_CATE_ID,
    APP_SUBCATE_ID,
    NDAYS,
    DATA_MB,
    DATA_MOU,
    DATA_MB_IDX,
    DATA_MOU_IDX,
    NDAYS_IDX,
    IDX,
    APP_CATE,
    APP_SUBCATE,
    LOADDATE,
    SOURCE,
    VC_PAR_KEY AS DATA_MNTH,
    CURRENT_TIMESTAMP AS VC_SYN_DT
FROM
    EDWOACS.TRU_ALL_APP_IDX_LIFESTYLE T
WHERE
    T.VC_PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT);