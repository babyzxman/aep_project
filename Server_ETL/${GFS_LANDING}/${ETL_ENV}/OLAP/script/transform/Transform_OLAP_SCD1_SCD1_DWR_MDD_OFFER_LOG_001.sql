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
 --TRUNCATE => DWR_MDD_OFFER_LOG
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_MDD_OFFER_LOG 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	RECORD_DTTM,
	SUBR_NUMB,
	CUST_NUMB,
	"ACTION",
	APP_ID,
	CONTENT_TYPE,
	CONTENT_ID,
	SUCCESS,
	PRICE,
	CMP_OFFER_CODE,
	CMP_OFFER_TRACKING,
	RESPONSE_CODE,
	RESPONSE_DESC,
	SBSCRPN_ID,
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	RECORD_DTTM,
	SUBR_NUMB,
	CUST_NUMB,
	"ACTION",
	APP_ID,
	CONTENT_TYPE,
	CONTENT_ID,
	SUCCESS,
	PRICE,
	CMP_OFFER_CODE,
	CMP_OFFER_TRACKING,
	RESPONSE_CODE,
	RESPONSE_DESC,
	SBSCRPN_ID, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_MDD_OFFER_LOG
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































