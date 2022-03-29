/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_DUNNING_EXTRA_CREDIT_TERM_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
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
#  1.0       Wasin P.            25-01-2022      Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTDVTB.DWR_DUNNING_EXTRA_CREDIT_TERM
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTDVTB.DWR_DUNNING_EXTRA_CREDIT_TERM
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
        DUNNING_GROUP
		,EXTRA_CREDIT
		,START_DATE			
        ,FILE_NAME
        ,FILE_DATE
        ,BUSINESS_DATE
)
SELECT   DUN.DUNNING_GROUP
		,DUN.EXTRA_CREDIT
		,DUN.START_DATE
        ,DUN.FILE_NAME        AS FILE_NAME 
        ,DUN.FILE_DATE        AS FILE_DATE
        ,'${DATE_DATE}'::DATE  AS BUSINESS_DATE
		
FROM   ${DB_ODS}.DIM_DUNNING_EXTRA_CREDIT_TERM as DUN
LEFT JOIN ${DB_BASE}.DWR_DUNNING_EXTRA_CREDIT_TERM AS BS
	ON DUN.DUNNING_GROUP = BS.DUNNING_GROUP
WHERE  DUN.FILE_DATE = '${DATE_DATE}'::DATE
AND (	
		(
			DUN.EXTRA_CREDIT <> BS.EXTRA_CREDIT
			OR DUN.START_DATE <> BS.START_DATE
		)OR BS.DUNNING_GROUP IS NULL
)
;


