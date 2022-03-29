/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_PARTNER_SALES_MAPPING.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner sale mapping.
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
#  1.0		Krailas S.	           18-08-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_PARTNER_SALES_MAPPING_T1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_PARTNER_SALES_MAPPING_T1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PARTNER_SALES_MAPPING_ID
,PARTNER_ID
,SALES_TYPE
,SALES_ID
,CREATED_BY
,CREATED_DATE
,MODIFIED_BY
,MODIFIED_DATE
,FILE_NAME 
,FILE_DATE
,BUSINESS_DATE
--,EXECUTION_ID
--,PROCESS_NAME
--,DW_LAST_UPDATE_TIME
)
SELECT 
SM.PARTNER_SALES_MAPPING_ID AS  PARTNER_SALES_MAPPING_ID
,SM.PARTNER_ID AS  PARTNER_ID
,SM.SALES_TYPE AS  SALES_TYPE
,SM.SALES_ID AS  SALES_ID
,SM.CREATED_BY AS  CREATED_BY
,SM.CREATED_DATE AS  CREATED_DATE
,SM.MODIFIED_BY AS  MODIFIED_BY
,SM.MODIFIED_DATE AS  MODIFIED_DATE
,SM.FILE_NAME  AS  FILE_NAME 
,SM.FILE_DATE AS  FILE_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS  EXECUTION_ID
--,NULL AS PROCESS_NAME
--,NULL AS DW_LAST_UPDATE_TIME

FROM ${DB_ODS}.DIM_DMS_PARTNER_SALES_MAPPING AS SM
WHERE FILE_DATE = '${DATE_DATE}'::date;
