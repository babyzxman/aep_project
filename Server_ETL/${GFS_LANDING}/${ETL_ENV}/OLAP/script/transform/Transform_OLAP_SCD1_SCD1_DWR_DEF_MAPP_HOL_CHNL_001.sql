/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_DEF_MAPP_HOL_CHNL_001.sql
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
 --TRUNCATE => DWR_DEF_MAPP_HOL_CHNL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DEF_MAPP_HOL_CHNL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	DTR_CD
    	, DTR_NM
    	, HOL_CHNL	
	, FILE_NAME
	, FILE_DATE
	, BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT 	
	DTR_CD
        , DTR_NM
        , HOL_CHNL	
	, FILE_NAME
	, FILE_DATE
	, '${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_DEF_MAPP_HOL_CHNL
WHERE FILE_DATE = '${DATE_DATE}'::DATE;





































