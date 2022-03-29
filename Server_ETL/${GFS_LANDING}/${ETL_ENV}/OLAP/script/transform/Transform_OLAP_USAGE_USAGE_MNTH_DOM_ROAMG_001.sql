/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_DOM_ROAMG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  MNTH_DOM_ROAMG
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_MNTH_DOM_ROAMG
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTC.MNTH_DOM_ROAMG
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
#  1.0     Thanyalak S.            2020-11-20              Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
    MNTH_ID,
    CELL_SITE_ID,
    PROVNC_CD,
    AMPHUR_CD,
    TUMBON_CD,
    SRVC_TYPE_NM,
    COMP_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    AOU_SEG,
    VOL,
    UOM_NM,
    RATE,
    ROAMG_NTWK_OPR_ID,
    ROAMG_NTWK_CONN,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    --INS_TXF_BATCHID,
    --UPD_PROC_NAME,
    --UPD_TXF_BATCHID,
    BUSINESS_DATE
)SELECT 
    CAST('${MONTH_ID}' AS INT) AS MNTH_ID,
    CELL_SITE_ID,
    PROVNC_CD,
    AMPHUR_CD,
    TUMBON_CD,
    SRVC_TYPE_NM,
    COMP_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    AOU_SEG,
    SUM(VOL),
    UOM_NM,
    MAX(RATE),
    ROAMG_NTWK_OPR_ID,
    ROAMG_NTWK_CONN,
    CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT,
    CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT,
    0                              AS REC_DELETED_FLAG,
    CAST('0' AS VARCHAR(10)) AS CTL_ID ,
    CAST('${PROCESS_NAME}' AS VARCHAR(30)) AS INS_PROC_NAME ,
    --NULL AS INS_TXF_BATCHID ,
    --NULL AS UPD_PROC_NAME ,
    --NULL AS UPD_TXF_BATCHID,
CAST('${MONTH_LDATE}' as DATE) AS BUSINESS_DATE
FROM DTPVTA.DAIL_DOM_ROAMG
WHERE CALL_START_DT >= '${MONTH_FDATE}' AND CALL_START_DT <= '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,12,14,15;
