/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_RD_TELP.sql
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
 --TRUNCATE => DWR_CCB_RD_TELP_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_RD_TELP_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	TELP_NUMB,
	BLPD_CODE,
	IMSI_GRUP,
	AREA_CODE,
	ALLC_TYPE,
	BRNC_CODE,
	DEAL_NUMB,
	GOLD_TYPE,
	SPCL_TYPE,
	LIVE_FLAG,
	RESV_FLAG,
	CARD_NUMB,
	TELP_TYPE,
	SWOF_DATE,
	LOAD_INDC,
	USED_FLAG,
	ASGN_RESN_CODE,
	RETN_FLAG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	DTAC_FLAG,
	ALLW_RUSE,
	COMP_CODE,
	NETW_TYPE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	TELP_NUMB,
	BLPD_CODE,
	IMSI_GRUP,
	AREA_CODE,
	ALLC_TYPE,
	BRNC_CODE,
	DEAL_NUMB,
	GOLD_TYPE,
	SPCL_TYPE,
	LIVE_FLAG,
	RESV_FLAG,
	CARD_NUMB,
	TELP_TYPE,
	SWOF_DATE,
	LOAD_INDC,
	USED_FLAG,
	ASGN_RESN_CODE,
	RETN_FLAG,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	DTAC_FLAG,
	ALLW_RUSE,
	COMP_CODE,
	NETW_TYPE,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_RD_TELP 
WHERE FILE_DATE = '${DATE_DATE}'::date ;
