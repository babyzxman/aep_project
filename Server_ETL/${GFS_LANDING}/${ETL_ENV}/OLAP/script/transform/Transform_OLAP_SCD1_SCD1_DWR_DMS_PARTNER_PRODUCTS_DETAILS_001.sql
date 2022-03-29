/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_PARTNER_PRODUCTS_DETAILS.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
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
#  1.0		Krailas S.      18-08-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_PARTNER_PRODUCTS_DETAILS_T1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_PARTNER_PRODUCTS_DETAILS_T1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PARTNER_ID
,SERVING_PARTNER_ID
,PRODUCT_CLASS_ID
,PRODUCT_CODE
,MIN_VALUE
,MAX_VALUE
,SAFETY_VALUE
,AVAILABLE_QUANTITY
,STATUS
,PARTNER_PRODUCT_ID
,MIN_DAYS
,MAX_DAYS
,SAFETY_DAYS
,INVENTORY
,PARTNER_TYPE_ID
,PARTNER_SUBTYPE_ID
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
PD.PARTNER_ID AS  PARTNER_ID
,PD.SERVING_PARTNER_ID AS  SERVING_PARTNER_ID
,PD.PRODUCT_CLASS_ID AS  PRODUCT_CLASS_ID
,PD.PRODUCT_CODE AS  PRODUCT_CODE
,PD.MIN_VALUE AS  MIN_VALUE
,PD.MAX_VALUE AS  MAX_VALUE
,PD.SAFETY_VALUE AS  SAFETY_VALUE
,PD.AVAILABLE_QUANTITY AS  AVAILABLE_QUANTITY
,PD.STATUS AS  STATUS
,PD.PARTNER_PRODUCT_ID AS  PARTNER_PRODUCT_ID
,PD.MIN_DAYS AS  MIN_DAYS
,PD.MAX_DAYS AS  MAX_DAYS
,PD.SAFETY_DAYS AS  SAFETY_DAYS
,PD.INVENTORY AS  INVENTORY
,PD.PARTNER_TYPE_ID AS  PARTNER_TYPE_ID
,PD.PARTNER_SUBTYPE_ID AS  PARTNER_SUBTYPE_ID
,PD.CREATED_BY AS  CREATED_BY
,PD.CREATED_DATE AS  CREATED_DATE
,PD.MODIFIED_BY AS  MODIFIED_BY
,PD.MODIFIED_DATE AS  MODIFIED_DATE
,PD.FILE_NAME AS FILE_NAME
,PD.FILE_DATE AS FILE_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS  EXECUTION_ID
--,NULL AS PROCESS_NAME --wait for config parameter in framework
--,NULL AS DW_LAST_UPDATE_TIME --wait for config parameter in framework

FROM ${DB_ODS}.DIM_DMS_PARTNER_PRODUCTS_DETAILS AS PD
WHERE FILE_DATE = '${DATE_DATE}'::date ;
