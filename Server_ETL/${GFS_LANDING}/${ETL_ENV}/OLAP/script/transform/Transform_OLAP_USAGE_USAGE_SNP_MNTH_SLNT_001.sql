/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_SNP_MNTH_SLNT_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SNP_MNTH_SLNT
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_SNP_MNTH_SLNT
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.SNP_MNTH_SLNT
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
#  1.0     Thanyalak S.            2020-11-01              Initial Version
#  2.0     Phornlaphatsiri V.      2023-06-20              Add column SBSCRPN_PKG_LATEST_ACTY_DT,EXCHG_M2DAY_LATEST_ACTY_DT,OUTG_PRE2PRE_LATEST_ACTY_DT,INV_AGING_OLDEST_ACTY_DT,
#  3.0     Watcharin Ko.           2023-07-27              Add column PREPAID_LATEST_ACTY_DT
#  4.0     Watcharin Ko.           2023-08-02              Add column RFLL_LATEST_ACTY_DT,INCM_SMS_LATEST_ACTY_DT,INCM_VC_LATEST_ACTY_DT
#                                                                     SLNT_1WAY_NEWCO_LATEST_ACTY_DT,SLNT_2WAY_NEWCO_LATEST_ACTY_DT
#  ---------------------------------------------------------------------
########################################################################*/

/* Insert into ready to target */
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    SUBR_ID,
    MNTH_ID,
    DT,
    DOM_VC_LATEST_ACTY_DT,
    DATA_LATEST_ACTY_DT,
    SMS_LATEST_ACTY_DT,
    MMS_LATEST_ACTY_DT,
    IDD_LATEST_ACTY_DT,
    IR_LATEST_ACTY_DT,
    SLNT_1WAY_LATEST_ACTY_DT,
    SLNT_2WAY_LATEST_ACTY_DT,
    SLNT_1WAY_NEWCO_LATEST_ACTY_DT,
    SLNT_2WAY_NEWCO_LATEST_ACTY_DT,
    SLNT_OUTG_LATEST_ACTY_DT,
    DIRECT_RFLL_LATEST_ACTY_DT,
    INCM_LATEST_ACTY_DT,
    INCM_SMS_LATEST_ACTY_DT,
    INCM_VC_LATEST_ACTY_DT,
    SBSCRPN_PKG_LATEST_ACTY_DT,
    RFLL_LATEST_ACTY_DT,
    EXCHG_M2DAY_LATEST_ACTY_DT, 
    OUTG_PRE2PRE_LATEST_ACTY_DT,
    INV_AGING_OLDEST_ACTY_DT,
    PREPAID_LATEST_ACTY_DT,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    BUSINESS_DATE
)
SELECT
    SUBR_ID,
    TO_CHAR(CAST('${DATE_DATE}' AS DATE),'YYYYMM')::INT AS MNTH_ID,
    DATE '${DATE_DATE}' AS DT,
    DOM_VC_LATEST_ACTY_DT,
    DATA_LATEST_ACTY_DT,
    SMS_LATEST_ACTY_DT,
    MMS_LATEST_ACTY_DT,
    IDD_LATEST_ACTY_DT,
    IR_LATEST_ACTY_DT,
    SLNT_1WAY_LATEST_ACTY_DT,
    SLNT_2WAY_LATEST_ACTY_DT,
    SLNT_1WAY_NEWCO_LATEST_ACTY_DT,
    SLNT_2WAY_NEWCO_LATEST_ACTY_DT,
    SLNT_OUTG_LATEST_ACTY_DT,
    DIRECT_RFLL_LATEST_ACTY_DT,
    INCM_LATEST_ACTY_DT,
    INCM_SMS_LATEST_ACTY_DT,
    INCM_VC_LATEST_ACTY_DT,
    SBSCRPN_PKG_LATEST_ACTY_DT,
    RFLL_LATEST_ACTY_DT,
    EXCHG_M2DAY_LATEST_ACTY_DT, 
    OUTG_PRE2PRE_LATEST_ACTY_DT,
    INV_AGING_OLDEST_ACTY_DT,
    PREPAID_LATEST_ACTY_DT,
    CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT,
    CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT,
    0 AS REC_DELETED_FLAG,
    0 AS CTL_ID ,
    NULL AS INS_PROC_NAME ,
    NULL AS INS_TXF_BATCHID ,
    NULL AS UPD_PROC_NAME ,
    NULL AS UPD_TXF_BATCHID,
    '${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_AGG}.SNP_DAIL_SLNT
WHERE DT = DATE '${DATE_DATE}';
