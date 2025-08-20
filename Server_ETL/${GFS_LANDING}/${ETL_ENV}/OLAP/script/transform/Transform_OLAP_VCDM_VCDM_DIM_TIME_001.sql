/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_DIM_TIME_001.sql
#  Project         :  True Guarantee
#  Process name    :  VCDM_DIM_TIME
#  Developer       :  Yutthana P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.DIM_TIME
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
SELECT DROP_PARTITIONS ('EDMACS.DIM_TIME', '${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE); 


 --STEP 2 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.DIM_TIME (
DWH_KEY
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
, 'TRU_DIM_TIME' AS PROCESS_NAME
, VC_PAR_KEY
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_DIM_TIME
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
