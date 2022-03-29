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
 --TRUNCATE => DWR_DPDP_PRODUCT_PROFILE_REPORT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DPDP_PRODUCT_PROFILE_REPORT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PRODUCT_ID,
	PRODUCT_NAME_EN,
	SERVICE_ID,
	PRODUCT_TYPE,
	PRODUCT_DESCRIPTION_EN,
	SUBSCRIBE_START_TIME,
	SUBSCRIBE_END_TIME,
	RENEWAL_MODE,
	SUBR_RELATION_EXPIRATION_RULE,
	RECURRING_PERIOD_TYPE,
	RECURRING_PERIOD_DURATION,
	RECURRING_PERIOD_START_TYPE,
	RECURRING_PERIOD_START_FIXED_D,
	USER_GROUP,
	RENTAL_BAHT,
	TARIFF_CODE_OF_THE_RENTAL,
	PARTIAL_CHARGE_FLAG,
	ALLOW_EXTEND,
	PROMOTION,
	PROMOTION_DURATION,
	PROMOTION_DOWNLOAD_LIMIT,
	PROMOTION_RENTAL,
	PROMOTION_RENTAL_TARIFF_CODE,
	CHARGING_TYPE,
	CHARGE_MODE,
	TRANSACTION_USAGE_FEE_BAHT,
	TARIFF_CODE_FOR_TRX_USAGE_FEE,
	PRMTN_TRX_USAGE_FEE_BAHT,
	TRFF_CD_FOR_PRMTN_TRX_USG_FEE,
	FREE_DOWNLOAD_QUOTA,

	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
        PRODUCT_ID,
	PRODUCT_NAME_EN,
	SERVICE_ID,
	PRODUCT_TYPE,
	PRODUCT_DESCRIPTION_EN,
	SUBSCRIBE_START_TIME,
	SUBSCRIBE_END_TIME,
	RENEWAL_MODE,
	SUBR_RELATION_EXPIRATION_RULE,
	RECURRING_PERIOD_TYPE,
	RECURRING_PERIOD_DURATION,
	RECURRING_PERIOD_START_TYPE,
	RECURRING_PERIOD_START_FIXED_D,
	USER_GROUP,
	RENTAL_BAHT,
	TARIFF_CODE_OF_THE_RENTAL,
	PARTIAL_CHARGE_FLAG,
	ALLOW_EXTEND,
	PROMOTION,
	PROMOTION_DURATION,
	PROMOTION_DOWNLOAD_LIMIT,
	PROMOTION_RENTAL,
	PROMOTION_RENTAL_TARIFF_CODE,
	CHARGING_TYPE,
	CHARGE_MODE,
	TRANSACTION_USAGE_FEE_BAHT,
	TARIFF_CODE_FOR_TRX_USAGE_FEE,
	PRMTN_TRX_USAGE_FEE_BAHT,
	TRFF_CD_FOR_PRMTN_TRX_USG_FEE,
	FREE_DOWNLOAD_QUOTA,
	
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DPDP_PRODUCT_PROFILE_REPORT
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































