/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_AGG_BONUS_BALANCE_DAILY.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_VCDM_AGG_BONUS_BALANCE_DAILY
#  Developer       :  Tanapat W.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.AGG_BONUS_BALANCE_SANP_D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Tanapat.W           2024-06-13      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
--SELECT DROP_PARTITIONS ('${DB_TRG}.TZTEST_AGG_BONUS_BALANCE_SANP_D','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);
