/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_FCT_SUBS_SERVICE_PREP_001.sql
#  Project         :  True Guarantee
#  Process name    :  VCDM_FCT_SUBS_SERVICE_PREP
#  Developer       :  Yutthana P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.FCT_SUBS_SERVICE_PREP
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Yutthana P.           2025-08-20      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDMACS.FCT_SUBS_SERVICE_PREP', '${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE); 


 --STEP 2 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.FCT_SUBS_SERVICE_PREP (
,  DWH_KEY
,  PROD_KEY
,  PROD_NBR
,  REF_RESRE_NBR
,  ACCT_ID
,  REF_TRANS_ID
,  PROD_TYP_CD
,  PROD_TYP_NM
,  PROD_SUB_TYP
,  PROD_OFR_KEY
,  PROD_OFR_CD
,  PROD_OFR_NM
,  PROD_OFR_TYP
,  EFF_DT
,  EXP_DT
,  EFF_TM_KEY_DAY
,  EXP_TM_KEY_DAY
,  PKG_DUE_DT
,  PKG_END_DT
,  SRC_TYP
,  INS_WF_RUN_ID
,  PPN_TM
,  UPD_WF_RUN_ID
,  UPD_TM
,  HD_LOADDATE
,  PAR_KEY
,  PROCESS_NAME
,  VC_PAR_KEY
,  VC_SYN_DATE
)
SELECT DWH_KEY
,  PROD_KEY
,  PROD_NBR
,  REF_RESRE_NBR
,  ACCT_ID
,  REF_TRANS_ID
,  PROD_TYP_CD
,  PROD_TYP_NM
,  PROD_SUB_TYP
,  PROD_OFR_KEY
,  PROD_OFR_CD
,  PROD_OFR_NM
,  PROD_OFR_TYP
,  EFF_DT
,  EXP_DT
,  EFF_TM_KEY_DAY
,  EXP_TM_KEY_DAY
,  PKG_DUE_DT
,  PKG_END_DT
,  SRC_TYP
,  INS_WF_RUN_ID
,  PPN_TM
,  UPD_WF_RUN_ID
,  UPD_TM
,  HD_LOADDATE
,  PAR_KEY
, 'TRU_FCT_SUBS_SERVICE_PREP' AS PROCESS_NAME
, VC_PAR_KEY
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_FCT_SUBS_SERVICE_PREP
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
