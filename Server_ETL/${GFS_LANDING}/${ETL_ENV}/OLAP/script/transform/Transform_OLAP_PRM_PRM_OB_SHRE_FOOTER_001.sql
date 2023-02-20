/*#######################################################################
#  Script        :  Transform_OLAP_PRM_PRM_OB_SHRE_FOOTER_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_OB_SHRE_FOOTER
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Postpaid Revenue Sharing 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.OB_SHRE_FOOTER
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
#  1.0       Gun.T            2020-10-16         Initial Version
#  2.0       Naruebej H.           2022-12-27      Change Execution_ID variable to Process_Name variable
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_SHRE_FOOTER_${PROCESS_NAME}; 


CREATE TABLE IF NOT EXISTS ${DB_STAGE}.T_OB_SHRE_FOOTER_${PROCESS_NAME} AS (
SELECT
      PAID_MNTH,
      SUB_APPL_CODE,
      BLPD_CODE,
      ORG_PARTY_ID,
      COUNT(DISTINCT INVC_NUMB||OPTR_CODE) AS TOTL_REC,
      SUM(NTWK_ACTY_ACTL_AMT) AS NTWK_ACTY_ACTL_AMT,
      SUM(NTWK_ACTY_SHRE_AMT) AS NTWK_ACTY_SHRE_AMT,
      CO_TYPE_CD
FROM ${DB_AGG}.OB_FILE_LOG_SHRE
WHERE PAID_MNTH = '${MONTH_ID}'
GROUP BY 1,2,3,4,8
) ; 

truncate table ${DB_AGG}.OB_SHRE_FOOTER;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
	PAID_MNTH
	,SUB_APPL_CODE
	,BLPD_CODE
	,ORG_PARTY_ID
	,TOTL_REC
	,NTWK_ACTY_ACTL_AMT
	,NTWK_ACTY_SHRE_AMT
	,CO_TYPE_CD
	,INS_PROC_NAME
	,BUSINESS_DATE
	,EXECUTION_ID
	,PROCESS_NAME
    	,DW_LAST_UPDATE_TIME
)
SELECT 
	PAID_MNTH::INT AS PAID_MNTH
	,SUB_APPL_CODE
	,BLPD_CODE
	,ORG_PARTY_ID::INT
	,TOTL_REC
	,NTWK_ACTY_ACTL_AMT
	,NTWK_ACTY_SHRE_AMT
	,CO_TYPE_CD
	,NULL AS INS_PROC_NAME 
	,'${DATE_DATE}'::DATE   AS BUSINESS_DATE
    	,'${EXECUTION_ID}'   	AS EXECUTION_ID
    	,'${PROCESS_NAME}'   	AS PROCESS_NAME
    	,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.T_OB_SHRE_FOOTER_${PROCESS_NAME} ;


DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_SHRE_FOOTER_${PROCESS_NAME};
