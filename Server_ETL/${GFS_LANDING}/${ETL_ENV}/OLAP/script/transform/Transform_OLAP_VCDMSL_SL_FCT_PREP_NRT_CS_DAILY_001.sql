/*#######################################################################
#  Script          :  Transform_OLAP_VCDMSL_SL_FCT_PREP_NRT_CS_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SL_FCT_PREP_NRT_CS
#  Developer       :  Tanapat W.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_PREP_NRT_CS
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
DELETE FROM EDWACS.SL_FCT_PREP_NRT_CS WHERE ACTV_TM_KEY_DAY IN (SELECT DISTINCT ACTV_TM_KEY_DAY 
 FROM  EDWOACS.SL_FCT_PREP_NRT_CS
 WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE) ;
 ) ;


 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_PREP_NRT_CS
(ACTV_TM_KEY_DAY
, ACTV_TM_KEY_DAY_HR
, ACTV_TM_KEY_HR
, ACTIVITY_TYPE_CODE
, MSISDN
, ORIG_SIM
, ORIG_IMSI
, FIRST_ACTV_PP_CODE
, FIRST_ACTV_PP_DESC
, SIM_OWNER_CODE
, HPA_PPN_TM_KEY_HR
, HPA_UPD_TM_KEY_HR
, BSNS_INTRACN_ITEM_ID
, BSNS_INTRACN_ID
, ACTN
, REF_CUST_ID
, REF_CMPNY_CD
, SIM_SRL_NBR
, ITEM_STAT
, REG_PARTNER_CODE
, OITEM_PPN_TM_KEY_HR
, PARTNER_CODE
, PARTNER_CODE_IND
, MAX_ACTV_TM_KEY_HR
, TOPUP_AMT
, TOPPING_AMT
, MAX_TPUP_TM_KEY_HR
, MAX_TOPPING_TM_KEY_HR
, TDS_SUB_CHANNEL_CODE
, BU_SUB_CHANNEL_CODE
, PARTNER_SCAB_CODE
, PARTNER_CCAATT
, CS20
, CS20P
, CS90
, CS90P
, CS150
, VAS_SUBS
, VAS_AMT
, ST_LOAD_TM_KEY_DAY
, ST_DEALER_CODE
, PARTNER_CODE2
, PARTNER_CODE_IND2
, HD_LOADDATE
, PAR_KEY
, VC_PAR_KEY)

SELECT
 ACTV_TM_KEY_DAY
, ACTV_TM_KEY_DAY_HR
, ACTV_TM_KEY_HR
, ACTIVITY_TYPE_CODE
, MSISDN
, ORIG_SIM
, ORIG_IMSI
, FIRST_ACTV_PP_CODE
, FIRST_ACTV_PP_DESC
, SIM_OWNER_CODE
, HPA_PPN_TM_KEY_HR
, HPA_UPD_TM_KEY_HR
, BSNS_INTRACN_ITEM_ID
, BSNS_INTRACN_ID
, ACTN
, REF_CUST_ID
, REF_CMPNY_CD
, SIM_SRL_NBR
, ITEM_STAT
, REG_PARTNER_CODE
, OITEM_PPN_TM_KEY_HR
, PARTNER_CODE
, PARTNER_CODE_IND
, MAX_ACTV_TM_KEY_HR
, TOPUP_AMT
, TOPPING_AMT
, MAX_TPUP_TM_KEY_HR
, MAX_TOPPING_TM_KEY_HR
, TDS_SUB_CHANNEL_CODE
, BU_SUB_CHANNEL_CODE
, PARTNER_SCAB_CODE
, PARTNER_CCAATT
, CS20
, CS20P
, CS90
, CS90P
, CS150
, VAS_SUBS
, VAS_AMT
, ST_LOAD_TM_KEY_DAY
, ST_DEALER_CODE
, PARTNER_CODE2
, PARTNER_CODE_IND2
, HD_LOADDATE
, PAR_KEY
, VC_PAR_KEY
FROM EDWOACS.SL_FCT_PREP_NRT_CS;