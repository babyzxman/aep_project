/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_LOGICAL_ADDR_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_LOGICAL_ADDR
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
 --Insert/Update => DTPVTC.MAST_DMS_LOGICAL_ADDR
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
LOGICAL_ID
,LOGICAL_TYPE
,LOGICAL_TAMBON_CD
,LOGICAL_TAMBON_NM
,LOGICAL_AREA_CD
,LOGICAL_AREA_NM
,BUSINESS_DATE
)
SELECT LOGI_ADD.LOCATION_ID AS LOGICAL_ID
,LOGI_ADD.LOCATION_TYPE AS LOGICAL_TYPE
,LOGI_ADD.LOCATION_TAMBON_CODE AS LOGICAL_TAMBON_CD
,LOGI_ADD.LOCATION_TAMBON_NAME AS LOGICAL_TAMBON_NM
,LOGI_ADD.LOCATION_AREA_CODE AS LOGICAL_AREA_CD
,LOGI_ADD.LOCATION_AREA_NAME AS LOGICAL_AREA_NM
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DTPVTC.DMS_D_LOCATION_ADDRESS LOGI_ADD;
