/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_PREP_CS_ALL.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_FCT_PREP_CS_ALL
#  Developer       :  Tanapat W.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_PREP_CS_ALL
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
DELETE FROM EDWACS.SL_FCT_PREP_CS_ALL WHERE ACTIVITY_TM_KEY_DAY IN (SELECT DISTINCT ACTIVITY_TM_KEY_DAY FROM  EDWOACS.TRU_FCT_PREP_CS_ALL) ;


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_PREP_CS_ALL
( STAGE_TM_KEY_DAY
, ACTIVITY_TM_KEY_DAY
, BUY_IN_DAY
, BUY_IN_MTH
, ACTV_TM_KEY_DAY
, SUBS_KEY
, MSISDN
, PROD_KEY
, TOPUP_QTY
, TOPUP_AMT
, TOPPING_QTY
, TOPPING_AMT
, TOTAL_QTY
, TOTAL_AMT
, SIM_PRICE
, SIM_PRICE_FLAG
, TP_AMT_N_NOAH
, NEW_VAS_TRX
, NEW_VAS_AMT
, NEW_VAS_TRX_1D
, BAN_NUM
, LOAD_TM_KEY_DAY
, PAR_KEY
, VC_PAR_KEY
, VC_SYN_DATE)
SELECT
STAGE_TM_KEY_DAY
, ACTIVITY_TM_KEY_DAY
, BUY_IN_DAY
, BUY_IN_MTH
, ACTV_TM_KEY_DAY
, SUBS_KEY
, MSISDN
, PROD_KEY
, TOPUP_QTY
, TOPUP_AMT
, TOPPING_QTY
, TOPPING_AMT
, TOTAL_QTY
, TOTAL_AMT
, SIM_PRICE
, SIM_PRICE_FLAG
, TP_AMT_N_NOAH
, NEW_VAS_TRX
, NEW_VAS_AMT
, NEW_VAS_TRX_1D
, BAN_NUM
, LOAD_TM_KEY_DAY
, PAR_KEY
, VC_PAR_KEY
, VC_SYN_DATE
FROM EDWOACS.TRU_FCT_PREP_CS_ALL;