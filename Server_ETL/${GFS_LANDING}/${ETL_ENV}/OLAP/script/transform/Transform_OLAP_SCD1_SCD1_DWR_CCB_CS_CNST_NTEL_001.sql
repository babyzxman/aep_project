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
#  2.0  Kanokwan R.              31-10-2022    Add column CNST_VRSN_TYPE

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_CNST_NTEL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_CNST_NTEL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	STRT_DTTM,
	END_DTTM,
	CNST_STTS,
	CNST_CHNL,
	CNST_VRSN_TYPE,	
	CNST_VRSN,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	STRT_DTTM,
	END_DTTM,
	CNST_STTS,
	CNST_CHNL,
	CNST_VRSN_TYPE,
	CNST_VRSN,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DWO_CCB_CS_CNST_NTEL
WHERE FILE_DATE = '${DATE_DATE}'::date ;