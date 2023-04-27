-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMP_CMPGN_OFFER_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTO.DIM_CMP_SIFT_OFFER_MASTER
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
-- 10-11-2020   Sunis N.               Create Version 1.0
-- 10-11-2021   Sunis N.               Add New Column : TRANS_TYPE
-- =====================================================================================================================
 
---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
/*
----------------------------------------
Obsoleted SIF SOURCE FILE on 2023-04-27
Ref#SR124300
----------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       CMPGN_OFFER_ID
      ,CMPGN_OFFER_CD
      ,CMPGN_OFFER_NM
      ,CMPGN_OFFER_DESC
      ,OFFER_PRICE
      ,PACK_CD
      ,PACK_GRP_CD
      ,EVENT_TRIGGER
      ,OFFER_START_DTTM
      ,OFFER_END_DTTM
      ,RESP_FULLFIL
      ,RECURRING_EVENT
      ,ACCUMULATION
      ,OFFER_CATG
      ,OFFER_GRP
      ,OFFER_VAL
      ,BONUS_UNIT
      ,BONUS_PCT
      ,BONUS_RSN_CD
      ,BONUS_AMT
      ,BONUS_VLDY
      ,CBS_OFFER_ID
      ,OPT_IN_SHRT_CD
      ,OPT_IN_KEYWORD
      ,FULFIL_SYSTEM
      ,ACCT_TYPE
      ,CMP_SYSTEM
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
      ,TRANS_TYPE
)
SELECT OFFER_ID AS CMPGN_OFFER_ID
      ,OFFER_ID AS CMPGN_OFFER_CD
      ,OFFER_NAME AS CMPGN_OFFER_NM
      ,OFFER_DESCRIPTION AS CMPGN_OFFER_DESC
      ,OFFER_REVENUE AS OFFER_PRICE
      ,PACKAGE_CODE AS PACK_CD
      ,NULL AS PACK_GRP_CD
      ,NULL AS EVENT_TRIGGER
      ,OFFER_START_TIME::DATE AS OFFER_START_TIME
      ,OFFER_END_TIME::DATE AS OFFER_END_DTTM
      ,CASE WHEN OPT_IN_SHORTCODE = '500' THEN 'Y' ELSE 'N' END AS RESP_FULLFIL
      ,NULL AS RECURRING_EVENT
      ,NULL AS ACCUMULATION
      ,OFFER_MEASUREMENT_GROUP AS OFFER_CATG
      ,REP_OFFER_CATEGORY AS OFFER_GRP
      ,OFFER_REVENUE AS OFFER_VAL
      ,BONUS_UNIT AS BONUS_UNIT
      ,BONUS_PERCENTAGE AS BONUS_PCT
      ,BONUS_REASON_CODE AS BONUS_RSN_CD
      ,BONUS_AMOUNT AS BONUS_AMT
      ,BONUS_VALIDITY AS BONUS_VLDY
      ,CBS_OFFER_ID AS CBS_OFFER_ID
      ,OPT_IN_SHORTCODE AS OPT_IN_SHRT_CD
      ,OPT_IN_KEYWORD AS OPT_IN_KEYWORD
      ,FULFILLMENT_SYSTEM AS FULFIL_SYSTEM
      ,CASE WHEN UPPER(OFFER_ACCOUNT_TYPE) = 'PREPAID'  THEN 'Prepaid'
            WHEN UPPER(OFFER_ACCOUNT_TYPE) = 'POSTPAID' THEN 'Postpaid'
       END AS ACCT_TYPE
      ,'SIFT' AS CMP_SYSTEM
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
FROM ${DB_ODS}.DIM_CMP_SIFT_OFFER_MASTER
WHERE FILE_DATE  = '${DATE_DATE}'::DATE ;

----------------------------------------
*/

SELECT CURRENT_DATE();
