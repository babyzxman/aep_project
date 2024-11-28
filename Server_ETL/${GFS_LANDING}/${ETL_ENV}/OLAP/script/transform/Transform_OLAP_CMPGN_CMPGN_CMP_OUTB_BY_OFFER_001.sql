-- ======================================================================================================================
-- Script Name    : Transform_OLAP_CMPGN_CMPGN_CMP_OUTB_BY_OFFER_001.sql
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
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 27-11-2020   Sunis N.               Create Version 1.0
-- 11-30-2021   Maytavee J.            Pelatro : Add Column CMP_SYSTEM , TRANS_TYPE Support Project Pelatro 
-- 14-06-2022   Surasak C.             AEP: Vertica Optimization 
-- 29-06-2022   Maytavee J.            Pelatro : Add Column CMPGN_PROD_TYPE , CMPGN_GRP_NM
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_CMP_OUTB_BY_OFFER 
 ON COMMIT PRESERVE ROWS AS
SELECT TO_CHAR(C.CONTACT_DT,'YYYYMM')::INT AS MNTH_ID
      ,C.CONTACT_DT
      ,C.CMPGN_CD
      ,CASE WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_LBAL_DETECTED%'  THEN 'Stretch Refill'
            WHEN C.EVENT_TRIGGER_NM LIKE '%BURN%' THEN 'Burn'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_DATASUBSCRIPTION_DAILYPKG_MAINTAINED_DETECTED%' THEN 'Happy 2 pay more'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_VOICESUBSCRIPTION_DAILYPKG_MAINTAINED_DETECTED%' THEN 'Happy 2 pay more'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_SLNT%' THEN 'Silent'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_SILN_RFLL%' THEN 'Silent'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_SILENT_WINBACK_TRIGGER%' THEN 'Silent'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_NEWB_IMPRV_CNTC%'THEN 'Newbie A'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_NEWB_OPTIM_CNTC%'THEN 'Newbie B'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_NEWB_STIM_CNTC%' THEN 'Newbie C'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_REFILL_TRIGGER%'  THEN 'Stretch Refill'
            WHEN C.EVENT_TRIGGER_NM LIKE '%DTAC_LBAL_SOS_CNTC%' THEN 'SOS Jaidee Borrow'
       END AS CMPGN_NM
      ,C.EVENT_TRIGGER_NM
      ,C.CMPGN_CELL_NM
      ,C.SEL_OFFER_CAT
      ,CASE WHEN O.OFFER_GRP LIKE '%Refill%'  THEN 'Refill'
            WHEN O.OFFER_GRP = 'Package' THEN 'Revenue'
       END AS OFFER_GROUP
      ,O.CMPGN_OFFER_CD  --PACK_CODE
      ,O.CMPGN_OFFER_NM
      ,O.OFFER_VAL AS PRICE
      ,C.CMP_SYSTEM
      ,C.TRANS_TYPE
      ,C.ACCT_TYPE_NM AS CMPGN_PROD_TYPE
      ,C.CMPGN_CD AS CMPGN_GRP_NM
      ,COUNT(*) CNT_ALL
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL THEN 1 ELSE 0 END) CNT_RESP
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' THEN 1 ELSE 0 END) CNT_RESP_SUCCESS
      ,SUM(CASE WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Package' THEN O.OFFER_VAL/1.07
                WHEN R.CONTACT_ID IS NOT NULL AND R.FULFIL_STAT_CD = 'SUCCESS' AND O.OFFER_GRP = 'Prepaid Refill' THEN O.OFFER_VAL
                ELSE 0
               END) TOTAL_AMOUNT 
FROM  (select CONTACT_ID, CONTACT_DT, CONTACT_DTTM, EVENT_TRIGGER_NM, CMPGN_CD, CMPGN_CELL_NM, CMPGN_OFFER_CD, SEL_OFFER_CAT, CMP_SYSTEM, TRANS_TYPE , ACCT_TYPE_NM
       from ${DB_AGG}.CMP_CMPGN_CONTACT WHERE CMPGN_TYPE = 'Outbound' AND CTRL_FLG = 'N' AND EVENT_TRIGGER_NM NOT LIKE '%DTAC_MNP_LV_CNTC%' 
       AND CONTACT_DTTM::DATE  BETWEEN '${DATE_DATE}'::DATE - 2  AND '${DATE_DATE}'::DATE AND (CMP_SYSTEM not in ('PELATRO','PELATRO-TRUE') OR CMP_SYSTEM IS NULL)) C
LEFT JOIN (select OFFER_GRP,CMPGN_OFFER_CD,CMPGN_OFFER_NM,OFFER_VAL from ${DB_AGG}.CMP_CMPGN_OFFER) O 
ON C.CMPGN_OFFER_CD = O.CMPGN_OFFER_CD  
LEFT  JOIN (select CONTACT_ID,FULFIL_STAT_CD,CMPGN_OFFER_CD,RESP_DTTM,RESP_STTS from ${DB_AGG}.CMP_CMPGN_RESP where RESP_STTS IN ('Response','Accept')) R 
ON C.CONTACT_ID = R.CONTACT_ID 
AND O.CMPGN_OFFER_CD = R.CMPGN_OFFER_CD 
AND C.CONTACT_DTTM <= R.RESP_DTTM 

GROUP BY /*+GBYTYPE(Pipe) */ 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
ORDER BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15;


---------------------------------------------------------------------------------------------------------
-- DELETE DATA FROM TARGET TABLE BEFORE INSERT ONLY OPTION
---------------------------------------------------------------------------------------------------------

--DELETE FROM ${DB_AGG}.CMP_OUTB_BY_OFFER
--WHERE CONTACT_DT BETWEEN '${DATE_DATE}'::DATE - 2  AND '${DATE_DATE}'::DATE ;

SELECT DROP_PARTITIONS('${DB_AGG}.CMP_OUTB_BY_OFFER', DATE '${DATE_DATE}' -2, DATE '${DATE_DATE}', 'true');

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
FROM  TMP_CMP_OUTB_BY_OFFER;

