-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMP_CMPGN_OFFER_XXX.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTO.DIM_PTRO_PRODUCT_CATALOG
-- Target table   : DTPVTA.CMP_CMPGN_OFFER
--
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 29-10-2021   Maytavee J.               Change source to Pelatro	
-- =====================================================================================================================
 
---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(	CMPGN_OFFER_ID
,	CMPGN_OFFER_CD
,	CMPGN_OFFER_NM
,	CMPGN_OFFER_DESC
,	OFFER_PRICE
,	PACK_CD
,	PACK_GRP_CD
,	EVENT_TRIGGER
,	OFFER_START_DTTM
,	OFFER_END_DTTM
,	RESP_FULLFIL
,	RECURRING_EVENT
,	ACCUMULATION
,	OFFER_CATG
,	OFFER_GRP
,   OFFER_TYPE
,	OFFER_VAL
,	BONUS_UNIT
,	BONUS_PCT
,	BONUS_RSN_CD
,	BONUS_AMT
,	BONUS_VLDY
,	CBS_OFFER_ID
,	OPT_IN_SHRT_CD
,	OPT_IN_KEYWORD
,	FULFIL_SYSTEM
,	ACCT_TYPE
,	CMP_SYSTEM
,	REC_START_DT
,	REC_END_DT
,	REC_DELETED_FLAG
,	CTL_ID
,	INS_PROC_NAME
,	INS_TXF_BATCHID
,	UPD_PROC_NAME
,	UPD_TXF_BATCHID
,	BUSINESS_DATE
,	TRANS_TYPE
)
SELECT	OFFERID AS CMPGN_OFFER_ID			
	,OFFERID AS CMPGN_OFFER_CD	
--	,CASE WHEN REGEXP_LIKE(OFFERNAME,'^((?![a-z]).)*$') THEN PACKAGENAME ELSE OFFERNAME END AS CMPGN_OFFER_NM --> OFFERNAME 20220615
	,OFFERNAME AS CMPGN_OFFER_NM
	,NULL AS CMPGN_OFFER_DESC			/*No OFFER_DESCRIPTION in Pelatro*/
	,CASE WHEN TELP_TYPE = 'TEL' THEN PACKAGEFEEEXCLUDEVAT ELSE PACKAGEFEEINCLUDEVAT END AS OFFER_PRICE
--	,CASE WHEN OfferName LIKE 'Refill%' THEN NULL ELSE OfferName END AS PACK_CD	--> CASE WHEN OfferName LIKE 'Refill%' THEN NULL ELSE OfferName END 20220615  PACKAGECODE
	,CASE WHEN PACKAGECODE LIKE 'Refill%' THEN NULL ELSE PACKAGECODE END AS PACK_CD
	,NULL AS PACK_GRP_CD
	,NULL AS EVENT_TRIGGER
	,EffectiveDate::DATE AS OFFER_START_DTTM
	,ExpirationDate::DATE AS OFFER_END_DTTM
	,NULL AS RESP_FULLFIL 				/*Pelatro : Move to CONTACT_HISTORY*/
	,NULL AS RECURRING_EVENT
	,NULL AS ACCUMULATION
	,OfferMeasurementGroup AS OFFER_CATG
--        ,CASE WHEN OfferCategory ilike '%refill%' then 'Prepaid Refill'  -- refill
--              WHEN REGEXP_LIKE(OfferCategory,'^(PO_|PP_).*') or OfferCategory is null then 'Package'
--                   ELSE OfferCategory END AS OFFER_GRP
	,CASE WHEN OFFER_TYPE = 'Prepaid Bonus' THEN 'Prepaid Refill'
	      WHEN OFFER_TYPE IN ('Main','Additional') OR OFFER_TYPE IS NULL THEN 'Package' ELSE OFFER_TYPE  END AS OFFER_GRP
--	,PACKAGEFEEEXCLUDEVAT AS OFFER_VAL
    ,OFFER_TYPE
	,CASE WHEN TELP_TYPE = 'TEL' THEN PACKAGEFEEEXCLUDEVAT ELSE PACKAGEFEEINCLUDEVAT END AS OFFER_VAL
	,NULL AS BONUS_UNIT 				/*No BONUS_UNIT in Pelatro*/
	,NULL AS BONUS_PCT 				/*No BONUS_PCT in Pelatro*/
	,NULL AS BONUS_RSN_CD 				/*No BONUS_RSN_CD in Pelatro*/
	,NULL AS BONUS_AMT 				/*No BONUS_AMT in Pelatro*/
	,NULL AS BONUS_VLDY 				/*No BONUS_VLDY in Pelatro*/
	,NULL AS CBS_OFFER_ID				/*No CBS_OFFER_ID in Pelatro*/
	,NULL AS OPT_IN_SHRT_CD 			/*Pelatro : Move to CONTACT_HISTORY*/
	,NULL AS OPT_IN_KEYWORD 			/*Pelatro : Move to CONTACT_HISTORY*/
	,NULL AS FULFIL_SYSTEM 				/*No FULFILLMENT_SYSTEM in Pelatro*/
	,NULL AS ACCT_TYPE 				/*Pelatro : Specified in Transaction level*/
	,'PELATRO' AS CMP_SYSTEM
	,'${DATE_DATE} 00:00:00'::TIMESTAMP(0) AS REC_START_DT
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,'0' AS CTL_ID
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,'REALTIME' AS TRANS_TYPE
FROM ${DB_BASE}.DWR_PTRO_PRODUCT_CATALOG A
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_PKPL_PCN B
ON A.PACKAGECODE = B.PACK_CODE ; 
