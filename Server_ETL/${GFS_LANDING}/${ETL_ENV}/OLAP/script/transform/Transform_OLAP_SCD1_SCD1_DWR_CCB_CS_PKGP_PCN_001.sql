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
 --TRUNCATE => DWR_CCB_CS_PKGP_PCN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_PKGP_PCN 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PKGP_CODE,
	PKGP_DESC_ENG,
	PKGP_DESC_THA,
	MRKT_DESC_ENG,
	MRKT_DESC_THA,
	PKGP_TYPE,
	NEW_PPTY_CODE,
	BLPD_CODE,
	BASE_PKGP_FLAG,
	XTRA_FEE_TYPE,
	WAVE_XTRA_FEE,
	ALLW_USED_HRDW,
	TELP_TYPE,
	SUBR_TYPE,
	EIS_PKGP,
	EFFC_DATE,
	EXPR_DATE,
	AUTH_ALL_HRDW,
	AUTH_ALL_USER,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	PKGP_CODE,
	PKGP_DESC_ENG,
	PKGP_DESC_THA,
	MRKT_DESC_ENG,
	MRKT_DESC_THA,
	PKGP_TYPE,
	NEW_PPTY_CODE,
	BLPD_CODE,
	BASE_PKGP_FLAG,
	XTRA_FEE_TYPE,
	WAVE_XTRA_FEE,
	ALLW_USED_HRDW,
	TELP_TYPE,
	SUBR_TYPE,
	EIS_PKGP,
	EFFC_DATE,
	EXPR_DATE,
	AUTH_ALL_HRDW,
	AUTH_ALL_USER,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CCB_CS_PKGP_PCN
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































