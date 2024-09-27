/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_AGG_AREA_POINT_BALANCE_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_AGG_AREA_POINT_BALANCE_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_AGG_AREA_POINT_BALANCE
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
 SELECT DROP_PARTITIONS ('EDWACS.LY_AGG_AREA_POINT_BALANCE','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_AGG_AREA_POINT_BALANCE
(
    AS_OF_DT,
    AS_OF_MTH,
    PROD_SUBS_TYPE,
    REWARD_SEGMENT,
    POINT_RNG,
    TRUEID_MEMBER,
    HOP_HINTS,
    PROVINCE,
    TDS_RGM_CODE,
    POINT_IND,
    YAU_IND,
    MAU_IND,
    POINT,
    NSUB,
    NCUST,
    HD_LOADDATE,
    SOURCE,
    PAR_KEY,
    VC_PAR_KEY,
    VC_SYN_DATE
)
SELECT    
    AS_OF_DT,
    AS_OF_MTH,
    PROD_SUBS_TYPE,
    REWARD_SEGMENT,
    POINT_RNG,
    TRUEID_MEMBER,
    HOP_HINTS,
    PROVINCE,
    TDS_RGM_CODE,
    POINT_IND,
    YAU_IND,
    MAU_IND,
    POINT,
    NSUB,
    NCUST,
    HD_LOADDATE,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_AGG_AREA_POINT_BALANCE

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






