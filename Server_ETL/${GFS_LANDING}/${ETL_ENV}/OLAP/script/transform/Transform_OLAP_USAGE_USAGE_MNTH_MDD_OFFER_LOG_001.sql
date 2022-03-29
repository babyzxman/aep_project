/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_MDD_OFFER_LOG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_MNTH_MDD_OFFER_LOG
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE MONTHLY.
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic MNTH_MDD_OFFER_LOG
#                          Usage Application dtac i.e. View, subscriber, register package.
#  Target Table         :  DTPVTC.MNTH_MDD_OFFER_LOG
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

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* DTPVTT.MNTH_MDD_OFFER_LOG_USAGE */
(
     MNTH_ID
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
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
-- processing columns.
--   process_name
--   execution_id
)
SELECT
     ${MONTH_ID} AS MNTH_ID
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
    ,SUM(NTRNS) AS NTRNS
    ,SUM(PRICE) AS PRICE
    ,'${DATE_DATE} 00:00:00'::timestamp AS REC_START_DT
    ,'9999-12-31 23:59:59'::timestamp   AS REC_END_DT
    ,'0'                     AS REC_DELETED_FLAG
    ,'0'                     AS CTL_ID
    ,'${PROCESS_NAME}'       AS INS_PROC_NAME
    ,${EXECUTION_ID}         AS INS_TXF_BATCHID
    ,NULL                    AS UPD_PROC_NAME
    ,NULL                    AS UPD_TXF_BATCHID 
FROM ${DB_COMMON}.DAIL_MDD_OFFER_LOG  
WHERE DAY_ID >= '${MONTH_FDATE}'::DATE
  AND DAY_ID <= '${MONTH_LDATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13;

