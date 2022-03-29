-- ======================================================================================================================
-- Script Name    : Transform_OLAP_BILLING_MNTH_BILL_CHRG_001.sql
-- Project        : OLAP - BILLING
-- Area           : BILLING
-- Source table   : Alias name
--                  DTPVTA.MNTH_BILL_CHRG_DETL  DTL
-- Target table   : DTPVTA.MNTH_BILL_CHRG
--
--  VARIABLE {DB_ODS}     -> DTPVTO
--  VARIABLE {DB_RUNNING} -> VERTICA
--  VARIABLE {DB_STAGE}   -> DTPVTT
--  VARIABLE {DB_ODS}     -> DTPVTO
--  VARIABLE {DB_AGG}     -> DTPVTA
--  VARIABLE {DB_TRG}     -> DTPVTC
--  VARIABLE {DB_COMMON}  -> DTPVTC
--  VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : NARUEBEJ H.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 10/08/2020 : Create Version 1.0
-- ======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_MNTH_BILL_CHRG
ON COMMIT PRESERVE ROWS AS 
SELECT MBCD.BILL_PERD
      ,MBCD.BILL_CYC_ID
      ,MBCD.INV_MNTH
      ,MBCD.PROD_ID
      ,MBCD.BILL_TYPE_CD
      ,MBCD.SBSCRPN_CLASS_CD
      ,MBCD.SBSCRPN_STAT_TYPE_CD
      ,MBCD.ACCT_TYPE_CD
      ,MBCD.ACCT_CLASS_CD
      ,MBCD.ACCT_STAT_CD
      ,MBCD.USG_FLAG
      ,MBCD.MAIN_OFFER_ID
      ,MBCD.USG_SRVC_PROD_ID
      ,MBCD.CHRG_PROD_ID
      ,MBCD.CHRG_OFFER_ID
      ,MBCD.OFFER_RANGE_NM
      ,MBCD.PROD_RANGE_ID
      ,MBCD.PKG_ROLL_FLAG
      ,MBCD.DEFND_VAL_ID
      ,MBCD.BILL_SHRE_FLAG
      ,MBCD.CO_TYPE_CD
      ,MBCD.USAGE_TYPE
      ,SUM(ZEROIFNULL(MBCD.TXN_CNT)) AS TXN_CNT
      ,SUM(CAST(CASE WHEN ACTL_UOM = '3' /* Second*/ THEN ACTL_DUR
                     WHEN ACTL_UOM = '101' /* Item*/ THEN (ACTL_DUR * 60.0000) 
                     ELSE 0.0000 END AS DECIMAL(18,4)) / 60.0000) AS ACTL_DUR
      ,SUM(CAST(CASE WHEN CHRG_UOM = '3' /* Second*/ THEN CHRG_DUR
                     WHEN CHRG_UOM = '101' /* Item*/ THEN (CHRG_DUR * 60.0000) 
                     ELSE 0.0000 END AS DECIMAL(18,4)) / 60.0000) AS CHRG_DUR
      ,SUM(ZEROIFNULL(MBCD.CHRG_AMT)) AS CHRG_AMT
      ,SUM(ZEROIFNULL(MBCD.DISC_AMT)) AS DISC_AMT
      ,SUM(ZEROIFNULL(MBCD.AFTR_DISC_AMT)) AS AFTR_DISC_AMT
      ,SUM(ZEROIFNULL(MBCD.TAX_RATE)) AS TAX_RATE
      ,SUM(ZEROIFNULL(MBCD.TAX_AMT)) AS TAX_AMT  
FROM  ${DB_AGG}.MNTH_BILL_CHRG_DETL AS MBCD
WHERE MBCD.BILL_PERD = ${PREV_MONTH_ID}
AND   MBCD.BILL_CYC_ID = ${CYCLE_NO}
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      BILL_PERD
      ,INV_MNTH
      ,BILL_CYC_ID
      ,PROD_ID
      ,BILL_TYPE_CD
      ,SBSCRPN_CLASS_CD
      ,SBSCRPN_STAT_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,ACCT_STAT_CD
      ,USG_FLAG
      ,USG_SRVC_PROD_ID
      ,PROD_RANGE_ID
      ,OFFER_RANGE_NM
      ,MAIN_OFFER_ID
      ,CHRG_PROD_ID
      ,CHRG_OFFER_ID
      ,PKG_ROLL_FLAG
      ,DEFND_VAL_ID
      ,BILL_SHRE_FLAG
      ,TXN_CNT
      ,ACTL_DUR
      ,CHRG_DUR
      ,CHRG_AMT
      ,DISC_AMT
      ,AFTR_DISC_AMT
      ,TAX_RATE
      ,TAX_AMT
      ,CO_TYPE_CD
      ,USAGE_TYPE
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID 
      ,BUSINESS_DATE
)
SELECT BILL_PERD
      ,INV_MNTH
      ,BILL_CYC_ID
      ,PROD_ID
      ,BILL_TYPE_CD
      ,SBSCRPN_CLASS_CD
      ,SBSCRPN_STAT_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,ACCT_STAT_CD
      ,USG_FLAG
      ,USG_SRVC_PROD_ID
      ,PROD_RANGE_ID
      ,OFFER_RANGE_NM
      ,MAIN_OFFER_ID
      ,CHRG_PROD_ID
      ,CHRG_OFFER_ID
      ,PKG_ROLL_FLAG
      ,DEFND_VAL_ID
      ,BILL_SHRE_FLAG
      ,TXN_CNT
      ,ACTL_DUR
      ,CHRG_DUR
      ,CHRG_AMT
      ,DISC_AMT
      ,AFTR_DISC_AMT
      ,TAX_RATE
      ,TAX_AMT
      ,CO_TYPE_CD
      ,USAGE_TYPE
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TMP_MNTH_BILL_CHRG
;
