/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_BLOC_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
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
#  1.0          Puvadee I.                21-00-2020      Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_CCB_CS_SUBR_BLOC
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_SUBR_BLOC
----------------------------------------------------------------*/
INSERT
	INTO
	${DB_STAGE}.${RTG_TABLE_NAME}( SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	CHNL_CODE,
	SRVC_CATG,
	STRT_DTTM,
	END_DTTM,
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
	CHNL_CODE,
	SRVC_CATG,
	STRT_DTTM,
	END_DTTM,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	--,EXECUTION_ID AS EXECUTION_ID
	--,PROCESS_NAME AS PROCESS_NAME
	--,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME

FROM ${DB_ODS}.DIM_CCB_CS_SUBR_BLOC SUBR
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

