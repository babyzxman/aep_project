/*#######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_DAIL_PMT_ALLC_COLLCT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_DAIL_PMT_ALLC_COLLCT 
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Daily Payment Allocation for Invoice of Collection Team
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DAIL_PMT_ALLC_COLLCT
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
#  1.0       Gun.T     		  2020-09-08         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PMT_ALLOCATE_PDPAC;

CREATE TABLE ${DB_STAGE}.TEMP_PMT_ALLOCATE_PDPAC  AS (
	SELECT 
		 PMT.PMT_DTTM AS PMT_DTM
		 ,PMT.PMT_ID AS PMT_ID
		 ,PMT.RCPT_HOST_NUM AS HOST_PMT_NUM
		 ,INV.INV_ID
		 ,INV.HOST_INV_NUM
		 ,CAST(INV.INV_DTTM AS DATE) AS INV_DT
		 ,INV.INV_DUE_DATE AS DUE_DT
		 ,INV.INV_RSN_TYPE_CD AS INV_RSN_TYPE_CD
		 ,INV.INV_RSN_TYPE_DESC AS AR_INV_RSN_TYPE_DESC
		 ,INV.INV_RSN_DTL_TYPE_CD AS INV_RSN_DTL_TYPE_CD
		 ,INV.INV_RSN_DTL_TYPE_DESC AS INV_RSN_DTL_TYPE_DESC
		 ,INV.INV_RSN_GRP_DESC AS AR_INV_RSN_GRP_DESC
		 ,INV.BILL_CYCL AS BILL_CYC_ID
		 ,INV.INV_STRT_DATE AS INV_PRD_START_DT
		 ,CASE    WHEN CAST(PMT.PMT_DTTM AS DATE) <= INV.INV_DUE_DATE
					 THEN 'Y'
					  ELSE 'N' 
		  END AS PMT_IN_DUE_FLAG
		 ,CASE WHEN INV.OUTSTND_BAL_AMT <> 0 THEN 'Y' ELSE 'N' END AS PMT_PRTL_FLAG
		 ,ALLC.ALLC_AMT *-1 AS AR_INV_PMT_AMT
	FROM ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY AS ALLC
	INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS PMT
		ON ALLC.PMT_ID = PMT.PMT_ID
	LEFT JOIN ${DB_COMMON}.BILL_T_INVOICE AS INV
		ON ALLC.INV_ID = INV.INV_ID
	WHERE CAST(ALLC.BUSINESS_DATE AS DATE) = DATE '${DATE_DATE}' 
) SEGMENTED BY HASH (PMT_ID, INV_ID) ALL NODES;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	PMT_DTM
    ,PMT_ID
    ,HOST_PMT_NUM
    ,INV_ID
    ,HOST_INV_NUM
    ,INV_DT
    ,DUE_DT
    ,INV_RSN_TYPE_CD
    ,AR_INV_RSN_TYPE_DESC
    ,INV_RSN_DTL_TYPE_CD
    ,INV_RSN_DTL_TYPE_DESC
    ,AR_INV_RSN_GRP_DESC
    ,BILL_CYC_ID
    ,INV_PRD_START_DT
    ,PMT_IN_DUE_FLAG
    ,PMT_PRTL_FLAG
    ,AR_INV_PMT_AMT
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
	PMT_DTM
	,PMT_ID
	,HOST_PMT_NUM
	,INV_ID
	,HOST_INV_NUM
	,INV_DT
	,DUE_DT
	,INV_RSN_TYPE_CD
	,AR_INV_RSN_TYPE_DESC
	,INV_RSN_DTL_TYPE_CD
	,INV_RSN_DTL_TYPE_DESC
	,AR_INV_RSN_GRP_DESC
	,BILL_CYC_ID::INT AS BILL_CYC_ID
	,INV_PRD_START_DT
	,PMT_IN_DUE_FLAG
	,PMT_PRTL_FLAG
	,AR_INV_PMT_AMT
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,'9999-12-31 23:59:59' AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_STAGE}.TEMP_PMT_ALLOCATE_PDPAC ;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PMT_ALLOCATE_PDPAC;

