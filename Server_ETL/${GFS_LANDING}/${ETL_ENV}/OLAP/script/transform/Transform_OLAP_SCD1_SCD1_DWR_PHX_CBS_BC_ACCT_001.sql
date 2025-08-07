/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_BC_ACCT_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_BC_ACCT
# Team                  : Inteltion
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DWO_PHX_CBS_BC_ACCT
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PHX_CBS_BC_ACCT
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
# 1.0       Varaporn L.			 2025-01-28         Initial Version
# --------------------------------------------------------------------
########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_BC_ACCT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_BC_ACCT
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	ACCOUNT_ID,
	HOME_REGISTRANT_ID,
	U_CUST_ID,
	THIRD_PARTY_ACCOUNT_ID,
	ROOT_ACCOUNT_ID,
	PARENT_ACCOUNT_ID,
	ACCOUNT_CODE,
	ACCOUNT_NAME,
	ACCOUNT_TYPE,
	PAYMENT_MODE,
	ACCOUNT_CATEGORY,
	ACCOUNT_PAYMENT_METHOD,
	BALANCE_USE_POLICY,
	DUNNING_FLAG,
	LATE_FEE_WAIVING_FLAG,
	ACCOUNT_CURRENCY_ID,
	BILL_CONTACT_INFORMATION,
	BILL_LANGUAGE,
	FREE_BILL_MEDIUM,
	LOWEST_LEVEL_HOME_BE_ID,
	LOWEST_LEVEL_HOME_BE_CODE,
	HOME_MANAGEMENT_REGION_ID,
	HOME_MANAGEMENT_REGION_CODE,
	STATUS,
	STATUS_REASON,
	STATUS_TIME,
	EFFECTIVE_TIME,
	EXPIRATION_TIME,
	CREATION_OPERATOR_ID,
	CREATION_DEPARTMENT_ID,
	CREATION_TIME,
	MODIFICATION_OPERATOR_ID,
	MODIFICATION_DEPARTMENT_ID,
	MODIFICATION_TIME,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)

SELECT
	src.ACCOUNT_ID,
	src.HOME_REGISTRANT_ID,
	src.U_CUST_ID,
	src.THIRD_PARTY_ACCOUNT_ID,
	src.ROOT_ACCOUNT_ID,
	src.PARENT_ACCOUNT_ID,
	src.ACCOUNT_CODE,
	src.ACCOUNT_NAME,
	src.ACCOUNT_TYPE,
	src.PAYMENT_MODE,
	src.ACCOUNT_CATEGORY,
	src.ACCOUNT_PAYMENT_METHOD,
	src.BALANCE_USE_POLICY,
	src.DUNNING_FLAG,
	src.LATE_FEE_WAIVING_FLAG,
	src.ACCOUNT_CURRENCY_ID,
	src.BILL_CONTACT_INFORMATION,
	src.BILL_LANGUAGE,
	src.FREE_BILL_MEDIUM,
	src.LOWEST_LEVEL_HOME_BE_ID,
	src.LOWEST_LEVEL_HOME_BE_CODE,
	src.HOME_MANAGEMENT_REGION_ID,
	src.HOME_MANAGEMENT_REGION_CODE,
	src.STATUS,
	src.STATUS_REASON,
	src.STATUS_TIME,
	src.EFFECTIVE_TIME,
	src.EXPIRATION_TIME,
	src.CREATION_OPERATOR_ID,
	src.CREATION_DEPARTMENT_ID,
	src.CREATION_TIME,
	src.MODIFICATION_OPERATOR_ID,
	src.MODIFICATION_DEPARTMENT_ID,
	src.MODIFICATION_TIME,
	src.FILE_NAME,
	src.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM
	${DB_ODS}.DWO_PHX_CBS_BC_ACCT src
LEFT JOIN ${DB_BASE}.DWR_PHX_CBS_BC_ACCT tgt ON
	src.ACCOUNT_ID = tgt.ACCOUNT_ID
	and src.EFFECTIVE_TIME = tgt.EFFECTIVE_TIME
WHERE
	src.FILE_DATE = '${DATE_DATE}'::date
	AND (tgt.ACCOUNT_ID IS NULL
		OR ( NOT(src.EXPIRATION_TIME <=> tgt.EXPIRATION_TIME)
		or NOT(src.HOME_REGISTRANT_ID <=> tgt.HOME_REGISTRANT_ID)
		or NOT(src.U_CUST_ID <=> tgt.U_CUST_ID)
		or NOT(src.THIRD_PARTY_ACCOUNT_ID <=> tgt.THIRD_PARTY_ACCOUNT_ID)
		or NOT(src.ROOT_ACCOUNT_ID <=> tgt.ROOT_ACCOUNT_ID)
		or NOT(src.PARENT_ACCOUNT_ID <=> tgt.PARENT_ACCOUNT_ID)
		or NOT(src.ACCOUNT_CODE <=> tgt.ACCOUNT_CODE)
		or NOT(src.ACCOUNT_NAME <=> tgt.ACCOUNT_NAME)
		or NOT(src.ACCOUNT_TYPE <=> tgt.ACCOUNT_TYPE)
		or NOT(src.PAYMENT_MODE <=> tgt.PAYMENT_MODE)
		or NOT(src.ACCOUNT_CATEGORY <=> tgt.ACCOUNT_CATEGORY)
		or NOT(src.ACCOUNT_PAYMENT_METHOD <=> tgt.ACCOUNT_PAYMENT_METHOD)
		or NOT(src.BALANCE_USE_POLICY <=> tgt.BALANCE_USE_POLICY)
		or NOT(src.DUNNING_FLAG <=> tgt.DUNNING_FLAG)
		or NOT(src.LATE_FEE_WAIVING_FLAG <=> tgt.LATE_FEE_WAIVING_FLAG)
		or NOT(src.ACCOUNT_CURRENCY_ID <=> tgt.ACCOUNT_CURRENCY_ID)
		or NOT(src.BILL_CONTACT_INFORMATION <=> tgt.BILL_CONTACT_INFORMATION)
		or NOT(src.BILL_LANGUAGE <=> tgt.BILL_LANGUAGE)
		or NOT(src.FREE_BILL_MEDIUM <=> tgt.FREE_BILL_MEDIUM)
		or NOT(src.LOWEST_LEVEL_HOME_BE_ID <=> tgt.LOWEST_LEVEL_HOME_BE_ID)
		or NOT(src.LOWEST_LEVEL_HOME_BE_CODE <=> tgt.LOWEST_LEVEL_HOME_BE_CODE)
		or NOT(src.HOME_MANAGEMENT_REGION_ID <=> tgt.HOME_MANAGEMENT_REGION_ID)
		or NOT(src.HOME_MANAGEMENT_REGION_CODE <=> tgt.HOME_MANAGEMENT_REGION_CODE)
		or NOT(src.STATUS <=> tgt.STATUS)
		or NOT(src.STATUS_REASON <=> tgt.STATUS_REASON)
		or NOT(src.STATUS_TIME <=> tgt.STATUS_TIME)
		or NOT(src.CREATION_OPERATOR_ID <=> tgt.CREATION_OPERATOR_ID)
		or NOT(src.CREATION_DEPARTMENT_ID <=> tgt.CREATION_DEPARTMENT_ID)
		or NOT(src.CREATION_TIME <=> tgt.CREATION_TIME)
		or NOT(src.MODIFICATION_OPERATOR_ID <=> tgt.MODIFICATION_OPERATOR_ID)
		or NOT(src.MODIFICATION_DEPARTMENT_ID <=> tgt.MODIFICATION_DEPARTMENT_ID)
		or NOT(src.MODIFICATION_TIME <=> tgt.MODIFICATION_TIME) )
		);





