/*#######################################################################
#  Script        :  Transform_OLAP_PRM_PRM_OB_BILL_FOOTER_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PRM_OB_BILL_FOOTER
#  Team          :  BI
#  Developer     :  Gun Thep-injai
#  SA            :  Gun Thep-injai
#  Description   :  Postpaid Revenue Sharing 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.OB_BILL_FOOTER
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

DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_BILL_FOOTER_${PROCESS_NAME} ; 
 

CREATE TABLE IF NOT EXISTS ${DB_STAGE}.T_OB_BILL_FOOTER_${PROCESS_NAME} AS (
SELECT  
	A.INVC_MNTH
	,A.SUB_APPL_CODE
	,A.BLPD_CODE
	,A.ORG_PARTY_ID
	,COUNT(*) AS TOTL_REC
	,SUM(CAST(A.NTWK_ACTY_ACTL_AMT AS DEC(18,2))) AS NTWK_ACTY_ACTL_AMT
	,A.CO_TYPE_NM
FROM ${DB_AGG}.OB_TMP_LOG_BILL_DTL AS A 
WHERE A.INVC_MNTH = '${MONTH_ID}'
GROUP BY 1,2,3,4,7
); 
 
truncate table ${DB_AGG}.OB_BILL_FOOTER;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    INVC_MNTH
    ,SUB_APPL_CODE
    ,BLPD_CODE
    ,ORG_PARTY_ID
    ,TOTL_REC
    ,NTWK_ACTY_ACTL_AMT
    ,CO_TYPE_NM
    ,INS_PROC_NAME
    ,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
)
SELECT
    INVC_MNTH::INT
    ,SUB_APPL_CODE::INT
    ,BLPD_CODE
    ,ORG_PARTY_ID::INT
    ,TOTL_REC
    ,NTWK_ACTY_ACTL_AMT
    ,CO_TYPE_NM
    ,NULL AS INS_PROC_NAME
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
    ,'${EXECUTION_ID}'   	AS EXECUTION_ID
    ,'${PROCESS_NAME}'   	AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.T_OB_BILL_FOOTER_${PROCESS_NAME} ;


DROP TABLE IF EXISTS ${DB_STAGE}.T_OB_BILL_FOOTER_${PROCESS_NAME} ; 

