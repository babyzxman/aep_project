/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CBS_DC_ACCT_COURTCASE_INFO_001.sql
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
 --TRUNCATE => DWR_CBS_DC_ACCT_COURTCASE_INFO
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_ACCT_COURTCASE_INFO 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	COURTCASE_ID,
	ACCT_CODE,
	SUE_AMOUNT,
	LEGAL_PROCESS_FLAG,
	BLACK_CASE_NUMBER,
	BLACK_CASE_DATE,
	RED_CASE_NUMBER,
	RED_CASE_DATE,
	COURT_NAME,
	LEGAL_OFFICE_NAME,
	UPDATE_DATE,
	UPDATE_OPER_ID,
	CREATE_DATE,
	CREATE_OPER_ID,
	COMP_CD,
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	COURTCASE_ID,
	ACCT_CODE,
	SUE_AMOUNT,
	LEGAL_PROCESS_FLAG,
	BLACK_CASE_NUMBER,
	BLACK_CASE_DATE,
	RED_CASE_NUMBER,
	RED_CASE_DATE,
	COURT_NAME,
	LEGAL_OFFICE_NAME,
	UPDATE_DATE,
	UPDATE_OPER_ID,
	CREATE_DATE,
	CREATE_OPER_ID,
	COMP_CD,
	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CBS_DC_ACCT_COURTCASE_INFO
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;



















































