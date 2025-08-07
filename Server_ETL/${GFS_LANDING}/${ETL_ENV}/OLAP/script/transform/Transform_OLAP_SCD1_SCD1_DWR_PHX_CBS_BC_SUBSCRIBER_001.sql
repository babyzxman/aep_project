 /***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_BC_SUBSCRIBER_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_BC_SUB_IDEN
# Team                  : Inteltion
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PHX_CBS_BC_SUB_IDEN
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PHX_CBS_BC_SUB_IDEN
# ---------------------------------------------------------------------
# Substitute Values And Database Variables
#          VERTICA       =  ${DB_RUNNING}
#          BUSINESSDATE  =  ${DATE_DATE}
#          DTPVTT        =  ${DB_STAGE}
#          DTPVTO        =  ${DB_ODS}
#          DTPVTA        =  ${DB_AGG}
#          DTPVTC        =  ${DB_TRG}
#          DTPVTB        =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Rujipas P.           2025-01-28         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_BC_SUBSCRIBER
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_BC_SUBSCRIBER
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SUBSCRIBER_ID,
	OWNER_REGISTER_CUSTOMER_ID,
	ACTUAL_USER_CUSTOMER_ID,
	THIRD_PARTY_SUBSCRIBER_KEY,
	SUBSCRIBER_CLASSIFICATION,
	NETWORK_TYPE,
	PASSWORD_OF_SUBSCRIBER,
	FIRST_SET_PASSWORD__FLAG,
	SUBSCRIBER_PHONIC_LANGUAGE_CODE,
	SUBSCRIBER_WRITTEN_LANGUAGE,
	SUBSCRIBER_LEVEL,
	SUBSCRIBER_DUNNING_CONTROL,
	BUSINESS_REGION_ID,
	BUSINESS_REGION_CODE,
	BUSINESS_ENTITY_ID,
	BUSINESS_ENTITY_CODE,
	SALES_CHANNEL_TYPE,
	SALES_CHANNEL_ID,
	SALES_ID,
	SUBSCRIBER_STATUS,
	STATUS_DETAIL,
	STATUS_CHANGE_TIME,
	EFFECTIVE_DATE,
	EXPIRATION_DATE,
	LATEST_ACTIVATION_TIME,
	ACTUAL_ACTIVATION_TIME,
	CREATOR_ID,
	DEPARTMENT_OF_CREATOR,
	CREATION_TIME,
	LAST_MODIFICATION_OPERATOR_ID,
	DEPARTMENT_OF_MODIFICATION_OPERATOR,
	LAST_MODIFICATION_TIME,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)

SELECT
	src.SUBSCRIBER_ID,
	src.OWNER_REGISTER_CUSTOMER_ID,
	src.ACTUAL_USER_CUSTOMER_ID,
	src.THIRD_PARTY_SUBSCRIBER_KEY,
	src.SUBSCRIBER_CLASSIFICATION,
	src.NETWORK_TYPE,
	src.PASSWORD_OF_SUBSCRIBER,
	src.FIRST_SET_PASSWORD__FLAG,
	src.SUBSCRIBER_PHONIC_LANGUAGE_CODE,
	src.SUBSCRIBER_WRITTEN_LANGUAGE,
	src.SUBSCRIBER_LEVEL,
	src.SUBSCRIBER_DUNNING_CONTROL,
	src.BUSINESS_REGION_ID,
	src.BUSINESS_REGION_CODE,
	src.BUSINESS_ENTITY_ID,
	src.BUSINESS_ENTITY_CODE,
	src.SALES_CHANNEL_TYPE,
	src.SALES_CHANNEL_ID,
	src.SALES_ID,
	src.SUBSCRIBER_STATUS,
	src.STATUS_DETAIL,
	src.STATUS_CHANGE_TIME,
	src.EFFECTIVE_DATE,
	src.EXPIRATION_DATE,
	src.LATEST_ACTIVATION_TIME,
	src.ACTUAL_ACTIVATION_TIME,
	src.CREATOR_ID,
	src.DEPARTMENT_OF_CREATOR,
	src.CREATION_TIME,
	src.LAST_MODIFICATION_OPERATOR_ID,
	src.DEPARTMENT_OF_MODIFICATION_OPERATOR,
	src.LAST_MODIFICATION_TIME,
	src.FILE_NAME,
	src.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_PHX_CBS_BC_SUBSCRIBER src
LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_SUBSCRIBER tgt 
	ON src.SUBSCRIBER_ID = tgt.SUBSCRIBER_ID
 	AND src.EFFECTIVE_DATE = tgt.EFFECTIVE_DATE
WHERE src.FILE_DATE = '${DATE_DATE}'::date 
	AND ( tgt.SUBSCRIBER_ID IS NULL
		OR (
			NOT(src.OWNER_REGISTER_CUSTOMER_ID <=> tgt.OWNER_REGISTER_CUSTOMER_ID)
			or NOT(src.ACTUAL_USER_CUSTOMER_ID <=> tgt.ACTUAL_USER_CUSTOMER_ID)
			or NOT(src.THIRD_PARTY_SUBSCRIBER_KEY <=> tgt.THIRD_PARTY_SUBSCRIBER_KEY)
			or NOT(src.SUBSCRIBER_CLASSIFICATION <=> tgt.SUBSCRIBER_CLASSIFICATION)
			or NOT(src.NETWORK_TYPE <=> tgt.NETWORK_TYPE)
			or NOT(src.PASSWORD_OF_SUBSCRIBER <=> tgt.PASSWORD_OF_SUBSCRIBER)
			or NOT(src.FIRST_SET_PASSWORD__FLAG <=> tgt.FIRST_SET_PASSWORD__FLAG)
			or NOT(src.SUBSCRIBER_PHONIC_LANGUAGE_CODE <=> tgt.SUBSCRIBER_PHONIC_LANGUAGE_CODE)
			or NOT(src.SUBSCRIBER_WRITTEN_LANGUAGE <=> tgt.SUBSCRIBER_WRITTEN_LANGUAGE)
			or NOT(src.SUBSCRIBER_LEVEL <=> tgt.SUBSCRIBER_LEVEL)
			or NOT(src.SUBSCRIBER_DUNNING_CONTROL <=> tgt.SUBSCRIBER_DUNNING_CONTROL)
			or NOT(src.BUSINESS_REGION_ID <=> tgt.BUSINESS_REGION_ID)
			or NOT(src.BUSINESS_REGION_CODE <=> tgt.BUSINESS_REGION_CODE)
			or NOT(src.BUSINESS_ENTITY_ID <=> tgt.BUSINESS_ENTITY_ID)
			or NOT(src.BUSINESS_ENTITY_CODE <=> tgt.BUSINESS_ENTITY_CODE)
			or NOT(src.SALES_CHANNEL_TYPE <=> tgt.SALES_CHANNEL_TYPE)
			or NOT(src.SALES_CHANNEL_ID <=> tgt.SALES_CHANNEL_ID)
			or NOT(src.SALES_ID <=> tgt.SALES_ID)
			or NOT(src.SUBSCRIBER_STATUS <=> tgt.SUBSCRIBER_STATUS)
			or NOT(src.STATUS_DETAIL <=> tgt.STATUS_DETAIL)
			or NOT(src.STATUS_CHANGE_TIME <=> tgt.STATUS_CHANGE_TIME)
			or NOT(src.EXPIRATION_DATE <=> tgt.EXPIRATION_DATE)
			or NOT(src.LATEST_ACTIVATION_TIME <=> tgt.LATEST_ACTIVATION_TIME)
			or NOT(src.ACTUAL_ACTIVATION_TIME <=> tgt.ACTUAL_ACTIVATION_TIME)
			or NOT(src.CREATOR_ID <=> tgt.CREATOR_ID)
			or NOT(src.DEPARTMENT_OF_CREATOR <=> tgt.DEPARTMENT_OF_CREATOR)
			or NOT(src.CREATION_TIME <=> tgt.CREATION_TIME)
			or NOT(src.LAST_MODIFICATION_OPERATOR_ID <=> tgt.LAST_MODIFICATION_OPERATOR_ID)
			or NOT(src.DEPARTMENT_OF_MODIFICATION_OPERATOR <=> tgt.DEPARTMENT_OF_MODIFICATION_OPERATOR)
			or NOT(src.LAST_MODIFICATION_TIME <=> tgt.LAST_MODIFICATION_TIME)
		)
	)
;





