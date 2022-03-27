/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_MAST_DMS_PROD_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MAST_DMS_PROD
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
 --Insert/Update => DTPVTC.MAST_DMS_PROD
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
PROD_SKU_ID
,PROD_SKU_CD
,PROD_SKU_NM
,PROD_TYPE_CD
,PROD_TYPE_NM
,PROD_TYPE_PART_GRP
,PROD_TYPE_SIM_CODE
,PROD_CD
,PROD_NM
,PROD_GRP_CD
,PROD_GRP_NM
,PROD_GRP_TYPE
,BUSINESS_DATE
)
SELECT MAS_PROD.PROD_SKU_ID AS PROD_SKU_ID
,MAS_PROD.PROD_SKU_CD AS PROD_SKU_CD
,MAS_PROD.PROD_SKU_NM AS PROD_SKU_NM
,MAS_PROD.PROD_TYPE_CD AS PROD_TYPE_CD
,MAS_PROD.PROD_TYPE_NM AS PROD_TYPE_NM
,MAS_PROD.PROD_TYPE_PART_GRP AS PROD_TYPE_PART_GRP
,MAS_PROD.PROD_TYPE_SIM_CODE AS PROD_TYPE_SIM_CODE
,MAS_PROD.PROD_CD AS PROD_CD
,MAS_PROD.PROD_NM AS PROD_NM
,MAS_PROD.PROD_GRP_CD AS PROD_GRP_CD
,MAS_PROD.PROD_GRP_NM AS PROD_GRP_NM
,MAS_PROD.PROD_GRP_TYPE AS PROD_GRP_TYPE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM ${DB_COMMON}.DMS_D_MASTER_PRODUCT MAS_PROD;
