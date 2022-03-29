/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_DTAC_APP_ACCS_LOG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_DTAC_APP_ACCS_LOG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPVTC.DAIL_DTAC_APP_ACCS_LOG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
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
#  1.0     Aman M.            2020-11-20         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG_DISTINCT;
CREATE TABLE ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG_DISTINCT AS
(
        SELECT DISTINCT *
        FROM ${DB_ODS}.DWO_MDD_DTAC_APP_ACCESSLOG AS A
        WHERE A.FILE_DATE = '${DATE_DATE}'
 );

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG;
CREATE TABLE ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG AS
(
        SELECT
                 A.FILE_DATE AS DAY_ID
                ,A.CUST_NUMB
                ,A.SUBR_NUMB
				,A.dtac_id
                ,COUNT(*) AS NTRNS
        FROM ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG_DISTINCT AS A
        WHERE A.FILE_DATE = '${DATE_DATE}'
        GROUP BY 1,2,3,4
 );

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAIL_DTAC_APP_ACCS_LOG;

/*
CREATE TABLE ${DB_STAGE}.VOL_DAIL_DTAC_APP_ACCS_LOG AS
 (
        SELECT
                A.DAY_ID
                ,SL.SUBR_ID
                ,SL.CURR_SBSCRPN_ID
                ,A.CUST_NUMB
                ,A.SUBR_NUMB
                ,ACCT.ACCT_TYPE_CD
                ,ACCT.ISSU_ORG_PARTY_ID AS CO_TYPE_CD
                ,A.NTRNS
        FROM DTPVTT.VOL_DTAC_APP_ACCS_LOG AS A
        LEFT JOIN DTPVTA.SBSCRPN_LOGIC AS SL
                ON A.CUST_NUMB = SL.ACCT_ID
               AND A.SUBR_NUMB = SL.MSISDN
        LEFT JOIN DTPVTC.ACCT AS ACCT
                ON A.CUST_NUMB = ACCT.ACCT_ID
 );
*/
CREATE TABLE ${DB_STAGE}.VOL_DAIL_DTAC_APP_ACCS_LOG AS
 (
        SELECT
                 A.DAY_ID
                ,SL.SUBR_ID
                ,SL.CURR_SBSCRPN_ID
                ,A.CUST_NUMB
                ,A.SUBR_NUMB
                ,ACCT.ACCT_TYPE_CD::INT AS ACCT_TYPE_CD
                ,ACCT.COMP_CODE         AS CO_TYPE_CD
                ,A.NTRNS
				,A.dtac_id
        FROM ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG AS A
        LEFT JOIN DTPVTA.SBSCRPN_LOGIC   AS SL
             ON A.CUST_NUMB = SL.ACCT_ID
            AND A.SUBR_NUMB = SL.MSISDN
        LEFT JOIN DTPVTB.DWR_CCB_CS_CUST AS ACCT
             ON A.CUST_NUMB = ACCT.CUST_NUMB
 );

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DAY_ID
    ,SUBR_ID
    ,CURR_SBSCRPN_ID
    ,SUBR_NUMB
    ,CUST_NUMB
    ,ACCT_TYPE_CD
    ,CO_TYPE_CD
    ,NTRNS
	,DTAC_ID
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
    A.DAY_ID
    ,A.SUBR_ID
    ,A.CURR_SBSCRPN_ID
    ,A.SUBR_NUMB
    ,A.CUST_NUMB
    ,A.ACCT_TYPE_CD
    ,A.CO_TYPE_CD
    ,A.NTRNS
	,A.dtac_id
    ,'${DATE_DATE} 00:00:00'                    AS REC_START_DT
    ,'9999-12-31 23:59:59'                      AS REC_END_DT
    ,'0'                                        AS REC_DELETED_FLAG
    ,'0'                                        AS CTL_ID
    ,'${PROCESS_NAME}'                          AS INS_PROC_NAME
    ,NULL                                       AS INS_TXF_BATCHID
    ,NULL                                       AS UPD_PROC_NAME
    ,NULL                                       AS UPD_TXF_BATCHID
    ,'${DATE_DATE}'::DATE                       AS BUSINESS_DATE
    ,'${EXECUTION_ID}'                          AS EXECUTION_ID
    ,'${PROCESS_NAME}'                          AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0)                       AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.VOL_DAIL_DTAC_APP_ACCS_LOG AS A ;

--DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG_DISTINCT;
--DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DTAC_APP_ACCS_LOG;
--DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DAIL_DTAC_APP_ACCS_LOG;
