/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_BC_OFFERING_INST_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_BC_OFFERING_INST
# Team                  : Inteltion
# Description           :
# ---------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PHX_CBS_BC_OFFERING_INST
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PHX_CBS_BC_OFFERING_INST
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
# 1.0       Vorapoj P.           2025-01-28         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
		OFFERING_SUBSCRIPTION_INSTANCE_ID,
		OWNER_REGISTER_CUSTOMER_ID,
		OFFERING_ID,
		PURCHASE_SEQUENCE_NUMBER,
		PRIMARY_OFFERING_FLAG,
		OFFERING_BUNDLE_FLAG,
		OFFERING_CLASS,
		PARENT_OFFERING_INSTANCE_ID,
		RELATED_OFFERING_SUBSCRIPTION_INSTANCE_ID,
		RELATED_GROUP_ID,
		THE_OWNER_ENTITY_OF_SUBSCRIPTION,
		OWNER_ENTITY_ID_OF_SUBSCRIPTION,
		SALES_CHANNEL_TYPE,
		SALES_CHANNEL_ID,
		SALES_ID,
		ACTIVATION_MODE,
		ACTIVATION_LIMIT_TIME,
		ACTIVATION_DATE,
		BEGIN_DATE_OF_TRIAL_EXPERIENCE,
		END_DATE_OF_TRIAL_EXPERIENCE,
		STATUS,
		SUSPEND_DETAIL,
		STATUS_CHANGE_TIME,
		EFFECTIVE_DATE,
		EXPIRATION_DATE,
		CREATOR_ID,
		DEPARTMENT_OF_CREATOR,
		CREATION_TIME,
		LAST_MODIFICATION_OPERATOR_ID,
		DEPARTMENT_OF_MODIFICATION_OPERATOR,
		LAST_MODIFICATION_TIME,
		HOME_BE_ID,
		FILE_DATE,
		FILE_NAME,
		BUSINESS_DATE
)
SELECT 
		OFFERING_SUBSCRIPTION_INSTANCE_ID,
		OWNER_REGISTER_CUSTOMER_ID,
		OFFERING_ID,
		PURCHASE_SEQUENCE_NUMBER,
		PRIMARY_OFFERING_FLAG,
		OFFERING_BUNDLE_FLAG,
		OFFERING_CLASS,
		PARENT_OFFERING_INSTANCE_ID,
		RELATED_OFFERING_SUBSCRIPTION_INSTANCE_ID,
		RELATED_GROUP_ID,
		THE_OWNER_ENTITY_OF_SUBSCRIPTION,
		OWNER_ENTITY_ID_OF_SUBSCRIPTION,
		SALES_CHANNEL_TYPE,
		SALES_CHANNEL_ID,
		SALES_ID,
		ACTIVATION_MODE,
		ACTIVATION_LIMIT_TIME,
		ACTIVATION_DATE,
		BEGIN_DATE_OF_TRIAL_EXPERIENCE,
		END_DATE_OF_TRIAL_EXPERIENCE,
		STATUS,
		SUSPEND_DETAIL,
		STATUS_CHANGE_TIME,
		EFFECTIVE_DATE,
		EXPIRATION_DATE,
		CREATOR_ID,
		DEPARTMENT_OF_CREATOR,
		CREATION_TIME,
		LAST_MODIFICATION_OPERATOR_ID,
		DEPARTMENT_OF_MODIFICATION_OPERATOR,
		LAST_MODIFICATION_TIME,
		HOME_BE_ID,
		FILE_DATE,
		FILE_NAME,
		'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_ODS}.DIM_PHX_CBS_BC_OFFERING_INST  CBS_TS_PRODUCTORDE
WHERE FILE_DATE = '${DATE_DATE}'::date ;