/*#######################################################################
#  Script        :  Transform_OLAP_PRM_MAPP_SRVC_PROFL_DTL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MAPP_SRVC_PROFL
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Master Content Service Profile Base on Provider Partner
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MAPP_SRVC_PROFL_DTL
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
#  1.0       Gun.T            2020-10-09         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SRVC_PROD_ID
	,PROV_ID
 	,PROV_LVL 
	,SHRE_TYPE
	,SHRE_RATE
	,EFFC_DT
	,EXPR_DT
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
	A.SRVC_PROD_CD AS SRVC_PROD_ID
	,A.PRTNR_CD AS PROV_ID
 	,A.PRTNR_LEVEL AS PROV_LVL 
	,CASE 
		WHEN A.SHARE_MODE IN ('SHM202', 'SHM203', 'SHM205', 'SHM206', 'SHM102', 'SHM104') THEN 'PERCENT'
		WHEN A.SHARE_MODE IN ('SHM201', 'SHM204', 'SHM207', 'SHM101', 'SHM103', 'SHM105') THEN 'MONETARY'
	END AS SHRE_TYPE
	,A.PRTNR_SHRE_RATE AS SHRE_RATE
	,A.SRVC_EFFC_DTTM AS EFFC_DT
	,A.SRVC_EXPR_DTTM AS EXPR_DT 
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_COMMON}.PRM_D_PARTNER_SERVICE AS A
WHERE 1=1
;
