/*------------------------------------------------------------------------------
-- Script Name    : Export_DGT_DAIL_PMT_D.sql
-- Description    : export file to landing zone for commission
-- Script Author  : Kosin Y
-- Created Date   : 2021-04-28
-- Change Log :
------------------------------------------------------------------------------*/

--Header
SELECT 
'DTAC_ID'
,'PMT_ID'
,'PAID_DATE'
,'MNTH'
,'SBSCRPN_ID'
,'CHNL_SRC_KEY'
,'CHNL_NM'
,'CHNL_DESC'
,'PMT_BANK_CD'
,'PMT_BANK_NM'
,'PMT_LOC_NM'
,'PAID_AMNT'
,'VAT_AMNT'
,'ADVC_AMT'
,'ADVC_FLAG'
;

--DATA
SELECT
     COALESCE(TO_CHAR(NULL),'') AS DTAC_ID
	,COALESCE(TO_CHAR(PMT_ID),'')
	,COALESCE(TO_CHAR(PAID_DATE),'')
	,COALESCE(TO_CHAR(PAID_DATE,'YYYYMM'),'') AS MNTH
	,COALESCE(TO_CHAR(SBSCRPN_ID),'')
	,COALESCE(TO_CHAR(CHNL_SRC_KEY),'')
	,COALESCE(TO_CHAR(CHNL_NM),'')
	,COALESCE(TO_CHAR(CHNL_DESC),'')
	,COALESCE(TO_CHAR(PMT_BANK_CD),'')
	,COALESCE(TO_CHAR(PMT_BANK_NM),'')
	,COALESCE(TO_CHAR(PMT_LOC_NM),'')
	,COALESCE(TO_CHAR(PAID_AMNT::DECIMAL(18,2)),'')
	,COALESCE(TO_CHAR(VAT_AMNT::DECIMAL(18,2)),'')
	,COALESCE(TO_CHAR(ADVC_AMT::DECIMAL(18,6)),'')
	,COALESCE(TO_CHAR(ADVC_FLAG),'')
FROM ${OLPDB}.DAIL_PMT
WHERE CAST(PAID_DATE AS DATE) = DATE '${BUSINESSDATE}'  
AND (
	PMT_BANK_CD = '318'
 	OR (PMT_BANK_CD = '918' AND CHNL_NM LIKE 'ARGUI%')
 	OR upper(CHNL_DESC) =  'DTAC APP'
) ; 
