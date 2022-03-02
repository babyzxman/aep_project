/*------------------------------------------------------------------------------
#-- Script Name    : Export_BIRECONCILE_GL.sql
#-- Description    : export file to Operation Report Reconcile
#-- Script Author  : Sunisa N.
#-- Created Date   : 2021-04-02
#-- Change Log     : 
#------------------------------------------------------------------------------*/

SELECT
        'SEQ'||','||
        'GL_Group'||','||
        'GL_Scenario'||','||
        'COMP_CD'||','||
        'ENTRY_DATE'||','||
        'RCPT_AMNT_EXC_VAT'||','||
        'RCPT_VAT'||','||
        'RCPT_AMNT'||','||
        'WTH_AMNT'
;

SELECT  
        GL_SNR.SEQ||','||
        GL_SNR.GL_Group||','||
        GL_SNR.GL_Scenario||','||
        GL_SNR.COMP_CD||','||
        GL_SNR.ENTRY_DATE||','||
        COALESCE(CAST(SUM(ABS(GL_VAL.RCPT_AMNT_EXC_VAT)) AS VARCHAR(100)),'')||','||
        COALESCE(CAST(SUM(ABS(GL_VAL.RCPT_VAT)) AS VARCHAR(100)),'')||','||
        COALESCE(CAST(SUM(ABS(GL_VAL.RCPT_AMNT)) AS VARCHAR(100)),'')||','||
        COALESCE(CAST(SUM(ABS(GL_VAL.WTH_AMNT)) AS VARCHAR(100)),'')
FROM 
(
SELECT  1 SEQ  ,'Payment'    GL_Group,'Payment (Postpaid)'                  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL 
SELECT  2 SEQ  ,'Request'    GL_Group,'Cancel Payment (Postpaid) - Request' GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  3 SEQ  ,'Un-Request' GL_Group,'Cancel Payment (Postpaid) - Reject'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  4 SEQ  ,'Cancel'     GL_Group,'Cancel Payment (Postpaid) - Approved Including BatCH VOID (POSTPAID)'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  5 SEQ  ,'Refund'     GL_Group,'Refund Request (Postpaid)'           GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  6 SEQ  ,'Refund'     GL_Group,'Refund cash out (Postpaid)'          GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  7 SEQ  ,'Refund'     GL_Group,'Refund method change (Postpaid)'     GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  8 SEQ  ,'Adjustment' GL_Group,'Adjustment-CRDRUnpaid (Postpaid)'    GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  9 SEQ  ,'Adjustment' GL_Group,'Payment correction adjustment (Postpaid)'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  10 SEQ ,'Adjustment' GL_Group,'Cancel Adjustment (Postpaid)'        GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  11 SEQ ,'Write-Off'  GL_Group,'Write-off (Postpaid)'                GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  12 SEQ ,'Payment'    GL_Group,'Retailer Recharge (Prepaid)'         GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  13 SEQ ,'Request'    GL_Group,'Cancel Payment (Retailer) - Request' GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  14 SEQ ,'Un-Request' GL_Group,'Cancel Payment (Retailer) - Reject'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  15 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Retailer) - Approved. Including Batch Cancel (Retailer)'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  16 SEQ ,'Payment'    GL_Group,'Prepaid Recharge (Prepaid) Including daily SUMMARY FROM retailer TOP up TO prepaid END customer'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  17 SEQ ,'Payment'    GL_Group,'Prepaid Recharge Debt (Prepaid)'     GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  18 SEQ ,'Request'    GL_Group,'Cancel Payment (Prepaid) - Request'  GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  19 SEQ ,'Un-Request' GL_Group,'Cancel Payment (Prepaid) - Reject'   GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  20 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Prepaid) - Approved Including Batch Cancel (Prepaid)'   GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  21 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Prepaid Debt) - Approved Including Batch Cancel (Prepaid Debt)'   GL_Scenario, 10 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  22 SEQ ,'Payment'    GL_Group,'Payment (Postpaid)'                  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL 
SELECT  23 SEQ ,'Request'    GL_Group,'Cancel Payment (Postpaid) - Request' GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  24 SEQ ,'Un-Request' GL_Group,'Cancel Payment (Postpaid) - Reject'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  25 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Postpaid) - Approved Including Batch Void (Postpaid)'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  26 SEQ ,'Refund'     GL_Group,'Refund Request (Postpaid'            GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  27 SEQ ,'Refund'     GL_Group,'Refund Request (Postpaid)'           GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  28 SEQ ,'Refund'     GL_Group,'Refund cash out (Postpaid)'          GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  29 SEQ ,'Refund'     GL_Group,'Refund method change (Postpaid)'     GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  30 SEQ ,'Adjustment' GL_Group,'Adjustment-CRDRUnpaid (Postpaid)'    GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  31 SEQ ,'Adjustment' GL_Group,'Payment correction adjustment (Postpaid)'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  32 SEQ ,'Adjustment' GL_Group,'Cancel Adjustment (Postpaid)'        GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  33 SEQ ,'Write-Off'  GL_Group,'Write-off (Postpaid)'                GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  34 SEQ ,'Payment'    GL_Group,'Retailer Recharge (Prepaid)'         GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  35 SEQ ,'Request'    GL_Group,'Cancel Payment (Retailer) - Request' GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  36 SEQ ,'Un-Request' GL_Group,'Cancel Payment (Retailer) - Reject'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  37 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Retailer) - Approved. Including Batch Cancel (Retailer)'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  38 SEQ ,'Payment'    GL_Group,'Prepaid Recharge (Prepaid) Including daily SUMMARY FROM retailer TOP up TO prepaid END customer'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  39 SEQ ,'Payment'    GL_Group,'Prepaid Recharge Debt (Prepaid)'     GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  40 SEQ ,'Request'    GL_Group,'Cancel Payment (Prepaid) - Request'  GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  41 SEQ ,'Un-Request' GL_Group,'Cancel Payment (Prepaid) - Reject'   GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  42 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Prepaid) - Approved Including Batch Cancel (Prepaid)'   GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE UNION ALL
SELECT  43 SEQ ,'Cancel'     GL_Group,'Cancel Payment (Prepaid Debt) - Approved Including Batch Cancel (Prepaid Debt)'   GL_Scenario, 20 COMP_CD,'${BUSINESSDATE}'  ENTRY_DATE 
) AS GL_SNR
LEFT JOIN 
(
SELECT 
        CAST('Payment (Postpaid)'  AS VARCHAR(100))  AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD') AS CRTD_DATE 
      , SUM(RCPT_AMNT)           AS RCPT_AMNT_EXC_VAT
      , SUM(RCPT_VAT)            AS RCPT_VAT
      , SUM(RCPT_AMNT+RCPT_VAT)  AS RCPT_AMNT 
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.SBSCRBR_PMT_INFO_UPD51
WHERE DOCM_TYPE_CODE IN ('06','07') 
AND   CRTD_DATE = DATE '${BUSINESSDATE}'  
GROUP BY 1,2,3

UNION ALL

SELECT 
        'Cancel Payment (Postpaid) - Request' AS Scenario
      , COMP_CODE
      , TO_CHAR(REQ_DATE,'YYYY-MM-DD') AS REQ_DATE 
      , SUM(RCPT_AMNT)            AS RCPT_AMNT_EXC_VAT   
      , SUM(RCPT_VAT)             AS RCPT_VAT           
      , SUM(RCPT_AMNT + RCPT_VAT) AS RCPT_AMNT     
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_32
WHERE RCPT_STTS2 = 'O'
AND   REQ_DATE = DATE '${BUSINESSDATE}'   
GROUP BY 1,2,3  

UNION ALL

SELECT 
       'Cancel Payment (Postpaid) - Reject'  AS Scenario 
      , COMP_CODE
      , TO_CHAR(REQ_DATE,'YYYY-MM-DD') AS REQ_DATE 
      , SUM(RCPT_AMNT)            AS RCPT_AMNT_EXC_VAT  
      , SUM(RCPT_VAT)             AS RCPT_VAT           
      , SUM(RCPT_AMNT + RCPT_VAT) AS RCPT_AMNT    
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_11
WHERE RCPT_STTS2 = 'J'
AND   REQ_DATE = DATE '${BUSINESSDATE}'   
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Postpaid) - Approved Including Batch Void (Postpaid)'  AS Scenario 
      , COMP_CODE
      , TO_CHAR(REQ_DATE,'YYYY-MM-DD') AS REQ_DATE 
      , SUM(RCPT_AMNT)            AS RCPT_AMNT_EXC_VAT  
      , SUM(RCPT_VAT)             AS RCPT_VAT           
      , SUM(RCPT_AMNT + RCPT_VAT) AS RCPT_AMNT    
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.SBSCRBR_PMT_REVERSAL_UPD_11
WHERE RCPT_STTS = 'F'
AND   REQ_DATE = DATE '${BUSINESSDATE}'  
GROUP BY 1,2,3

UNION ALL


SELECT  
       'Refund Request (Postpaid)' AS Scenario 
      , COMP_CD COMP_CODE
      , TO_CHAR(RFD_DATE,'YYYY-MM-DD')  AS RFD_DATE 
      , SUM(RCPT_AMT)                AS RCPT_AMNT_EXC_VAT  
      , SUM(RCPT_TAX_AMT)            AS RCPT_VAT           
      , SUM(RCPT_AMT + RCPT_TAX_AMT) AS RCPT_AMNT     
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.CUST_RFD_PMT_INFO
WHERE RFD_RSN_CD IN ( '080001', '080002', '080003', '080004', '080005')
AND   RFD_DATE  = DATE '${BUSINESSDATE}'  
GROUP BY 1,2,3

UNION ALL

SELECT 
        'Refund cash out (Postpaid)' AS Scenario 
      , COMP_CD COMP_CODE
      , TO_CHAR(RFD_DATE,'YYYY-MM-DD')  AS RFD_DATE 
      , SUM(RCPT_AMT)                AS RCPT_AMNT_EXC_VAT  
      , SUM(RCPT_TAX_AMT)            AS RCPT_VAT           
      , SUM(RCPT_AMT + RCPT_TAX_AMT) AS RCPT_AMNT 
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.CUST_RFD_INFO
WHERE RFD_DATE = DATE '${BUSINESSDATE}' 
GROUP BY 1,2,3

UNION ALL

SELECT  
       'Refund method change (Postpaid)' AS Scenario
      , COMP_CD COMP_CODE
      , TO_CHAR(RFD_DATE,'YYYY-MM-DD') AS RFD_DATE 
      , SUM(RCPT_AMT)                AS RCPT_AMNT_EXC_VAT  
      , SUM(RCPT_TAX_AMT)            AS RCPT_VAT           
      , SUM(RCPT_AMT + RCPT_TAX_AMT) AS RCPT_AMNT    
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.CUST_RFD_PMT_INFO
WHERE RFD_RSN_CD IN ( '080008')
AND   RFD_DATE = DATE '${BUSINESSDATE}'  
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Adjustment-CRDRUnpaid (Postpaid)'  AS Scenario
      , COMP_CODE
      , TO_CHAR(adj_dt,'YYYY-MM-DD')  AS ADJ_DT
      , SUM(TMP_DIV) AS RCPT_AMNT_EXC_VAT  
      , SUM(ADJ_VAT) AS RCPT_VAT           
      , SUM(ADJ_AMT) AS RCPT_AMNT         
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.AR_ADJ_CBS
WHERE (DCMNT_TYPE_SRC_CD IN ('08','09') OR ADJ_TYPE_SRC_CD = 'CBF' )
AND   ADJ_DT  = DATE '${BUSINESSDATE}'  
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Payment correction adjustment (Postpaid)' AS Scenario
      , COMP_CODE
      , TO_CHAR(ADJ_DT,'YYYY-MM-DD')  AS ADJ_DT
      , SUM(TMP_DIV) AS RCPT_AMNT_EXC_VAT  
      , SUM(ADJ_VAT) AS RCPT_VAT           
      , SUM(ADJ_AMT) AS RCPT_AMNT      
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.AR_ADJ_CBS
WHERE DCMNT_TYPE_SRC_CD IN ('10','11') 
AND   ADJ_DT = DATE '${BUSINESSDATE}'    
AND   ADJ_TYPE_SRC_CD = 'PCA'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Adjustment (Postpaid)' AS Scenario
      , COMP_CODE
      , TO_CHAR(ADJ_DT,'YYYY-MM-DD')  AS ADJ_DT
      , SUM(TMP_DIV *-1) AS RCPT_AMNT_EXC_VAT  
      , SUM(ADJ_VAT *-1) AS RCPT_VAT           
      , SUM(ADJ_AMT *-1) AS RCPT_AMNT     
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.AR_ADJ_CBS
WHERE ADJ_TYPE_SRC_CD = 'CPC'
AND   ADJ_DT  = DATE '${BUSINESSDATE}'    
GROUP BY 1,2,3


UNION ALL

SELECT 
       'Write-off (Postpaid)'  AS Scenario 
      , COMP_CODE
      , TO_CHAR(WROF_DATE,'YYYY-MM-DD') AS WROF_DATE 
      , SUM(INV_AMT)              AS RCPT_AMNT_EXC_VAT  
      , SUM(INV_TAX_AMT)          AS RCPT_VAT           
      , SUM(INV_AMT+ INV_TAX_AMT) AS RCPT_AMNT          
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.WROF
WHERE WROF_DATE  = DATE '${BUSINESSDATE}'      
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Retailer Recharge (Prepaid)' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD') AS CRTD_DATE
      , SUM(PMT_TXN_AMT)          AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)          AS RCPT_VAT           
      , SUM(PMT_TXN_AMT_INVAT)    AS RCPT_AMNT     
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO
WHERE DCMNT_TYPE_CD = 17
AND   CRTD_DATE = DATE '${BUSINESSDATE}'     
AND   SRC_FLAG  = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Retailer) - Request'  AS Scenario
      , COMP_CODE 
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)               AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)               AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT) AS RCPT_AMNT  
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD2 = 'O'
AND   DCMNT_TYPE_CD = 17
AND   CRTD_DATE = DATE '${BUSINESSDATE}'     
AND   SRC_FLAG  = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Retailer) - Reject' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)                 AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)                 AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT)   AS RCPT_AMNT  
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD2 = 'J'
AND   DCMNT_TYPE_CD = 17
AND   CRTD_DATE = DATE '${BUSINESSDATE}'    
AND   SRC_FLAG  = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT
       'Cancel Payment (Retailer) - Approved. Including Batch Cancel (Retailer)' AS Scenario 
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)                 AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)                 AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT)   AS RCPT_AMNT   
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD = 'F'
AND   DCMNT_TYPE_CD = 17
AND   CRTD_DATE = DATE '${BUSINESSDATE}'       
AND   SRC_FLAG  = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Prepaid Recharge (Prepaid) Including daily SUMMARY FROM retailer TOP up TO prepaid END customer' AS Scenario 
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')
      , SUM(PMT_TXN_AMT)             AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)             AS RCPT_VAT           
      , SUM(PMT_TXN_AMT_INVAT)       AS RCPT_AMNT    
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO
WHERE DCMNT_TYPE_CD IN ('01','02','18','20')
AND   CRTD_DATE = DATE '${BUSINESSDATE}'    
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Prepaid Recharge Debt (Prepaid)'  AS Scenario 
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')
      , SUM(PMT_TXN_AMT)       AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)       AS RCPT_VAT           
      , SUM(PMT_TXN_AMT_INVAT) AS RCPT_AMNT         
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT   
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO
WHERE DCMNT_TYPE_CD = '03'
AND   CRTD_DATE = DATE '${BUSINESSDATE}'     
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Prepaid) - Request' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)               AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)               AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT) AS RCPT_AMNT      
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT   
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD2 = 'O'
AND   REQ_ST_CD <> 'F'
AND   DCMNT_TYPE_CD IN ('01','02','18','20')
AND   CRTD_DATE = DATE '${BUSINESSDATE}'  
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Prepaid) - Reject' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)               AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)               AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT) AS RCPT_AMNT   
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT   
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD2 = 'J'
AND   DCMNT_TYPE_CD IN ('01','02','18','20')
AND   CRTD_DATE = DATE '${BUSINESSDATE}'  
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3 

UNION ALL

SELECT 
       'Cancel Payment (Prepaid) - Approved Including Batch Cancel (Prepaid)' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)               AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)               AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT) AS RCPT_AMNT   
      , SUM(CAST(0 AS DECIMAL(18,4))) AS WTH_AMNT   
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD = 'F'
AND   DCMNT_TYPE_CD IN ('01','02','18','20')
AND   CRTD_DATE = DATE '${BUSINESSDATE}'  
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3

UNION ALL

SELECT 
       'Cancel Payment (Prepaid Debt) - Approved Including Batch Cancel (Prepaid Debt)' AS Scenario
      , COMP_CODE
      , TO_CHAR(CRTD_DATE,'YYYY-MM-DD')  AS CRTD_DATE
      , SUM(PMT_TXN_AMT)                 AS RCPT_AMNT_EXC_VAT  
      , SUM(PMT_VAT_AMT)                 AS RCPT_VAT           
      , SUM(PMT_TXN_AMT + PMT_VAT_AMT)   AS RCPT_AMNT     
      , SUM(CAST(0 AS DECIMAL(18,4)))     AS WTH_AMNT   
FROM  ${DB_OPR}.DAIL_RCPT_STAT_INFO_OPT15
WHERE REQ_ST_CD = 'F'
AND   DCMNT_TYPE_CD = '03'
AND   CRTD_DATE = DATE '${BUSINESSDATE}'      
AND   SRC_FLAG = 'CBS'
GROUP BY 1,2,3 
 
UNION ALL

SELECT
        CASE WHEN TRANS_TYPE IN ('PMA', 'PPM', 'UPA') THEN 'Payment (Postpaid)'
             WHEN TRANS_TYPE IN ('PMR', 'PBP') THEN 'Cancel Payment (Postpaid) - Approved Including Batch Void (Postpaid)'
             WHEN TRANS_TYPE IN ('CNT', 'DNT') THEN 'Adjustment-CRDRUnpaid (Postpaid)'
        END AS  Scenario
      , COMP_CD AS COMP_CODE
      , TO_CHAR(ENTRY_DATE,'YYYY-MM-DD') AS ENTRY_DATE
      , SUM(CAST(0 AS DECIMAL(18,4)))  AS RCPT_AMNT_EXC_VAT
      , SUM(CAST(0 AS DECIMAL(18,4)))  AS RCPT_VAT
      , SUM(CAST(0 AS DECIMAL(18,4)))  AS RCPT_AMNT 
      , SUM(CASE WHEN REPLACE(SPLIT_PART(REGEXP_SUBSTR(EXT_PROPERTY,'"WHTSERVICEFLAG":"[0-9]*"' ),':',2),'"','') = '1' 
                 THEN (CAST(REPLACE(SPLIT_PART(REGEXP_SUBSTR(EXT_PROPERTY,'"WITH_TAX1":"[0-9]*"' ),':',2),'"','') AS DECIMAL(18,4))) 
                     +(CAST(REPLACE(SPLIT_PART(REGEXP_SUBSTR(EXT_PROPERTY,'"WITH_TAX3":"[0-9]*"' ),':',2),'"','') AS DECIMAL(18,4))) 
                     +(CAST(REPLACE(SPLIT_PART(REGEXP_SUBSTR(EXT_PROPERTY,'"WITH_TAX5":"[0-9]*"' ),':',2),'"','') AS DECIMAL(18,4))) 
                 ELSE 0
            END/10000)  AS  WTH_AMNT 
FROM  ${DB_BASE}.DWR_CBS_AR_LOG_TRX 
WHERE CAST(ENTRY_DATE AS DATE) = DATE '${BUSINESSDATE}'   
AND   TRANS_TYPE IN ('PMA', 'PPM', 'UPA', 'PMR', 'PBP','CNT', 'DNT') 
GROUP BY 1,2,3

) AS GL_VAL
ON   GL_SNR.GL_SCENARIO = GL_VAL.SCENARIO
AND  GL_SNR.COMP_CD = GL_VAL.COMP_CODE
GROUP BY GL_SNR.SEQ, GL_SNR.GL_Group, GL_SNR.GL_Scenario, GL_SNR.COMP_CD, GL_SNR.ENTRY_DATE
ORDER BY GL_SNR.SEQ
;

