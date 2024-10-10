/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_CRM_SR_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_CRM_SR_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_CRM_SR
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
DELETE FROM EDWACS.SL_FCT_CRM_SR;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_CRM_SR
(
    SR_NBR 
    ,SR_CTGRY 
    ,SR_SUB_CTGRY 
    ,PROD_LINE 
    ,PROD_NM 
    ,PROD_TYPE 
    ,SR_ISSUE 
    ,SR_OPEN_DT  
    ,SR_CLOSE_DT  
    ,OWN_DIVISION 
    ,CREATER_DIVISION 
    ,ACCT_TYPE 
    ,ACCT_SUB_CTGRY_CD  
    ,PROD_KEY  
    ,SRVC_ID 
    ,SR_DETAIL  
    ,SR_STAT 
    ,SR_RSN 
    ,SR_SUB_RSN 
    ,PREFER_CHNL 
    ,SUB_CHNL  
    ,SR_CREATE_DT  
    ,SR_LAST_UPD_DT  
    ,CREATOR_ID  
    ,CREATOR_FIRST_NM  
    ,CREATOR_LAST_NM  
    ,OWN_ID  
    ,OWN_FIRST_NM  
    ,OWN_LAST_NM  
    ,COMMITTED_DT  
    ,SR_SUB_STAT 
    ,SR_RESOLUTION 
    ,ACCT_NM 
    ,COMMIT_TM  
    ,ACCT_NBR 
    ,SR_SRC 
    ,LEGAL_CASE 
    ,CONTACT_NBR 
    ,PRVNC_NM  
    ,FCR_FLAG  
    ,SR_SUMMARY  
    ,REWARD_SEGMENT  
    ,PKG_NM 
    ,TROUBLE_TICKET_FLAG  
    ,CTT  
    ,NTT  
    ,CUST_KEY  
    ,IDNT_NBR 
    ,IDNT_NBR_ENCR 
    ,CONTACT_IDNT_NBR 
    ,CONTACT_IDNT_NBR_ENCR 
    ,CONTACT_NM  
    ,CVG_FLAG  
    ,DVC_NM 
    ,DVC_MODEL 
    ,OTH_DVC  
    ,ACTIVITY_CHNL 
    ,DIVISION_CD 
    ,RCU 
    ,HOUSE_NBR 
    ,ROOM 
    ,FLOOR 
    ,BUILDING 
    ,MOO  
    ,SOI 
    ,STREET  
    ,SUB_DSTRCT 
    ,DSTRCT 
    ,POSTAL_PRVNC  
    ,POSTAL_CD 
    ,COUNTRY 
    ,CONTACT_E_MAIL 
    ,ACCT_E_MAIL  
    ,CONTACT_PHONE 
    ,COMPANY_CD 
    ,CASE_ID 
    ,SEVERITY 
    ,CASE_TYPE 
    ,ORDER_NBR  
    ,ACCT_SUB_TYPE 
    ,PARENT_OWN_L1_ID  
    ,PARENT_OWN_L1_NM  
    ,PARENT_OWN_L2_ID  
    ,PARENT_OWN_L2_NM  
    ,CLOSE_BY 
    ,CLOSE_BY_NM 
    ,CLOSE_BY_DIVISION 
    ,CUST_SATISF_SCORE 
    ,CUST_SATISF_TYPE 
    ,OPEN_SUB_ACTIVATE  
    ,MOST_USG_AREA 
    ,LATITUDE 
    ,LONGTITUDE 
    ,SCAB_CD  
    ,MICRO_TEAM_CD  
    ,GIS_TICKET 
    ,GIS_STAT 
    ,GIS_DESC 
    ,PP_DESC 
    ,PP_CD  
    ,CVG_BILL  
    ,SR_ROW_ID  
    ,LAST_UPD_STG_DT  
    ,SR_TYPE  
    ,SUB_VOL  
    ,REWARD_SEGMENT_STAT  
    ,CUST_SUB_TYPE  
    ,CELEB_IND  
    ,PRVNC_PDS 
    ,DSTRCT_AREA_PDS 
    ,DSTRCT_PDS  
    ,SR_TEMPLATE_FLAG  
    ,AE_ID  
    ,AE_DIVISION 
    ,OLD_BILL_FORMAT 
    ,NEW_BILL_FORMAT 
    ,SMS_BILL_MEDIA 
    ,EMAIL_OR_WEB_SITE 
    ,NEW_SMS_BILL_MEDIA 
    ,EMAIL 
    ,BIRTH_DT  
    ,BILL_COMPLAINT_MTH  
    ,ADJUSTER_NM 
    ,ADJUSTER_ID  
    ,ADJUSTER_DIVISION 
    ,ACTUAL_ADJUST 
    ,SR_RESULT  
    ,MODULE_CHNL 
    ,PREFERRED_LANG 
    ,HD_LOADDATE  
    ,SOURCE 
    ,PAR_KEY  
    ,VC_PAR_KEY  
    ,VC_SYN_DATE  
)
SELECT
    SR_NBR 
    ,SR_CTGRY 
    ,SR_SUB_CTGRY 
    ,PROD_LINE 
    ,PROD_NM 
    ,PROD_TYPE 
    ,SR_ISSUE 
    ,SR_OPEN_DT  
    ,SR_CLOSE_DT  
    ,OWN_DIVISION 
    ,CREATER_DIVISION 
    ,ACCT_TYPE 
    ,ACCT_SUB_CTGRY_CD  
    ,PROD_KEY
    ,SRVC_ID 
    ,SR_DETAIL  
    ,SR_STAT 
    ,SR_RSN 
    ,SR_SUB_RSN 
    ,PREFER_CHNL 
    ,SUB_CHNL  
    ,SR_CREATE_DT  
    ,SR_LAST_UPD_DT  
    ,CREATOR_ID  
    ,CREATOR_FIRST_NM  
    ,CREATOR_LAST_NM  
    ,OWN_ID  
    ,OWN_FIRST_NM  
    ,OWN_LAST_NM  
    ,COMMITTED_DT  
    ,SR_SUB_STAT 
    ,SR_RESOLUTION 
    ,ACCT_NM 
    ,COMMIT_TM  
    ,ACCT_NBR 
    ,SR_SRC 
    ,LEGAL_CASE 
    ,CONTACT_NBR 
    ,PRVNC_NM  
    ,FCR_FLAG  
    ,SR_SUMMARY  
    ,REWARD_SEGMENT  
    ,PKG_NM 
    ,TROUBLE_TICKET_FLAG  
    ,CTT  
    ,NTT  
    ,CUST_KEY
    ,IDNT_NBR 
    ,IDNT_NBR_ENCR 
    ,CONTACT_IDNT_NBR 
    ,CONTACT_IDNT_NBR_ENCR 
    ,CONTACT_NM  
    ,CVG_FLAG  
    ,DVC_NM 
    ,DVC_MODEL 
    ,OTH_DVC  
    ,ACTIVITY_CHNL 
    ,DIVISION_CD 
    ,RCU 
    ,HOUSE_NBR 
    ,ROOM 
    ,FLOOR 
    ,BUILDING 
    ,MOO  
    ,SOI 
    ,STREET  
    ,SUB_DSTRCT 
    ,DSTRCT 
    ,POSTAL_PRVNC  
    ,POSTAL_CD 
    ,COUNTRY 
    ,CONTACT_E_MAIL 
    ,ACCT_E_MAIL  
    ,CONTACT_PHONE 
    ,COMPANY_CD 
    ,CASE_ID 
    ,SEVERITY 
    ,CASE_TYPE 
    ,ORDER_NBR  
    ,ACCT_SUB_TYPE 
    ,PARENT_OWN_L1_ID  
    ,PARENT_OWN_L1_NM  
    ,PARENT_OWN_L2_ID  
    ,PARENT_OWN_L2_NM  
    ,CLOSE_BY 
    ,CLOSE_BY_NM 
    ,CLOSE_BY_DIVISION 
    ,CUST_SATISF_SCORE 
    ,CUST_SATISF_TYPE 
    ,OPEN_SUB_ACTIVATE  
    ,MOST_USG_AREA 
    ,LATITUDE 
    ,LONGTITUDE 
    ,SCAB_CD  
    ,MICRO_TEAM_CD  
    ,GIS_TICKET 
    ,GIS_STAT 
    ,GIS_DESC 
    ,PP_DESC 
    ,PP_CD  
    ,CVG_BILL  
    ,SR_ROW_ID  
    ,LAST_UPD_STG_DT  
    ,SR_TYPE  
    ,SUB_VOL  
    ,REWARD_SEGMENT_STAT  
    ,CUST_SUB_TYPE  
    ,CELEB_IND  
    ,PRVNC_PDS 
    ,DSTRCT_AREA_PDS 
    ,DSTRCT_PDS  
    ,SR_TEMPLATE_FLAG  
    ,AE_ID  
    ,AE_DIVISION 
    ,OLD_BILL_FORMAT 
    ,NEW_BILL_FORMAT 
    ,SMS_BILL_MEDIA 
    ,EMAIL_OR_WEB_SITE 
    ,NEW_SMS_BILL_MEDIA 
    ,EMAIL 
    ,BIRTH_DT  
    ,BILL_COMPLAINT_MTH  
    ,ADJUSTER_NM 
    ,ADJUSTER_ID  
    ,ADJUSTER_DIVISION 
    ,ACTUAL_ADJUST 
    ,SR_RESULT  
    ,MODULE_CHNL 
    ,PREFERRED_LANG 
    ,HD_LOADDATE   
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_CRM_SR
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;






