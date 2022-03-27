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
 --TRUNCATE => DWR_DPDP_BUNDLE_PROFILE_REPORT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DPDP_BUNDLE_PROFILE_REPORT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	BUNDLE_ID,
	NAME_EN,
	DESCRIPTION_EN,
	SUBSCRIBE_START_TIME,
	SUBSCRIBE_END_TIME,
	PERIOD_TYPE,
	PERIOD_LENGTH,
	RENEWAL_MODE,
	USER_GROUP,
	USAGE_QUOTA,
	RENTAL_FEE_BAHT,
	RENTAL_FEE_TARIFF_CODE,
	PARTIAL_CHARGE,
	REWARD_RESOURCE,
	ELEMENTS_ID,
	ELEMENT_TYPE,
	REVENUE_SHARE_PERCENTAGE,
	CHARGING_TYPE,
	CHARGING_MODE,
	TRANSACTION_USAGE_FEE_BAHT,
	TRX_USAGE_FEE_TARIFF_CODE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
        BUNDLE_ID,
        NAME_EN,
        DESCRIPTION_EN,
        SUBSCRIBE_START_TIME,
        SUBSCRIBE_END_TIME,
        PERIOD_TYPE,
        PERIOD_LENGTH,
        RENEWAL_MODE,
        USER_GROUP,
        USAGE_QUOTA,
        RENTAL_FEE_BAHT,
        RENTAL_FEE_TARIFF_CODE,
        PARTIAL_CHARGE,
        REWARD_RESOURCE,
        ELEMENTS_ID,
        ELEMENT_TYPE,
        REVENUE_SHARE_PERCENTAGE,
        CHARGING_TYPE,
        CHARGING_MODE,
        TRANSACTION_USAGE_FEE_BAHT,
        TRX_USAGE_FEE_TARIFF_CODE,
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DPDP_BUNDLE_PROFILE_REPORT
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































