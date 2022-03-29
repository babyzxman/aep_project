/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_PARTNER_PRODUCTS_LICENSES.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction PARTNER_PRODUCTS_LICENSES.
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
#  1.0		Nattawut K.	           28-07-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_PARTNER_PRODUCTS_LICENSES
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_PARTNER_PRODUCTS_LICENSES
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
PARTNER_ID
,PRODUCT_CLASS_ID
,STATUS
,PARTNER_PRODUCTS_LICENSE_ID
,PARTNER_CODE
,SERVING_PARTNER_CODE
,ACTIVE_DATE
,INACTIVE_DATE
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
SELECT PL.PARTNER_ID AS  PARTNER_ID
    ,PL.PRODUCT_CLASS_ID AS  PRODUCT_CLASS_ID
    ,PL.STATUS AS  STATUS
    ,PL.PARTNER_PRODUCTS_LICENSE_ID AS  PARTNER_PRODUCTS_LICENSE_ID
    ,PL.PARTNER_CODE AS  PARTNER_CODE
    ,PL.SERVING_PARTNER_CODE AS  SERVING_PARTNER_CODE
    ,PL.ACTIVE_DATE AS  ACTIVE_DATE
    ,PL.INACTIVE_DATE AS  INACTIVE_DATE
    ,PL.CREATED_BY AS  CREATED_BY
    ,PL.CREATED_DATE AS  CREATED_DATE
    ,PL.MODIFIED_BY AS  MODIFIED_BY
    ,PL.MODIFIED_DATE AS  MODIFIED_DATE
    ,PL.FILE_NAME AS FILE_NAME
    ,PL.FILE_DATE AS FILE_DATE
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    --,${EXECUTION_ID} AS EXECUTION_ID
    --,'TEST' AS PROCESS_NAME
    --,NULL AS DW_LAST_UPDATE_TIME

FROM ${DB_ODS}.DIM_DMS_PARTNER_PRODUCTS_LICENSES AS PL
WHERE FILE_DATE = '${DATE_DATE}'::date ;
