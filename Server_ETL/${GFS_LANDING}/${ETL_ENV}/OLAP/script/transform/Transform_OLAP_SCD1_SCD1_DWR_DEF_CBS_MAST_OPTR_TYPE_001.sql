/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DEF_CBS_MAST_OPTR_TYPE.sql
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
#  1.0  	Sasipin S.          11-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_DEF_CBS_MAST_OPTR_TYPE
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DEF_CBS_MAST_OPTR_TYPE
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	OPTR_TYPE_ID,
	OPTR_TYPE_CD,
	OPTR_TYPE_DESC,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
	OPTR_TYPE_ID,
	OPTR_TYPE_CD,
	OPTR_TYPE_DESC,
	FILE_NAME,
	FILE_DATE, 
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DEF_CBS_MAST_OPTR_TYPE
WHERE FILE_DATE = '${DATE_DATE}'::date ;


