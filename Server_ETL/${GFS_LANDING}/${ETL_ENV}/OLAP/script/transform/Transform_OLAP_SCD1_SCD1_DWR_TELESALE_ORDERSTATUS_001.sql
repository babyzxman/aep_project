/*#######################################################################
#  Script          :  Transform_OLAP_SCD1_SCD1_DWR_TELESALE_ORDERSTATUS_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SCD1_DWR_TELESALE_ORDERSTATUS
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTB.DWR_TELESALE_ORDERSTATUS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.         2023-01-23      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

--- Last Call Time ---
CREATE LOCAL TEMPORARY TABLE TEMP_TELESALE_ORDERSTAT ON COMMIT PRESERVE ROWS AS (
SELECT    PDS_IMPORT_DATE
         ,CAMP_GROUP
         ,PROJECT_GROUP
         ,PROJECT_SUB_GROUP
         ,CAMPAIGN_NAME
         ,CAMPAIGN_CODE
         ,CAMPAIGN_TRANS_ID
         ,DREF_ID
         ,DREF_CAMPAIGN_NAME
         ,FULL_NAME
         ,CONTACT_NO1
         ,CONTACT_NO2
         ,CUST_GRADE
         ,PROPENSITY_BUY
         ,LEAD_CONSENT_STATUS
         ,LEAD_SALES
         ,INTEREST_PRODUCT
         ,CALL_TIME
         ,CONTACT_INFO
         ,CALL_RESULT
         ,CONTACTABLE
         ,AGENT_ID
         ,WRAPUP_RESULT_LV1
         ,WRAPUP_RESULT_LV2
         ,WRAPUP_RESULT_LV3
         ,CALL_CONSENT_RESULT
         ,DIVISION
         ,OUTGOING_NUMBER
         ,ASSET_NUMBER
         ,SUBS_STATUS
         ,ORDER_DATE
         ,INSTALLATION_DATE
         ,PROMOTION_CODE
         ,PROMOTION_DESCRIPTION
         ,RC_PRICE
         ,NET_RC
         ,PARTNER_CODE
         ,PARTNER_TYPE
         ,TDS_CHANNEL
         ,CUSTOMER_PROVINCE
         ,CANCEL_REASON
         ,UPDATE_DATETIME
         ,FILE_NAME
         ,FILE_DATE

	  
FROM  ${DB_ODS}.DWO_TELESALE_ORDERSTATUS
WHERE FILE_DATE = '${DATE_DATE}'::DATE 
LIMIT 1 OVER(PARTITION BY CAMPAIGN_TRANS_ID ORDER BY CALL_TIME DESC)
) 
SEGMENTED BY HASH(CAMPAIGN_TRANS_ID) ALL NODES
;

/* -------------------------------------------------------------
 --Insert/Update => DWR_TELESALE_ORDERSTATUS 
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 PDS_IMPORT_DATE
,CAMP_GROUP
,PROJECT_GROUP
,PROJECT_SUB_GROUP
,CAMPAIGN_NAME
,CAMPAIGN_CODE
,CAMPAIGN_TRANS_ID
,DREF_ID
,DREF_CAMPAIGN_NAME
,FULL_NAME
,CONTACT_NO1
,CONTACT_NO2
,CUST_GRADE
,PROPENSITY_BUY
,LEAD_CONSENT_STATUS
,LEAD_SALES
,INTEREST_PRODUCT
,CALL_TIME
,CONTACT_INFO
,CALL_RESULT
,CONTACTABLE
,AGENT_ID
,WRAPUP_RESULT_LV1
,WRAPUP_RESULT_LV2
,WRAPUP_RESULT_LV3
,CALL_CONSENT_RESULT
,DIVISION
,OUTGOING_NUMBER
,ASSET_NUMBER
,SUBS_STATUS
,ORDER_DATE
,INSTALLATION_DATE
,PROMOTION_CODE
,PROMOTION_DESCRIPTION
,RC_PRICE
,NET_RC
,PARTNER_CODE
,PARTNER_TYPE
,TDS_CHANNEL
,CUSTOMER_PROVINCE
,CANCEL_REASON
,UPDATE_DATETIME
,FILE_NAME
,FILE_DATE
,BUSINESS_DATE
)
SELECT    PDS_IMPORT_DATE
         ,CAMP_GROUP
         ,PROJECT_GROUP
         ,PROJECT_SUB_GROUP
         ,CAMPAIGN_NAME
         ,CAMPAIGN_CODE
         ,CAMPAIGN_TRANS_ID
         ,DREF_ID
         ,DREF_CAMPAIGN_NAME
         ,FULL_NAME
         ,CONTACT_NO1
         ,CONTACT_NO2
         ,CUST_GRADE
         ,PROPENSITY_BUY
         ,LEAD_CONSENT_STATUS
         ,LEAD_SALES
         ,INTEREST_PRODUCT
         ,CALL_TIME
         ,CONTACT_INFO
         ,CALL_RESULT
         ,CONTACTABLE
         ,AGENT_ID
         ,WRAPUP_RESULT_LV1
         ,WRAPUP_RESULT_LV2
         ,WRAPUP_RESULT_LV3
         ,CALL_CONSENT_RESULT
         ,DIVISION
         ,OUTGOING_NUMBER
         ,ASSET_NUMBER
         ,SUBS_STATUS
         ,ORDER_DATE
         ,INSTALLATION_DATE
         ,PROMOTION_CODE
         ,PROMOTION_DESCRIPTION
         ,RC_PRICE
         ,NET_RC
         ,PARTNER_CODE
         ,PARTNER_TYPE
         ,TDS_CHANNEL
         ,CUSTOMER_PROVINCE
         ,CANCEL_REASON
         ,UPDATE_DATETIME
         ,FILE_NAME
         ,FILE_DATE
         ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
FROM  TEMP_TELESALE_ORDERSTAT ;
