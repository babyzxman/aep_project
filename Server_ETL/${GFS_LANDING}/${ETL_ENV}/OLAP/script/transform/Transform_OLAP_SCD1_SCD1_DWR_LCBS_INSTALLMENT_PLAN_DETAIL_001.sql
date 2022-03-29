--*******************************************************************************
--   Script         : Transform_OLAP_SCD1_SCD1_DWR_LCBS_INSTALLMENT_PLAN_DETAIL_001.sql
--   Developer      : Kosin Yodped
--   SA             : Kosin Yodped
--   Create date    : 2022-02-02
--   Description    : Installment Plan Detail
--  
--   ------------------------------------------------------------------------------
--   DEPENDENTCY :
--     ${DB_BASE}   = DTPVTB
--     ${DB_STAGE}  = DTPVTT
--     ${DB_COMMON} = DTPVTC
--     ${DB_ODS}    = DTPVTO
--   ------------------------------------------------------------------------------
--    Version   Changed By            Dated            Descriptions
--    1.0       Kosin Y.          	  2022-02-02       Initail Version
--   
-- *******************************************************************************
--TRUNCATE => DWR_LCBS_INSTALLMENT_PLAN_DETAIL  
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_LCBS_INSTALLMENT_PLAN_DETAIL 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	INSTALMENT_ID
	,ACCOUNT_CODE
	,SUBSCRIBER_NUMBER
	,SALE_ORDER_ID
	,INSTALMENT_CURRENT_CYCLE
	,INSTALMENT_TOTAL_CYCLE
	,INSTALMENT_ITEM
	,INSTALMENT_ITEM_DESC
	,ITEM_PRICE
	,INSTALMENT_START_DATE
	,INSTALMENT_END_DATE
	,STATUS
	,LATEST_INSTALMENT_DATE
	,NEXT_INSTALMENT_DATE
	,CREATE_DATE_TIME
	,UPDATE_DATE_TIME
	,EXPIRE_DATE
	,CLOSURE_DESCRIPTION
	,INSTALMENT_CYCLE_NUMBER
	,CHARGED_DATE
	,CHARGED_AMOUNT
	,SEND_CHARGED
	,CHARGED_STATUS
	,STATUS_DATE_TIME
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
)
SELECT
    INSTALMENT_ID
	,ACCOUNT_CODE
	,SUBSCRIBER_NUMBER
	,SALE_ORDER_ID
	,INSTALMENT_CURRENT_CYCLE
	,INSTALMENT_TOTAL_CYCLE
	,INSTALMENT_ITEM
	,INSTALMENT_ITEM_DESC
	,ITEM_PRICE
	,INSTALMENT_START_DATE
	,INSTALMENT_END_DATE
	,STATUS
	,LATEST_INSTALMENT_DATE
	,NEXT_INSTALMENT_DATE
	,CREATE_DATE_TIME
	,UPDATE_DATE_TIME
	,EXPIRE_DATE
	,CLOSURE_DESCRIPTION
	,INSTALMENT_CYCLE_NUMBER
	,CHARGED_DATE
	,CHARGED_AMOUNT
	,SEND_CHARGED
	,CHARGED_STATUS
	,STATUS_DATE_TIME
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DWO_LCBS_INSTALLMENT_PLAN_DETAIL_BAK_JOY
WHERE FILE_DATE = '${DATE_DATE}'::date ;
