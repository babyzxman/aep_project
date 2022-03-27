/*#######################################################################
#  Script        :  Transform_OLAP_PRM_MAPP_SRVC_PROFL_DTL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MAPP_SRVC_PROFL_DTL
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
#  1.1	     Kosin Y.	      2021-07-21	 Add Column - SUBR_TYPE 
#  ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     SRVC_PROD_ID
	,PROV_ID
 	,PROV_LVL 
	,SHRE_TYPE
	,SHRE_RATE
	,EFFC_DT
	,EXPR_DT
	,SUBR_TYPE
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
	 A.SRVC_PROD_CD AS SRVC_PROD_ID
	,A.PRTNR_CD     AS PROV_ID
 	,A.PRTNR_LEVEL  AS PROV_LVL 
	,CASE 
		WHEN A.SHARE_MODE IN ('SHM202', 'SHM203', 'SHM205', 'SHM206', 'SHM102', 'SHM104') THEN 'PERCENT'
		WHEN A.SHARE_MODE IN ('SHM201', 'SHM204', 'SHM207', 'SHM101', 'SHM103', 'SHM105') THEN 'MONETARY'
	END AS SHRE_TYPE
	,A.PRTNR_SHRE_RATE AS SHRE_RATE
	,A.SRVC_EFFC_DTTM AS EFFC_DT
	,A.SRVC_EXPR_DTTM AS EXPR_DT 
	,A.SUBR_TYPE
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,'${EXECUTION_ID}'::INT   	AS EXECUTION_ID
	,'${PROCESS_NAME}'   	AS PROCESS_NAME
	,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM ${DB_COMMON}.PRM_D_PARTNER_SERVICE AS A 
LIMIT 1 Over (PARTITION BY A.SRVC_PROD_CD, A.PRTNR_CD, A.PRTNR_LEVEL , A.SUBR_TYPE , CAST(A.SRVC_EFFC_DTTM AS DATE) , CAST(A.SRVC_EFFC_DTTM AS DATE) ORDER BY A.SRVC_EFFC_DTTM DESC, A.SRVC_EXPR_DTTM DESC) 
;
