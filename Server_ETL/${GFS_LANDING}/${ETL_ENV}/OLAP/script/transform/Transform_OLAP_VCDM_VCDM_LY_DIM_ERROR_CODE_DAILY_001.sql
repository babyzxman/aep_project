/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_DIM_ERROR_CODE_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_DIM_ERROR_CODE_DAILY
#  Developer       :  Win W.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_DIM_ERROR_CODE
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
 DELETE FROM EDWACS.LY_DIM_ERROR_CODE;

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_DIM_ERROR_CODE
(
    ERROR_CD ,
    RETURN_GRP ,
    ERROR_DESC ,
    MSG ,
    HD_LOADDATE ,
    SOURCE ,
    PAR_KEY ,
    VC_PAR_KEY ,
    VC_SYN_DATE 
)
SELECT    

    ERROR_CD,
    RETURN_GRP,
    ERROR_DESC,
    MSG,
    HD_LOADDATE ,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_DIM_TRUEYOU_ERROR_CODE

WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






