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
 --TRUNCATE => DTPVTB.DWR_CCB_CS_PMPT_RWRD
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTB.DWR_CCB_CS_PMPT_RWRD 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
        SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	STRT_DTTM,
	END_DTTM,
	EXPR_FLAG,
	WAVE_FLAG,
	FEE_AMNT,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	HIGH_END_FLAG,
	HIGH_END_DATE,
	SBSCRPN_ID,
        FILE_NAME,
        FILE_DATE,
	BUSINESS_DATE
        --,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
        PMPT.SEQN AS SEQN
	,PMPT.CUST_NUMB AS CUST_NUMB
	,PMPT.SUBR_NUMB AS SUBR_NUMB
	,PMPT.STRT_DTTM AS STRT_DTTM
	,PMPT.END_DTTM AS END_DTTM
	,PMPT.EXPR_FLAG AS EXPR_FLAG
	,PMPT.WAVE_FLAG AS WAVE_FLAG
	,PMPT.FEE_AMNT AS FEE_AMNT
	,PMPT.CRTD_DTTM AS CRTD_DTTM
	,PMPT.CRTD_BY AS CRTD_BY
	,PMPT.LAST_CHNG_DTTM  AS LAST_CHNG_DTTM
	,PMPT.LAST_CHNG_BY AS LAST_CHNG_BY
	,PMPT.HIGH_END_FLAG AS HIGH_END_FLAG
	,PMPT.HIGH_END_DATE AS HIGH_END_DATE
	,PMPT.SBSCRPN_ID AS SBSCRPN_ID
        ,PMPT.FILE_NAME AS FILE_NAME
        ,PMPT.FILE_DATE AS FILE_DATE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CCB_CS_PMPT_RWRD PMPT
WHERE FILE_DATE = '${DATE_DATE}'::date ;



















































