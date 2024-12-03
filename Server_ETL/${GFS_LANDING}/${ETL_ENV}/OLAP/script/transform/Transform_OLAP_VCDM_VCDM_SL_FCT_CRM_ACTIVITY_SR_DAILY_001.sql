/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_CRM_ACTIVITY_SR_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_CRM_ACTIVITY_SR_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_CRM_ACTIVITY_SR
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-11-18      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDMACS.SL_FCT_CRM_ACTIVITY_SR;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMACS.SL_FCT_CRM_ACTIVITY_SR
(
     ACTIVITY_NBR
    ,ACTIVITY_TYPE
    ,SR_NBR
    ,ACTIVITY_STAT
    ,ACTIVITY_PRIORITY
    ,ACTIVITY_OWN
    ,ACTIVITY_OWN_DIVISION
    ,ASSIGNER_ID
    ,ASSIGNER_DIVISION
    ,UPD_DT
    ,TRU1_ASSIGN_DT
    ,ACTIVITY_DESC
    ,ACTIVITY_COMMENT
    ,ACTIVITY_START_DT
    ,ACTUAL_START_DT
    ,DUE_DT
    ,END_DT
    ,ACTUAL_END_DT
    ,CVG_FLAG
    ,DVC_NM
    ,DVC_MODEL
    ,OTH_DVC
    ,ACTIVITY_CHNL
    ,SUB_STAT
    ,SR_CONTACT_PHONE
    ,SR_OWN_DIVISION
    ,SR_OWN_DIVISION_CD
    ,SR_DETAIL
    ,SR_CONTACT_E_MAIL
    ,IDNT_NBR
    ,IDNT_NBR_ENCR
    ,IDNT_NBR_TYPE
    ,CALL_ID
    ,CREATED_DT
    ,ANI
    ,LAST_IVR_MENU
    ,IVR_START_TM
    ,PABX_ID
    ,VDN
    ,COMPANY_CD
    ,ACTIVITY_RSN
    ,CASE_TYPE
    ,ACCT_TYPE
    ,ACCT_SUB_TYPE
    ,CUST_GRADE
    ,PARENT_OWN_L1_ID
    ,PARENT_OWN_L1_NM
    ,PARENT_OWN_L2_ID
    ,PARENT_OWN_L2_NM
    ,ACTIVITY_PLAN
    ,ACCT_NBR
    ,PREFER_DT
    ,LAST_UPD_STG_DT
    ,HD_LOADDATE 
    ,SOURCE 
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT  
      ACTIVITY_NBR
    ,ACTIVITY_TYPE
    ,SR_NBR
    ,ACTIVITY_STAT
    ,ACTIVITY_PRIORITY
    ,ACTIVITY_OWN
    ,ACTIVITY_OWN_DIVISION
    ,ASSIGNER_ID
    ,ASSIGNER_DIVISION
    ,UPD_DT
    ,TRU1_ASSIGN_DT
    ,ACTIVITY_DESC
    ,ACTIVITY_COMMENT
    ,ACTIVITY_START_DT
    ,ACTUAL_START_DT
    ,DUE_DT
    ,END_DT
    ,ACTUAL_END_DT
    ,CVG_FLAG
    ,DVC_NM
    ,DVC_MODEL
    ,OTH_DVC
    ,ACTIVITY_CHNL
    ,SUB_STAT
    ,SR_CONTACT_PHONE
    ,SR_OWN_DIVISION
    ,SR_OWN_DIVISION_CD
    ,SR_DETAIL
    ,SR_CONTACT_E_MAIL
    ,IDNT_NBR
    ,IDNT_NBR_ENCR
    ,IDNT_NBR_TYPE
    ,CALL_ID
    ,CREATED_DT
    ,ANI
    ,LAST_IVR_MENU
    ,IVR_START_TM
    ,PABX_ID
    ,VDN
    ,COMPANY_CD
    ,ACTIVITY_RSN
    ,CASE_TYPE
    ,ACCT_TYPE
    ,ACCT_SUB_TYPE
    ,CUST_GRADE
    ,PARENT_OWN_L1_ID
    ,PARENT_OWN_L1_NM
    ,PARENT_OWN_L2_ID
    ,PARENT_OWN_L2_NM
    ,ACTIVITY_PLAN
    ,ACCT_NBR
    ,PREFER_DT
    ,LAST_UPD_STG_DT
    ,HD_LOADDATE 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_CRM_ACTIVITY_SR
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






