/*------------------------------------------------------------------------------
-- Script Name    : Export_DAIL_CSHCARD_NOT_ALLC.sql
-- Description    : export file to landing zone for XXX
-- Script Author  : Sunisa N.
-- Created Date   : 2018-04-27
-- 2020-09-08     : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header 
SELECT
    'RFLL_DT'         ,
    'INVENTORY_SL_NO' ,
    'PARTNER_ID'      ,
    'PRTNR_CD'        ,
    'PRTNR_NM'        ,
    'SOLD_TO_ID'      ,
    'STOCK_TRF_ID '   ,
    'PRODUCT_CODE'    ,
    'ITEM_NO'         ,
    'MSISDN'          ,
    'PACKING_LIST_NO' ,
    'SECONDARY_ORDER' ,
    'INVOICE_NO'      ,
    'INV_STATUS'      ,
    'VG_LOCN_STAT'    ,
    'USER_STAT'
;
--Data
SELECT 
    COALESCE(TO_CHAR(RFLL_DT),'')
   ,COALESCE(TO_CHAR(INVENTORY_SL_NO),'')
   ,COALESCE(to_char(PARTNER_ID,'FM999999999'),'')
   ,COALESCE(TO_CHAR(PRTNR_CD),'')
   ,COALESCE(TO_CHAR(PRTNR_NM),'')
   ,COALESCE(to_char(SOLD_TO_ID,'FM999999999'),'')
   ,COALESCE(to_char(STOCK_TRF_ID,'FM999999999'),'')
   ,COALESCE(TO_CHAR(PRODUCT_CODE),'')
   ,COALESCE(TO_CHAR(ITEM_NO),'')
   ,COALESCE(TO_CHAR(MSISDN),'')
   ,COALESCE(TO_CHAR(PACKING_LIST_NO),'')
   ,COALESCE(TO_CHAR(SECONDARY_ORDER),'')
   ,COALESCE(TO_CHAR(INVOICE_NO),'')
   ,COALESCE(TO_CHAR(INV_STATUS),'')
   ,COALESCE(TO_CHAR(VG_LOCN_STAT),'')
   ,COALESCE(TO_CHAR(USER_STAT),'')
FROM ${TGTVDB}.DAIL_CSHCARD_NOT_ALLC
WHERE /*COALESCE(INV_STATUS,'')    NOT IN ( 'PENDNG_GRN')
AND*/ COALESCE(VG_LOCN_STAT,'')    NOT IN ( 'U','EXS-UD-WH')
AND RFLL_DT BETWEEN DATE'${BUSINESSDATE}' - INTERVAL '1' DAY AND DATE'${BUSINESSDATE}'
AND(INV_STATUS IS NULL  OR VG_LOCN_STAT IS NULL)
;



