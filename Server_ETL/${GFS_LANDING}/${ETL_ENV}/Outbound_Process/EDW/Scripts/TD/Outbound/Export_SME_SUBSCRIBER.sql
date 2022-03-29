/*------------------------------------------------------------------------------
-- Script Name    : Export_SME_SUBSCRIBER.sql 
-- Description    : export list of subscriber who are under SME group that active in previous month.
-- Script Author  : Sunisa N.
-- Created Date   : 2019-02-11
-- Change Log     :
-- 2019-08-14     : Q108859 B2B UpsellDownsell Revenue Report 
--                  - Filter only SME (segment code = 2000, 3000) 
--                  - Add columns Sales Team Name (Register) ,Sales Man Code (Register),Sales Man Name (Register), Sales Man Code  ,Master Group Code,Master Group Name ,Switch On Date, Current Package Start Date ,Product Type,Product Sub Type
--                  - Change order by column
-- 2020-09-08 : Nattapon B. On Header remove system table migration to Vertica
------------------------------------------------------------------------------*/

--Haeder
SELECT
    'Segment Code'                          ,
    'Sales Team Name (Register)'            ,
    'Sales Man Code (Register)'             ,
    'Sales Man Name (Register)'             ,
    'Sales Team Name'                       ,
    'Sales Man Code'                        ,
    'Sales Man Name'                        ,
    'Master Group Code'                     ,
    'Master Group Name'                     ,
    'Group Code'                            ,
    'Group Name'                            ,
    'BRN No.'                               ,
    'Account Name'                          ,
    'Customer No.'                          ,
    'Switch On Date'                        ,
    'Subscriber number'                     ,
    'Subscriber Status'                     ,
    'Account Type Name'                     ,
    'Avg. 3M Usage Voice (min)'             ,
    'Avg. 3M Usage SMS'                     ,
    'Avg. 3M Usage MMS'                     ,
    'Avg. 3M Usage Data (GB)'               ,
    'Avg. 3M Main Package Fee'              ,
    'Fix pay (Main Pk)'                     ,
    'Fix pay (Additional Pk)'               ,
    'Bundle Device Fee'                     ,
    'Leasing Device Fee'                    ,
    'Excess charge'                         ,
    'Compare excess charge to main fee (%)' ,
    'Bundling Handset (Brand)'              ,
    'Bundling Handset (Model)'              ,
    'AOU (day)'                             ,
    'Current Package Start Date'            ,
    'Pro Expire Date'                       ,
    'Pro Expire Sub in 3 months'            ,
    'Actual Expiry Date (Bundle)'           ,
    'Actual Expiry sub 3 months (Bundle)'   ,
    'Current PK Group Code'                 ,
    'Current PK Code'                       ,
    'PK Description'                        ,
    'Product Type'                          ,
    'Product Sub Type'
;

--Data
SELECT 
	 COALESCE(TO_CHAR(SME.CORP_SGMT_CD),'')
        ,COALESCE(TO_CHAR(REG.SLTM_NM),'')  
	,COALESCE(TO_CHAR(SME.SLMN_CD_REG),'')
	,COALESCE(TO_CHAR(REG.SLMN_NM),'')
	,COALESCE(TO_CHAR(SME.SLTM_NM),'')  
	,COALESCE(TO_CHAR(SME.SLMN_CD),'')  
	,COALESCE(TO_CHAR(SME.SLMN_NM),'')  
	,COALESCE(TO_CHAR(MGN.MAST_GRP_CD),'')    
	,COALESCE(TO_CHAR(MGN.MAST_GRP_NM),'')  
	,COALESCE(TO_CHAR(SME.CORP_GRP_CD),'')  
	,COALESCE(TO_CHAR(SME.CORP_NM),'')  
	,COALESCE(TO_CHAR(SME.BRN_NUM),'')  
	,TRIM(COALESCE(TO_CHAR(SME.TITL),'')||COALESCE(TO_CHAR(DTPVTB.secureaccess('UNICODE',SME.FRST_NAME)),'')||' '||COALESCE(TO_CHAR(DTPVTB.secureaccess('UNICODE',SME.LAST_NAME)),'')) as ACCT_NM 
	--,COALESCE(TO_CHAR(SME.ACCT_NM),'')  
	,COALESCE(TO_CHAR(SME.ACCT_ID),'')  
	,COALESCE(TO_CHAR(SME.SWON_DT,'YYYY-MM-DD'),'') 
	,COALESCE(TRIM(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SME.MSISDN) AS VARCHAR(255))),'')  
	,COALESCE(TO_CHAR(SME.SBSCRPN_STAT_CD),'')  
	,COALESCE(TRIM(CAST(UPPER(SME.ACCT_TYPE_NM) AS VARCHAR(255))),'')  
	,COALESCE(TO_CHAR(SME.VC_DOM_MOU_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.SMS_DOM_CNT_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.MMS_DOM_CNT_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.DATA_DOM_MB_AVG3M/1024.00::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.MAIN_FEE_AMNT_AVG3M::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.MAIN_PKG_FEE::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.ADDL_PKG_FEE::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.CURR_DVC_BNDL_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.CURR_DVC_LEAS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TO_CHAR(SME.CURR_USG_EXCESS_AMT::DECIMAL(18,2)),'') 
	,COALESCE(TRIM(TO_CHAR((CASE WHEN SME.MAIN_PKG_FEE > 0 THEN (SME.CURR_USG_EXCESS_AMT/CAST(SME.MAIN_PKG_FEE AS DECIMAL(18,4))) *100 ELSE 0 END)::DECIMAL(18,2),'FM999999999999999999.99')),'') 
	,COALESCE(TRIM(CAST(SME.DVC_BNDL_BRND  AS VARCHAR(255))),'')  
	,COALESCE(TRIM(CAST(SME.DVC_BNDL_MODL  AS VARCHAR(255))),'')  
    ,COALESCE(TO_CHAR(SME.AOU_DAY),'') 
	,COALESCE(TO_CHAR(SME.CURR_PKG_START_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TO_CHAR(SME.CURR_PKG_END_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TRIM(TO_CHAR((CASE WHEN SME.MAIN_PKG_EXPR_IN_3M = 1  THEN SME.CURR_PKG_END_DT END)::DATE,'YYYY-MM-DD')),'')  
	,COALESCE(TO_CHAR(SME.LEAS_END_DT,'YYYY-MM-DD'),'')  
	,COALESCE(TRIM(TO_CHAR((CASE WHEN SME.LEAS_EXPR_IN_3M =  1 THEN SME.LEAS_END_DT  END)::DATE,'YYYY-MM-DD')),'')  
	,COALESCE(TO_CHAR(SME.CURR_PKGP_CD),'')  
	,COALESCE(TO_CHAR(SME.CURR_PKG_CD),'')  
	,COALESCE(TO_CHAR(SME.CURR_PKG_NM),'') 
	,COALESCE(TO_CHAR(SRVC.SRVC_TYPE),'')   
	,COALESCE(TO_CHAR(SRVC.SUB_SRVC_TYPE),'') 
FROM ${TGTVDB}.MNTH_CORP_ANLS SME
LEFT JOIN ${TGTVDB}.ODS_DEF_MAST_GRP_NM AS MGN
   ON SME.CORP_GRP_CD  = MGN.CORP_GRP_CD
LEFT JOIN ${TGTVDB}.ODS_DEF_MAST_SRVC_TYPE AS SRVC
   ON SME.CURR_PKG_CD = SRVC.PACK_CD
LEFT JOIN ${TGTVDB}.ODS_DEF_MAST_SALE_REG AS REG
   ON SME.SLMN_CD_REG = REG.SLMN_CD_REG
  AND REG.FLAG = 'S'
WHERE MNTH_ID = ${G_MNTH}
  AND CORP_SGMT_CD IN ('2000', '3000') 
ORDER BY 1,5,6,8,9,10,11,12,14,15,16
;

