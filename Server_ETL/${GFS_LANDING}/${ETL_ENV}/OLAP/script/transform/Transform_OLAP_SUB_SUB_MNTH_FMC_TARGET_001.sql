/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_MNTH_FMC_TARGET_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MNTH_FMC_TARGET
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Nattawut Kraisornkhaisri
#  Description     :  fmc_target
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.MNTH_FMC_TARGET
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      DTPVTT_FIX     =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Nattawut K.               09-09-2020       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(MNTH_ID
,ACCT_ID
,ACCT_TYPE
,DREF_ID
,DREF_CAMPAIGN_NO
,DREF_CAMPAIGN_NAME
,LEAD_CREATE_DATE
,TITLE
,NAME
,SURNAME
,ID_NUMB
,CONTACT_NO1
,CONTACT_NO2
,BILL_SUB_DISTRICT
,BILL_DISTRICT
,BILL_PROVINCE
,CUST_GRADE
,PROPENSITY_BUY
,CONSENT_STATUS
,TRUE_PRODUCT_FLG
,SEND_ID_CARD_FLG
,SEND_PROFILE_DATE
,BUSINESS_DATE)
SELECT A.MNTH_ID
,A.ACCT_ID
,'1' as ACCT_TYPE
,A.DREF_ID
,A.DREF_CAMPAIGN_NO
,A.DREF_CAMPAIGN_NAME
,A.LEAD_CREATE_DATE
,A.TITLE
,A.NAME
,A.SURNAME
,A.ID_NUMB
,A.CONTACT_NO1
,A.CONTACT_NO2
,A.BILL_SUB_DISTRICT
,A.BILL_DISTRICT
,A.BILL_PROVINCE
,A.CUST_GRADE
,A.PROPENSITY_BUY
,A.CONSENT_STATUS
,NULL as TRUE_PRODUCT_FLG
,'N' AS SEND_ID_CARD_FLG
,null::date AS SEND_PROFILE_DATE
,DATE'${DATA_DATE}' AS BUSINESS_DATE
FROM DTPVTT.MNTH_FMC_TARGET A ;