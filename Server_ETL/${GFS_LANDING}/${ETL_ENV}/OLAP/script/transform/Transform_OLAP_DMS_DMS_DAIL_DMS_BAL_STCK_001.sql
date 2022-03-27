/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_DAIL_DMS_BAL_STCK_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DAIL_DMS_BAL_STCK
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
DELETE FROM ${DB_AGG}.DAIL_DMS_BAL_STCK
WHERE BAL_STCK_DT = '${DATE_DATE}'::DATE
AND PROCESS_NAME = 'DMS_DAIL_DMS_BAL_STCK';

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.DAIL_DMS_BAL_STCK
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (BAL_STCK_DT
,PRTNR_ID
,PROD_SKU_ID
,UNIT_PRICE
,TOT_INV_VOL
,TOT_INV_AMT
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
SELECT BAL_STCK.BALANCE_STOCK_DT AS BAL_STCK_DT
,BAL_STCK.PARTNER_CODE AS PRTNR_ID
,BAL_STCK.PROD_SKU_CD AS PROD_SKU_ID
,BAL_STCK.UNIT_PRICE AS UNIT_PRICE
,BAL_STCK.TOT_INV_VOL AS TOT_INV_VOL
,BAL_STCK.TOT_INV_AMT AS TOT_INV_AMT
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_DATE
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_DATE
,'0' AS RECORD_DELETED_FLAG
,'0' AS CTL_ID
,'0' AS FILE_ID
,null AS PROCESS_ID
,null AS UPDATE_PROCESS_NAME
,null AS UPDATE_PROCESS_ID
,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_TS
,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_TS
,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.DMS_A_BALANCE_STOCK_DAILY BAL_STCK
WHERE BALANCE_STOCK_DT = '${DATE_DATE}'::DATE ;