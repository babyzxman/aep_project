/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDMPF_PF_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST_MONTHLY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDMPF_PF_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST_MONTHLY
#  Developer       :  Phuwasit C.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.PF_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST_SNAP_M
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
SELECT DROP_PARTITIONS ('EDMACS.PF_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST_SNAP_M','${DATE_YEAR}${DATE_MONTH}'::INT,'${DATE_YEAR}${DATE_MONTH}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMACS.PF_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST_SNAP_M (
        ROOT_ID,
        REF_PROD_KEY,
        INTEREST_RANK1,
        INTEREST_RANK2,
        INTEREST_RANK3,
        INTEREST_RANK4,
        INTEREST_RANK5,
        LOADDATE,
        SOURCE,
        VC_DATA_MTH,
        VC_LOAD_DT
    )
 
(SELECT
    ROOT_ID,
    REF_PROD_KEY,
    INTEREST_RANK1,
    INTEREST_RANK2,
    INTEREST_RANK3,
    INTEREST_RANK4,
    INTEREST_RANK5,
    LOADDATE,
    SRC AS SOURCE,
    PAR_KEY AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    EDWOACS.DTN_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST D
WHERE
    D.PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT)
UNION ALL
(SELECT
    ROOT_ID,
    REF_PROD_KEY,
    INTEREST_RANK1,
    INTEREST_RANK2,
    INTEREST_RANK3,
    INTEREST_RANK4,
    INTEREST_RANK5,
    LOADDATE,
    SRC AS SOURCE,
    PAR_KEY AS VC_DATA_MTH,
    CURRENT_TIMESTAMP AS VC_LOAD_DT
FROM
    EDWOACS.TRU_DIM_ROOT_LIFESTYLE_CTGRY_INTEREST T
WHERE
    T.PAR_KEY = '${DATE_YEAR}${DATE_MONTH}'::INT);