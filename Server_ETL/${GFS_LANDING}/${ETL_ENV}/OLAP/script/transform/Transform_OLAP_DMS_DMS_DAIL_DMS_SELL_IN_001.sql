/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_DAIL_DMS_SELL_IN_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DAIL_DMS_SELL_IN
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
DELETE FROM ${DB_AGG}.DAIL_DMS_SELL_IN
WHERE SELL_IN_DT >= '${DATE_DATE}'::DATE - 60
AND PROCESS_NAME = 'DMS_DAIL_DMS_SELL_IN';

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.DAIL_DMS_SELL_IN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
 SELL_IN_DT,
 PRTNR_ID,
 PROD_SKU_ID,
 ORD_ID,
 ORD_TYPE_NM,
 DIRECT_LOCATION_ID,
 UNIT_PRICE,
 DISCOUNT,
 DISCOUNT_AMT,
 NO_OF_TXN,
 TOT_TXN_AMT,
 FROM_PRTNR_ID,
 FROM_PRTNR_TYPE,
 EDW_PRTNR_ID,
 EDW_PROD_SKU_ID,
 EDW_FROM_PRTNR_ID,
 REC_START_DT,
 REC_END_DT,
 REC_DELETED_FLAG,
 CTL_ID,
 INS_PROC_NAME,
 INS_TXF_BATCHID,
 UPD_PROC_NAME,
 UPD_TXF_BATCHID,
 BUSINESS_DATE
)
SELECT SELL_IN.SELL_IN_DT AS SELL_IN_DT
,CASE WHEN ORD_TYPE_NM = 'Sales Return' THEN SELL_IN.FROM_PARTNER_CODE ELSE SELL_IN.PARTNER_CODE END AS PRTNR_ID
,SELL_IN.PROD_SKU_ID AS PROD_SKU_ID
,SELL_IN.ORD_ID AS ORD_ID
,SELL_IN.ORD_TYPE_NM AS ORD_TYPE_NM
,SELL_IN.DIRECT_LOCATION_ID AS DIRECT_LOCATION_ID
,SELL_IN.UNIT_PRICE AS UNIT_PRICE
,SELL_IN.DISCOUNT AS DISCOUNT
,null AS DISCOUNT_AMT
,SELL_IN.NO_OF_TXN AS NO_OF_TXN
,SELL_IN.TOT_TXN_AMT AS TOT_TXN_AMT
,SELL_IN.FROM_PRTNR_ID AS FROM_PRTNR_ID
,SELL_IN.FROM_PRTNR_TYPE AS FROM_PRTNR_TYPE
,NULL AS EDW_PRTNR_ID
,NULL AS EDW_PROD_SKU_ID
,NULL AS EDW_FROM_PRTNR_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS REC_END_DT
,0 AS REC_DELETED_FLAG
,0 AS CTL_ID
,NULL AS INS_PROC_NAME
,NULL AS INS_TXF_BATCHID
,NULL AS UPD_PROC_NAME
,NULL AS UPD_TXF_BATCHID
,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM DTPVTC.DMS_A_ORDER_SELLIN_DAILY SELL_IN
WHERE SELL_IN_DT >= '${DATE_DATE}'::DATE - 60;