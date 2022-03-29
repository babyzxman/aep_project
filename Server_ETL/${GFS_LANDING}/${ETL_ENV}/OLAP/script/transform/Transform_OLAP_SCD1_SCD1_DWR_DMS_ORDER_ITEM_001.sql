/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_ORDER_ITEM.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction order item.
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
#  1.0       Nattawut K.        24-07-2020        Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_ORDER_ITEM
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_ORDER_ITEM
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
ORDER_ITEM_ID
,ORDER_SL_NO
,PRODUCT_CODE
,UNIT_PRICE
,AVAILABLE_QTY
,SUGGESTED_QTY
,ORDER_QTY
,DISCOUNT
,ORDER_NO
,FULFILLED_QTY
,DELIVERY_ADDRESS
,INVOICE_NO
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
SELECT OI.ORDER_ITEM_ID AS ORDER_ITEM_ID
    ,OI.ORDER_SL_NO AS ORDER_SL_NO
    ,OI.PRODUCT_CODE AS PRODUCT_CODE
    ,OI.UNIT_PRICE AS UNIT_PRICE
    ,OI.AVAILABLE_QTY AS AVAILABLE_QTY
    ,OI.SUGGESTED_QTY AS SUGGESTED_QTY
    ,OI.ORDER_QTY AS ORDER_QTY
    ,OI.DISCOUNT AS DISCOUNT
    ,OI.ORDER_NO AS ORDER_NO
    ,OI.FULFILLED_QTY AS FULFILLED_QTY
    ,OI.DELIVERY_ADDRESS AS DELIVERY_ADDRESS
    ,OI.INVOICE_NO AS INVOICE_NO
    ,OI.CREATED_BY AS CREATED_BY
    ,OI.CREATED_DATE AS CREATED_DATE
    ,OI.MODIFIED_BY AS MODIFIED_BY
    ,OI.MODIFIED_DATE AS MODIFIED_DATE
    ,OI.FILE_NAME AS FILE_NAME
    ,OI.FILE_DATE AS FILE_DATE
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    --,${EXECUTION_ID} AS EXECUTION_ID
    --,'TEST' AS PROCESS_NAME
    --,NULL AS DW_LAST_UPDATE_TIME

FROM ${DB_ODS}.DWO_DMS_ORDER_ITEM AS OI
WHERE FILE_DATE = '${DATE_DATE}'::date ;
