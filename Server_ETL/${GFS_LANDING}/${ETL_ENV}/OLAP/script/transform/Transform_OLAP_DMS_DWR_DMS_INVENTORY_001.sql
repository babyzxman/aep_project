/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_INVENTORY.sql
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
#  1.0  Krailas s.            18-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_INVENTORY
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_INVENTORY
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
INVENTORY_SL_NO
,PARTNER_ID
,SOLD_TO_ID
,STOCK_TRF_ID
,PRODUCT_CODE
,ITEM_NO
,MSISDN
,PACKING_LIST_NO
,SECONDARY_ORDER
,INVOICE_NO
,INV_STATUS
,ACTIVATED_BY
,ACTIVATED_DATE
,WARRANTY_PERIOD
,EXPIRY_DATE
,CLASSIFICATON_REASON
,IMEI_NO
,MNP_FLAG
,MNP_NUMBER
,LOC_CODE
,RETURNED
,MASTER_CARTON_CODE
,PRODUCT_CATEGORY
,PRODUCT_NAME
,ALCTD_PARTNER_ID
,PARTNER_TYPE_ID
,LOC_ID
,SYNC_HDD
,CREATED_BY
,CREATED_DATE
,MODIFIED_BY
,MODIFIED_DATE
,UPDATE_FLAG
,FILE_NAME
,FILE_DATE


)
SELECT INV.INVENTORY_SL_NO AS INVENTORY_SL_NO
 ,INV.PARTNER_ID AS PARTNER_ID
 ,INV.SOLD_TO_ID AS SOLD_TO_ID
 ,INV.STOCK_TRF_ID AS STOCK_TRF_ID
 ,INV.PRODUCT_CODE AS   PRODUCT_CODE
 ,INV.ITEM_NO AS   ITEM_NO
 ,INV.MSISDN AS MSISDN
 ,INV.PACKING_LIST_NO AS   PACKING_LIST_NO
 ,INV.SECONDARY_ORDER AS   SECONDARY_ORDER
 ,INV.INVOICE_NO AS   INVOICE_NO
 ,INV.INV_STATUS AS  INV_STATUS
 ,INV.ACTIVATED_BY AS   ACTIVATED_BY
 ,INV.ACTIVATED_DATE AS      ACTIVATED_DATE
 ,INV.WARRANTY_PERIOD AS      WARRANTY_PERIOD
 ,INV.EXPIRY_DATE AS   EXPIRY_DATE
 ,INV.CLASSIFICATON_REASON AS  CLASSIFICATON_REASON
 ,INV.IMEI_NO AS   IMEI_NO
 ,INV.MNP_FLAG AS    MNP_FLAG
 ,INV.MNP_NUMBER AS   MNP_NUMBER
 ,INV.LOC_CODE AS   LOC_CODE
 ,INV.RETURNED AS    RETURNED
 ,INV.MASTER_CARTON_CODE AS MASTER_CARTON_CODE
 ,INV.PRODUCT_CATEGORY AS   PRODUCT_CATEGORY
 ,INV.PRODUCT_NAME AS  PRODUCT_NAME
 ,INV.ALCTD_PARTNER_ID AS ALCTD_PARTNER_ID
 ,INV.PARTNER_TYPE_ID AS   PARTNER_TYPE_ID
 ,INV.LOC_ID AS   LOC_ID
 ,INV.SYNC_HDD AS    SYNC_HDD
 ,INV.CREATED_BY AS   CREATED_BY
 ,INV.CREATED_DATE AS  CREATED_DATE
 ,INV.MODIFIED_BY AS   MODIFIED_BY
 ,INV.MODIFIED_DATE AS  MODIFIED_DATE
 ,INV.UPDATE_FLAG AS    UPDATE_FLAG
 ,INV.FILE_NAME AS FILE_NAME
 ,INV.FILE_DATE AS FILE_DATE


FROM ${DB_ODS}.DWO_DMS_INVENTORY  INV

WHERE INV.FILE_DATE = '${DATE_DATE}'::date ;


