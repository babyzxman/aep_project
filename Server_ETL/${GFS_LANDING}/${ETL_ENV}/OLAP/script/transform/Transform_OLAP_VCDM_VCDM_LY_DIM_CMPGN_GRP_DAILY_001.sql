/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_LY_DIM_CMPGN_GRP_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_LY_DIM_CMPGN_GRP_DAILY
#  Developer       :  Siriwan P.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.LY_DIM_CMPGN_GRP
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
 DELETE FROM EDWACS.LY_DIM_CMPGN_GRP;

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.LY_DIM_CMPGN_GRP
(
    CMPGN_GRP_KEY ,
    CMPGN_GRP ,
    CMPGN_CD ,
    CMPGN_NM ,
    OWNER ,
    HD_LOADDATE ,
    SOURCE ,
    PAR_KEY ,
    VC_PAR_KEY ,
    VC_SYN_DATE 
)
SELECT    

 CMPGN_GRP_KEY ,
    CMPGN_GRP ,
    CMPGN_CD ,
    CMPGN_NM ,
    OWNER ,
    HD_LOADDATE ,
    'TRUE' AS SOURCE ,
    PAR_KEY ,
    '${DATE_DATE}'::DATE AS VC_PAR_KEY ,
    CURRENT_TIMESTAMP AS VC_SYN_DATE 

     FROM EDWOACS.TRU_LY_DIM_TRUEYOU_CMPGN_GRP CMP_GRP

WHERE CMP_GRP.VC_PAR_KEY = '${DATE_DATE}'::DATE;






