/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_ECM_FACE_RECOG.sql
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
#  1.0       Sasipin S.        24-00-2020      Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_ECM_FACE_RECOG_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------*/
 --Insert/Update => DWR_ECM_FACE_RECOG_SCD1
----------------------------------------------------------------

DELETE FROM DTPVTB.DWR_ECM_FACE_RECOG
WHERE BUSINESS_DATE = '${DATE_DATE}'::date ;

/*--------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        CUSTOMER_NUMBER,
	SUBSCRIBE_NUMBER,
	ACCT_TYPE,
	REG_CHANNEL,
	CREATE_BY,
	CREATE_DATE,
	NBTC_VERIFY,
	CONFIDENCE,
	VERIFY_TYPE,
	RTR_CODE,
	DOCUMENT_OWNER,
	ID_NUMBER,
	SIM_SERIAL_NUMBER,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
       CUSTOMER_NUMBER,
	SUBSCRIBE_NUMBER,
	ACCT_TYPE,
	REG_CHANNEL,
	CREATE_BY,
	CREATE_DATE,
	NBTC_VERIFY,
	CONFIDENCE,
	VERIFY_TYPE,
	RTR_CODE,
	DOCUMENT_OWNER,
	ID_NUMBER,
	SIM_SERIAL_NUMBER,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::date AS BUSINESS_DATE 
	
        --,FACE.EXECUTION_ID AS EXECUTION_ID
        --,FACE.PROCESS_NAME AS PROCESS_NAME
        --,FACE.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
 FROM ${DB_ODS}.DWO_ECM_FACE_RECOG
WHERE FILE_DATE = '${DATE_DATE}'::date ;



