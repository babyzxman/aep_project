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
 --TRUNCATE => DWR_VMS_SM_SUPL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_VMS_SM_SUPL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SUPL_ID,
	SUPL_SHRT_NAME,
	SUPL_NAME,
	CNTC_ADR1,
	CNTC_ADR2,
	CNTC_ADR3,
	CNTC_PVNC,
	CNTC_PSCD,
	CNTC_CNTY,
	MAIL_ADR1,
	MAIL_ADR2,
	MAIL_ADR3,
	MAIL_PVNC,
	MAIL_PSCD,
	MAIL_CNTY,
	CNTC_PRSN,
	OFFC_TELP,
	OFFC_FAX,
	EMAL_ADDR,
	SUPL_TYPE,
	DUMM_SUPL_ID,
	CERT_SERL_NUMB,
	CERT_STTS,
	DEL_FLAG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	REQ_ID,
	REQ_STTS,
	CERT_EXPR_DT,
	DUMM_RCRD_FLAG,
	SCHD_LOAD,
	DTR_CODE,	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	SUPL_ID,
	SUPL_SHRT_NAME,
	SUPL_NAME,
	CNTC_ADR1,
	CNTC_ADR2,
	CNTC_ADR3,
	CNTC_PVNC,
	CNTC_PSCD,
	CNTC_CNTY,
	MAIL_ADR1,
	MAIL_ADR2,
	MAIL_ADR3,
	MAIL_PVNC,
	MAIL_PSCD,
	MAIL_CNTY,
	CNTC_PRSN,
	OFFC_TELP,
	OFFC_FAX,
	EMAL_ADDR,
	SUPL_TYPE,
	DUMM_SUPL_ID,
	CERT_SERL_NUMB,
	CERT_STTS,
	DEL_FLAG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	REQ_ID,
	REQ_STTS,
	CERT_EXPR_DT,
	DUMM_RCRD_FLAG,
	SCHD_LOAD,
	DTR_CODE,
	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_VMS_SM_SUPL
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































