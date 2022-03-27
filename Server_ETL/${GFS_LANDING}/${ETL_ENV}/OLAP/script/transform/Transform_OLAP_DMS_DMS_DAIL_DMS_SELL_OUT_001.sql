/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_DAIL_DMS_SELL_OUT_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DAIL_DMS_SELL_OUT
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
DELETE FROM ${DB_AGG}.DAIL_DMS_SELL_OUT
WHERE SELL_OUT_DT >= '${DATE_DATE}'::DATE - 60
AND PROCESS_NAME = 'DMS_DAIL_DMS_SELL_OUT';

/* -------------------------------------------------------------
 --Insert/Update => DTPVTT.DAIL_DMS_SELL_OUT_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELL_OUT_DT
,PRTNR_ID
,PROD_SKU_ID
,UNIT_PRICE
,PROMO_PRICE
,NO_OF_TXN
,TOT_TXN_AMT
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,FILE_ID
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS
,BUSINESS_DATE
)
SELECT SELL_OUT.SELL_OUT_DT AS SELL_OUT_DT
,SELL_OUT.PARTNER_CODE AS PRTNR_ID
,SELL_OUT.PROD_SKU_CD AS PROD_SKU_ID
,COALESCE(SELL_OUT.UNIT_PRICE,0)AS UNIT_PRICE
,COALESCE(SELL_OUT.PROMO_PRICE,0)AS PROMO_PRICE 
,COALESCE(COUNT(SELL_OUT.PROD_SKU_CD),0)AS NO_OF_TXN 
,SUM(COALESCE(SELL_OUT.UNIT_PRICE,0))AS TOT_TXN_AMT
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_DATE
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_DATE
,'0' AS RECORD_DELETED_FLAG
,'0' AS CTL_ID
,'0' AS FILE_ID
,null AS PROCESS_ID
,'DMS_DAIL_DMS_SELL_OUT' AS UPDATE_PROCESS_NAME
,null AS UPDATE_PROCESS_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_TS
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_TS
,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.DMS_A_ORDER_SELLOUT_DAILY SELL_OUT
WHERE SELL_OUT_DT >= '${DATE_DATE}'::DATE - 60
group by 1,2,3,4,5,8,9,10,11,12,13,14,15,16,17,18;