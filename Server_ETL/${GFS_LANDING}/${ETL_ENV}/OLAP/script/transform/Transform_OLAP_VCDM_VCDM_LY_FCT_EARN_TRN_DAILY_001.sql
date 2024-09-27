/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_FCT_EARN_TRN_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_FCT_EARN_TRN_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_FCT_EARN_TRN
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
 SELECT DROP_PARTITIONS ('EDWACS.LY_FCT_EARN_TRN','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_FCT_EARN_TRN
(
    TRN_DT ,
    IDNT_NBR ,
    REWARD_SEGMENT ,
    ACTIVITY_CD ,
    ACTIVITY_DESC ,
    POINT_TYPE_GRP ,
    TOT_POINT ,
    PRE_IND ,
    POST_IND ,
    TMH_IND ,
    TOL_IND ,
    TVS_IND ,
    HD_LOADDATE ,
    SOURCE ,
    PAR_KEY ,
    VC_PAR_KEY ,
    VC_SYN_DATE 
)
SELECT    
    TRN_DT ,
    IDNT_NBR ,
    REWARD_SEGMENT ,
    ACTIVITY_CD ,
    ACTIVITY_DESC ,
    POINT_TYPE_GRP ,
    TOT_POINT ,
    PRE_IND ,
    POST_IND ,
    TMH_IND ,
    TOL_IND ,
    TVS_IND ,
    HD_LOADDATE ,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_FCT_TRUEYOU_EARN_TRN

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






