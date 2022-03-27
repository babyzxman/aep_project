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
 --TRUNCATE => DWR_CCB_SC_USER
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_SC_USER 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	USER_CODE,
	GRUP_CODE,
	LOCN_CODE,
	DATA_GRUP,
	USER_NAME,
	REFN_NAME,
	ADDR,
	TELP_NUMB,
	FAX,
	EMAL,
	EFFC_DATE,
	EXPR_DATE,
	ALLC_FLAG,
	PMTN_FLAG,
	REMK,
	OLD_GRUP_CODE,
	OLD_EXPR_DATE,
	PSWD_CHNG_DATE,
	CARE_GRUP_CODE,
	MAXM_ADJS_AMNT,
	MAXM_CRLM_AMNT,
	MAXM_ARRR_PSPN,
	MAXM_CRLM_PSPN,
	MAXM_MARK_PSPN,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	LOGN_FAIL,
	WEB_GRUP_CODE,	
	USER_CHNL,
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	USER_CODE,
	GRUP_CODE,
	LOCN_CODE,
	DATA_GRUP,
	USER_NAME,
	REFN_NAME,
	ADDR,
	TELP_NUMB,
	FAX,
	EMAL,
	EFFC_DATE,
	EXPR_DATE,
	ALLC_FLAG,
	PMTN_FLAG,
	REMK,
	OLD_GRUP_CODE,
	OLD_EXPR_DATE,
	PSWD_CHNG_DATE,
	CARE_GRUP_CODE,
	MAXM_ADJS_AMNT,
	MAXM_CRLM_AMNT,
	MAXM_ARRR_PSPN,
	MAXM_CRLM_PSPN,
	MAXM_MARK_PSPN,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	LOGN_FAIL,
	WEB_GRUP_CODE,	
	USER_CHNL,	
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CCB_SC_USER
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































