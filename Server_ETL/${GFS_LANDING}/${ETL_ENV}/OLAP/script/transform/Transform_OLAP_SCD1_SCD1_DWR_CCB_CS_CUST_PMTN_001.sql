/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_CS_CUST_PMTN.sql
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
 --TRUNCATE => DWR_CCB_CS_CUST_PMTN_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_CUST_PMTN_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SEQN,
	CUST_NUMB,
	CUST_PMTN_CODE,
	PMTN_STRT_DATE,
	STRT_DATE,
	END_DATE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	PACK_CODE,
	STRT_DTTM,
	END_DTTM,
	SWOF_DTTM,
	PROV_STRT_DTTM,
	INIT_END_DTTM,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	SEQN,
	CUST_NUMB,
	CUST_PMTN_CODE,
	PMTN_STRT_DATE,
	STRT_DATE,
	END_DATE,
	CRTD_DTTM,
	CRTD_BY,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	PACK_CODE,
	STRT_DTTM,
	END_DTTM,
	SWOF_DTTM,
	PROV_STRT_DTTM,
	INIT_END_DTTM,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_CS_CUST_PMTN 
 WHERE FILE_DATE = '${DATE_DATE}'::date;

