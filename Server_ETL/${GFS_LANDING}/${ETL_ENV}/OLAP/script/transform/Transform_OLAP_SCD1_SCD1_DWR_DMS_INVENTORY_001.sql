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
#  1.1  Kanokwan R.           27-08-2021    MODIFY SCRIPT USE DATA FROM DTPVTO.DWO_DMS_MOVEMENT_FOR_SALES ONLY  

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
	,BUSINESS_DATE

)
SELECT 
	-- CAST(SALES.SERIALNUMBER * 100 AS INTEGER)	AS INVENTORY_SL_NO
        CASE WHEN LENGTH(SALES.SERIALNUMBER) = 20 THEN CAST(SUBSTR(SALES.SERIALNUMBER,5,16) AS INTEGER)
		ELSE CAST(SALES.SERIALNUMBER * 100 AS DECIMAL(38,0)) END	AS INVENTORY_SL_NO
	,SALES.DTR_ID 			AS PARTNER_ID
	,SALES.RTR_ID 			AS SOLD_TO_ID
	,SALES.SUB_SHOP_ID 		AS STOCK_TRF_ID
	,SALES.PRODUCTCODE 		AS PRODUCT_CODE
	,SALES.SERIALNUMBER 			AS ITEM_NO
	,SALES.MSISDN				AS MSISDN
	,CAST(NULL AS VARCHAR(50)) 		AS PACKING_LIST_NO
	,CAST(NULL AS VARCHAR(50))  		AS SECONDARY_ORDER
	,SALES.INVOICENUMBER 			AS INVOICE_NO
	,SALES.INV_STATUS			
	,CAST(NULL AS VARCHAR(32)) 		AS ACTIVATED_BY
	,CAST(CAST(SALES.ACTIVATED_DTTM AS TIMESTAMP) AS DATE) 	AS ACTIVATED_DATE
	,CAST(NULL AS DATE) 			AS WARRANTY_PERIOD
	,CAST(NULL AS DATE) 			AS EXPIRY_DATE
	,CAST(NULL AS VARCHAR(50)) 		AS CLASSIFICATON_REASON
	,CAST(NULL AS VARCHAR(50)) 		AS IMEI_NO
	,CAST(NULL AS CHAR(1)) 			AS MNP_FLAG
	,CAST(NULL AS INTEGER) 			AS MNP_NUMBER
	,CAST(NULL AS VARCHAR(50)) 		AS LOC_CODE
	,CAST(NULL AS CHAR(1)) 			AS RETURNED
	,CAST(NULL AS DECIMAL(38,0)) 		AS  MASTER_CARTON_CODE
	,CAST(NULL AS VARCHAR(50)) 		AS PRODUCT_CATEGORY
	,CAST(NULL AS VARCHAR(200)) 		AS PRODUCT_NAME
	,CAST(NULL AS DECIMAL(38,0)) 		AS ALCTD_PARTNER_ID
	,CAST(NULL AS INTEGER) 			AS PARTNER_TYPE_ID
	,CAST(NULL AS INTEGER) 			AS LOC_ID
	,CAST(NULL AS CHAR(1)) 			AS SYNC_HDD
	,CAST(NULL AS VARCHAR(31)) 		AS CREATED_BY
	,CAST(SALES.CREATEDTTM AS TIMESTAMP) 	AS CREATED_DATE
	,CAST(NULL AS VARCHAR(32)) 		AS MODIFIED_BY
	,CAST(SALES.MODIFYDTTM AS TIMESTAMP) 	AS MODIFIED_DATE
	,CAST(NULL AS CHAR(1)) 			AS UPDATE_FLAG
	,SALES.FILE_NAME 			AS FILE_NAME
	,SALES.FILE_DATE 			AS FILE_DATE
	,'${DATE_DATE}'::DATE 			AS BUSINESS_DATE
	
FROM ${DB_ODS}.DWO_DMS_MOVEMENT_FOR_SALES  SALES
WHERE SALES.FILE_DATE = '${DATE_DATE}'::date ;