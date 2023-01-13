-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMP_IVR_OUTB_BY_OFFER_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : DTPVTA.CMP_CMPGN_CONTACT
--                  DTPVTA.CMP_CMPGN_INFO
--                  DTPVTA.CMP_CMPGN_OFFER
-- Target table   : DTPVTA.CMP_IVR_OUTB_BY_OFFER
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
------------------------------------------------------------------------------------------------------------------------
-- Author         : Naruebej 
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 27-11-2020   Naruebej                Create Version 1.0
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_CMP_OUTB_BY_OFFER
 ON COMMIT PRESERVE ROWS AS
SELECT TO_CHAR(C.CONTACT_DTTM,'YYYYMM')::INT AS MNTH_ID
      ,C.CONTACT_DTTM::DATE CONTACT_DT
      ,C.CMPGN_CD AS CMPGN_CD
      ,C.CMPGN_NM AS CMPGN_NM
      ,C.EVENT_TRIGGER_NM
      ,C.CMPGN_CELL_NM
      ,C.SEL_OFFER_CAT
      ,CASE WHEN O.OFFER_GRP LIKE '%Refill%' THEN 'Refill'
            WHEN O.OFFER_GRP = 'Package'     THEN 'Revenue'
       END AS OFFER_GROUP
      ,C.CMPGN_OFFER_CD  --PACK_CODE
      ,C.CMPGN_OFFER_NM
      ,C.CMP_SYSTEM
      ,C.TRANS_TYPE
      ,C.ACCT_TYPE_NM AS CMPGN_PROD_TYPE
      ,C.CMPGN_GRP_NM AS CMPGN_GRP_NM
      ,COUNT(*) CNT_ALL
      ,COUNT(C.TRANSACTION_ID)   AS TTL_CONTACT_CNT
      ,COUNT(C.IVR_REF_ID) AS TTL_IVR_CNT
      ,SUM(CASE WHEN UPPER(C.CMPGN_CONTACT_STAT) = 'FAILED' 
                AND (UPPER(C.CALL_TYPE) = 'FAIL' 
                  OR UPPER(COALESCE(C.IVR_STAT_CD,'n/a')) <> 'OVER LIMIT TIME') THEN 1 ELSE 0 END ) AS TTL_FAIL_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL'          THEN 1 ELSE 0 END)                   AS IVR_CALL_STAT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'UNCALLED'      THEN 1 ELSE 0 END)                   AS IVR_UNCALL_STAT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'OVER LIMIT TIME' THEN 1 ELSE 0 END)                   AS IVR_OVERLIMTIME_STAT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL' AND UPPER(C.IVR_STAT_CD) = 'REACH'   THEN 1 ELSE 0 END) AS IVR_CALL_REACH_STAT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL' AND UPPER(C.IVR_STAT_CD) = 'UNREACH' THEN 1 ELSE 0 END) AS IVR_CALL_UNREACH_STAT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL' AND C.ATTEMPT_STATUS = '1' THEN 1 ELSE 0 END) AS IVR_CALL_ATTEMPT_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL' AND C.ATTEMPT_STATUS = '1' AND C.STATUS = '0' AND C.ERRCODE = '0' THEN 1 ELSE 0 END) AS IVR_CALL_SUCCESS_CNT
      ,SUM(CASE WHEN UPPER(C.CALL_TYPE) = 'CALL' AND C.ATTEMPT_STATUS = '1' AND C.STATUS <> '0' AND C.ERRCODE <> '0' THEN 1 ELSE 0 END) AS IVR_CALL_FAILED_CNT
FROM  ${DB_AGG}.CMP_CMPGN_IVR_OUTB_RESP AS C
LEFT  JOIN ${DB_AGG}.CMP_CMPGN_OFFER O
ON    C.CMPGN_OFFER_CD = O.CMPGN_OFFER_CD
WHERE C.CONTACT_DTTM::DATE BETWEEN '${DATE_DATE}'::DATE - 2 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
SELECT DROP_PARTITIONS('${DB_AGG}.CMP_IVR_OUTB_BY_OFFER','${DATE_DATE}'::DATE - 2 , '${DATE_DATE}'::DATE,'TRUE');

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
      ,CMPGN_OFFER_CD
      ,CMPGN_OFFER_NM
      ,CMP_SYSTEM
      ,TRANS_TYPE
      ,CMPGN_PROD_TYPE
      ,CMPGN_GRP_NM
      ,TTL_CONTACT_CNT
      ,TTL_IVR_CNT
      ,TTL_FAIL_CNT
      ,IVR_CALL_STAT_CNT
      ,IVR_UNCALL_STAT_CNT
      ,IVR_OVERLIMTIME_STAT_CNT
      ,IVR_CALL_REACH_STAT_CNT
      ,IVR_CALL_UNREACH_STAT_CNT
      ,IVR_CALL_ATTEMPT_CNT
      ,IVR_CALL_SUCCESS_CNT
      ,IVR_CALL_FAILED_CNT
      ,BUSINESS_DATE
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
      ,CMP_SYSTEM
      ,TRANS_TYPE
      ,CMPGN_PROD_TYPE
      ,CMPGN_GRP_NM
      ,TTL_CONTACT_CNT
      ,TTL_IVR_CNT
      ,TTL_FAIL_CNT
      ,IVR_CALL_STAT_CNT
      ,IVR_UNCALL_STAT_CNT
      ,IVR_OVERLIMTIME_STAT_CNT
      ,IVR_CALL_REACH_STAT_CNT
      ,IVR_CALL_UNREACH_STAT_CNT
      ,IVR_CALL_ATTEMPT_CNT
      ,IVR_CALL_SUCCESS_CNT
      ,IVR_CALL_FAILED_CNT
      ,'${DATE_DATE}'::DATE BUSINESS_DATE
FROM  TMP_CMP_OUTB_BY_OFFER;

