/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_T_PAYMENT_ADJUSTMENT_DETAIL_DAILY_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_T_PAYMENT_ADJUSTMENT_DETAIL_DAILY 
#  Team          :  BI
#  Developer     :  Kosin Yodped
#  SA            :  Gun Thep-injai
#  Description   :  Summay Payment Adjustment Daily Detail. 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTC.PMT_T_PAYMENT_ADJUSTMENT_DETAIL_DAILY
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Gun.T            2020-09-29         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    PMT_ID 
    ,PMT_REFN_LN_ID 
    ,PMT_TYPE_CD 
    ,USG_SRVC_TYPE_CD 
    ,ADJ_AMT 
    ,ADJ_TAX_AMT  
    ,COMP_CD
    ,BUSINESS_DATE  
)
SELECT
      (CASE WHEN LTRX.RECEIPT_NO IS NOT NULL THEN
            CASE WHEN LTRX.EXT_PROPERTY LIKE '%ISPFRECEIPTACCOUNT%'
                  THEN LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)||'_'||LTRX.ACCT_ID::INTEGER
            ELSE LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)
            END
      ELSE LTRX.COMP_CD||'_'||LTRX.TRANS_ID::INTEGER
      END)::VARCHAR(150) AS PMT_ID 
      ,LTRXD.INVOICE_DETAIL_ID AS PMT_REFN_LN_ID
      ,LTRXD.TRANS_TYPE AS PMT_TYPE_CD
      ,LTRXD.INVOICE_SERVICE_TYPE AS USG_SRVC_TYPE_CD 
      ,SUM(LTRXD.TRX_AMT / 10000.0) AS ADJ_AMT
      ,SUM(LTRXD.TAX_AMT / 10000.0) AS ADJ_TAX_AMT 
      ,LTRX.COMP_CD  
      ,CAST(LTRX.BUSINESS_DATE  AS DATE) AS BUSINESS_DATE
FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX     AS LTRX 
INNER JOIN ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL AS LTRXD
      ON LTRX.LOG_ID  = LTRXD.LOG_ID 
      AND LTRX.COMP_CD = LTRXD.COMP_CD 
INNER JOIN ${DB_BASE}.DWR_CBS_AR_DIC_TRX_TYPE AS DTT 
      ON LTRXD.TRANS_TYPE = DTT.TRANS_TYPE
	  AND LTRXD.COMP_CD = DTT.COMP_CD 
WHERE  1=1  
AND DTT.TRANS_TYPE IN ('CNT', 'PCA', 'CIV')
AND LTRX.TRANS_TYPE <> 'BLL'
AND LTRX.BUSINESS_DATE = DATE '${DATE_DATE}'
GROUP BY 1,2,3,4,7,8;
