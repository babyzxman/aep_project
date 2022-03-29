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
 --TRUNCATE => DWR_VMS_GNRT_VOCH
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_VMS_GNRT_VOCH 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	GNRT_NUMB,
	SUPL_ID,
	VOCH_TYPE_ID,
	PRDT_ID,
	SUPL_PRCE,
	SMI_PRCE,
	QNTY,
	STRT_SERL_NUMB,
	END_SERL_NUMB,
	SUPL_EXPR_DT,
	SMI_EXPR_DT,
	RCRD_PER_FILE,
	DUMM_RCRD_CUNT,
	GNRT_STTS,
	APPR_DTTM,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	MTHD_ID,
	CRED_PERD,
	PMTN_FLAG,
	GNRT_CMMT,
	PMTN_MTHD_ID,
	GNRT_PMTN_STTS,
	VAS_PCKG_ID,
	VAS_LOAD_STTS,
	DUMM_RCRD_AMNT,
	VCTP_ID,
	VCTP_HDRD_RUNN,
	ALLC_STTS,
	LOAD_AMNT,
	ON_PRCS_AMNT,
	FG_AMNT,
	ALLC_AMNT,
	USE_AMNT,
	BARR_AMNT,
	DELT_AMNT,
	VOCH_CTGR,
	USE_AMNT_DTN,
	BARR_AMNT_DTN,
	DELT_AMNT_DTN,
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	GNRT_NUMB,
	SUPL_ID,
	VOCH_TYPE_ID,
	PRDT_ID,
	SUPL_PRCE,
	SMI_PRCE,
	QNTY,
	STRT_SERL_NUMB,
	END_SERL_NUMB,
	SUPL_EXPR_DT,
	SMI_EXPR_DT,
	RCRD_PER_FILE,
	DUMM_RCRD_CUNT,
	GNRT_STTS,
	APPR_DTTM,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	MTHD_ID,
	CRED_PERD,
	PMTN_FLAG,
	GNRT_CMMT,
	PMTN_MTHD_ID,
	GNRT_PMTN_STTS,
	VAS_PCKG_ID,
	VAS_LOAD_STTS,
	DUMM_RCRD_AMNT,
	VCTP_ID,
	VCTP_HDRD_RUNN,
	ALLC_STTS,
	LOAD_AMNT,
	ON_PRCS_AMNT,
	FG_AMNT,
	ALLC_AMNT,
	USE_AMNT,
	BARR_AMNT,
	DELT_AMNT,
	VOCH_CTGR,
	USE_AMNT_DTN,
	BARR_AMNT_DTN,
	DELT_AMNT_DTN, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_VMS_GNRT_VOCH
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































