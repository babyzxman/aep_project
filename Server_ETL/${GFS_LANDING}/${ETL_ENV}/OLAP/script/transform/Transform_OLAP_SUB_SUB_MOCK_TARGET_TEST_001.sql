/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_MOCK_SOURCE_TEST_001.sql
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
#  1.0  Krailas s.            22-12-2020    Initial Version

########################################################################
***********************************************************************/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
DATE,
TRAN_TYPE,
SULR_TRAN ,
ID
)
SELECT
SST.DATE,
SST.TRAN_TYPE,
CASE WHEN SST.TRAN_TYPE = 'A' THEN 'START'
	when SST.TRAN_TYPE = 'B' THEN 'LAST' end as SULR_TRAN ,
SST.ID
FROM DTPVTC.MOCK_SOURCE_TEST SST
WHERE DATE = '${DATE_DATE}'::date ;