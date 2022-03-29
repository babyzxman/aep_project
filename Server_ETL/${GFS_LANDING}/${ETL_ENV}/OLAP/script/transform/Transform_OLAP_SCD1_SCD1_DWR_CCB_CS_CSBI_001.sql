/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_CS_CSBI.sql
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
 --TRUNCATE => DWR_CCB_CS_CSBI_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_CCB_CS_CSBI_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	CUST_NUMB,
	BLDY,
	FREQ_CODE,
	NEXT_INVC_DATE,
	FUTR_INVC_DATE,
	LAST_INVC_DATE,
	DVRT_CODE,
	RECV_STMT_FLAG,
	CUST_INST_SHT1,
	CUST_INST_SHT2,
	CUST_INST_SHT3,
	CUST_INST_SHT4,
	CUST_INST_SHT5,
	CUST_INST_SHT6,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)
SELECT 
	CUST_NUMB,
	BLDY,
	FREQ_CODE,
	NEXT_INVC_DATE,
	FUTR_INVC_DATE,
	LAST_INVC_DATE,
	DVRT_CODE,
	RECV_STMT_FLAG,
	CUST_INST_SHT1,
	CUST_INST_SHT2,
	CUST_INST_SHT3,
	CUST_INST_SHT4,
	CUST_INST_SHT5,
	CUST_INST_SHT6,
	LAST_CHNG_DTTM,
	LAST_CHNG_BY,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
 FROM ${DB_ODS}.DWO_CCB_CS_CSBI 
WHERE FILE_DATE = '${DATE_DATE}'::date ;

