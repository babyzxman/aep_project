/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_CRM_MNP_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_CRM_MNP_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_CRM_MNP
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDWACS.SL_FCT_CRM_MNP;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_CRM_MNP
(
    RECEIVE_DT 
    ,PROD_KEY DOUBLE
    ,RESOURCE_NBR 
    ,ACCT_NBR 
    ,ACCT_CTGRY 
    ,ACCT_TYPE 
    ,SRVC_TYPE 
    ,CONTACT_LANG 
    ,CUST_KEY DOUBLE
    ,IDNT_NBR 
    ,IDNT_NBR_ENCR 
    ,SUB_STAT 
    ,ARPU_AMT DOUBLE
    ,PROD_AGING DOUBLE
    ,COMPANY_CD 
    ,PORTOUT_RECEIPT 
    ,CONTACT_CMPGN 
    ,MKT_ID 
    ,CANCEL_ID 
    ,CONTRACT 
    ,PP 
    ,DISC_NM 
    ,OFFER_1 
    ,OFFER_2 
    ,OFFER_3 
    ,OFFER_4 
    ,RET_STAT 
    ,CMPGN_COMMENT 
    ,CMPGN_ID 
    ,CMPGN_NM 
    ,PIN 
    ,PIN_STAT 
    ,REQ_PIN_DT 
    ,CREATED_DT 
    ,UPD_DT 
    ,ASSIGN_DT 
    ,CLOSE_DT 
    ,INPROGRESS_DT 
    ,CANCEL_DT 
    ,COMPLETE_DT 
    ,REJECT_DT 
    ,TECHNICAL_REJECT_DT 
    ,TERMINATE_DT 
    ,SR_NBR 
    ,SR_STAT 
    ,SR_SUB_STAT 
    ,SR_CREATE_DT 
    ,SR_CTGRY 
    ,SR_SUB_CTGRY 
    ,SR_ISSUE 
    ,SR_RESOLUTION 
    ,SR_PORTOUT_RSN 
    ,SR_PORT_SUB_RSN 
    ,SR_OWN_NM 
    ,RET_ID 
    ,UPD_BY 
    ,ROW_ID 
    ,DONER 
    ,BILL_CYCLE 
    ,RET_AGENT_NM 
    ,OWN_AGENT_NM 
    ,TITLE_NM 
    ,CONTACT_NM 
    ,OFFER_ID 
    ,REWARD_SEGMENT 
    ,LAST_UPD_DT 
    ,REGION_NM  
    ,HOPHOZ  
    ,PP_CD  
    ,PP_NM  
    ,PP_DESC  
    ,PP_RATE  
    ,HD_LOADDATE 
    ,SOURCE 
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT  
    RECEIVE_DT 
    ,PROD_KEY DOUBLE
    ,RESOURCE_NBR 
    ,ACCT_NBR 
    ,ACCT_CTGRY 
    ,ACCT_TYPE 
    ,SRVC_TYPE 
    ,CONTACT_LANG 
    ,CUST_KEY DOUBLE
    ,IDNT_NBR 
    ,IDNT_NBR_ENCR 
    ,SUB_STAT 
    ,ARPU_AMT DOUBLE
    ,PROD_AGING DOUBLE
    ,COMPANY_CD 
    ,PORTOUT_RECEIPT 
    ,CONTACT_CMPGN 
    ,MKT_ID 
    ,CANCEL_ID 
    ,CONTRACT 
    ,PP 
    ,DISC_NM 
    ,OFFER_1 
    ,OFFER_2 
    ,OFFER_3 
    ,OFFER_4 
    ,RET_STAT 
    ,CMPGN_COMMENT 
    ,CMPGN_ID 
    ,CMPGN_NM 
    ,PIN 
    ,PIN_STAT 
    ,REQ_PIN_DT 
    ,CREATED_DT 
    ,UPD_DT 
    ,ASSIGN_DT 
    ,CLOSE_DT 
    ,INPROGRESS_DT 
    ,CANCEL_DT 
    ,COMPLETE_DT 
    ,REJECT_DT 
    ,TECHNICAL_REJECT_DT 
    ,TERMINATE_DT 
    ,SR_NBR 
    ,SR_STAT 
    ,SR_SUB_STAT 
    ,SR_CREATE_DT 
    ,SR_CTGRY 
    ,SR_SUB_CTGRY 
    ,SR_ISSUE 
    ,SR_RESOLUTION 
    ,SR_PORTOUT_RSN 
    ,SR_PORT_SUB_RSN 
    ,SR_OWN_NM 
    ,RET_ID 
    ,UPD_BY 
    ,ROW_ID 
    ,DONER 
    ,BILL_CYCLE 
    ,RET_AGENT_NM 
    ,OWN_AGENT_NM 
    ,TITLE_NM 
    ,CONTACT_NM 
    ,OFFER_ID 
    ,REWARD_SEGMENT 
    ,LAST_UPD_DT 
    ,REGION_NM  
    ,HOPHOZ  
    ,PP_CD  
    ,PP_NM  
    ,PP_DESC  
    ,PP_RATE  
    ,HD_LOADDATE 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_CRM_MNP
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






