/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_CS_SBSP_PCN.sql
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
 --TRUNCATE => DWR_CCB_CS_SBSP_PCN_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_SBSP_PCN_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	SPND_RESN_CODE,
	CRTD_DTTM,
	CRTD_BY,
	USSP_DTTM,
	USSP_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	SEQN,
	CUST_NUMB,
	SUBR_NUMB,
	SPND_RESN_CODE,
	CRTD_DTTM,
	CRTD_BY,
	USSP_DTTM,
	USSP_BY,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_CCB_CS_SBSP_PCN 
WHERE FILE_DATE = '${DATE_DATE}'::date ;
