/*#######################################################################
#  Script          :  Transform_OLAP_SCD1_SCD1_DWR_TELESALE_LEAD_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  SCD1_DWR_TELESALE_LEAD
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTB.DWR_TELESALE_LEAD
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

CREATE LOCAL TEMPORARY TABLE TEMP_MERGE_TELESALE_LEAD ON COMMIT PRESERVE ROWS AS (
SELECT  DETAIL.PDS_IMPORT_DATE
       ,DETAIL.CAMP_GROUP
       ,DETAIL.PROJECT_GROUP
       ,DETAIL.PROJECT_SUB_GROUP
       ,DETAIL.CAMPAIGN_NAME
       ,DETAIL.CAMPAIGN_CODE
       ,DETAIL.CAMPAIGN_TRANS_ID
       ,DETAIL.DREF_ID
       ,DETAIL.DREF_CAMPAIGN_NAME
       ,DETAIL.FULL_NAME
       ,CONTACT1.CONTACT_NO1
       ,CONTACT2.CONTACT_NO2
       ,DETAIL.CUST_GRADE
       ,DETAIL.PROPENSITY_BUY
       ,DETAIL.LEAD_CONSENT_STATUS
       ,DETAIL.LEAD_SALES
       ,DETAIL.INTEREST_PRODUCT
	   ,DETAIL.FILE_DATE
	   ,DETAIL.FILE_NAME
	   
FROM ${DB_ODS}.DWO_TELESALE_LEAD DETAIL

LEFT JOIN ${DB_ODS}.DWO_TELESALE_LEAD CONTACT1
ON  DETAIL.CAMPAIGN_TRANS_ID = CONTACT1.CAMPAIGN_TRANS_ID 
AND DETAIL.FILE_DATE = CONTACT1.FILE_DATE
AND CONTACT1.CONTACT_NO1 IS NOT NULL      

LEFT JOIN ${DB_ODS}.DWO_TELESALE_LEAD CONTACT2
ON  DETAIL.CAMPAIGN_TRANS_ID = CONTACT2.CAMPAIGN_TRANS_ID  
AND DETAIL.FILE_DATE = CONTACT2.FILE_DATE
AND CONTACT2.CONTACT_NO2 IS NOT NULL

WHERE DETAIL.FILE_DATE = '${DATE_DATE}'::DATE 
LIMIT 1 OVER(PARTITION BY DETAIL.CAMPAIGN_TRANS_ID ORDER BY DETAIL.PDS_IMPORT_DATE DESC)
) 
SEGMENTED BY HASH(CAMPAIGN_TRANS_ID) ALL NODES
;

/* -------------------------------------------------------------
 --Insert/Update => DWR_TELESALE_LEAD 
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  PDS_IMPORT_DATE,
  CAMP_GROUP,
  PROJECT_GROUP,
  PROJECT_SUB_GROUP,
  CAMPAIGN_NAME,
  CAMPAIGN_CODE,
  CAMPAIGN_TRANS_ID,
  DREF_ID,
  DREF_CAMPAIGN_NAME,
  FULL_NAME,
  CONTACT_NO1,
  CONTACT_NO2,
  CUST_GRADE,
  PROPENSITY_BUY,
  LEAD_CONSENT_STATUS,
  LEAD_SALES,
  INTEREST_PRODUCT,
  FILE_NAME,
  FILE_DATE,
  BUSINESS_DATE
)
SELECT   PDS_IMPORT_DATE,
         CAMP_GROUP,
         PROJECT_GROUP,
         PROJECT_SUB_GROUP,
         CAMPAIGN_NAME,
         CAMPAIGN_CODE,
         CAMPAIGN_TRANS_ID,
         DREF_ID,
         DREF_CAMPAIGN_NAME,
         FULL_NAME,
         CONTACT_NO1,
         CONTACT_NO2,
         CUST_GRADE,
         PROPENSITY_BUY,
         LEAD_CONSENT_STATUS,
         LEAD_SALES,
         INTEREST_PRODUCT,
         FILE_NAME,
         FILE_DATE,
         '${DATE_DATE}'::DATE AS BUSINESS_DATE
	
FROM  TEMP_MERGE_TELESALE_LEAD ;
