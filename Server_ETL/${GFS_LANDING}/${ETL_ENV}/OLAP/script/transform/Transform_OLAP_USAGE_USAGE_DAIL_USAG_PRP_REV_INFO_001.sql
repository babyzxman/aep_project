/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USAG_PRP_REV_INFO_001.sql 
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_USAG_PRP_REV_INFO
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_USAG_PRP_REV_INFO
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USAG_PRP_REV_INFO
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Ugrite H.            2021-02-27              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_T01;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_T01 AS
(
	SELECT
		 NARU.MNTH_ID
		,CAST(NARU.START_DATE as DATE) AS START_DATE
		,'Prepaid1800' AS PROD_NM
		,COALESCE(PROF.SUBR_TYPE ,'N') AS SBSCRPN_CLASS_CD
		,CASE WHEN PROF.SUBR_TYPE = 'V' THEN 'VIP'
                      WHEN PROF.SUBR_TYPE = 'S' THEN 'STAFF'
                      ELSE 'Normal' END AS SBSCRPN_CLASS_NM
		,NARU.USG_SRVC_PROD_ID
		,NARU.SRVC_PROD_ID
		,COALESCE(NKTE.NTWK_TYPE_CD,-1) AS NTWK_TYPE_CD
		,CAST(NULL AS INT) AS RSRC_CD  
		,NARU.CO_PARTY_ID
		--,NARU.DEFND_VAL_ID
                ,case when NARU.DEFND_VAL_ID = '' then NULL else NARU.DEFND_VAL_ID end as DEFND_VAL_ID
		,CAST(SUM(NARU.NCALL) AS DECIMAL(30,0)) AS NCALL
		,CAST(SUM(NARU.ALLC_EXCL_VAT) AS DECIMAL(30,4)) AS ALLC_EXCL_VAT
		,CAST(SUM(NARU.ALLC_VAT) AS DECIMAL(30,4)) AS ALLC_VAT
		,CAST(SUM(NARU.EXCL_VAT) AS DECIMAL(30,4)) AS EXCL_VAT
		,CAST(SUM(NARU.VAT) AS DECIMAL(30,4))  AS VAT
		,CAST(SUM(NARU.MOU) AS DECIMAL(30,4)) AS MOU
	FROM ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_SUM NARU
	LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS PROF
		ON NARU.CHRGD_SBSCRPN_ID = PROF.SBSCRPN_ID
	LEFT JOIN ${DB_AGG}.MAPP_OPTR  NKTE
		ON NARU.TRMNG_HM_NTWK_OPR_ID = NKTE.NTWK_SRC_CD
	GROUP BY 1,2,3,4,5,6,7,8,9,10,11
) SEGMENTED BY HASH(USG_SRVC_PROD_ID) ALL NODES KSAFE 1;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
         DAY_ID
	,MNTH_ID
	,PROD_NM
	,SBSCRPN_CLASS_NM
	,USG_SRVC_PROD_ID
	,NTWK_TYPE_CD
	,EXCL_VAT
	,VAT
	,ALLC_EXCL_VAT
	,ALLC_VAT
	,NCALL
	,MOU
	,SBSCRPN_CLASS_CD
	,CO_PARTY_ID
	,RSRC_CD
	,DEFND_VAL_ID
	,EDW_USG_SRVC_PROD_ID	
	,EDW_DEFND_VAL_ID	
	,REC_START_DT
	,REC_END_DT
	,REC_DELETED_FLAG
	,CTL_ID
	,INS_PROC_NAME
	,INS_TXF_BATCHID
	,UPD_PROC_NAME
	,UPD_TXF_BATCHID
	,EXECUTION_ID
	,PROCESS_NAME
	,BUSINESS_DATE
)
SELECT
	 START_DATE AS DAY_ID	
	,MNTH_ID	
	,PROD_NM	
	,SBSCRPN_CLASS_NM	
	,USG_SRVC_PROD_ID	
	,NTWK_TYPE_CD	
	,EXCL_VAT	
	,VAT	
	,ALLC_EXCL_VAT	
	,ALLC_VAT	
	,NCALL	
	,MOU	
	,SBSCRPN_CLASS_CD	
	,CO_PARTY_ID	
	,RSRC_CD	
	,DEFND_VAL_ID	
	,NULL AS EDW_USG_SRVC_PROD_ID	
	,NULL AS EDW_DEFND_VAL_ID	
        ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT	
        ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP)  AS REC_END_DT	
        ,CAST(0 as INT) AS REC_DELETED_FLAG	
        ,CAST('0' AS VARCHAR(10)) AS CTL_ID	
        ,NULL                     AS INS_PROC_NAME	
        ,NULL                     AS INS_TXF_BATCHID	
        ,NULL                     AS UPD_PROC_NAME	
        ,NULL                     AS UPD_TXF_BATCHID	
        ,CAST('${EXECUTION_ID}' AS BIGINT)       AS EXECUTION_ID	
        ,CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME	
        ,CAST('${DATE_DATE}' AS DATE)            AS BUSINESS_DATE	
FROM ${DB_STAGE}.USAGE_DAIL_USAG_PRP_REV_INFO_T01;

