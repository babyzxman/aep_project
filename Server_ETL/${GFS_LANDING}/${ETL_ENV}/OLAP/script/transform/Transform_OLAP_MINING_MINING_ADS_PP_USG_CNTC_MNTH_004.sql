/*################################################################################
#  Script          :  Transform_OLAP_MINING_MINING_ADS_PP_USG_CNTC_MNTH_004.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_ADS_PP_USG_CNTC_MNTH 
#  Team            :  BI
#  Developer       :  Owat       
#  SA              :  
#  Description     :  Subscription Profile Monthly
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}_MN.ADS_PP_USG_CNTC_MNTH 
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Owat      	  2021-03-08  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ROOT_SBSCRPN_ID
,CURR_SBSCRPN_ID
,KEY_MNTH
,DOC_UNQSUBGQ10AVG
,DOC_UNQSUBLT10AVG
,MSG_UNQSUBGQ10AVG
,MSG_UNQSUBLT10AVG
,START_DATE
,END_DATE
,RECORD_DELETED_FLAG
,CTL_ID
,PROCESS_NAME
,PROCESS_ID
,UPDATE_PROCESS_NAME
,UPDATE_PROCESS_ID
,START_TS
,END_TS
,BUSINESS_DATE
)
SELECT 
	 VLD_SUBR.ROOT_SBSCRPN_ID AS ROOT_SBSCRPN_ID
	,VLD_SUBR.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
	,VLD_SUBR.KEY_MNTH AS KEY_MNTH
	,CAST((COALESCE((ROUND(SUM(CNT_TOP_INOUT.DOC_UNQSUBGQ10) / CAST(VLD_SUBR.FULL_MNTH_CNT AS DECIMAL(18,4)), 2)), 0)) AS DECIMAL(18,2)) AS DOC_UNQSUBGQ10AVG
	,CAST((COALESCE((ROUND(SUM(CNT_TOP_INOUT.DOC_UNQSUBLT10) / CAST(VLD_SUBR.FULL_MNTH_CNT AS DECIMAL(18,4)), 2)), 0)) AS DECIMAL(18,2)) AS DOC_UNQSUBLT10AVG
	,CAST((COALESCE((ROUND(SUM(CNT_TOP_INOUT.MSG_UNQSUBGQ10) / CAST(VLD_SUBR.FULL_MNTH_CNT AS DECIMAL(18,4)), 2)), 0)) AS DECIMAL(18,2)) AS MSG_UNQSUBGQ10AVG
	,CAST((COALESCE((ROUND(SUM(CNT_TOP_INOUT.MSG_UNQSUBLT10) / CAST(VLD_SUBR.FULL_MNTH_CNT AS DECIMAL(18,4)), 2)), 0)) AS DECIMAL(18,2)) AS MSG_UNQSUBLT10AVG
	,'${DATE_DATE}'::DATE 	AS START_DATE
	,'9999-12-31' 		AS END_DATE
	,'0'				AS RECORD_DELETED_FLAG
	,'0'				AS CTL_ID
	,'${PROCESS_NAME}'  AS PROCESS_NAME
	,NULL 			AS PROCESS_ID
	,NULL 			AS UPDATE_PROCESS_NAME
	,NULL 			AS UPDATE_PROCESS_ID
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP)	AS START_TS
	,'9999-12-31 23:59:59'::TIMESTAMP 			AS END_TS
	,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
FROM DTPVTT.TEMP_USG_CNTC_VLD_SUBR_MNTH AS VLD_SUBR
LEFT OUTER JOIN DTPVTT.CNT_TOP_INOUT 
ON VLD_SUBR.ROOT_SBSCRPN_ID = CNT_TOP_INOUT.ROOT_SBSCRPN_ID
GROUP BY VLD_SUBR.ROOT_SBSCRPN_ID, 
VLD_SUBR.CURR_SBSCRPN_ID, 
VLD_SUBR.KEY_MNTH, 
VLD_SUBR.FULL_MNTH_CNT ;


DROP TABLE IF EXISTS DTPVTT.TOPMST_INOUT ; 
DROP TABLE IF EXISTS DTPVTT.CNT_TOP_INOUT;



