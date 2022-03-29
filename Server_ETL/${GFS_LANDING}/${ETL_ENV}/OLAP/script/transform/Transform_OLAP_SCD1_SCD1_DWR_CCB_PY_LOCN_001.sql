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
 --TRUNCATE => DWR_CCB_PY_LOCN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_PY_LOCN 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	LOCN_CODE,
	BRNC_CODE,
	LOCN_TYPE_CODE,
	LOCN_NAME,
	OLD_LOCN_CODE,
	ADDR_1,
	ADDR_2,
	AMPR_DESC,
	PVNC_CODE,
	POST_CODE,
	PSCD_SEQN_NUMB,
	TELE_NUMB,
	FAX_NUMB,
	TAX_ID,
	EMAL_ADDR,
	EFFC_DATE,
	EXPR_DATE,
	PMNT_FLAG,
	COMS_FLAG,
	REMK1,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	TAX_BRNC_CODE,
	DTAC_BRNC,
	DTN_BRNC,
	PSB_BRNC,
	TAC_PROP,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	LOCN_CODE,
	BRNC_CODE,
	LOCN_TYPE_CODE,
	LOCN_NAME,
	OLD_LOCN_CODE,
	ADDR_1,
	ADDR_2,
	AMPR_DESC,
	PVNC_CODE,
	POST_CODE,
	PSCD_SEQN_NUMB,
	TELE_NUMB,
	FAX_NUMB,
	TAX_ID,
	EMAL_ADDR,
	EFFC_DATE,
	EXPR_DATE,
	PMNT_FLAG,
	COMS_FLAG,
	REMK1,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	TAX_BRNC_CODE,
	DTAC_BRNC,
	DTN_BRNC,
	PSB_BRNC,
	TAC_PROP,       
        FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_CCB_PY_LOCN
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































