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
 --TRUNCATE => DWR_VMS_VCTP_HDRD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_VMS_VCTP_HDRD 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	VCTP_ID,
	VCTP_HDRD_RUNN,
	VOCH_TYPE_ID,
	VCTP_PRFX_ID,
	CARD_TYPE_ID,
	VCTP_NAME,
	MAIN_PCKT_PRCE,
	MAIN_PCKT_VLDT,
	VTS_EXPT_CUNT,
	DEL_FLAG,
	CRTD_BY,
	CRTD_DTTM,
	LAST_CHNG_BY,
	LAST_CHNG_DTTM,
	SUPL_PRCE,
	VOCH_CTGR,
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	VCTP_ID,
	VCTP_HDRD_RUNN,
	VOCH_TYPE_ID,
	VCTP_PRFX_ID,
	CARD_TYPE_ID,
	VCTP_NAME,
	MAIN_PCKT_PRCE,
	MAIN_PCKT_VLDT,
	VTS_EXPT_CUNT,
	DEL_FLAG,
	CRTD_BY,
	CRTD_DTTM,
	LAST_CHNG_BY,
	LAST_CHNG_DTTM,
	SUPL_PRCE,
	VOCH_CTGR, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_VMS_VCTP_HDRD
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































