/*#######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_MNTH_UNEARN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_MNTH_UNEARN
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Unearn
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-Unearn
#  Target Table  :  DTPVTA.MNTH_UNEARN
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.      2022-09-19         Initial Version
#  1.1       Kosin Y.         2022-11-03         Revenue_From_Content_Debt_Charged Add condition for Exclude DOB-Partial Charge Back
#  1.2       Kosin Y.         2022-12-12         Remove 
#													- Revenue_From_Content_Debt_Charged
#													- Adjust_for_Content_Partial_Charge
#  ---------------------------------------------------------------------
########################################################################*/

----- STEP 1
----- Positive Negative Adjust Problem  ----
CREATE LOCAL TEMPORARY TABLE TMP_POST_NEG_PROB ON COMMIT PRESERVE ROWS AS 
(
SELECT TO_CHAR(ADJ.BUSINESS_DATE,'YYYYMM')::INT AS MNTH_ID,
       (SUM(CASE WHEN ADJ.ADJ_AMT < 0 ---- Negative 
	             AND ADJ.ADJ_RSN_CD IN ('7000','7003','1') THEN ADJ.ADJ_AMT 
	   END)*100/107)::DECIMAL(18,2) AS Negative_Problem_Free_Airtime_Other,
       (SUM(CASE WHEN ADJ.ADJ_AMT < 0 ---- Negative
	             AND ADJ.ADJ_RSN_CD:: VARCHAR(18) LIKE('4%') THEN ADJ.ADJ_AMT
       END)*100/107)::DECIMAL(18,2) AS Negative_Problem_Free_Airtime_4xxx,
       (SUM(CASE WHEN ADJ.ADJ_AMT >= 0 ---- Positive
	             AND ADJ.ADJ_RSN_CD:: VARCHAR(18) LIKE('4%') THEN ADJ.ADJ_AMT
       END)*100/107)::DECIMAL(18,2) AS Positive_Problem_Free_Airtime_4xxx,
       (SUM(CASE WHEN ADJ.ADJ_AMT < 0 ---- Negative
	             AND ADJ.ADJ_RSN_CD:: VARCHAR(18) LIKE('1%') THEN ADJ.ADJ_AMT
       END)*100/107)::DECIMAL(18,2) AS Adjust_for_HOL_Proserm_Rectify_By_RTR
	   
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_POCKET_DAILY AS ADJ 
INNER JOIN ${DB_ODS}.DIM_CBS_ACCOUNT_TYPE AS ACCT
ON  ADJ.POCKT_CD = ACCT.ACCOUNTTYPE
AND ACCT.FILE_DATE = DATE '${MONTH_LDATE}'
WHERE 1 = 1
AND ADJ.BUSINESS_DATE  BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
AND ADJ.USG_SRVC_TYPE_CD IN ('3906','3919') 
AND ADJ.SUBR_TYPE = 'Prepaid'
GROUP BY 1
);

----- STEP 2
---- Revenue_From_Content_Debt_Charged ----
/*
CREATE LOCAL TEMPORARY TABLE TMP_CPA_PARTIAL ON COMMIT PRESERVE ROWS AS 
( 
SELECT TO_CHAR(RETN.BUSINESS_DATE,'YYYYMM') AS MNTH_ID,
      (SUM(RETN.RETURN_AMT)*100/107)::DECIMAL(18,2) AS Revenue_From_Content_Debt_Charged

FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY AS RETN 
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS PCN
	ON  RETN.MSISDN = PCN.SUBR_NUMB
	AND RETN.ACCT_ID = PCN.CUST_NUMB
	AND RETN.RETURN_TMSTMP BETWEEN PCN.SWON_DTTM
	AND IFNULL(PCN.SWOF_DTTM, CAST('9999-12-31 23:59:59' AS TIMESTAMP(0)))
LEFT JOIN DTPVTA.MAPP_SRVC_PROFL AS MSP
	ON TRIM(RETN.SRVC_PROD_CD)  = TRIM(MSP.SRVC_PROD_ID)
LEFT JOIN DTPVTB.DWR_DPDP_PRODUCT_PROFILE_REPORT_DOB_PARTIAL_HIST AS DPDP
	ON MSP.SRVC_ID = DPDP.TARIFF_CODE_FOR_TRX_USAGE_FEE 
	AND DATE '${MONTH_LDATE}' BETWEEN CAST(DPDP.SUBSCRIBE_START_TIME AS DATE) AND CAST(DPDP.SUBSCRIBE_END_TIME AS DATE) 
	AND DATE '${MONTH_LDATE}' BETWEEN CAST(DPDP.RCRD_STRT_DT AS DATE) AND CAST(DPDP.RCRD_END_DT AS DATE)
WHERE RETN.BUSINESS_DATE BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
AND RETN.SUBR_TYPE = 'Prepaid'
AND RETN.USG_SRVC_TYPE_CD = '1600'
AND DPDP.TARIFF_CODE_FOR_TRX_USAGE_FEE IS NULL
GROUP BY 1
);

----- STEP 3
CREATE LOCAL TEMPORARY TABLE TMP_119 ON COMMIT PRESERVE ROWS AS 
(
SELECT TO_CHAR(DAY_ID,'YYYYMM') AS MNTH_ID,
       SUM(EXCL_VAT) AS CHRG_AMT_EXC_VAT
FROM ${DB_AGG}.DAIL_USAG_PRP_REV_INFO
WHERE DAY_ID  BETWEEN  DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
AND USG_SRVC_PROD_ID IN ('1828','1800')  ---- RBT , CPA_SMS
GROUP BY 1
);

----- STEP 3
CREATE LOCAL TEMPORARY TABLE TMP_COMMON_119 ON COMMIT PRESERVE ROWS AS 
(
SELECT TO_CHAR(DATA_DT,'YYYYMM') AS MNTH_ID,
       (SUM(NTWK_ACTY_CHRG_AMT)*100/107)::DECIMAL(18,2) AS CHRG_AMT_EXC_VAT
FROM ${DB_COMMON}.USG_A_USAGE_DAILY_PRE 
WHERE USG_SRVC_PROD_ID IN ('1800','1828') ---- RBT , CPA_SMS
AND DATA_DT BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
GROUP BY 1
);

----- STEP 5
CREATE LOCAL TEMPORARY TABLE TMP_CONTENT_CHARGED ON COMMIT PRESERVE ROWS AS
( 
SELECT PROB.*,
       COMMON.CHRG_AMT_EXC_VAT - TMP1.CHRG_AMT_EXC_VAT  AS Adjust_for_Content_Partial_Charge,
       CPA.Revenue_From_Content_Debt_Charged
	   
FROM TMP_119 TMP1
INNER JOIN TMP_COMMON_119 COMMON
ON TMP1.MNTH_ID = COMMON.MNTH_ID
INNER JOIN TMP_CPA_PARTIAL CPA
ON TMP1.MNTH_ID = CPA.MNTH_ID
INNER JOIN TMP_POST_NEG_PROB PROB
ON TMP1.MNTH_ID = PROB.MNTH_ID
);
*/

----- STEP 6
-------  RFLLL PRE2POST CDR VS CYCLE  -------
--- REFILL TRX  ----
CREATE LOCAL TEMPORARY TABLE TMP_REFILL_TRX ON COMMIT PRESERVE ROWS AS 
(
SELECT TO_CHAR(RFLL_DT,'YYYYMM') AS MNTH_ID, 
       SUM((NO_OF_RFLL*RFLL_SELL_AMT)*100/107)::DECIMAL(18,4) AS Adjust_Lost_From_HOL_Reversal_Topup -- TOPUP_EXCL_VAT
FROM ${DB_AGG}.FCT_DAIL_RFLL
WHERE RFLL_DT BETWEEN  DATE '${MONTH_FDATE}'  AND  DATE '${MONTH_LDATE}'
AND RFLL_TYPE_CD = '7' ---- dtac Refills Happy
GROUP BY 1
);

------------------------------------------------------------------------------------------
-- DTPVTA.MNTH_UNEARN
------------------------------------------------------------------------------------------
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
       MNTH_ID
      ,ADJUST_LOST_FROM_HOL_REVERSAL_TOPUP 
      ,NEGATIVE_PROBLEM_FREE_AIRTIME_OTHER
      ,NEGATIVE_PROBLEM_FREE_AIRTIME_4XXX
      ,POSITIVE_PROBLEM_FREE_AIRTIME_4XXX
      ,ADJUST_FOR_HOL_PROSERM_RECTIFY_BY_RTR
      ,ADJUST_FOR_CONTENT_PARTIAL_CHARGE
      ,REVENUE_FROM_CONTENT_DEBT_CHARGED
      ,BUSINESS_DATE
)
SELECT CNT.MNTH_ID
      ,SUM(TRX.Adjust_Lost_From_HOL_Reversal_Topup)   AS ADJUST_LOST_FROM_HOL_REVERSAL_TOPUP
      ,SUM(CNT.Negative_Problem_Free_Airtime_Other)   AS NEGATIVE_PROBLEM_FREE_AIRTIME_OTHER
      ,SUM(CNT.Negative_Problem_Free_Airtime_4xxx)    AS NEGATIVE_PROBLEM_FREE_AIRTIME_4XXX
      ,SUM(CNT.Positive_Problem_Free_Airtime_4xxx)    AS POSITIVE_PROBLEM_FREE_AIRTIME_4XXX
      ,SUM(CNT.Adjust_for_HOL_Proserm_Rectify_By_RTR) AS ADJUST_FOR_HOL_PROSERM_RECTIFY_BY_RTR
      ,0.00                                           AS ADJUST_FOR_CONTENT_PARTIAL_CHARGE
      ,0.00                                           AS REVENUE_FROM_CONTENT_DEBT_CHARGED
      ,DATE '${DATE_DATE}' AS BUSINESS_DATE

FROM TMP_CONTENT_CHARGED CNT
INNER JOIN TMP_REFILL_TRX TRX
ON CNT.MNTH_ID = TRX.MNTH_ID
GROUP BY 1
;
