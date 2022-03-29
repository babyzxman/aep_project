/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_DC_PA_PLAN.sql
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
#  Version   	Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  	Sasipin S.          09-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_DC_PA_PLAN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_PA_PLAN
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PA_PLAN_ID,
	ACCT_ID,
	COMP_CD,
	MSISDN,
	OPEN_AMOUNT,
	AGREED_AMOUNT,
	REMAIN_AMOUNT,
	PA_TYPE,
	INSTALMENT_TYPE,
	PERIOD_VALUE,
	CREATE_DEPT_ID,
	CREATE_OPER_ID,
	CREATE_DATE,
	AUTH_DEPT_ID,
	AUTH_OPER_ID,
	AUTH_DATE,
	CLOSE_DATE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
        PA_PLAN_ID,
	ACCT_ID,
	COMP_CD,
	MSISDN,
	OPEN_AMOUNT,
	AGREED_AMOUNT,
	REMAIN_AMOUNT,
	PA_TYPE,
	INSTALMENT_TYPE,
	PERIOD_VALUE,
	CREATE_DEPT_ID,
	CREATE_OPER_ID,
	CREATE_DATE,
	AUTH_DEPT_ID,
	AUTH_OPER_ID,
	AUTH_DATE,
	CLOSE_DATE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	--,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_DC_PA_PLAN
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;


