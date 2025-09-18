/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_ISMS_STATUS_RESPONSE.sql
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
#  1.0  Krailas s.            18-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_ISMS_STATUS_RESPONSE
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_ISMS_STATUS_RESPONSE
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	MOBILENUMBER,
	CAMPAIGNCODE,
	OFFERCODE,
	STATUS,
	QNUMBER,
	MENU,
	FREETEXT,
	UPDATEDATETIME,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE

)
SELECT 
	MOBILENUMBER 
	,CAMPAIGNCODE
	,OFFERCODE
	,STATUS
	,QNUMBER
	,TRIM(COALESCE(SPLIT_PART(ISMS.FREETEXT,' ',1),'N/A')) AS MENU
	,CASE WHEN COALESCE(STRPOS(TRIM(FREETEXT),' '),0) > 0 
		THEN  TRIM(SUBSTR(TRIM(FREETEXT),STRPOS(TRIM(FREETEXT),' '),length(TRIM(FREETEXT))))
		END AS FREETEXT
	,UPDATEDATETIME 
	,FILE_NAME 
	,FILE_DATE
	,'${DATE_DATE}'::DATE  AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CMT_ISMS_STATUS_RESPONSE ISMS
WHERE FILE_DATE = '${DATE_DATE}'::DATE ; 


/* -------------------------------------------------------------
 --DROP PARTITION IN CASE OF REPROCESS ON DATE_DATE 
----------------------------------------------------------------*/

DELETE FROM DTPVTB.DWR_ISMS_STATUS_RESPONSE
WHERE BUSINESS_DATE = '${DATE_DATE}'::DATE;
--SELECT DROP_PARTITIONS('DTPVTB.DWR_ISMS_STATUS_RESPONSE','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE,'true');
