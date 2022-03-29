/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_SNP_MNTH_SUBR_LOCN_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SNP_MNTH_SUBR_LOCN
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_SNP_MNTH_SUBR_LOCN
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.SNP_MNTH_SUBR_LOCN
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
#  1.0     Thanyalak S.            2020-10-27         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    MNTH_ID,
    SUBR_ID,
    CURR_SBSCRPN_ID,
    ACCT_TYPE,
    DATA_DT,
    L1W_TMBN_CD,
    L1W_AMPHUR_CD,
    L1W_PROVNC_CD,
    L1W_CLSTR_CD,
    L4W_TMBN_CD,
    L4W_AMPHUR_CD,
    L4W_PROVNC_CD,
    L4W_CLSTR_CD,
    L1W_CELL_SITE_ID,
    L4W_CELL_SITE_ID,
    SIM_TMBN_CD,
    SIM_AMPHUR_CD,
    SIM_PROVNC_CD,
    SIM_CLSTR_CD,
    DMS_PRTNR_ID,
    SWON_LOCN_CD,
    SWON_LOCN_PRTNR_ID,
    SWON_TMBN_CD,
    SWON_AMPHUR_CD,
    SWON_PROVNC_CD,
    FRST_USG_DT,
    FRST_USG_TMBN_CD,
    FRST_USG_AMPHUR_CD,
    FRST_USG_PROVNC_CD,
    SWTCH_ON_DT,
    SWTCH_ON_RSN_CD,
    SWTCH_OFF_DT,
    SWTCH_OFF_RSN_CD,
    CCB_STAT_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    COMP_CD,
    PREV_DTAC_SWTCH_ON_DT,
    CURR_PKG_ID,
    SBSCRPN_CLASS_CD,
    SIM_SPCL_TYPE_CD,
    --EDW_L1W_CELL_SITE_ID,
    --EDW_L4W_CELL_SITE_ID,
    --EDW_DMS_PRTNR_ID,
    --EDW_SWON_LOCN_PRTNR_ID,
    --EDW_CURR_PKG_ID,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID,
    BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
    --dw_last_update_time
)SELECT
    to_char(CAST('${DATE_DATE}' AS DATE),'YYYYMM')::INT AS MNTH_ID,
    SUBR_ID,
    CURR_SBSCRPN_ID,
    ACCT_TYPE,
    DATA_DT,
    L1W_TMBN_CD,
    L1W_AMPHUR_CD,
    L1W_PROVNC_CD,
    L1W_CLSTR_CD,
    L4W_TMBN_CD,
    L4W_AMPHUR_CD,
    L4W_PROVNC_CD,
    L4W_CLSTR_CD,
    L1W_CELL_SITE_ID,
    L4W_CELL_SITE_ID,
    SIM_TMBN_CD,
    SIM_AMPHUR_CD,
    SIM_PROVNC_CD,
    SIM_CLSTR_CD,
    DMS_PRTNR_ID,
    SWON_LOCN_CD,
    SWON_LOCN_PRTNR_ID,
    SWON_TMBN_CD,
    SWON_AMPHUR_CD,
    SWON_PROVNC_CD,
    FRST_USG_DT,
    FRST_USG_TMBN_CD,
    FRST_USG_AMPHUR_CD,
    FRST_USG_PROVNC_CD,
    SWTCH_ON_DT,
    SWTCH_ON_RSN_CD,
    SWTCH_OFF_DT,
    SWTCH_OFF_RSN_CD,
    CCB_STAT_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    COMP_CD,
    PREV_DTAC_SWTCH_ON_DT,
    CURR_PKG_ID,
    SBSCRPN_CLASS_CD,
    SIM_SPCL_TYPE_CD
,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
,CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT
,0                                            AS REC_DELETED_FLAG
,0                                            AS CTL_ID    
,NULL                                      AS INS_PROC_NAME
,NULL                                      AS INS_TXF_BATCHID       
,NULL                                      AS UPD_PROC_NAME
,NULL                                      AS UPD_TXF_BATCHID
,'${DATE_DATE}' AS BUSINESS_DATE
FROM DTPVTA.SNP_DAIL_SUBR_LOCN
WHERE DT = '${MONTH_LDATE}';

