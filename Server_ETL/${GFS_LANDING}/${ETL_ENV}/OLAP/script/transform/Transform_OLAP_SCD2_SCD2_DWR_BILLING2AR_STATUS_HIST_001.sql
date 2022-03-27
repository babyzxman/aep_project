/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_DWR_BILLING2AR_STATUS_HIST_001.sql 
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
#  1.0       Sasipin S.	           28-08-2020	   Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
       BILL_CYCLE_ID
      ,STATUS
      ,COMP_CD
      ,FILE_NAME
      ,FILE_DATE
      ,EXECUTION_ID
      ,RCRD_STRT_DT
)
SELECT BILL_CYCLE_ID
      ,STATUS
      ,COMP_CD
      ,FILE_NAME
      ,FILE_DATE
      ,${EXECUTION_ID} AS EXECUTION_ID
      ,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DIM_CBS_AR_LOG_BILLING2AR_STATUS
WHERE FILE_DATE = DATE'${NEXT_DATE_DATE}' ;

