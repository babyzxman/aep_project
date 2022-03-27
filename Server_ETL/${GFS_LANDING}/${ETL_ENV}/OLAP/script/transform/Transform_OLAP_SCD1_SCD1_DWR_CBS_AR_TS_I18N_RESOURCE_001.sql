


/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_TS_I18N_RESOURCE .sql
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
#  1.0  	Sasipin S.          24-08-2020    		Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_TS_I18N_RESOURCE 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_TS_I18N_RESOURCE 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        TABLENAME,
	COMP_CD,
	KEYFIELD,
	RESOURCEKEY,
	LANGTYPE,
	NAME_LANG,
	NAME_RESOURCE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       TABLENAME,
	COMP_CD,
	KEYFIELD,
	RESOURCEKEY,
	LANGTYPE,
	NAME_LANG,
	NAME_RESOURCE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CBS_AR_TS_I18N_RESOURCE 
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;





