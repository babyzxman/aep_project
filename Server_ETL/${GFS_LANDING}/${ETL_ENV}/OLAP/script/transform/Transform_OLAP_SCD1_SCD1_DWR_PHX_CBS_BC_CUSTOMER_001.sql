/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_BC_CUSTOMER_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_BC_CUSTOMER
# Team                  : Inteltion
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PHX_CBS_BC_CUSTOMER
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PHX_CBS_BC_CUSTOMER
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
# 1.0       Vorapoj P.           2025-02-05         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_BC_CUSTOMER
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_BC_CUSTOMER
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	CUSTOMER_ID,
	THIRD_PARTY_CUSTOMER_KEY,
	CUSTOMER_TYPE,
	CUSTOMER_SEGMENT,
	CUSTOMER_CLASS,
	CUSTOMER_NODE_TYPE,
	DUMMY_CUSTOMER_FLAG,
	CUSTOMER_CODE,
	IDENTITY_TYPE_OF_CUSTOMER,
	IDENTITY_NUMBER,
	PARENT_CUSTOMER_ID,
	REGISTER_CUSTOMER_ID,
	DEFAULT_PASSWORD_OF_CUSTOMER,
	DEFAULT_WRITTEN_LANGUAGE_CODE_OF_CUSTOMER,
	DEFAULT_PHONIC_LANGUAGE_CODE_OF_CUSTOMER,
	DEFAULT_BILLING_CYCLE_TYPE_OF_CUSTOMER,
	DEFAULT_CURRENCY_ID_OF_CUSTOMER,
	CUSTOMER_LEVEL,
	CUSTOMER_LOYALTY_LEVEL,
	DUNNING_CONTROL_OF_CUSTOMER,
	STATUS_OF_CUSTOMER,
	STATUS_REASON,
	BUSINESS_REGION_ID,
	BUSINESS_REGION_CODE,
	BUSINESS_ENTITY_ID,
	BUSINESS_ENTITY_CODE,
	SALES_CHANNEL_TYPE,
	SALES_CHANNEL_ID,
	SALES_ID,
	EFFECTIVE_DATE,
	EXPIRATION_DATE,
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
	src.CUSTOMER_ID,
	src.THIRD_PARTY_CUSTOMER_KEY,
	src.CUSTOMER_TYPE,
	src.CUSTOMER_SEGMENT,
	src.CUSTOMER_CLASS,
	src.CUSTOMER_NODE_TYPE,
	src.DUMMY_CUSTOMER_FLAG,
	src.CUSTOMER_CODE,
	src.IDENTITY_TYPE_OF_CUSTOMER,
	src.IDENTITY_NUMBER,
	src.PARENT_CUSTOMER_ID,
	src.REGISTER_CUSTOMER_ID,
	src.DEFAULT_PASSWORD_OF_CUSTOMER,
	src.DEFAULT_WRITTEN_LANGUAGE_CODE_OF_CUSTOMER,
	src.DEFAULT_PHONIC_LANGUAGE_CODE_OF_CUSTOMER,
	src.DEFAULT_BILLING_CYCLE_TYPE_OF_CUSTOMER,
	src.DEFAULT_CURRENCY_ID_OF_CUSTOMER,
	src.CUSTOMER_LEVEL,
	src.CUSTOMER_LOYALTY_LEVEL,
	src.DUNNING_CONTROL_OF_CUSTOMER,
	src.STATUS_OF_CUSTOMER,
	src.STATUS_REASON,
	src.BUSINESS_REGION_ID,
	src.BUSINESS_REGION_CODE,
	src.BUSINESS_ENTITY_ID,
	src.BUSINESS_ENTITY_CODE,
	src.SALES_CHANNEL_TYPE,
	src.SALES_CHANNEL_ID,
	src.SALES_ID,
	src.EFFECTIVE_DATE,
	src.EXPIRATION_DATE,
	src.CREATOR_ID,
	src.DEPARTMENT_OF_CREATOR,
	src.CREATION_TIME,
	src.LAST_MODIFICATION_OPERATOR_ID,
	src.DEPARTMENT_OF_MODIFICATION_OPERATOR,
	src.LAST_MODIFICATION_TIME,
	src.FILE_NAME,
	src.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_PHX_CBS_BC_CUSTOMER src
LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_CUSTOMER tgt ON
	src.CUSTOMER_ID = tgt.CUSTOMER_ID
	and src.EFFECTIVE_DATE = tgt.EFFECTIVE_DATE
WHERE src.FILE_DATE = '${DATE_DATE}'::date 
	AND (tgt.CUSTOMER_ID IS NULL
			OR (
				NOT(src.THIRD_PARTY_CUSTOMER_KEY <=> tgt.THIRD_PARTY_CUSTOMER_KEY)
				 or NOT(src.CUSTOMER_TYPE <=> tgt.CUSTOMER_TYPE)
				 or NOT(src.CUSTOMER_SEGMENT <=> tgt.CUSTOMER_SEGMENT)
				 or NOT(src.CUSTOMER_CLASS <=> tgt.CUSTOMER_CLASS)
				 or NOT(src.CUSTOMER_NODE_TYPE <=> tgt.CUSTOMER_NODE_TYPE)
				 or NOT(src.DUMMY_CUSTOMER_FLAG <=> tgt.DUMMY_CUSTOMER_FLAG)
				 or NOT(src.CUSTOMER_CODE <=> tgt.CUSTOMER_CODE)
				 or NOT(src.IDENTITY_TYPE_OF_CUSTOMER <=> tgt.IDENTITY_TYPE_OF_CUSTOMER)
				 or NOT(src.IDENTITY_NUMBER <=> tgt.IDENTITY_NUMBER)
				 or NOT(src.PARENT_CUSTOMER_ID <=> tgt.PARENT_CUSTOMER_ID)
				 or NOT(src.REGISTER_CUSTOMER_ID <=> tgt.REGISTER_CUSTOMER_ID)
				 or NOT(src.DEFAULT_PASSWORD_OF_CUSTOMER <=> tgt.DEFAULT_PASSWORD_OF_CUSTOMER)
				 or NOT(src.DEFAULT_WRITTEN_LANGUAGE_CODE_OF_CUSTOMER <=> tgt.DEFAULT_WRITTEN_LANGUAGE_CODE_OF_CUSTOMER)
				 or NOT(src.DEFAULT_PHONIC_LANGUAGE_CODE_OF_CUSTOMER <=> tgt.DEFAULT_PHONIC_LANGUAGE_CODE_OF_CUSTOMER)
				 or NOT(src.DEFAULT_BILLING_CYCLE_TYPE_OF_CUSTOMER <=> tgt.DEFAULT_BILLING_CYCLE_TYPE_OF_CUSTOMER)
				 or NOT(src.DEFAULT_CURRENCY_ID_OF_CUSTOMER <=> tgt.DEFAULT_CURRENCY_ID_OF_CUSTOMER)
				 or NOT(src.CUSTOMER_LEVEL <=> tgt.CUSTOMER_LEVEL)
				 or NOT(src.CUSTOMER_LOYALTY_LEVEL <=> tgt.CUSTOMER_LOYALTY_LEVEL)
				 or NOT(src.DUNNING_CONTROL_OF_CUSTOMER <=> tgt.DUNNING_CONTROL_OF_CUSTOMER)
				 or NOT(src.STATUS_OF_CUSTOMER <=> tgt.STATUS_OF_CUSTOMER)
				 or NOT(src.STATUS_REASON <=> tgt.STATUS_REASON)
				 or NOT(src.BUSINESS_REGION_ID <=> tgt.BUSINESS_REGION_ID)
				 or NOT(src.BUSINESS_REGION_CODE <=> tgt.BUSINESS_REGION_CODE)
				 or NOT(src.BUSINESS_ENTITY_ID <=> tgt.BUSINESS_ENTITY_ID)
				 or NOT(src.BUSINESS_ENTITY_CODE <=> tgt.BUSINESS_ENTITY_CODE)
				 or NOT(src.SALES_CHANNEL_TYPE <=> tgt.SALES_CHANNEL_TYPE)
				 or NOT(src.SALES_CHANNEL_ID <=> tgt.SALES_CHANNEL_ID)
				 or NOT(src.SALES_ID <=> tgt.SALES_ID)
				 or NOT(src.EXPIRATION_DATE <=> tgt.EXPIRATION_DATE)
				 or NOT(src.CREATOR_ID <=> tgt.CREATOR_ID)
				 or NOT(src.DEPARTMENT_OF_CREATOR <=> tgt.DEPARTMENT_OF_CREATOR)
				 or NOT(src.CREATION_TIME <=> tgt.CREATION_TIME)
				 or NOT(src.LAST_MODIFICATION_OPERATOR_ID <=> tgt.LAST_MODIFICATION_OPERATOR_ID)
				 or NOT(src.DEPARTMENT_OF_MODIFICATION_OPERATOR <=> tgt.DEPARTMENT_OF_MODIFICATION_OPERATOR)
				 or NOT(src.LAST_MODIFICATION_TIME <=> tgt.LAST_MODIFICATION_TIME)
			)
		);





