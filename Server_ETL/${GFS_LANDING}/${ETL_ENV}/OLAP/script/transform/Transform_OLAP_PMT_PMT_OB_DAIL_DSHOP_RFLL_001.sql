/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_OB_DAIL_DSHOP_RFLL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_OB_DAIL_DSHOP_RFLL 
#  Team          :  BI
#  Developer     :  Kosin Yodped
#  SA            :  Gun Thep-injai
#  Description   :  Daily Prepaid Customer Recieve 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.OB_DAIL_DSHOP_RFLL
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
#  1.0       Kosin Y.         2020-09-10         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.T_PMT_PREPAID_DAIL_PMT_PODDRL; 


CREATE TABLE ${DB_STAGE}.T_PMT_PREPAID_DAIL_PMT_PODDRL AS (
SELECT 
     CAST(PMT.PMT_DTTM AS DATE) AS PMT_DTM
    ,PMT.PMT_ID AS PMT_ID 
    ,PMT.PMT_TYPE_CD AS PMT_TYPE_CD
    ,DTT.DESCRIPTION AS PMT_TYPE_DESC 
    ,PMT.PAYER_PRMRY_ACCT_ID AS PAYER_ACCT_ID 
    ,PMT.PAYER_SBSCRPN_ID AS PAYER_SBSCRPN_ID
    ,PMT.PAYER_MSISDN AS PAYER_SRVC_NUM_VAL
    ,PMT.PMT_AMT AS PMT_TXN_AMT
    ,PMT.COMP_CD AS COMP_CD
    ,PMT.PMT_STAT_CD AS PMT_STAT_TYPE_CD
	,PMT.RVSL_DTTM
    ,PMT.PMT_BY_LOCN_CD AS PMT_LOC_CD
    ,PMT.PMT_BY_LOCN_DESC AS PMT_LOC_NM
FROM ${DB_COMMON}.PMT_T_PAYMENT_PREPAID_DAILY  AS PMT  
LEFT JOIN ${DB_BASE}.DWR_CBS_AR_DIC_TRX_TYPE AS DTT
	ON PMT.PMT_TYPE_CD = DTT.TRANS_TYPE
	AND PMT.COMP_CD = DTT.COMP_CD
WHERE CAST(PMT.BUSINESS_DATE AS DATE) = DATE'${DATE_DATE}'
AND PMT.PMT_CLASS_DESC = 'Prepaid Payment' -- Other Payment  
) SEGMENTED BY HASH (PMT_ID) ALL NODES;

 


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SUBR_NUMBER
    ,RFLL_DT
    ,LOCN_CD
    ,LOCN_NM
    ,COMP_CD
    ,RFLL_TYPE_CD
    ,RFLL_TYPE_NM
	,TOTL_RFLL_AMT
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
SELECT
     P.PAYER_SRVC_NUM_VAL AS SUBR_NUMBER
    ,P.PMT_DTM AS RFLL_DT
    ,P.PMT_LOC_CD AS LOCN_CD
    ,P.PMT_LOC_NM AS LOCN_NM
    ,P.COMP_CD 
    ,P.PMT_TYPE_CD AS RFLL_TYPE_CD
    ,P.PMT_TYPE_DESC AS RFLL_TYPE_NM
    ,SUM(
		CASE WHEN P.PMT_STAT_TYPE_CD = 'R' AND CAST(P.RVSL_DTTM AS DATE) = DATE '${DATE_DATE}' THEN 0.0000 ELSE P.PMT_TXN_AMT END
    ) AS TOTL_RFLL_AMT
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_STAGE}.T_PMT_PREPAID_DAIL_PMT_PODDRL AS P  
GROUP BY 1,2,3,4,5,6,7 ; 


DROP TABLE IF EXISTS ${DB_STAGE}.T_PMT_PREPAID_DAIL_PMT_PODDRL; 

