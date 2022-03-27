-- ======================================================================================================================
-- Script Name    : Transform_OLAP_USAGE_USAGE_MNTH_BILL_USAG_001.sql
-- Project        :
-- Area           : Usage
-- Source table   : DTPVTA.MNTH_BILL_USAG_DETL
-- Target table   : DTPVTA.MNTH_BILL_USAG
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
-- 25-02-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

CREATE LOCAL TEMPORARY TABLE VOL_MNTH_BILL_USAG_DETL
 ON COMMIT PRESERVE ROWS AS
SELECT
       BILL_PERD
      ,BILL_CYC_ID
      ,INV_MNTH
      ,PROD_ID
      ,BILL_TYPE_CD
      ,SBSCRPN_CLASS_CD
      ,SBSCRPN_STAT_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,ACCT_STAT_CD
      ,USG_SRVC_PROD_ID
      ,MAIN_OFFER_ID
      ,CHRG_PROD_ID
      ,PKG_ROLL_FLAG
      ,TRMNG_NTWK_ID
      ,DEFND_VAL_ID
      ,BILL_SHRE_FLAG
      ,CO_TYPE_CD
      ,USG_FLAG
      ,SUM(NCALL) AS NCALL
      ,SUM(NCALL_CHRG) AS NCALL_CHRG
      ,SUM(NCALL_REFUND) AS NCALL_REFUND
      ,SUM(NCALL_POCKET) AS NCALL_POCKET
      ,SUM(ACTL_DUR_MIN) AS ACTL_DUR_MIN
      ,SUM(CHRG_DUR_MIN) AS CHRG_DUR_MIN
      ,SUM(ACTL_VOL) AS ACTL_VOL
      ,SUM(CHRG_VOL) AS CHRG_VOL
      ,SUM(ACTL_AMT) AS ACTL_AMT
      ,SUM(CALL_FRWD_AMNT) AS CALL_FRWD_AMNT
      ,SUM(DISC_AMT) AS DISC_AMT
      ,SUM(AFTR_DISC_AMT) AS AFTR_DISC_AMT	
FROM  ${DB_AGG}.MNTH_BILL_USAG_DETL
WHERE BILL_PERD = '${PREV_MONTH_ID}'
AND   BILL_CYC_ID = '${CYCLE_NO}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19
;

SELECT COUNT(*) FROM VOL_MNTH_BILL_USAG_DETL ;

-----------------------------------------------------------
-- CLEAR DATA BEFORE LOAD TO TARGET
-----------------------------------------------------------
--DELETE FROM ${DB_TRG}.MNTH_BILL_USAG 
--WHERE  BILL_PERD = ${PREV_MONTH_ID}
--AND    BILL_CYC_ID = ${CYCLE_NO};

-----------------------------------------------------------
-- INSERT TO TARGET TABLE  
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 	   
       BILL_PERD
      ,BILL_CYC_ID
      ,INV_MNTH
      ,PROD_ID
      ,BILL_TYPE_CD
      ,SBSCRPN_CLASS_CD
      ,SBSCRPN_STAT_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,ACCT_STAT_CD
      ,USG_SRVC_PROD_ID
      ,MAIN_OFFER_ID
      ,CHRG_PROD_ID
      ,PKG_ROLL_FLAG
      ,TRMNG_NTWK_ID
      ,DEFND_VAL_ID
      ,BILL_SHRE_FLAG
      ,NCALL
      ,NCALL_CHRG
      ,NCALL_REFUND
      ,NCALL_POCKET
      ,ACTL_DUR_MIN
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMT
      ,DISC_AMT
      ,AFTR_DISC_AMT
      ,CO_TYPE_CD
      ,USG_FLAG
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
SELECT A.BILL_PERD
      ,A.BILL_CYC_ID
      ,A.INV_MNTH
      ,A.PROD_ID
      ,A.BILL_TYPE_CD
      ,A.SBSCRPN_CLASS_CD
      ,A.SBSCRPN_STAT_TYPE_CD
      ,A.ACCT_TYPE_CD
      ,A.ACCT_CLASS_CD
      ,A.ACCT_STAT_CD
      ,A.USG_SRVC_PROD_ID
      ,A.MAIN_OFFER_ID
      ,A.CHRG_PROD_ID
      ,A.PKG_ROLL_FLAG
      ,A.TRMNG_NTWK_ID
      ,A.DEFND_VAL_ID
      ,A.BILL_SHRE_FLAG
      ,ZEROIFNULL(A.NCALL)
      ,ZEROIFNULL(A.NCALL_CHRG)
      ,ZEROIFNULL(A.NCALL_REFUND)
      ,ZEROIFNULL(A.NCALL_POCKET)
      ,ZEROIFNULL(A.ACTL_DUR_MIN)
      ,ZEROIFNULL(A.CHRG_DUR_MIN)
      ,ZEROIFNULL(A.ACTL_VOL)
      ,ZEROIFNULL(A.CHRG_VOL)
      ,ZEROIFNULL(A.ACTL_AMT)
      ,ZEROIFNULL(A.DISC_AMT)
      ,ZEROIFNULL(A.AFTR_DISC_AMT)
      ,A.CO_TYPE_CD
      ,A.USG_FLAG
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
      ,'9999-12-31 23:59:59' REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
FROM  VOL_MNTH_BILL_USAG_DETL A;

