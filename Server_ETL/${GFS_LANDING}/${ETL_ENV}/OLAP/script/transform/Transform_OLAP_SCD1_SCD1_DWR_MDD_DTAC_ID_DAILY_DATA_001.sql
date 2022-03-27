/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_MDD_DTAC_ID_DAILY_DATA.sql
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
#  1.0          Maytavee J.                2021-08-06      Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_MDD_DTAC_APP_ACCESSLOG_SCD1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_MDD_DTAC_APP_ACCESSLOG_SCD1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	TIMESTAMP,
	DTACID,
	CUST_NUMB,
	SUBR_NUMB,
	SUBSCRIBERSTATUS,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE
)
SELECT 
	TO_TIMESTAMP(Timestamp,'YYYYMMDDHH24MISSUS') AS TIMESTAMP,
	DTACID,
	CUST_NUMB,
	SUBR_NUMB,
--	${DB_BASE}.secureprotect('AlphaNumeric',SUBR_NUMB),
	SUBSCRIBERSTATUS,
	SBSCRPN_ID,
	FILE_NAME,
	FILE_DATE
FROM ${DB_ODS}.DWO_MDD_DTAC_ID_DAILY_DATA 
WHERE FILE_DATE = '${DATE_DATE}'::date ;
--LIMIT 1 OVER(PARTITION BY SBSCRPN_ID ORDER BY TIMESTAMP DESC) ;
