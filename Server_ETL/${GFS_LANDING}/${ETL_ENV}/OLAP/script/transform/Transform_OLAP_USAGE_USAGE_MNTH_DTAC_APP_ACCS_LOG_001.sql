/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_DTAC_APP_ACCS_LOG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  MNTH_DTAC_APP_ACCS_LOG
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_MNTH_DTAC_APP_ACCS_LOG
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.MNTH_DTAC_APP_ACCS_LOG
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
#  1.0     Thanyalak S.            2020-12-01              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_MNTH_DTAC_APP_ACCS_LOG_T01;

CREATE TABLE ${DB_STAGE}.USAGE_MNTH_DTAC_APP_ACCS_LOG_T01 AS(
SELECT CAST(to_char(REC_START_DT,'YYYYMM') AS INT) AS MNTH_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD
    ,CO_TYPE_CD
    ,SUM(NTRNS) AS NTRNS
FROM ${DB_AGG}.DAIL_DTAC_APP_ACCS_LOG AS A
WHERE to_char(REC_START_DT,'YYYYMM') = '${MONTH_ID}'
GROUP BY 1,2,3,4,5,6,7
)SEGMENTED BY HASH(SUBR_NUMB, CUST_NUMB) ALL NODES KSAFE 1;

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    MNTH_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD
    ,CO_TYPE_CD
    ,NTRNS
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    --,INS_TXF_BATCHID
    --,UPD_PROC_NAME
    --,UPD_TXF_BATCHID
    ,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,DW_LAST_UPDATE_TIME
)SELECT
     MNTH_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD
    ,CAST(CO_TYPE_CD AS VARCHAR(2)) AS CO_TYPE_CD
    ,NTRNS
    ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
    ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT
    ,0                              AS REC_DELETED_FLAG
    ,CAST('0' AS VARCHAR(10)) AS CTL_ID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(30)) AS INS_PROC_NAME
    --,NULL AS INS_TXF_BATCHID
    --,NULL AS UPD_PROC_NAME
    --,NULL AS UPD_TXF_BATCHID
    ,CAST('${MONTH_LDATE}' as DATE) AS BUSINESS_DATE
    ,'${EXECUTION_ID}'   	AS EXECUTION_ID
    ,'${PROCESS_NAME}'   	AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0)	AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.USAGE_MNTH_DTAC_APP_ACCS_LOG_T01;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_MNTH_DTAC_APP_ACCS_LOG_T01;
