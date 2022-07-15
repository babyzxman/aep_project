/* #######################################################################
# Script : Transform_OLAP_BILL_BILL_MNTH_BILL_CHRG_SUM_001.sql
# Project : DTAC - AEP
# Process name : BILL_MNTH_BILL_CHRG_SUM
# Team : BI
# Developer : Krailas S.
# SA : Kosin Yodped
# Description : Postpaid invoice amount
# --------------------------------------------------------------------
# Purpose : SQL Script to Vertica for Preparing T3
# Target Table : DTPVTA.MNTH_BILL_CHRG_SUM
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
# ${DB_RUNNING} = VERTICA
# ${DB_STAGE} = DTPVTT
# ${DB_ODS} = DTPVTO
# ${DB_AGG} = DTPVTA
# ${DB_TRG} = DTPVTC
# ${DB_COMMON} = DTPVTC
# ${DB_BASE} = DTPVTB
# ---------------------------------------------------------------------
# Change History:
# Version Changed By Date Descriptions
# ---------------------------------------------------------------------
# 1.0		Krailas S.	           06-06-2022	   Initial Version
# ---------------------------------------------------------------------
######################################################################## */

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT 
	A.INV_MNTH
	,A.BILL_CYC_ID
	,A.ACCT_CLASS_CD
	,A.ACCT_CLASS_NM
	,A.BILL_TYPE_CD
	,A.BILL_TYPE_NM
	,A.CORP_GRP_CD
	,A.CORP_GRP_NM
	,A.SUB_SRVC_TYPE
	,A.MAST_GRP_CD
	,A.MAST_GRP_NM
	,A.MAIN_PKG_CD 
	,A.MAIN_PKG_NM 
	,A.MAIN_PKG_PROD_GRP 
	,A.CHRG_PKG_CD 
	,A.CHRG_PKG_NM 
	,A.CHRG_PKG_PROD_GRP_LV2 
	,A.CHRG_PKG_PROD_GRP_LV3 
	,A.FEE_GROUP
	,A.FEE_TYPE
	,A.SUB_FEE_TYPE
	,SUM(CHRG_AMT) AS CHRG_AMT
	,SUM(TAX_AMT) AS TAX_AMT
	,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP(0)) AS REC_START_DT
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,'0' AS CTL_ID
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	FROM ${DB_AGG}.MNTH_BILL_CHRG_ACCT_SUM AS A
	where INV_MNTH = ${MONTH_ID}
 	and BILL_CYC_ID = ${CYCLE_NO} 
	group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21
);