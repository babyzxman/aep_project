/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USAG_USSD_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USAG_USSD
#  Team                 :  BI
#  Developer            :  Chutima K.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DAIL_USAG_USSD
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USAG_USSD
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
#  1.0     Chutima K.            2021-02-10         Initial Version
#  1.1	   Nathawut K.		 2022-02-04	    edit condition column NTRN_ELGB,NTRN_AVLB
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DAIL_USAG_USSD_T01;

CREATE TABLE ${DB_STAGE}.USAGE_DAIL_USAG_USSD_T01 AS
SELECT CAST(USSD.TIME_STAMP AS DATE) AS NTWK_ACTY_START_DT
      ,USSD.USSD_CODEX AS PROD_ID
      ,USSD.FUNTION AS FUNC_CD
      ,DIM.USSD_SUB_DESC AS FUNC_NM
      ,20 AS CO_TYPE_CD
      ,COUNT(DISTINCT USSD.SUBRNUMB) AS NSUBR
      ,SUM(CASE WHEN USSD.STATUS = 0 THEN 1 ELSE 0 END) AS NTRN_SUCC
      ,SUM(CASE WHEN USSD.STATUS <= -1 AND USSD.ERRCODE > '1' THEN 1 ELSE 0 END) AS NTRN_ELGB
      ,SUM(CASE WHEN USSD.STATUS <= -1 AND USSD.ERRCODE <= '1' THEN 1 ELSE 0 END) AS NTRN_AVLB
      ,COUNT(DISTINCT(CASE WHEN USSD.STATUS = 0 THEN USSD.SUBRNUMB END)) AS NSUBR_SUCC
FROM  (SELECT TIME_STAMP
             ,SUBSTR(TRIM(OTHER),2,3) AS USSD_CODEX
             ,TRIM(FUNTION) AS FUNTION
             ,SUBRNUMB
             ,STATUS
             ,ERRCODE
       FROM  ${DB_ODS}.DWO_USSD_ALL_TRANS
       WHERE FILE_DATE = '${DATE_DATE}'
       AND   USSD_CODE <> '399'
      ) AS USSD
LEFT  JOIN ${DB_ODS}.DIM_USSD_USSD AS DIM
ON    USSD.USSD_CODEX = DIM.USSD_CODE
AND   USSD.FUNTION = DIM.USSD_SUB_CODE
AND   DIM.FILE_DATE = '${DATE_DATE}'
GROUP BY 1,2,3,4
;

/* DTPVTT.DAIL_USAG_USSD_USAGE */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
	NTWK_ACTY_START_DT
	,PROD_ID
	,FUNC_CD
	,FUNC_NM
	,CO_TYPE_CD
	,NSUBR
	,NTRN_SUCC
	,NTRN_ELGB
	,NTRN_AVLB
	,NSUBR_SUCC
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
	,dw_last_update_time      
)
SELECT
	NTWK_ACTY_START_DT
	,PROD_ID
	,FUNC_CD
	,FUNC_NM
	,CO_TYPE_CD
	,NSUBR
	,NTRN_SUCC
	,NTRN_ELGB
	,NTRN_AVLB
	,NSUBR_SUCC
	,'${DATE_DATE} 00:00:00'::timestamp(0)      AS REC_START_DT
	,'9999-12-31 23:59:59'::timestamp(0)        AS REC_END_DT
	,'0'                                        AS REC_DELETED_FLAG
	,'0'                                        AS CTL_ID
	,'${PROCESS_NAME}'                          AS INS_PROC_NAME
	,'0'									      AS INS_TXF_BATCHID
	,NULL 									  AS UPD_PROC_NAME
	,'0' 										  AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::date                   AS BUSINESS_DATE
	,'${EXECUTION_ID}'			AS EXECUTION_ID
	,'${PROCESS_NAME}'			AS PROCESS_NAME
	,CURRENT_TIMESTAMP(0) 			AS dw_last_update_time
FROM ${DB_STAGE}.USAGE_DAIL_USAG_USSD_T01
;
