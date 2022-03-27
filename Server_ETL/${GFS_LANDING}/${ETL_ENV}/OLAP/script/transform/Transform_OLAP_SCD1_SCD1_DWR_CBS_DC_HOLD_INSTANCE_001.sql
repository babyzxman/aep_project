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
 --TRUNCATE => DWR_CBS_DC_HOLD_INSTANCE
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_HOLD_INSTANCE 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	HOLD_REQUEST_ID,
	COMP_CD,
	ACCT_ID,
	MSISDN,
	HOLD_CODE,
	BEGIN_DATE,
	END_DT,
	REASON_CODE,
	STATUS,
	CREATE_DATE,
	CREATE_OPER_ID,
	UNHOLD_DATE,
	UNHOLD_REASON,
	UNHOLD_OPER_ID,
	LAST_UPDATE_DATE,
	LAST_OPER_ID,
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	HOLD_REQUEST_ID,
	COMP_CD,
	ACCT_ID,
	MSISDN,
	HOLD_CODE,
	BEGIN_DATE,
	END_DT,
	REASON_CODE,
	STATUS,
	CREATE_DATE,
	CREATE_OPER_ID,
	UNHOLD_DATE,
	UNHOLD_REASON,
	UNHOLD_OPER_ID,
	LAST_UPDATE_DATE,
	LAST_OPER_ID,      
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_DC_HOLD_INSTANCE
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;



















































