/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_PRTNR_ADDR_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_PRTNR_ADDR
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
 --Insert/Update => DTPVTC.MAST_DMS_PRTNR_ADDR
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT PART_ADD.PARTNER_ID AS PRTNR_ID
,PART_ADD.ADDRESS_TYPE AS ADDR_TYPE
,PART_ADD.LOCATION_ID AS LOCATION_ID
,PART_ADD.TAMBON_CODE AS TAMBON_CD
,PART_ADD.TAMBON_NAME AS TAMBON_NM
,PART_ADD.AMPHUR_CODE AS AMPHUR_CD
,PART_ADD.AMPHUR_NAME AS AMPHUR_NM
,PART_ADD.PROVINCE_CODE AS PROVINCE_CD
,PART_ADD.PROVINCE_NAME AS PROVINCE_NM
,PART_ADD.POSTCODE AS POSTCODE
,PART_ADD.ZONE_CODE AS ZONE_CD
,PART_ADD.ZONE_NAME AS ZONE_NM
,PART_ADD.ADDRESS_LINE1 AS ADDR_LINE1
,PART_ADD.ADDRESS_LINE2 AS ADDR_LINE2
,PART_ADD.MALL_TYPE_CODE AS MALL_TYPE_CD
,PART_ADD.MALL_TYPE_NAME AS MALL_TYPE_NM
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DTPVTC.DMS_D_PARTNER_ADDRESS PART_ADD)
