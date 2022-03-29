/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_A_INVENTORY_SELLIN_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_A_INVENTORY_SELLIN_DAILY
#  Team            :  BI
#  Developer       :  Kanokwan R.	
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL SCRIPT TO LOAD T3 
#  Target Table    :  DTPVTC.DMS_A_INVENTORY_SELLIN_DAILY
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
#  1.0		Kanokwan R.	           04-08-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


/* -------------------------------------------------------------
 --Create temp table => DMS_A_INVENTORY_SELLIN_DAILY_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DMS_A_INVENTORY_SELLIN_DAILY_TEMP ON COMMIT PRESERVE ROWS AS 
SELECT '${DATE_DATE}'::DATE AS DAY_ID
    ,INV.INVENTORY_SL_NO AS INVENTORY_SL_NO
    ,INV.SECONDARY_ORDER AS SECONDARY_ORDER
    ,INV.INVOICE_NO AS INVOICE_NO
    ,INV.MSISDN AS MSISDN
    ,INV.SOLD_TO_ID AS PARTNER_ID
    ,PRTNR.PARTNER_CODE AS PARTNER_CODE
    ,PRTNR.PARTNER_NAME AS PARTNER_NAME
    ,INV.PRODUCT_CODE AS PROD_SKU_CD
    ,PROD.PROD_SKU_NM AS PROD_SKU_NM
    ,PROD.PROD_TYPE_NM AS PROD_TYPE_NM
    ,PROD.PROD_GRP_NM AS PROD_GRP_NM
    ,PROD.PROD_GRP_TYPE AS PROD_GRP_TYPE
    ,INV.CREATED_DATE AS CREATED_DATE
    ,INV.MODIFIED_DATE AS MODIFIED_DATE

FROM ${DB_BASE}.DWR_DMS_INVENTORY INV

LEFT JOIN ${DB_COMMON}.DMS_D_MASTER_PRODUCT PROD
ON INV.PRODUCT_CODE = PROD.PROD_SKU_CD

LEFT JOIN ${DB_BASE}.DWR_DMS_PARTNER_PROFILE PRTNR
ON INV.SOLD_TO_ID = PRTNR.PARTNER_ID

WHERE INV.ACTIVATED_DATE IS NOT NULL 
AND  INV.INV_STATUS <> 'ACTIVTD' 
AND INV.SOLD_TO_ID is not null
;
/*
SELECT DAY_ID,COUNT(*)
FROM DMS_A_INVENTORY_SELLIN_DAILY_TEMP
GROUP BY 1;
*/

/* -------------------------------------------------------------
 --Insert TO => DMS_A_INVENTORY_SELLIN_DAILY
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
( 
DAY_ID
,INVENTORY_SL_NO
,SECONDARY_ORDER
,INVOICE_NO
,MSISDN
,PARTNER_ID
,PARTNER_CODE
,PARTNER_NAME
,PROD_SKU_CD
,PROD_SKU_NM
,PROD_TYPE_NM
,PROD_GRP_NM
,PROD_GRP_TYPE
,CREATED_DATE
,MODIFIED_DATE
,BUSINESS_DATE

)
SELECT 
DAY_ID
,INVENTORY_SL_NO
,SECONDARY_ORDER
,INVOICE_NO
,MSISDN
,PARTNER_ID
,PARTNER_CODE
,PARTNER_NAME
,PROD_SKU_CD
,PROD_SKU_NM
,PROD_TYPE_NM
,PROD_GRP_NM
,PROD_GRP_TYPE
,CREATED_DATE
,MODIFIED_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DMS_A_INVENTORY_SELLIN_DAILY_TEMP ;