/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_SALE_INFO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_SALE_INFO
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           29-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTT.MAST_DMS_SALE_INFO_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SALE_ID
,SALE_CD
,SALE_NM
,SALE_STAT
,EMP_CD
,ROLE_CD
,ROLE_NM
,START_DT
,LAST_DT
,ROLE_GRP_CD
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,FILE_ID
,PROCESS_NAME
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS
,BUSINESS_DATE
)
SELECT SALE_IN.SALE_ID AS SALE_ID
,SALE_IN.SALE_CODE AS SALE_CD
,SALE_IN.SALE_NAME AS SALE_NM
,SALE_IN.SALE_STATUS AS SALE_STAT
,SALE_IN.EMP_CODE AS EMP_CD
,SALE_IN.ROLE_CODE AS ROLE_CD
,SALE_IN.ROLE_NAME AS ROLE_NM
,SALE_IN.START_DATE AS START_DT
,SALE_IN.LAST_DATE AS LAST_DT
,SALE_IN.ROLE_GROUP_CODE AS ROLE_GRP_CD
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_DATE
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_DATE
,'0' AS RECORD_DELETED_FLAG
,'0' AS CTL_ID
,'0' AS FILE_ID
,'DMS_MAST_DMS_SALE_INFO' AS PROCESS_NAME
,null AS PROCESS_ID
,'DMS_MAST_DMS_SALE_INFO' AS UPDATE_PROCESS_NAME
,null AS UPDATE_PROCESS_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_TS
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_TS
,'${DATE_DATE}'::DATE  AS BUSINESS_DATE

FROM ${DB_COMMON}.DMS_D_SALE_INFO SALE_IN;