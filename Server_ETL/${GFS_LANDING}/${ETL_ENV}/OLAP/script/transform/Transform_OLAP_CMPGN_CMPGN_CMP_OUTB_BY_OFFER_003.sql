-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMP_OUTB_BY_OFFER_002.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTA.CMP_CMPGN_CONTACT
--                  DTPVTA.CMP_CMPGN_RESP
--                  DTPVTA.CMP_CMPGN_OFFER
-- Target table   : DTPVTA.CMP_OUTB_BY_OFFER
--
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Naruebej 
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 27-11-2020   Naruebej                Create Version 1.0
-- 29-06-2022   Maytavee J.             Pelatro : Add Column CMPGN_PROD_TYPE , CMPGN_GRP_NM
-- 20-10-2022   Naruebej                Change Null to C.EVENT_TRIGGER_NM on TMP_CMP_OUTB_BY_OFFER
-- 10-11-2022   Naruebej                Add 2 new column: Message_Pattern_Id and Message_Pattern_Name
-- 15-12-2022   Kanokwan R.             Add 1 new column: APP_USG_NM
-- 15-02-2023   Naruebej                Add filter only CONTACT_STTS = 'SUCCESS'
--                                      Add condition for IVR channel for TOTAL_AMOUNT
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_CMP_CMPGN_CONTACT
 ON COMMIT PRESERVE ROWS AS
SELECT
     CONTACT_ID
    ,CONTACT_DTTM
    ,CONTACT_DT
    ,MSISDN
    ,CMPGN_CD
    ,EVENT_TRIGGER_NM
    ,PKG_CD
    ,CMPGN_OFFER_CD
    ,CMPGN_CELL_NM
    ,ACCT_TYPE_NM
    ,SEL_OFFER_CAT
    ,TRANS_TYPE
    ,REGEXP_SUBSTR(MESSAGE_TO_CUSTOMER,'(^[0-9]{5}):(.*)',1,1,'',1)::INT AS MESSAGE_PATTERN_ID
    ,MESSAGE_TO_CUSTOMER
    ,CMP_SYSTEM
    ,APP_USG_NM AS APP_USG_NM -- Support Campaign Dashboard Pelatro
    ,INTRCT_CHNL
FROM ${DB_AGG}.CMP_CMPGN_CONTACT 
WHERE CMPGN_TYPE = 'Outbound'
  AND CTRL_FLG = 'N' 
  AND CONTACT_DTTM::DATE  BETWEEN '${DATE_DATE}'::DATE - 2  AND '${DATE_DATE}'::DATE
  AND CMP_SYSTEM = 'PELATRO-TRUE'
  AND CONTACT_STTS = 'SUCCESS'
 ;

CREATE LOCAL TEMPORARY TABLE TMP_MESSAGE_PATTERN_MASTER
 ON COMMIT PRESERVE ROWS AS
 (
SELECT PATTERN_ID
      ,NAME 
FROM ${DB_ODS}.DIM_DEF_MASTER_PTRO_MESSAGE_PATTERN AS MSG
WHERE MSG.FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_DEF_MASTER_PTRO_MESSAGE_PATTERN)
GROUP BY 1,2
) 
UNSEGMENTED ALL NODES;

CREATE LOCAL TEMPORARY TABLE TMP_CMP_OUTB_BY_OFFER
 ON COMMIT PRESERVE ROWS AS
SELECT TO_CHAR(C.CONTACT_DT,'YYYYMM')::INT AS MNTH_ID
      ,C.CONTACT_DT
      ,I.CMPGN_CD AS CMPGN_CD
      ,I.CMPGN_NM AS CMPGN_NM
      ,C.EVENT_TRIGGER_NM
      ,C.CMPGN_CELL_NM
      ,C.SEL_OFFER_CAT
      ,CASE WHEN O.OFFER_GRP LIKE '%Refill%'  THEN 'Refill'
            WHEN O.OFFER_GRP = 'Package' THEN 'Revenue'
       END AS OFFER_GROUP
      ,O.CMPGN_OFFER_CD  --PACK_CODE
      ,O.CMPGN_OFFER_NM
      ,COALESCE(O.OFFER_VAL,0.00) AS PRICE
--      ,COALESCE(O.OFFER_VAL::INT,0.00) AS PRICE
      ,C.CMP_SYSTEM
      ,C.TRANS_TYPE
      ,C.ACCT_TYPE_NM AS CMPGN_PROD_TYPE
      ,I.CMPGN_GRP_NM AS CMPGN_GRP_NM
      ,C.MESSAGE_PATTERN_ID
	  ,C.APP_USG_NM
      ,MSG.NAME MESSAGE_PATTERN_NAME
      ,COUNT(*) CNT_ALL
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL THEN 1 ELSE 0 END) CNT_RESP
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' THEN 1 ELSE 0 END) CNT_RESP_SUCCESS
--      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Package' THEN --O.OFFER_VAL
--                              CASE WHEN O.OFFER_VAL::INT = '0' OR O.OFFER_VAL IS NULL THEN PROD.PKG_FEE_EXCL_VAT ELSE O.OFFER_VAL END
--                WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Prepaid Refill' THEN --O.OFFER_VAL/1.07
--                              CASE WHEN O.OFFER_VAL::INT = '0' OR O.OFFER_VAL IS NULL THEN PROD.PKG_FEE_INCL_VAT/1.07 ELSE O.OFFER_VAL END
--                ELSE 0
--               END) TOTAL_AMOUNT
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Package' THEN O.OFFER_VAL/1.07
                WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Prepaid Refill' THEN O.OFFER_VAL
                WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND C.INTRCT_CHNL = 'IVR' AND R.RESP_STTS = 'Response'
                 AND O.OFFER_GRP in ('Emergency Refill' /* 'Jaidee Borrow' */,'Jaidee Day Giveaway' /* 'Jaidee Jakwan' */) THEN R.PP_FULFIL_BONS_AMNT/100
                ELSE 0
               END) TOTAL_AMOUNT
FROM  TMP_CMP_CMPGN_CONTACT C
INNER JOIN ${DB_AGG}.CMP_CMPGN_INFO AS I
   ON C.CMPGN_CD = I.CMPGN_CD
   AND C.CMP_SYSTEM = I.CMP_SYSTEM
LEFT  JOIN ${DB_AGG}.CMP_CMPGN_OFFER O
ON    C.CMPGN_OFFER_CD = O.CMPGN_OFFER_CD
LEFT  JOIN ${DB_AGG}.CMP_CMPGN_RESP R
ON    C.CONTACT_ID = R.CONTACT_ID
AND   O.CMPGN_OFFER_CD = R.CMPGN_OFFER_CD
AND   C.CONTACT_DTTM <= R.RESP_DTTM
AND   C.MSISDN = R.MSISDN
AND   R.RESP_STTS IN ('Response','Accept')
LEFT JOIN TMP_MESSAGE_PATTERN_MASTER AS MSG
ON    C.MESSAGE_PATTERN_ID = MSG.PATTERN_ID
--LEFT JOIN ${DB_AGG}.DIM_PROD PROD
--ON    C.PKG_CD = PROD.PKG_CD
/* WHERE C.CMPGN_TYPE = 'Outbound'
  AND C.CTRL_FLG = 'N'
  AND C.CONTACT_DTTM::DATE  BETWEEN '${DATE_DATE}'::DATE - 2  AND '${DATE_DATE}'::DATE
  AND C.CMP_SYSTEM = 'PELATRO' */
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       MNTH_ID
      ,CONTACT_DT
      ,CMPGN_CD
      ,CMPGN_NM
      ,EVENT_TRIGGER_NM
      ,CMPGN_CELL_NM
      ,SEL_OFFER_CAT
      ,OFFER_GROUP
      ,PACK_CODE
      ,CMPGN_OFFER_NM
      ,PRICE
      ,CNT_ALL
      ,CNT_RESP
      ,CNT_RESP_SUCCESS
      ,TOTAL_AMOUNT
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
      ,CMP_SYSTEM
      ,TRANS_TYPE
      ,CMPGN_PROD_TYPE
      ,CMPGN_GRP_NM
      ,MESSAGE_PATTERN_ID
      ,MESSAGE_PATTERN_NAME
	  ,APP_USG_NM
)
SELECT
       MNTH_ID
      ,CONTACT_DT
      ,CMPGN_CD
      ,CMPGN_NM
      ,EVENT_TRIGGER_NM
      ,CMPGN_CELL_NM
      ,SEL_OFFER_CAT
      ,OFFER_GROUP
      ,CMPGN_OFFER_CD
      ,CMPGN_OFFER_NM
      ,PRICE
      ,CNT_ALL
      ,CNT_RESP
      ,CNT_RESP_SUCCESS
      ,TOTAL_AMOUNT
      ,'${DATE_DATE} 00:00:00'::TIMESTAMP(0) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
      ,CMP_SYSTEM
      ,TRANS_TYPE
      ,CMPGN_PROD_TYPE
      ,CMPGN_GRP_NM
      ,MESSAGE_PATTERN_ID
      ,MESSAGE_PATTERN_NAME
	  ,APP_USG_NM
FROM  TMP_CMP_OUTB_BY_OFFER;
