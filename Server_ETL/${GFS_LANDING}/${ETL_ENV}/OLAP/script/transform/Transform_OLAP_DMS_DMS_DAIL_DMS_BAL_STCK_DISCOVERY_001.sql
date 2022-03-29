/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_DAIL_DMS_BAL_STCK_DISCOVERY_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTA.DAIL_DMS_BAL_STCK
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
#  1.0		Nattawut K.	           12-02-2021	   Initial Version
#
########################################################################
***********************************************************************/

CREATE LOCAL TEMPORARY table VOL_DAIL_DMS_BAL_STCK ON COMMIT PRESERVE ROWS AS
    SELECT '${DATE_DATE}'::DATE AS BAL_STCK_DT
           ,PARTNER_CODE AS PRTNR_ID
           ,PRODUCT_CODE AS PROD_SKU_ID
           ,COST_PER_UNIT AS UNIT_PRICE
           ,CAST(STOCK_AVAILABLE AS INTEGER) AS TOT_INV_VOL
           ,STOCK_AVAILABLE * COST_PER_UNIT AS TOT_INV_AMT
           
    FROM ${DB_ODS}.DWO_DCVRY_INVENTORYSTOCK
    WHERE FILE_DATE = '${DATE_DATE}'::DATE
    AND COST_PER_UNIT > 0
    AND STOCK_AVAILABLE > 0 ;
	
DELETE FROM ${DB_AGG}.DAIL_DMS_BAL_STCK
WHERE BAL_STCK_DT = '${DATE_DATE}'::DATE
AND PROCESS_NAME = 'DMS_DAIL_DMS_BAL_STCK_DISCOVERY';


--INSERT INTO READY TO TARGET


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
BAL_STCK_DT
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
SELECT BAL_STCK_DT
,PRTNR_ID
,PROD_SKU_ID
,UNIT_PRICE
,TOT_INV_VOL
,TOT_INV_AMT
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
FROM VOL_DAIL_DMS_BAL_STCK ;