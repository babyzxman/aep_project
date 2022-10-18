/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST.sql
#  Team            :  BI
#  Developer       :  Kosin Y.
#  SA              :  
#  Description     :  Master for DPDP-Product DOB-Partial
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTDVTB.DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST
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
#  1.0       Kosin Y.        	   2022-09-12      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 


/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	PRODUCT_ID
	,PRODUCT_NAME_EN
	,SERVICE_ID
	,PRODUCT_TYPE
	,PRODUCT_DESCRIPTION_EN
	,SUBSCRIBE_START_TIME
	,SUBSCRIBE_END_TIME
	,RENEWAL_MODE
	,SUBR_RELATION_EXPIRATION_RULE
	,RECURRING_PERIOD_TYPE
	,RECURRING_PERIOD_DURATION
	,RECURRING_PERIOD_START_TYPE
	,RECURRING_PERIOD_START_FIXED_D
	,USER_GROUP
	,RENTAL_BAHT
	,TARIFF_CODE_OF_THE_RENTAL
	,PARTIAL_CHARGE_FLAG
	,ALLOW_EXTEND
	,PROMOTION
	,PROMOTION_DURATION
	,PROMOTION_DOWNLOAD_LIMIT
	,PROMOTION_RENTAL
	,PROMOTION_RENTAL_TARIFF_CODE
	,CHARGING_TYPE
	,CHARGE_MODE
	,TRANSACTION_USAGE_FEE_BAHT
	,TARIFF_CODE_FOR_TRX_USAGE_FEE
	,PRMTN_TRX_USAGE_FEE_BAHT
	,TRFF_CD_FOR_PRMTN_TRX_USG_FEE
	,FREE_DOWNLOAD_QUOTA
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	,RCRD_STRT_DT 
)
SELECT   
	PRODUCT_ID
	,PRODUCT_NAME_EN
	,SERVICE_ID
	,PRODUCT_TYPE
	,PRODUCT_DESCRIPTION_EN
	,SUBSCRIBE_START_TIME
	,SUBSCRIBE_END_TIME
	,RENEWAL_MODE
	,SUBR_RELATION_EXPIRATION_RULE
	,RECURRING_PERIOD_TYPE
	,RECURRING_PERIOD_DURATION
	,RECURRING_PERIOD_START_TYPE
	,RECURRING_PERIOD_START_FIXED_D
	,USER_GROUP
	,RENTAL_BAHT
	,TARIFF_CODE_OF_THE_RENTAL
	,PARTIAL_CHARGE_FLAG
	,ALLOW_EXTEND
	,PROMOTION
	,PROMOTION_DURATION
	,PROMOTION_DOWNLOAD_LIMIT
	,PROMOTION_RENTAL
	,PROMOTION_RENTAL_TARIFF_CODE
	,CHARGING_TYPE
	,CHARGE_MODE
	,TRANSACTION_USAGE_FEE_BAHT
	,TARIFF_CODE_FOR_TRX_USAGE_FEE
	,PRMTN_TRX_USAGE_FEE_BAHT
	,TRFF_CD_FOR_PRMTN_TRX_USG_FEE
	,FREE_DOWNLOAD_QUOTA
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE as BUSINESS_DATE
	,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT  
FROM ${DB_ODS}.dim_dpdp_product_profile_report_dob_partial
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;
