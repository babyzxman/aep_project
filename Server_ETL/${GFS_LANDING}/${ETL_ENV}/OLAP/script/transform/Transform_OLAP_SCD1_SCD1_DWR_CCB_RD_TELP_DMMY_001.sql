/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_RD_TELP_DMMY.sql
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
 --TRUNCATE => DWR_CCB_RD_TELP_DMMY
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_RD_TELP_DMMY
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	DMMY_NUMB,
	TELP_NUMB,
	IMSI_GRUP,
	AREA_CODE,
	SPCL_TYPE,
	TELP_TYPE,
	TRNS_STTS,
	CARD_NUMB,
	DEAL_NUMB,
	SWON_DATE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
--,EXECUTION_ID
--,PROCESS_NAME
--,DW_LAST_UPDATE_TIME

)
SELECT
	DMMY_NUMB,
	DTPVTB.secureprotect('AlphaNumeric',Substr(DMMY_NUMB,1,11)) as DMMY_NUMB_ENCRYPT,
	IMSI_GRUP,
	AREA_CODE,
	SPCL_TYPE,
	TELP_TYPE,
	TRNS_STTS,
	CARD_NUMB,
	DEAL_NUMB,
	SWON_DATE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS  EXECUTION_ID
--,NULL AS PROCESS_NAME --wait for config parameter in framework
--,NULL AS DW_LAST_UPDATE_TIME --wait for config parameter in framework

FROM ${DB_ODS}.DIM_CCB_RD_TELP_DMMY
WHERE FILE_DATE = '${DATE_DATE}'::date ;

