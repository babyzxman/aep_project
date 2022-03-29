/*#######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_DAIL_RFLL_SOS_RET_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_DAIL_RFLL_SOS_RET 
#  Team          :  BI
#  Developer     :  Puvadee.I 
#  SA            :  Kosin Yodped   
#  Description   :  SOS Return Transaction
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_RFLL_SOS_RET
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
#  1.0       Puvadee.I        2020-10-20         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	FULL_RETURN_DT
	,FULL_RETURN_AMNT
	,ACCT_TXN_ID
	,SBSCRPN_ID
	,CUST_NUMB
	,SUBR_NUMB
	,BORROW_DTTM
	,SOS_AMNT
	,RETURN_FEE_AMNT
	,MSISDN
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
	A.RETURN_TMSTMP AS FULL_RETURN_DT
	,A.RETURN_AMT AS FULL_RETURN_AMNT
	,NULL AS ACCT_TXN_ID
	,A.SBSCRPN_ID AS SBSCRPN_ID
	,A.ACCT_ID AS CUST_NUMB
	,A.MSISDN AS SUBR_NUMB
	,A.ORGNL_ACTION_TMSTMP AS BORROW_DTTM
	,A.ORGNL_DEBT_AMT AS SOS_AMNT 
	,A.RETURN_FEE_AMT AS RETURN_FEE_AMNT
	,A.MSISDN 
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_COMMON}.FINANCE_A_RETURN_DAILY AS A
WHERE 1=1
AND A.USG_SRVC_TYPE_CD = '1650'
AND A.BUSINESS_DATE = DATE '${DATE_DATE}'
;
