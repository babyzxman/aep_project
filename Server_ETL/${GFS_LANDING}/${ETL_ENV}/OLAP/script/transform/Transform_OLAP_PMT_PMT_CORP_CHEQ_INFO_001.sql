/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_CORP_CHEQ_INFO_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_CORP_CHEQ_INFO 
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Coperate Payment By Cheq
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.CORP_CHEQ_INFO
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
#  1.0       Kosin.Y      	  2020-09-11         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

SELECT DROP_PARTITIONS('${DB_AGG}.CORP_CHEQ_INFO','${DATE_DATE}','${DATE_DATE}','true');
SELECT PARTITION_TABLE('${DB_AGG}.CORP_CHEQ_INFO');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	 PARTY_ID
	,ACCT_ID
	,SBSCRPN_ID
	,COMP_CD
	,COMP_SHRT_NM
	,PMT_ID
	,CHEQ_ID
	,BANK_BRCH_PARTY_ID
	,CHEQ_NUMB
	,CHEQ_DT
	,CHEQ_STAT_CD
	,CHEQ_STAT_DESC
	,CHEQ_TRNS_TYPE_CD
	,CHEQ_TRNS_TYPE_DESC
	,CHEQ_AMT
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
SELECT DISTINCT 
    CCP.PARTY_ID AS PARTY_ID
    ,CCP.ACCT_ID AS ACCT_ID
    ,CCP.SBSCRPN_ID AS SBSCRPN_ID
    ,PMT.COMP_CD AS COMP_CD
    ,DCT.CO_TYPE_SHRT_NM AS COMP_SHRT_NM 
    ,PMT.PMT_ID AS PMT_ID
    ,PMT.CHCK_NUM AS CHEQ_ID
    ,PMT.BANK_BRNC_CD AS BANK_BRCH_PARTY_ID
    ,PMT.CHCK_NUM AS CHEQ_NUMB
    ,PMT.CHCK_DT AS CHEQ_DT
    ,PMT.CHCK_STAT_CD AS CHEQ_STAT_CD
    ,PMT.CHCK_STAT_DESC AS CHEQ_STAT_DESC
    ,PMT.CHCK_STAT_RSN_CD AS CHEQ_TRNS_TYPE_CD
    ,PMT.CHCK_STAT_RSN_DESC AS CHEQ_TRNS_TYPE_DESC
    ,PMT.CHCK_AMT AS CHEQ_AMT
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_AGG}.CORP_CUST_PROF AS CCP
INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS PMT
    ON CCP.ACCT_ID = PMT.PAYER_PRMRY_ACCT_ID
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE AS DCT
	ON PMT.COMP_CD = DCT.CO_TYPE_SRC_CD

WHERE PMT.PMT_MTHD_TYPE_DESC LIKE '%Cheque%'
AND ( CAST(PMT.PMT_DTTM AS DATE) = DATE '${DATE_DATE}'
	OR CAST(PMT.RVSL_DTTM AS DATE) = DATE '${DATE_DATE}'
) ; 
