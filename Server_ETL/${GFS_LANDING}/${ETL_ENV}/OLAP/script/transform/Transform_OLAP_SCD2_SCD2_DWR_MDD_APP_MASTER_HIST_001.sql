/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_MDD_APP_MASTER_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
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
#  1.0       SASIPIN S.         2020-11-16      Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	APP_ID,
	APP_NAME,
	PARTNER_ID,
	PARTNER_NAME,
   	FILE_DATE,
    FILE_NAME,
    RCRD_STRT_DT
)
SELECT
   	APP_ID,
	APP_NAME,
	PARTNER_ID,
	PARTNER_NAME,
	FILE_DATE,
    FILE_NAME,
   	'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_MDD_APP_MASTER
WHERE FILE_DATE = DATE'${DATE_DATE}'
LIMIT 1 OVER(PARTITION BY APP_ID,
	APP_NAME,
	PARTNER_ID,
	PARTNER_NAME ORDER BY load_date DESC);
