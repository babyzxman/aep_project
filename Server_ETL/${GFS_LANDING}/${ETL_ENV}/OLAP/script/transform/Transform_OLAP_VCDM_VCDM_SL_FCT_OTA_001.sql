/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_OTA_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_OTA
#  Developer       :  Wattanachai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_OTA
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wattanachai P.           2025-05-28      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDMACS.SL_FCT_OTA', '${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE); 


 --STEP 2 INSERT DATA TO TABLE--
 INSERT INTO EDMACS.SL_FCT_OTA (
BATCH_ORDR_ID
,  REF_BATCH_ORDR_ID
,  ORDR_ID
,  BATCH_STATUS
,  BATCH_CREATE_DT
,  UPDATE_DT
,  PROD_KEY
,  REF_RESRE_NBR
,  CUST_ACCT_NBR
,  SL_CD,
,  DLR_CD
,  OTA_RUN_DT
,  OTA_CHNL
,  OTA_SUBMIT_DT
,  OTA_STATUS
,  OTA_STATUS_DT
,  OTA_REQ_ID
,  OTA_FAIL_REASON
,  OTA_DR_STATUS
,  OLD_IMSI
,  NEW_IMSI
,  RETRY_CNT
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
SELECT BATCH_ORDR_ID
,  REF_BATCH_ORDR_ID
,  ORDR_ID
,  BATCH_STATUS
,  BATCH_CREATE_DT
,  UPDATE_DT
,  PROD_KEY
,  REF_RESRE_NBR
,  CUST_ACCT_NBR
,  SL_CD,
,  DLR_CD
,  OTA_RUN_DT
,  OTA_CHNL
,  OTA_SUBMIT_DT
,  OTA_STATUS
,  OTA_STATUS_DT
,  OTA_REQ_ID
,  OTA_FAIL_REASON
,  OTA_DR_STATUS
,  OLD_IMSI
,  NEW_IMSI
,  RETRY_CNT
,  INS_WF_RUN_ID
,  PPN_TM
,  UPD_WF_RUN_ID
,  UPD_TM
,  HD_LOADDATE
,  PAR_KEY
, 'TRU_FCT_OTA' AS PROCESS_NAME
, VC_PAR_KEY
,CURRENT_TIMESTAMP AS VC_SYN_DATE
FROM EDWOACS.TRU_FCT_OTA
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE ;
