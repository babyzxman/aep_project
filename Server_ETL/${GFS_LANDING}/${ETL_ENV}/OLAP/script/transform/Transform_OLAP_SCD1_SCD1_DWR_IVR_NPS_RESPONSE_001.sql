/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SCD1_DWR_IVR_NPS_RESPONSE.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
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
#  1.0          Maytavee J..                2021-08-31      Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_IVR_NPS_RESPONSE
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Only => DWR_IVR_NPS_RESPONSE
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MOBILE_NUMBER,
	CAMPAIGN_CODE,
	OFFER_CODE,
	STATUS,
	QUESTION_LAYER1,
	QUESTION_LAYER2,
	QUESTION_LAYER3,
	QUESTION_LAYER4,
	QUESTION_LAYER5,
	QUESTION_LAYER6,
	UPDATE_DATE_TIME,
	FILE_NAME,
	FILE_DATE
)
SELECT 
	MOBILE_NUMBER,
	CAMPAIGN_CODE,
	OFFER_CODE,
	STATUS,
	QUESTION_LAYER1,
	QUESTION_LAYER2,
	QUESTION_LAYER3,
	QUESTION_LAYER4,
	QUESTION_LAYER5,
	QUESTION_LAYER6,
	UPDATE_DATE_TIME,
	FILE_NAME,
	FILE_DATE
 FROM ${DB_ODS}.DWO_IVR_NPS_CALLOUT 
WHERE FILE_DATE = '${DATE_DATE}'::date ;



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MOBILE_NUMBER,
	CAMPAIGN_CODE,
	OFFER_CODE,
	STATUS,
	QUESTION_LAYER1,
	QUESTION_LAYER2,
	QUESTION_LAYER3,
	QUESTION_LAYER4,
	QUESTION_LAYER5,
	QUESTION_LAYER6,
	UPDATE_DATE_TIME,
	FILE_NAME,
	FILE_DATE
)
SELECT 
	MOBILE_NUMBER,
	CAMPAIGN_CODE,
	OFFER_CODE,
	STATUS,
	QUESTION_LAYER1,
	QUESTION_LAYER2,
	QUESTION_LAYER3,
	QUESTION_LAYER4,
	QUESTION_LAYER5,
	QUESTION_LAYER6,
	UPDATE_DATE_TIME,
	FILE_NAME,
	FILE_DATE
 FROM ${DB_ODS}.DWO_IVR_NPS_CALLIN 
WHERE FILE_DATE = '${DATE_DATE}'::date ;
