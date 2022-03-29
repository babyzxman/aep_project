/*#######################################################################
#  Script        :  Transform_OLAP_PRM_MNTH_VAS_PRP_SHRE_DTL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MNTH_VAS_PRP_SHRE_DTL
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Monthly Prepaid Vas Sharing Detail
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MNTH_VAS_PRP_SHRE_DTL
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
#  1.0       Gun.T            2020-08-17         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MNTH_ID
	,NTWK_ACTY_START_MNTH
	,SBSCRPN_ID
	,USG_SRVC_PROD_ID
	,SRVC_PROD_ID
	,ORG_PARTY_ID
	,ORG_NM
	,PRTL_FLAG
	,NCALL
	,NCALL_CHRG
	,NCALL_REFUND
	,CHRG_AMNT
	,ALLC_AMNT
	,SHRE_AMNT
	,SHRE_RATE
	,SRVC_RATE
	,ACTL_DUR_TM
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
	,EXECUTION_ID
	,PROCESS_NAME
    	,DW_LAST_UPDATE_TIME
)
SELECT 
	'${MONTH_ID}' :: INT AS MNTH_ID
	,TO_CHAR(A.NTWK_ACTY_START_DT, 'YYYYMM')::INT AS NTWK_ACTY_START_MNTH
	,A.SBSCRPN_ID
	,A.USG_SRVC_PROD_ID
	,A.SRVC_PROD_ID
	,A.ORG_PARTY_ID
	,A.ORG_NM
	,A.PRTL_FLAG
	,CAST(SUM(A.NCALL) AS DECIMAL(18,0)) AS NCALL
	,CAST(SUM(A.NCALL_CHRG) AS DECIMAL(18,0)) AS NCALL_CHRG
	,CAST(SUM(A.NCALL_REFUND) AS DECIMAL(18,0)) AS  NCALL_REFUND
	,CAST(SUM(A.CHRG_AMNT) AS DECIMAL(18,4)) AS CHRG_AMNT
	,CAST(SUM(A.ALLC_AMNT) AS DECIMAL(18,4)) AS  ALLC_AMNT
	,CAST(SUM(A.SHRE_AMNT) AS DECIMAL(18,4)) AS  SHRE_AMNT
	,CAST(A.SHRE_RATE AS DECIMAL(18,4)) AS  SHRE_RATE
	,CAST(A.SRVC_RATE AS DECIMAL(18,4)) AS  SRVC_RATE
	,CAST(SUM(A.ACTL_DUR_TM) AS DECIMAL(18,4)) AS  ACTL_DUR_TM
	,A.COMP_CD
	,A.COMP_SHRT_NM
	,CAST('${MONTH_LDATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
        ,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE
	,'${EXECUTION_ID}'   	AS EXECUTION_ID
    	,'${PROCESS_NAME}'   	AS PROCESS_NAME
    	,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME 
FROM ${DB_AGG}.DAIL_VAS_PRP_SHRE_DTL  A
WHERE  TO_CHAR(A.REC_START_DT, 'YYYYMM')  = '${MONTH_ID}'  
GROUP BY 1,2,3,4,5,6,7,8,15,16,18,19 ; 

DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME} WHERE NCALL_CHRG - NCALL_REFUND = 0  AND CHRG_AMNT = 0 ;  
