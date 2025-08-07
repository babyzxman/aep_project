/***********************************************************************
#######################################################################
# Script Name           : Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_AR_DIC_PAYMENT_METHOD_001
# Project               : True-Phoenix
# Area                  : SCD1
# Process Name          : SCD1_DWR_PHX_CBS_AR_DIC_PAYMENT_METHOD
# Team                  : Inteltion
# Description           :
# --------------------------------------------------------------------
# Source table          :  ${DB_ODS}.DIM_PHX_CBS_AR_DIC_PAYMENT_METHOD
# ---------------------------------------------------------------------
# Target Table          :  ${DB_BASE}.DWR_PHX_CBS_AR_DIC_PAYMENT_METHOD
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
 --TRUNCATE => DWR_PHX_CBS_AR_DIC_PAYMENT_METHOD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_AR_DIC_PAYMENT_METHOD
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PAYMENT_METHOD_ID,
	BALANCE_TYPE_ID,
	PAYMENT_METHOD_TYPE,
	PAYMENT_METHOD_DESCRIPTION,
	WRITE_OFF_PRIORITY,
	GUI_DISPLAY_ID,
	STATUS,
	OPERATOR_ID,
	DEPARTMENT_ID,
	CREATION_TIME,
	STATUS_TIME,
	REMARKS,
	LOWEST_LEVEL_HOME_BE_ID,
	LOWEST_LEVEL_HOME_BE_CODE,
	HOME_MANAGEMENT_REGION_ID,
	HOME_MANAGEMENT_REGION_CODE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT
	PAYMENT_METHOD_ID,
	BALANCE_TYPE_ID,
	PAYMENT_METHOD_TYPE,
	PAYMENT_METHOD_DESCRIPTION,
	WRITE_OFF_PRIORITY,
	GUI_DISPLAY_ID,
	STATUS,
	OPERATOR_ID,
	DEPARTMENT_ID,
	CREATION_TIME,
	STATUS_TIME,
	REMARKS,
	LOWEST_LEVEL_HOME_BE_ID,
	LOWEST_LEVEL_HOME_BE_CODE,
	HOME_MANAGEMENT_REGION_ID,
	HOME_MANAGEMENT_REGION_CODE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_PHX_CBS_AR_DIC_PAYMENT_METHOD 
WHERE FILE_DATE = '${DATE_DATE}'::date ;





