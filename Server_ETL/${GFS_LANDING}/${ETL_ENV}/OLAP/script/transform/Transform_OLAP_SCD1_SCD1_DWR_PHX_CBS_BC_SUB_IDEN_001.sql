/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_BC_SUB_IDEN_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_BC_SUB_IDEN
# Team                  : Inteltion
# Description           :
# ---------------------------------------------------------------------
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
# 1.0       Vorapoj P.           2025-01-28         Initial Version
# ---------------------------------------------------------------------
########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_BC_SUB_IDEN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_BC_SUB_IDEN
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SUBSCRIBER_IDENTIFIER_ID,
	SUBSCRIBER_ID,
	OWNER_REGISTER_CUSTOMER_ID,
	NETWORK_TYPE,
	IDENTITY_TYPE,
	IDENTITY_NUMBER,
	PRIMARY_IDENTITY_FLAG,
	EFFECTIVE_DATE,
	EXPIRATION_DATE,
	CREATOR_ID,
	DEPARTMENT_OF_CREATOR,
	CREATION_TIME,
	LAST_MODIFICATION_OPERATOR_ID,
	DEPARTMENT_OF_MODIFICATION_OPERATOR,
	LAST_MODIFICATION_TIME,
	HOME_BE_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)

SELECT
	src.SUBSCRIBER_IDENTIFIER_ID,
	src.SUBSCRIBER_ID,
	src.OWNER_REGISTER_CUSTOMER_ID,
	src.NETWORK_TYPE,
	src.IDENTITY_TYPE,
	src.IDENTITY_NUMBER,
	src.PRIMARY_IDENTITY_FLAG,
	src.EFFECTIVE_DATE,
	src.EXPIRATION_DATE,
	src.CREATOR_ID,
	src.DEPARTMENT_OF_CREATOR,
	src.CREATION_TIME,
	src.LAST_MODIFICATION_OPERATOR_ID,
	src.DEPARTMENT_OF_MODIFICATION_OPERATOR,
	src.LAST_MODIFICATION_TIME,
	src.HOME_BE_ID,
	src.FILE_NAME,
	src.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_PHX_CBS_BC_SUB_IDEN src
LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_SUB_IDEN tgt ON
	src.SUBSCRIBER_IDENTIFIER_ID = tgt.SUBSCRIBER_IDENTIFIER_ID
	AND src.EFFECTIVE_DATE = tgt.EFFECTIVE_DATE
WHERE src.FILE_DATE = '${DATE_DATE}'::date 
	AND (tgt.SUBSCRIBER_IDENTIFIER_ID IS null
		OR ( NOT(src.SUBSCRIBER_ID <=> tgt.SUBSCRIBER_ID)
				or NOT(src.OWNER_REGISTER_CUSTOMER_ID <=> tgt.OWNER_REGISTER_CUSTOMER_ID)
				or NOT(src.NETWORK_TYPE <=> tgt.NETWORK_TYPE)
				or NOT(src.IDENTITY_TYPE <=> tgt.IDENTITY_TYPE)
				or NOT(src.IDENTITY_NUMBER <=> tgt.IDENTITY_NUMBER)
				or NOT(src.PRIMARY_IDENTITY_FLAG <=> tgt.PRIMARY_IDENTITY_FLAG)
				or NOT(src.EXPIRATION_DATE <=> tgt.EXPIRATION_DATE)
				or NOT(src.CREATOR_ID <=> tgt.CREATOR_ID)
				or NOT(src.DEPARTMENT_OF_CREATOR <=> tgt.DEPARTMENT_OF_CREATOR)
				or NOT(src.CREATION_TIME <=> tgt.CREATION_TIME)
				or NOT(src.LAST_MODIFICATION_OPERATOR_ID <=> tgt.LAST_MODIFICATION_OPERATOR_ID)
				or NOT(src.DEPARTMENT_OF_MODIFICATION_OPERATOR <=> tgt.DEPARTMENT_OF_MODIFICATION_OPERATOR)
				or NOT(src.LAST_MODIFICATION_TIME <=> tgt.LAST_MODIFICATION_TIME)
				or NOT(src.HOME_BE_ID <=> tgt.HOME_BE_ID)		
			)
		)
;







