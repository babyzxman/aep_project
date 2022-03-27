/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_VAS_USG_POP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_MNTH_VAS_USG_POP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic MNTH_VAS_USG_POP
#                       :
#  Target Table         :  DTPVTC.MNTH_VAS_USG_POP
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
#  1.0     Gun T.            2020-11-20         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*SELECT DROP_PARTITIONS('${DB_TRG}.mnth_vas_usg_pop', '${MONTH_FDATE}', '${MONTH_LDATE}','true');*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

/* DTPVTT.MNTH_VAS_USG_POP_USAGE */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
     MNTH_ID
    ,SBSCRPN_ID
    ,AIRTM_TYPE_CD
    ,VAS_APPL_CD
    ,ACCT_ID
    ,OFFER_ID
    ,NTWK_ACTY_REC_TYPE_CD
    ,NTWK_ACTY_ACTL_AMT
    ,CHRG_DUR_TM
    ,ACTL_DUR_TM
    ,CHRG_VOL
    ,ACTL_VOL
    ,NCALL
    ,CHRG_FLAG
    ,PROD_ID
    ,APN_ID_VAL
    ,CONTNT_ITEM_PROD_ID
    ,DEFND_VAL_ID
    ,CONTNT_APP_CD
    ,NCALL_CHRG
    ,NCALL_REFUND
    ,USG_SRVC_PROD_ID
    ,COMP_CD
    ,COMP_SHRT_NM 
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
     ${MONTH_ID} AS MNTH_ID
    ,SBSCRPN_ID
    ,AIRTM_TYPE_CD
    ,VAS_APPL_CD
    ,ACCT_ID
    ,OFFER_ID
    ,NTWK_ACTY_REC_TYPE_CD
    ,SUM(NTWK_ACTY_ACTL_AMT)
    ,SUM(CAST(CHRG_DUR_TM AS BIGINT)) AS CHRG_DUR_TM
    ,SUM(CAST(ACTL_DUR_TM AS BIGINT)) AS ACTL_DUR_TM
    ,SUM(CHRG_VOL)
    ,SUM(ACTL_VOL)
    ,SUM(NCALL)
    ,CHRG_FLAG
    ,TRIM(PROD_ID)
    ,APN_ID_VAL
    ,CONTNT_ITEM_PROD_ID
    ,DEFND_VAL_ID
    ,CAST(CONTNT_APP_CD AS INT) AS CONTNT_APP_CD
    ,SUM(NCALL_CHRG)            AS NCALL_CHRG
    ,SUM(NCALL_REFUND)          AS NCALL_REFUND
    ,USG_SRVC_PROD_ID
    ,COMP_CD
    ,COMP_SHRT_NM 
    ,'${MONTH_LDATE} 00:00:00'  AS REC_START_DT
    ,'9999-12-31 23:59:59'      AS REC_END_DT
    ,'0'                        AS REC_DELETED_FLAG
    ,'0'                        AS CTL_ID
    ,'${PROCESS_NAME}'          AS INS_PROC_NAME
    ,'${EXECUTION_ID}'          AS INS_TXF_BATCHID
    ,NULL  AS UPD_PROC_NAME
    ,NULL  AS UPD_TXF_BATCHID
    ,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_AGG}.DAIL_VAS_USG_POP
WHERE NTWK_ACTY_START_DT BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE
  AND  CAST(rec_start_dt AS DATE) BETWEEN '${MONTH_FDATE}'::DATE AND '${MONTH_LDATE}'::DATE
GROUP BY  2,3,4,5,6,7,14,15,16,17,18,19,22,23,24
;


--5904
