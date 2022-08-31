-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_DAIL_DIGITAL_PROD_SUMM_001.sql
-- Project        :
-- Area           : Finance
-- Source table   :
-- Target table   : DTPVTA.DAIL_DIGITAL_PROD_SUMM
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
-- 24/07/2022   Sunisa N.              Create Version 1.0
--======================================================================================================================

-----------------------------------------------------------
-- INSERT DATA --
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,CUST_GRP
      ,CUST_SEGMENT
      ,MOST_USED_PROVNC
      ,PROD_REG_AOU_BAND
      ,USER_GRADE
      ,USER_GRP
      ,USER_TYPE
      ,DIGITAL_PROD
      ,DIGITAL_MWB_GRP
      ,DIGITAL_PROD_GRP
      ,DIGITAL_PROD_CAT
      ,DIGITAL_PRTNR_NM
      ,GAME_NM
      ,PMT_METH
      ,BUCKET_SIZE
      ,TTL_CHRG_TXN_CNT
      ,CHRG_SUCCESS_TXN_CNT
      ,CHRG_FAIL_TXN_CNT
      ,GROSS_REVN_AMT
      ,SRVC_FEE_AMT
      ,T2P_SHRE_AMT
      ,NET_REVN_AMT
      ,DISC_AMT
      ,BONUS_AMT
      ,RFND_TXN_CNT
      ,RFND_MAIN_AMT
      ,RFND_BONUS_AMT
      ,RETURN_TXN_CNT
      ,RETURN_AMT
      ,BUSINESS_DATE
      --,EXECUTION_ID
      --,PROCESS_NAME
      --,DW_LAST_UPDATE_TIME

)
SELECT 
       DDP.DAY_ID
      ,DDP.ACCT_TYPE_NM AS CUST_GRP
      ,CASE WHEN DDP.ACCT_TYPE_NM = 'PREPAID'  THEN DDP.ACCT_CLASS_NM
            WHEN DDP.ACCT_TYPE_NM = 'POSTPAID' THEN DDP.SIM_TYPE
            ELSE 'N/A'
       END AS CUST_SEGMENT
      ,CM.PROVINCE_EN
      ,CASE WHEN '${DATE_DATE}'::DATE - DDP.PROD_REG_DTTM::DATE +1 BETWEEN 0 AND 30 THEN '0 - 30 Days'
            WHEN '${DATE_DATE}'::DATE - DDP.PROD_REG_DTTM::DATE +1 BETWEEN 31 AND 90 THEN '31 - 90 Days'
            WHEN '${DATE_DATE}'::DATE - DDP.PROD_REG_DTTM::DATE +1 >= 91 THEN '91 Days up'
       END AS PROD_REG_AOU
      ,DDP.USER_GRADE
      ,DDP.USER_GRP
      ,DDP.USER_TYPE
      ,DDP.DIGITAL_PROD
      ,DDP.DIGITAL_MWB_GRP
      ,DDP.DIGITAL_PROD_GRP
      ,DDP.DIGITAL_PROD_CAT
      ,DDP.DIGITAL_PRTNR_NM
      ,DDP.GAME_NM
      ,DDP.PMT_METH
      ,DDP.BUCKET_SIZE
      ,SUM(DDP.CHRG_TXN_CNT) AS TTL_CHRG_TXN_CNT
      ,SUM(DDP.CHRG_SUCCESS_TXN_CNT) AS CHRG_SUCCESS_TXN_CNT
      ,SUM(DDP.CHRG_FAIL_TXN_CNT) AS CHRG_FAIL_TXN_CNT
      ,SUM(DDP.GROSS_REVN_AMT) AS GROSS_REVN_AMT
      ,SUM(DDP.SRVC_FEE_AMT) AS SRVC_FEE_AMT
      ,SUM(DDP.T2P_SHRE_AMT) AS T2P_SHRE_AMT
      ,SUM(DDP.NET_REVN_AMT) AS NET_REVN_AMT
      ,SUM(DDP.DISC_AMT) AS DISC_AMT
      ,SUM(DDP.BONUS_AMT) AS BONUS_AMT
      ,SUM(DDP.RFND_TXN_CNT) AS RFND_TXN_CNT
      ,SUM(DDP.RFND_MAIN_AMT) AS RFND_MAIN_AMT
      ,SUM(DDP.RFND_BONUS_AMT) AS RFND_BONUS_AMT
      ,SUM(DDP.RETURN_TXN_CNT) AS RETURN_TXN_CNT
      ,SUM(DDP.RETURN_AMT) AS RETURN_AMT
      ,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM  ${DB_AGG}.DAIL_DIGITAL_PROD AS DDP
LEFT  JOIN ${DB_AGG}.CLSTR_MAST AS CM
ON    DDP.L4W_PROVNC_CD = CM.PROVINCE_CD
AND   DDP.L4W_AMPHUR_CD = CM.AMPHUR_CD
AND   DDP.L4W_TMBN_CD = CM.TUMBON_CD

WHERE DDP.DAY_ID = DATE '${DATE_DATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16;

