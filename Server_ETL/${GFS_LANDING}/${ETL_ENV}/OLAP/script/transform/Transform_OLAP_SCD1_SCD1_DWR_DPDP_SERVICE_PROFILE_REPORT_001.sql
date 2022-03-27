/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_DPDP_SERVICE_PROFILE_REPORT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DPDP_SERVICE_PROFILE_REPORT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SERVICE_ID,
	SERVICE_NAME_EN,
	PARTNER_ID,
	PARTNER_NAME,
	SERVICE_STATUS,
	NAME_ON_INVOICE_EN,
	DESCRIPTION_EN,
	EFFECTIVE_TIME,
	EXPIRATION_TIME,
	SERVICE_TYPE,
	DELIVERY_CHANNEL,
	SUBSCRIPTION_TYPE,
	SERVICE_PRIORITY,
	SERVICE_CATEGORY,
	SERVICE_SUB_CATEGORY,
	SEND2FRIEND_FLAG,
	AOC_FLAG,
	CP1_REVENUE_SHARE_PERCENTAGE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	SERVICE_ID,
	SERVICE_NAME_EN,
	PARTNER_ID,
	PARTNER_NAME,
	SERVICE_STATUS,
	NAME_ON_INVOICE_EN,
	DESCRIPTION_EN,
	EFFECTIVE_TIME,
	EXPIRATION_TIME,
	SERVICE_TYPE,
	DELIVERY_CHANNEL,
	SUBSCRIPTION_TYPE,
	SERVICE_PRIORITY,
	SERVICE_CATEGORY,
	SERVICE_SUB_CATEGORY,
	SEND2FRIEND_FLAG,
	AOC_FLAG,
	CP1_REVENUE_SHARE_PERCENTAGE,
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DPDP_SERVICE_PROFILE_REPORT
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































