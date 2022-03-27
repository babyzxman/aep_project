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
 --TRUNCATE => DWR_CBS_DC_PA_DETAIL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_PA_DETAIL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SERL_NUMB,
	GNRT_NUMB,
	BTCH_ID,
	ENCY_ID,
	SMI_PRCE,
	SMI_CRED_PERD,
	PMTN_LOGO_ID,
	PMTN_LOGO_AMNT,
	STTS_FOLW,
	STTS_LOAD,
	STTS_GNRT,
	STTS_USE,
	LOAD_DTTM,
	PMTN_FLAG,
	PMTN_FILE_ID,
	STTS_LOAD_PCKG,
	USE_DTTM,
	VCTP_ID,
	VCTP_HDRD_RUNN,
	CRTD_BY,
	CRTD_DTTM,
	LAST_CHNG_BY,
	LAST_CHNG_DTTM,
	REFL_COMP,
	SUBR_NUMB,	
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	SERL_NUMB,
	GNRT_NUMB,
	BTCH_ID,
	ENCY_ID,
	SMI_PRCE,
	SMI_CRED_PERD,
	PMTN_LOGO_ID,
	PMTN_LOGO_AMNT,
	STTS_FOLW,
	STTS_LOAD,
	STTS_GNRT,
	STTS_USE,
	LOAD_DTTM,
	PMTN_FLAG,
	PMTN_FILE_ID,
	STTS_LOAD_PCKG,
	USE_DTTM,
	VCTP_ID,
	VCTP_HDRD_RUNN,
	CRTD_BY,
	CRTD_DTTM,
	LAST_CHNG_BY,
	LAST_CHNG_DTTM,
	REFL_COMP,
	SUBR_NUMB, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_VMS_VOCH
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































