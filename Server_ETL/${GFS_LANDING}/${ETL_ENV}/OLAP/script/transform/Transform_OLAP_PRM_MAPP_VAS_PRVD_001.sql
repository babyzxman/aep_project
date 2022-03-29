/*#######################################################################
#  Script        :  Transform_OLAP_PRM_MAPP_VAS_PRVD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_MAPP_VAS_PRVD
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Master Content Service Profile Base on Provider Partner
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.MAPP_VAS_PRVD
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
	PARTY_ID
	,PARTY_SRC_CD
	,ORG_NM
	,WROF_PERD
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
	'25_'||TRIM(P.PROVIDERCODE) AS PARTY_ID
    ,P.PROVIDERCODE AS PARTY_SRC_CD
    ,P.PROVIDERNAME AS ORG_NM 
    ,NULL AS WR_OFF_PRD 
    ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT  
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
	,0 AS REC_DELETED_FLAG
	,0 AS CTL_ID    
	,NULL AS INS_PROC_NAME
	,NULL AS INS_TXF_BATCHID       
	,NULL AS UPD_PROC_NAME
	,NULL AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM ${DB_ODS}.DIM_PRM_PARTNER_PROFILE AS P
WHERE P.FILE_DATE = DATE '${NEXT_DATE_DATE}'
;
