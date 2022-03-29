/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_DIRECT_CHNL_ADDR_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_DIRECT_CHNL_ADDR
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
 --Insert/Update => DTPVTC.MAST_DMS_DIRECT_CHNL_ADDR
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT LOGI_ADD.LOGICAL_ID AS DIRECT_LOCATION_ID
,LOGI_ADD.LOGICAL_CODE AS DIRECT_CHNL_CD
,LOGI_ADD.LOGICAL_NAME AS DIRECT_CHNL_NM
,LOGI_ADD.LOGICAL_TYPE_CODE AS DIRECT_CHNL_TYPE_CD
,LOGI_ADD.LOGICAL_TYPE_NAME AS DIRECT_CHNL_TYPE_NM
,LOGI_ADD.LOGICAL_TAMBON_CODE AS TAMBON_CD
,LOGI_ADD.LOGICAL_TAMBON_NAME AS TAMBON_NM
,LOGI_ADD.LOGICAL_AMPHUR_CODE AS AMPHUR_CD
,LOGI_ADD.LOGICAL_AMPHUR_NAME AS AMPHUR_NM
,LOGI_ADD.LOGICAL_PROVINCE_CODE AS PROVINCE_CD
,LOGI_ADD.LOGICAL_PROVINCE_NAME AS PROVINCE_NM
,null AS POSTCODE
,LOGI_ADD.LOGICAL_ZONE_CODE AS ZONE_CD
,LOGI_ADD.LOGICAL_ZONE_NAME AS ZONE_NM
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DTPVTC.DMS_D_LOGICAL_ADDRESS LOGI_ADD)
