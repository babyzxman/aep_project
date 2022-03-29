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
 --TRUNCATE => DWR_CBS_DC_PA_DETAIL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_PA_DETAIL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PA_PLAN_DETAIL_ID,
	COMP_CD,
	PA_PLAN_ID,
	PAYMENT_NO,
	INSTAL_DEADLINE,
	INSTAL_AMOUNT,
	ACTUAL_PAYMENT_DATE,
	ACTUAL_PAID_AMOUNT,
	STATUS,
	CREATE_DEPT_ID,
	CREATE_OPER_ID,
	CREATE_DATE,
	UPDATE_DATE,
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	PA_PLAN_DETAIL_ID,
	COMP_CD,
	PA_PLAN_ID,
	PAYMENT_NO,
	INSTAL_DEADLINE,
	INSTAL_AMOUNT,
	ACTUAL_PAYMENT_DATE,
	ACTUAL_PAID_AMOUNT,
	STATUS,
	CREATE_DEPT_ID,
	CREATE_OPER_ID,
	CREATE_DATE,
	UPDATE_DATE,     
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_DC_PA_DETAIL
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;



















































