/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_T_PAYMENT_ALLOC_DAILY_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_T_PAYMENT_ALLOC_DAILY
#  Team          :  BI
#  Developer     :  Kosin Yodped
#  SA            :  Gun Thep-injai
#  Description   :  Summay Payment Allocation for Invoice 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTC.PMT_T_PAYMENT_ALLOC_DAILY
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
#  1.0       Gun.T            2020-08-09         Initial Version
#  2.0       Naruebej H.      2023-08-15         Fix duplicate record while get PMT_ID value
#  ---------------------------------------------------------------------
########################################################################*/
 
DROP TABLE IF EXISTS ${DB_STAGE}.T_CBS_AR_LOG_TRX_DETAIL_PMT_PTPAD ;

CREATE TABLE ${DB_STAGE}.T_CBS_AR_LOG_TRX_DETAIL_PMT_PTPAD  AS (
	SELECT 
		LTRXD.COMP_CD
		,LTRXD.INVOICE_NO 
		,LTRXD.ENTRY_DATE 
		,CTBE.TRANS_ID
		,LTRXD.CREDIT_ID
		,LTRXD.TRX_AMT
		,LTRXD.TAX_AMT
	    ,DATE '${DATE_DATE}' AS BUSINESS_DATE
	FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL AS LTRXD
	LEFT JOIN ${DB_BASE}.DWR_CBS_AR_CREDIT_BALANCE AS CTBE
		  ON LTRXD.CREDIT_ID = CTBE.CREDIT_ID
		  AND LTRXD.COMP_CD = CTBE.COMP_CD
	WHERE LTRXD.TRANS_TYPE = 'POA'
	  AND LTRXD.INVOICE_SERVICE_TYPE NOT IN ('5201', '5101') 
	  AND CAST(LTRXD.ENTRY_DATE AS DATE)  = DATE '${DATE_DATE}'
) SEGMENTED BY HASH (COMP_CD , INVOICE_NO) ALL NODES;

CREATE LOCAL TEMP TABLE T_CBS_TRX_INV_PMT_REL 
ON COMMIT PRESERVE ROWS AS 
SELECT 
LTRXD.INVOICE_NO 
,LTRXD.TRANS_ID
,LTRXD.COMP_CD
,LTRX.RECEIPT_NO
	,(CASE WHEN LTRX.RECEIPT_NO IS NOT NULL THEN
			CASE WHEN LTRX.EXT_PROPERTY LIKE '%ISPFRECEIPTACCOUNT%'
				 THEN LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)||'_'||CAST(LTRX.ACCT_ID::INTEGER AS VARCHAR(20))
			ELSE LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)
			END
		 ELSE LTRX.COMP_CD||'_'||LTRX.TRANS_ID::INTEGER
		 END)::VARCHAR(150)	PMT_ID
		 ,LTRX.TRANS_TYPE
from ${DB_STAGE}.T_CBS_AR_LOG_TRX_DETAIL_PMT_PTPAD LTRXD
INNER JOIN ${DB_BASE}.DWR_CBS_AR_LOG_TRX AS LTRX
  ON LTRXD.TRANS_ID = LTRX.TRANS_ID
  AND LTRXD.COMP_CD = LTRX.COMP_CD
Limit 1 over(partition by LTRXD.INVOICE_NO ,LTRXD.TRANS_ID
,LTRXD.COMP_CD order by 
CASE WHEN LTRX.RECEIPT_NO IS NOT NULL THEN
	 CASE WHEN LTRX.EXT_PROPERTY LIKE '%ISPFRECEIPTACCOUNT%' THEN 1 ELSE 2 END
	 ELSE 3 
END)
;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	INV_ID
	,HOST_INV_NUM
	,PMT_ID
	,RCPT_HOST_NUM
	,ALLC_DTTM
	,STAT_TYPE_CD
	,STAT_TYPE_DESC
	,ALLC_AMT
	,ALLC_TAX_AMT
	,BUSINESS_DATE
)
SELECT
     IFNULL(EDW_INV.INV_ID, LTRXD.COMP_CD||'_'||LTRXD.INVOICE_NO)					AS INV_ID
    ,LTRXD.INVOICE_NO          														AS HOST_INV_NUM
/*	,(CASE WHEN LTRX.RECEIPT_NO IS NOT NULL THEN
			CASE WHEN LTRX.EXT_PROPERTY LIKE '%ISPFRECEIPTACCOUNT%'
				 THEN LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)||'_'||CAST(LTRX.ACCT_ID::INTEGER AS VARCHAR(20))
			ELSE LTRX.COMP_CD||'_'||Trim(LTRX.RECEIPT_NO)
			END
		 ELSE LTRX.COMP_CD||'_'||LTRX.TRANS_ID::INTEGER
		 END)::VARCHAR(150)															AS PMT_ID */
	,LTRX.PMT_ID	 
    ,LTRX.RECEIPT_NO      															AS RCPT_HOST_NUM
    ,LTRXD.ENTRY_DATE    															AS ALLC_DTTM
    ,(CASE WHEN LTRXD.TRX_AMT < 0 THEN 'N' ELSE 'R' END)::VARCHAR(2)              	AS STAT_TYPE_CD
    ,(CASE WHEN LTRXD.TRX_AMT < 0 THEN 'Normal' ELSE 'Reversal' END)::VARCHAR(10) 	AS STAT_TYPE_DESC
    ,sum(ZeroIfNull(LTRXD.TRX_AMT) + ZeroIfNull(LTRXD.TAX_AMT)) / 10000.0000      	AS ALLC_AMT
    ,sum(ZeroIfNull(LTRXD.TAX_AMT)) / 10000.0000 									AS ALLC_TAX_AMT
    ,LTRXD.BUSINESS_DATE        													AS BUSINESS_DATE
FROM ${DB_STAGE}.T_CBS_AR_LOG_TRX_DETAIL_PMT_PTPAD AS LTRXD
--INNER JOIN ${DB_BASE}.DWR_CBS_AR_LOG_TRX AS LTRX
INNER JOIN T_CBS_TRX_INV_PMT_REL AS LTRX
  ON LTRXD.TRANS_ID = LTRX.TRANS_ID
  AND LTRXD.INVOICE_NO = LTRX.INVOICE_NO
  AND LTRXD.COMP_CD = LTRX.COMP_CD
LEFT JOIN ${DB_BASE}.DEF_EDW_INVOICE AS EDW_INV
	ON LTRXD.INVOICE_NO  = EDW_INV.INV_ID
WHERE LTRX.TRANS_TYPE <> 'BLL'
AND LTRXD.TRX_AMT <> 0
GROUP BY 1,2,3,4,5,6,7,10 ;

DROP TABLE IF EXISTS ${DB_STAGE}.T_CBS_AR_LOG_TRX_DETAIL_PMT_PTPAD ;
