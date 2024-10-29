/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_PREP_DETAIL_DAILY_001.sql 
#  Project         :  DTAC - AEP 
#  Process name    :  SL_FCT_PREP_DETAIL_DAILY
#  Developer       :  Tanapat W.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_PREP_DETAIL_DAILY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Apipa K.           2024-06-24      Initial Version

#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDWACS.SL_FCT_PREP_DETAIL_DAILY ;


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_PREP_DETAIL_DAILY
SELECT *
FROM EDWOACS.TRU_FCT_PREP_DETAIL_DAILY;