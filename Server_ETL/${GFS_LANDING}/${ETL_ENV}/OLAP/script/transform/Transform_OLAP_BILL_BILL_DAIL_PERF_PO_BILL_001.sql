--======================================================================================================================
--Script : Transform_OLAP_BILL_DAIL_PERF_PO_BILL_001.sql
--Project : DTAC - AEP
--Process name : BILL_DAIL_PERF_PO_BILL
--Team : BI
--Developer : Arunee D.
--SA : 
--Description : Postpaid Billing Revenue
------------------------------------------------------------------------------------------------------------------------
--Purpose : SQL Script to Vertica for Preparing T3
--Target Table : ${DB_AGG}.DAIL_PERF_PO_BILL
------------------------------------------------------------------------------------------------------------------------
--DATABASE VARIABLES AND SUBSTITUTE VALUES
--${DB_RUNNING} = VERTICA
--${DB_STAGE}   = DTPVTT
--${DB_ODS}     = DTPVTO
--${DB_AGG}     = DTPVTA
--${DB_TRG}     = DTPVTC
--${DB_COMMON}  = DTPVTC
--${DB_BASE}    = DTPVTB
------------------------------------------------------------------------------------------------------------------------
--Change History:
--Version Changed By Date Descriptions
------------------------------------------------------------------------------------------------------------------------
--1.0  Arunee D.      19-09-2024     Initial Version
--======================================================================================================================

------------------------------------------------------------------------------------------------------------------------
--Insert Data into Ready to Target table - DAIL_PERF_PO_BILL
------------------------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  DAY_ID
 ,INV_MNTH
 ,BILL_CYCLE
 ,ACCT_TYPE
 ,ACCT_CLASS
 ,M2M_FLAG
 ,DVC_BUNDLE_FLAG
 ,SUB_TYPE_NM
 ,BILL_TYPE_NM 
 ,REPORT_CATG
 ,REPORT_SUB_CATG  
 ,USG_SRVC_PROD_NM
 ,CCAATT
 ,TOTL_BILL_AMNT
 ,BUSINESS_DATE
)
SELECT 
  DAY_ID
 ,INV_MNTH
 ,BILL_CYCLE
 ,ACCT_TYPE
 ,ACCT_CLASS
 ,M2M_FLAG
 ,DVC_BUNDLE_FLAG
 ,SUB_TYPE_NM
 ,BILL_TYPE_NM 
 ,REPORT_CATG
 ,REPORT_SUB_CATG  
 ,CASE WHEN REPORT_CATG = 'Total' THEN
       CASE WHEN TOTL_TAX_AMNT = 0 THEN 'Total (Exclude VAT 0%)'
            WHEN TOTL_TAX_AMNT <> 0 THEN 'Total (Exclude VAT 7%)'
       END 
  ELSE USG_SRVC_PROD_NM
  END AS USG_SRVC_PROD_NM
 ,CCAATT
 ,CAST(SUM(TOTL_BILL_AMNT) AS DECIMAL(38,4)) AS TOTL_BILL_AMNT
 ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_AGG}.DAIL_PERF_PO_BILL_SUBR
WHERE INV_MNTH = ${MONTH_ID}
AND BILL_CYCLE = ${CYCLE_NO}
GROUP BY 
   DAY_ID
  ,INV_MNTH
  ,BILL_CYCLE
  ,ACCT_TYPE
  ,ACCT_CLASS
  ,M2M_FLAG
  ,DVC_BUNDLE_FLAG
  ,SUB_TYPE_NM
  ,BILL_TYPE_NM 
  ,REPORT_CATG
  ,REPORT_SUB_CATG  
  ,CASE WHEN REPORT_CATG = 'Total' THEN
        CASE WHEN TOTL_TAX_AMNT = 0 THEN 'Total (Exclude VAT 0%)'
             WHEN TOTL_TAX_AMNT <> 0 THEN 'Total (Exclude VAT 7%)'
        END 
   ELSE USG_SRVC_PROD_NM
   END
  ,CCAATT;
