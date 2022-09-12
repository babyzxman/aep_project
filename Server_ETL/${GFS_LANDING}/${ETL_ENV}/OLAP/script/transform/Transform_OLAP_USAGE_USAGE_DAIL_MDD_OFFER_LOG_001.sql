/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_MDD_OFFER_LOG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_MDD_OFFER_LOG
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic DAIL_MDD_OFFER_LOG
#                          Usage Application dtac i.e. View, subscriber, register package.
#  Target Table         :  DTPVTC.DAIL_MDD_OFFER_LOG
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
#  1.0     Gun T.            2020-10-28         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_MDD_OFFER_LOG_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_MDD_OFFER_LOG_T01 AS
(
SELECT 
	CAST(A.RECORD_DTTM AS DATE) AS 	DAY_ID
	,B.SUBR_ID
	,B.CURR_SBSCRPN_ID
	,A.SUBR_NUMB 
	,A.CUST_NUMB
	,C.ACCT_TYPE_CD
	,C.COMP_CODE AS CO_TYPE_CD 
	,CAST(CASE 
		WHEN UPPER(A.ACTION) = 'SUBSCRIBE' AND A.SUCCESS = '1' THEN 'Subscription Success'
		WHEN UPPER(A.ACTION) = 'SUBSCRIBE' AND A.SUCCESS = '0' THEN 'Subscription Fail'
		ELSE 'View' END 
        AS VARCHAR(20)) AS ACTION
	,CASE WHEN A.CONTENT_TYPE = 'PACKAGE' THEN A.CONTENT_ID ELSE NULL END AS PACK_CODE
	,A.APP_ID
	,CASE WHEN (A.CMP_OFFER_CODE IS NOT NULL OR A.CMP_OFFER_POID IS NOT NULL) THEN 'Y' ELSE 'N' END AS CMP_FLAG
	,A.RESPONSE_CODE  
	,A.RESPONSE_DESC
	,COUNT(1) AS NTRNS
	,SUM(A.PRICE) AS PRICE
FROM ${DB_ODS}.DWO_MDD_OFFER_LOG AS A
LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS B
 ON  A.CUST_NUMB = B.ACCT_ID
AND A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
LEFT JOIN ${DB_BASE}.dwr_ccb_cs_cust AS C
 ON  A.CUST_NUMB = C.CUST_NUMB
 --AND C.BUSINESS_DATE = '${DATE_DATE}'::DATE
WHERE A.RECORD_DTTM::DATE = '${DATE_DATE}'::DATE 
  AND UPPER(A.ACTION) <> 'TOGGLEBN'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13
)
SEGMENTED BY HASH(DAY_ID,SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* DTPVTT.DAIL_MDD_OFFER_LOG_USAGE */
(
     DAY_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD
    ,CO_TYPE_CD
    ,ACTION
    ,PACK_CODE
    ,APP_ID
    ,CMP_FLAG
    ,RESPONSE_CODE
    ,RESPONSE_DESC
    ,NTRNS
    ,PRICE
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,dw_last_update_time
    ,BUSINESS_DATE
)
SELECT
     DAY_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD::int AS ACCT_TYPE_CD
    ,CO_TYPE_CD::int   AS CO_TYPE_CD
    ,ACTION
    ,PACK_CODE
    ,APP_ID
    ,CMP_FLAG
    ,RESPONSE_CODE
    ,RESPONSE_DESC
    ,NTRNS
    ,PRICE
    ,'${DATE_DATE} 00:00:00'::timestamp(0)      AS REC_START_DT
    ,'9999-12-31 23:59:59'::timestamp(0)        AS REC_END_DT
    ,'0'                                        AS REC_DELETED_FLAG
    ,'0'                                        AS CTL_ID
    ,'${PROCESS_NAME}'                          AS INS_PROC_NAME
    ,0                                          AS INS_TXF_BATCHID
    ,'${EXECUTION_ID}'				AS EXECUTION_ID
    ,'${PROCESS_NAME}'				AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0) 			AS dw_last_update_time
    ,'${DATE_DATE}'::DATE 			AS BUSINESS_DATE
FROM ${DB_STAGE}.IUSAGE_DAIL_MDD_OFFER_LOG_T01
;

