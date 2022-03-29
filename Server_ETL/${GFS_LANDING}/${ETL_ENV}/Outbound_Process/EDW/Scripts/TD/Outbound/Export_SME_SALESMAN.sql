/*------------------------------------------------------------------------------
-- Script Name    : Export_SME_SALESMAN.sql 
-- Description    : export list of SALES Man who taking care SME customer that active in previous month.
-- Script Author  : Sunisa N.
-- Created Date   : 2019-02-11
-- Change Log     :
-- 2019-08-14     : Q108859 B2B UpsellDownsell Revenue Report  
--                  - Filter only SME (segment code = 2000, 3000)  
--                  - Add columns Sales Man Code
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header
SELECT
    'Sales Team Name'                             ,
    'Sales Man Code'                              ,
    'Sales Man Name'                              ,
    'Count (Master Group Code)'                   ,
    'Count (Group Code)'                          ,
    'Count (Customer No.)'                        ,
    'Count (Subscriber)'                          ,
    'Summary Fix pay (Main Pk)'                   ,
    'Summary Fix pay (Additional Pk)'             ,
    'Summary Bundle Device Fee'                   ,
    'Summary Leasing Device Fee'                  ,
    'Summary Excess charge'                       ,
    'Compare excess charge to main fee (%)'       ,
    'Count Branding Handset'                      ,
    'Count Pro Expire Sub in 3 months'            ,
    'Minimum Actual Expiry sub 3 months (Bundle)' ,
    'Summary Invoice Revenue (Last Month)'        ,
    'Summary Invoice Revenue (previous month)'    ,
    'Compare with previous invoice (%)'           ,
    'Summary Overdue > 30D'                       ,
    'Count Gross Add(Subscriber)'                 ,
    'Count Churn(Subscriber)'                     ,
    'Net-Ad(Subscriber)'                          ,
    'Summary Gross Add(Pack Fee)'                 ,
    'Summary Churn(Pack Fee)'                     ,
    'Net-Ad(Pack Fee)'
;

--Data
SELECT 
	 COALESCE(TRIM(CAST(SLMN.SLTM_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(SLMN.SLMN_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(SLMN.SLMN_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_MAST_GRP_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_CORP_GRP_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_ACCT_ID  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_SUBR_ID  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(SUM_CURR_MAIN_FEE_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_ADDL_FEE_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_DVC_BNDL_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_DVC_LEAS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_USG_EXCESS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(COMP_EXCESS_CHARG::DECIMAL(18,2)),'') 
	,COALESCE(TRIM(CAST(CNT_DVC_BNDL_BRND  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_PRO_EXPR_SUBR  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(MIN_ACTL_EXPR_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TO_CHAR(SUM_CURR_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_PREV_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(COMP_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_OVERDUE30D_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TRIM(CAST(SUM_GA_FLG  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(SUM_CHURN_FLG  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(NET_ADD_SUBR  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(SUM_GROSS_ADD::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CHURN::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(NET_ADD_PACK::DECIMAL(18,2)),'')  
FROM 
(
SELECT 
     SLTM_NM
	,SLMN_CD
	,SLMN_NM
	,COUNT(DISTINCT MGN.MAST_GRP_CD) AS CNT_MAST_GRP_CD
	,COUNT(DISTINCT SME.CORP_GRP_CD) AS CNT_CORP_GRP_CD
	,COUNT(DISTINCT ACCT_ID) AS CNT_ACCT_ID
	,COUNT(DISTINCT SUBR_ID) AS CNT_SUBR_ID
	,SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) AS SUM_CURR_MAIN_FEE_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN ADDL_PKG_FEE ELSE 0 END) AS SUM_CURR_ADDL_FEE_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_DVC_BNDL_AMT ELSE 0 END) AS SUM_CURR_DVC_BNDL_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_DVC_LEAS_AMT ELSE 0 END) AS SUM_CURR_DVC_LEAS_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_USG_EXCESS_AMT ELSE 0 END) AS SUM_CURR_USG_EXCESS_AMT
	-- ,(CASE WHEN SUM_CURR_MAIN_FEE_AMT > 0 THEN (SUM_CURR_USG_EXCESS_AMT/CAST(SUM_CURR_MAIN_FEE_AMT AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_EXCESS_CHARG
  ,(CASE WHEN SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) > 0 THEN (SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_USG_EXCESS_AMT ELSE 0 END)/CAST(SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_EXCESS_CHARG
	,COUNT(DISTINCT DVC_BNDL_BRND) AS CNT_DVC_BNDL_BRND
	,SUM(MAIN_PKG_EXPR_IN_3M) AS CNT_PRO_EXPR_SUBR
	,MIN(CASE WHEN LEAS_EXPR_IN_3M =  1  THEN LEAS_END_DT  END) AS MIN_ACTL_EXPR_DT
	,SUM(GA_FLG) AS SUM_GA_FLG
	,SUM(CHURN_FLG) AS SUM_CHURN_FLG
	,SUM(GA_FLG) - SUM(CHURN_FLG) AS NET_ADD_SUBR
	,SUM(CASE WHEN GA_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END ) AS SUM_GROSS_ADD
	,SUM(CASE WHEN CHURN_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END )  AS SUM_CHURN
	-- ,(SUM_GROSS_ADD - SUM_CHURN) AS NET_ADD_PACK
  ,(SUM(CASE WHEN GA_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END ) - SUM(CASE WHEN CHURN_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END )) AS NET_ADD_PACK
FROM ${TGTVDB}.MNTH_CORP_ANLS SME
LEFT JOIN ${TGTVDB}.ODS_DEF_MAST_GRP_NM AS MGN
   ON SME.CORP_GRP_CD  = MGN.CORP_GRP_CD
WHERE MNTH_ID = ${G_MNTH}
  AND CORP_SGMT_CD IN ('2000', '3000') 
GROUP BY 1,2,3
) SLMN
JOIN
(
SELECT
     SLTM_NM
    ,SLMN_CD
    ,SUM(CURR_INV_AMT) AS SUM_CURR_INV_AMT
    ,SUM(PREV_INV_AMT) AS SUM_PREV_INV_AMT
    -- ,(CASE WHEN SUM_PREV_INV_AMT > 0 THEN (SUM_CURR_INV_AMT /CAST(SUM_PREV_INV_AMT AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_INV_AMT
    ,(CASE WHEN SUM(PREV_INV_AMT) > 0 THEN (SUM(CURR_INV_AMT) /CAST(SUM(PREV_INV_AMT) AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_INV_AMT
    ,SUM(OVERDUE30D_AMT) AS SUM_OVERDUE30D_AMT
FROM
(
  SELECT  DISTINCT
       SLTM_NM
      ,SLMN_CD
      ,ACCT_ID
      ,CURR_INV_AMT
      ,PREV_INV_AMT
      ,OVERDUE30D_AMT
  FROM ${TGTVDB}.MNTH_CORP_ANLS
  WHERE MNTH_ID = ${G_MNTH}
    AND CORP_SGMT_CD IN ('2000', '3000') 
) LVL_CUST
GROUP BY 1,2 
) INV  
   ON SLMN.SLTM_NM = INV.SLTM_NM
  AND SLMN.SLMN_CD = INV.SLMN_CD
ORDER BY 1,2
;

