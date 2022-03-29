/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_DAIL_DMS_SELL_OUT_DISCOVERY_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTA.DAIL_DMS_SELL_OUT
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

CREATE LOCAL TEMPORARY table VOL_DAIL_DMS_SELL_OUT_01 ON COMMIT PRESERVE ROWS AS
    SELECT CAST(SELLOUT.DOCUMENT_DTTM AS DATE) AS  SELL_OUT_DT
        ,SELLOUT.PARTNER_CODE  AS  PRTNR_ID
        ,SELLOUT.PRODUCT_CODE  AS  PROD_SKU_ID
        ,SELLOUT.UNIT_AMOUNT  AS  UNIT_PRICE
        ,0  AS  PROMO_PRICE
        ,SELLOUT.SALE_AMOUNT
        ,SELLOUT.TRANSACTION_TYPE
        ,COUNT(DISTINCT DOCUMENT_NUMBER) AS NO_OF_TXN
        ,SUM(DISCOUNT_AMOUNT_LINE) AS  DISCOUNT_AMOUNT

    FROM ${DB_ODS}.DWO_DCVRY_SELL_OUT SELLOUT
    WHERE FILE_DATE = '${DATE_DATE}'::DATE
    GROUP BY 1,2,3,4,5,6,7,DOCUMENT_NUMBER,IMEI_NUMBER,DOCUMENT_DTTM
    LIMIT 1 OVER (PARTITION BY SELLOUT.DOCUMENT_NUMBER, COALESCE(SELLOUT.IMEI_NUMBER,'A'),PRODUCT_CODE ORDER BY SELLOUT.DOCUMENT_DTTM DESC );
	

DELETE FROM ${DB_AGG}.DAIL_DMS_SELL_OUT
WHERE SELL_OUT_DT = '${DATE_DATE}'::DATE
AND PROCESS_NAME = 'DMS_DAIL_DMS_SELL_OUT_DISCOVERY';
    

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
SELECT SELL_OUT_DT
    ,PRTNR_ID
    ,PROD_SKU_ID
    ,UNIT_PRICE
    ,PROMO_PRICE
    ,SUM(CASE WHEN TRANSACTION_TYPE = 'SR' THEN NO_OF_TXN * -1 ELSE NO_OF_TXN END) AS NO_OF_TXN
    ,SUM(CASE WHEN TRANSACTION_TYPE = 'SR' THEN (UNIT_PRICE - DISCOUNT_AMOUNT) * NO_OF_TXN * -1  
         ELSE (UNIT_PRICE - DISCOUNT_AMOUNT) * NO_OF_TXN 
    	 END) AS TOT_TXN_AMT  
    ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_DATE
    ,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_DATE
    ,'0' AS RECORD_DELETED_FLAG
    ,'0' AS CTL_ID
    ,'0' AS FILE_ID
    ,null AS PROCESS_ID
    ,'DMS_DAIL_DMS_SELL_OUT_DISCOVERY' AS UPDATE_PROCESS_NAME
    ,null AS UPDATE_PROCESS_ID
    ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS START_TS
    ,'9999-12-31 23:59:59'::TIMESTAMP(0) AS END_TS
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM VOL_DAIL_DMS_SELL_OUT_01
GROUP BY 1,2,3,4,5,8,9,10,11,12,13,14,15,16,17,18;


