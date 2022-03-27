/*------------------------------------------------------------------------------
-- Script Name    : Export_SME_GROUP.sql 
-- Description    : export list of group code who are under SME group that active in previous month.
-- Script Author  : Sunisa N.
-- Created Date   : 2019-02-11
-- Change Log     :
-- 2019-08-14     : Q108859 B2B UpsellDownsell Revenue Report 
--                  - Filter only SME (segment code = 2000, 3000)   
--                  - Add columns Sales Man Code
--                  - Change order by column
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Header
SELECT
    'Segment Code'                              ,
    'Sales Team Name'                           ,
    'Sales Man Code'                            ,
    'Sales Man Name'                            ,
    'Master Group Code'                         ,
    'Master Group Name'                         ,
    'Group Code'                                ,
    'Group Name'                                ,
    'Count (BRN No.)'                           ,
    'Count (Customer No.)'                      ,
    'Count (Subscriber)'                        ,
    'Account Type Name'                         ,
    'Summary Avg. 3M Usage Voice (min)'         ,
    'Summary Avg. 3M Usage SMS'                 ,
    'Summary Avg. 3M Usage MMS'                 ,
    'Summary Avg. 3M Usage Data (GB)'           ,
    'Summary Fix pay (Main Pk)'                 ,
    'Summary Fix pay (Additional Pk)'           ,
    'Summary Bundle Device Fee'                 ,
    'Summary Leasing Device Fee'                ,
    'Summary Excess charge'                     ,
    'Compare excess charge to main fee (%)'     ,
    'Count Bundling Handset (Brand)'            ,
    'Count Bundling Handset (Model)'            ,
    'Maximum AOU (day)'                         ,
    'Minimum Pro Expire Date'                   ,
    'Count Pro Expire Sub in 3 months'          ,
    'Minimum Actual Expiry Date (Bundle)'       ,
    'Count Actual Expiry sub 3 months (Bundle)' ,
    'Summary Invoice Revenue (Last Month)'      ,
    'Summary Invoice Revenue (Previous Month)'  ,
    'Compare with previous invoice (%)'         ,
    'Summary Overdue > 30D'                     ,
    'Count Gross Add(Subscriber)'               ,
    'Count Churn(Subscriber)'                   ,
    'Net-Ad(Subscriber)'                        ,
    'Summary Gross Add(Pack Fee)'               ,
    'Summary Churn(Pack Fee)'                   ,
    'Net-Ad(Pack Fee)'
;

--Data
SELECT
	 COALESCE(TRIM(CAST(GRP.CORP_SGMT_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(GRP.SLTM_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(GRP.SLMN_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(GRP.SLMN_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(MGN.MAST_GRP_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(MGN.MAST_GRP_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(GRP.CORP_GRP_CD  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(GRP.CORP_NM  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_BRN_NUM  AS VARCHAR(255))),'') 
    ,COALESCE(TRIM(CAST(CNT_ACCT_ID  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(CNT_SUBR_ID  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(GRP.ACCT_TYPE_NM),'') 
	,COALESCE(TO_CHAR(SUM_VC_DOM_MOU_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_SMS_DOM_CNT_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_MMS_DOM_CNT_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_DATA_DOM_GB_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_MAIN_FEE_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_ADDL_FEE_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_DVC_BNDL_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_DVC_LEAS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CURR_USG_EXCESS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(COMP_EXCESS_CHARG::DECIMAL(18,2)),'') 
	,COALESCE(TRIM(CAST(DVC_BNDL_BRND  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(DVC_BNDL_MODL  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(MAX_AOU_DAY),'') 
	,COALESCE(TO_CHAR(MIN_PRO_EXPR_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TRIM(CAST(CNT_PRO_EXPR_SUBR  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(MIN_ACTL_EXPR_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TO_CHAR(CNT_ACTL_EXPR_SUBR),'') 
	,COALESCE(TO_CHAR(SUM_CURR_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_PREV_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(COMP_INV_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_OVERDUE30D_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TRIM(CAST(SUM_GA_FLG  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(SUM_CHURN_FLG  AS VARCHAR(255))),'') 
	,COALESCE(TRIM(CAST(NET_ADD_SUBR  AS VARCHAR(255))),'') 
	,COALESCE(TO_CHAR(SUM_GROSS_ADD::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SUM_CHURN::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(NET_ADD_PACK::DECIMAL(18,2)),'') AS TXT
FROM 
(
SELECT 
	 CORP_SGMT_CD
	,SLTM_NM
	,SLMN_CD
	,SLMN_NM
	,CORP_GRP_CD
    ,COALESCE(CORP_NM,'') AS CORP_NM
	,COUNT(DISTINCT BRN_NUM) AS CNT_BRN_NUM
    ,COUNT(DISTINCT ACCT_ID) AS CNT_ACCT_ID
	,COUNT(DISTINCT SUBR_ID) AS CNT_SUBR_ID
	,UPPER(ACCT_TYPE_NM)     AS ACCT_TYPE_NM
	,SUM(VC_DOM_MOU_AVG3M)   AS SUM_VC_DOM_MOU_AVG3M
	,SUM(SMS_DOM_CNT_AVG3M)  AS SUM_SMS_DOM_CNT_AVG3M
	,SUM(MMS_DOM_CNT_AVG3M)  AS SUM_MMS_DOM_CNT_AVG3M
	,SUM(DATA_DOM_MB_AVG3M)/1024.00  AS SUM_DATA_DOM_GB_AVG3M
	,SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) AS SUM_CURR_MAIN_FEE_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN ADDL_PKG_FEE ELSE 0 END) AS SUM_CURR_ADDL_FEE_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_DVC_BNDL_AMT ELSE 0 END) AS SUM_CURR_DVC_BNDL_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_DVC_LEAS_AMT ELSE 0 END) AS SUM_CURR_DVC_LEAS_AMT
	,SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_USG_EXCESS_AMT ELSE 0 END) AS SUM_CURR_USG_EXCESS_AMT
  -- ,(CASE WHEN SUM_CURR_MAIN_FEE_AMT > 0 THEN (SUM_CURR_USG_EXCESS_AMT/CAST(SUM_CURR_MAIN_FEE_AMT AS DECIMAL(18,4))) * 100 ELSE 0 END)  AS COMP_EXCESS_CHARG
  ,(CASE WHEN SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) > 0 THEN (SUM(CASE WHEN CHURN_FLG = 0 THEN CURR_USG_EXCESS_AMT ELSE 0 END)/CAST(SUM(CASE WHEN CHURN_FLG = 0 THEN MAIN_PKG_FEE ELSE 0 END) AS DECIMAL(18,4))) * 100 ELSE 0 END)  AS COMP_EXCESS_CHARG	
	,COUNT(DISTINCT DVC_BNDL_BRND) AS DVC_BNDL_BRND
	,COUNT(DISTINCT DVC_BNDL_MODL) AS DVC_BNDL_MODL
	,MAX(AOU_DAY) AS MAX_AOU_DAY
	,MIN(CURR_PKG_END_DT) AS MIN_PRO_EXPR_DT
	,SUM(MAIN_PKG_EXPR_IN_3M ) AS CNT_PRO_EXPR_SUBR
	,MIN(LEAS_END_DT) AS MIN_ACTL_EXPR_DT
	,SUM(LEAS_EXPR_IN_3M) AS CNT_ACTL_EXPR_SUBR
	,SUM(GA_FLG) AS SUM_GA_FLG
	,SUM(CHURN_FLG) AS SUM_CHURN_FLG
	,SUM(GA_FLG) - SUM(CHURN_FLG) AS NET_ADD_SUBR
	,SUM(CASE WHEN GA_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END ) AS SUM_GROSS_ADD
	,SUM(CASE WHEN CHURN_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END )  AS SUM_CHURN
	-- ,(SUM_GROSS_ADD - SUM_CHURN) AS NET_ADD_PACK
  ,(SUM(CASE WHEN GA_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END ) - SUM(CASE WHEN CHURN_FLG = 1  THEN COALESCE(MAIN_PKG_FEE,0) ELSE 0 END )) AS NET_ADD_PACK
FROM ${TGTVDB}.MNTH_CORP_ANLS
WHERE MNTH_ID = ${G_MNTH}
  AND CORP_SGMT_CD IN ('2000', '3000') 
GROUP BY 1,2,3,4,5,6,10
) GRP
JOIN
(
SELECT 
         CORP_SGMT_CD
        ,SLTM_NM
        ,SLMN_CD
        ,CORP_GRP_CD
        ,ACCT_TYPE_NM
        ,SUM(CURR_INV_AMT) AS SUM_CURR_INV_AMT  
        ,SUM(PREV_INV_AMT) AS SUM_PREV_INV_AMT
        --,(CASE WHEN SUM_PREV_INV_AMT > 0 THEN (SUM_CURR_INV_AMT /CAST(SUM_PREV_INV_AMT AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_INV_AMT8
        ,(CASE WHEN SUM(PREV_INV_AMT) > 0 THEN (SUM(CURR_INV_AMT) /CAST(SUM(PREV_INV_AMT) AS DECIMAL(18,4)))*100 ELSE 0 END)  AS COMP_INV_AMT
        ,SUM(OVERDUE30D_AMT) AS SUM_OVERDUE30D_AMT
FROM 
(
  SELECT DISTINCT
           CORP_SGMT_CD
          ,SLTM_NM
          ,SLMN_CD
          ,CORP_GRP_CD
          ,ACCT_ID
          ,UPPER(ACCT_TYPE_NM) AS ACCT_TYPE_NM
          ,CURR_INV_AMT  
          ,PREV_INV_AMT
          ,OVERDUE30D_AMT
  FROM  ${TGTVDB}.MNTH_CORP_ANLS
  WHERE MNTH_ID = ${G_MNTH}
    AND CORP_SGMT_CD IN ('2000', '3000') 
)  LVL_CUST
GROUP BY 1,2,3,4,5
) INV
   ON GRP.CORP_SGMT_CD = INV.CORP_SGMT_CD
  AND GRP.SLTM_NM      = INV.SLTM_NM
  AND GRP.SLMN_CD      = INV.SLMN_CD
  AND GRP.CORP_GRP_CD  = INV.CORP_GRP_CD
  AND GRP.ACCT_TYPE_NM = INV.ACCT_TYPE_NM
LEFT JOIN ${TGTVDB}.ODS_DEF_MAST_GRP_NM MGN
   ON  GRP.CORP_GRP_CD =  MGN.CORP_GRP_CD
ORDER BY 1,2,3,5,6,7,8 
;


