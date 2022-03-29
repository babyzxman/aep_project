/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_DAIL_RFLL_ADJ_PRP_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_DAIL_RFLL_ADJ_PRP
#  Team          :  BI
#  Developer     :  Puvadee I.
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for load data to semantic table DAIL_RFLL_ADJ_PRP
#  Target Table  :  DTPVTA.DAIL_RFLL_ADJ_PRP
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
#  1.0       Puvade I.        2020-10-30         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */ 

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	 PRP_ADJ_DT       
	,PARTY_ID          
	,ACCT_ID           
	,SBSCRPN_ID       
	,ACCS_METH_ID    
	,ACCS_METH_VAL  
	,ADJ_DB_AMT
	,ADJ_CR_AMT
	,ADJ_DB_DAY
	,ADJ_CR_DAY
	,ADJ_EXPR_DB_AMT
	,ADJ_EXPR_CR_AMT
	,COMP_CD
	,COMP_SHRT_NM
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
	A.BUSINESS_DATE AS PRP_ADJ_DT       
	,NULL AS PARTY_ID          
	,A.PRMRY_ACCT_ID AS ACCT_ID           
	,A.SBSCRPN_ID AS SBSCRPN_ID       
	,NULL AS ACCS_METH_ID    
	,A.MSISDN AS ACCS_METH_VAL  
	,SUM(
		CASE 
			WHEN A.USG_SRVC_TYPE_CD IN ( '3906', '3919') AND (ZEROIFNULL(A.ADJ_AMT)) < 0 THEN (ZEROIFNULL(A.ADJ_AMT))
			ELSE 0.0000 
		END
	) AS ADJ_DB_AMT
	,SUM(
		CASE 
			WHEN A.USG_SRVC_TYPE_CD IN ( '3906', '3919') AND (ZEROIFNULL(A.ADJ_AMT)) > 0 THEN (ZEROIFNULL(A.ADJ_AMT))
			ELSE 0.0000 
		END
	) AS ADJ_CR_AMT
	,SUM(
		CASE 
			WHEN A.USG_SRVC_TYPE_CD IN ( '3906', '3919') AND A.VLDY_DYS_ADD < 0 THEN A.VLDY_DYS_ADD 
			ELSE 0.0000 
		END
	) AS ADJ_DB_DAY
	,SUM(
		CASE 
			WHEN A.USG_SRVC_TYPE_CD IN ( '3906', '3919') AND A.VLDY_DYS_ADD > 0 THEN A.VLDY_DYS_ADD 
			ELSE 0.0000 
		END
	) AS ADJ_CR_DAY
	,SUM(
		CASE 
			WHEN A.ADJ_TYPE_DESC IN ('Balance Lost From Subr Expire') AND (ZEROIFNULL(A.ADJ_AMT) + ZEROIFNULL(A.BONUS_AMT)) < 0  THEN (ZEROIFNULL(A.ADJ_AMT) + ZEROIFNULL(A.BONUS_AMT))
			ELSE 0.0000 
		END
	)ADJ_EXPR_DB_AMT
	,SUM(
		CASE 
			WHEN A.ADJ_TYPE_DESC IN ('Balance Lost From Subr Expire') AND (ZEROIFNULL(A.ADJ_AMT) + ZEROIFNULL(A.BONUS_AMT)) >= 0  THEN (ZEROIFNULL(A.ADJ_AMT) + ZEROIFNULL(A.BONUS_AMT))
			ELSE 0.0000 
		END
	) AS ADJ_EXPR_CR_AMT
	,A.COMP_CD AS COMP_CD
	,B.CO_TYPE_SHRT_NM AS COMP_SHRT_NM 
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_COMMON}.FINANCE_A_ADJUSTMENT_DAILY AS A
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE AS B
	ON A.COMP_CD = B.CO_TYPE_CD 
WHERE A.BUSINESS_DATE = DATE '${DATE_DATE}'
AND A.SUBR_TYPE  = 'Prepaid' 
AND (
		A.USG_SRVC_TYPE_CD IN ( '3906', '3919')
		OR (A.ADJ_TYPE_DESC IN ('Balance Lost From Subr Expire'))
)
GROUP BY 1,2,3,4,5,6,13,14 ;
