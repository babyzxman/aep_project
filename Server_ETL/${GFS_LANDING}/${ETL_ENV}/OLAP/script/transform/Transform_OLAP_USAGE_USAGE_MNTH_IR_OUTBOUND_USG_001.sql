/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_MNTH_IR_OUTBOUND_USG_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  MNTH_IR_OUTBOUND_USG
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_MNTH_IR_OUTBOUND_USG
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.MNTH_IR_OUTBOUND_USG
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
#  2.0     Anon Y.                 2021-08-11              Add Cast Column ORIGNG_CNTRY_ID,TRMNG_CNTRY_ID
#  2.1     Ugrite H.               2021-09-11              Remove Cast Column ORIGNG_CNTRY_ID,TRMNG_CNTRY_ID
#  3.0     Nattawut K.             2023-10-09              Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_MNTH_IR_OUTBOUND_USG_T01;

CREATE TABLE ${DB_STAGE}.USAGE_MNTH_IR_OUTBOUND_USG_T01 
AS (
SELECT
     CAST('${MONTH_ID}' AS INT) AS NTWK_ACTY_START_MNTH
    ,SBSCRPN_ID AS SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD AS NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID AS USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD AS SRVC_TYPE_CD
    ,ACCT_TYPE_CD AS ACCT_TYPE_CD
    ,ACCT_CLASS_CD AS ACCT_CLASS_CD
    ,OFFER_ID AS OFFER_ID
    ,ADD_OFFER_ID AS ADD_OFFER_ID
    ,ADD_PROD_ID AS ADD_PROD_ID
    ,SRVC_PROD_ID AS SRVC_PROD_ID
    ,ORIGNG_NTWK_CD AS ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID AS ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID AS TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID AS TRMNG_CONTINENT_ZONE_ID
    ,CALL_DEST AS CALL_DEST
    ,R2M_IND AS R2M_IND
    ,HAPP_GO_INTR_IND AS HAPP_GO_INTR_IND
    ,PREP_CAML_IND AS PREP_CAML_IND
    ,INFO_SRC AS INFO_SRC
    ,CO_TYPE_CD AS CO_TYPE_CD
	,IMSI_NUM
    ,SUM(NCALL) AS NCALL
    ,SUM(ACTL_DUR_SEC) AS ACTL_DUR_SEC
    ,SUM(ACTL_DUR_MIN) AS ACTL_DUR_MIN
    ,SUM(CHRG_DUR_SEC) AS CHRG_DUR_SEC
    ,SUM(CHRG_DUR_MIN) AS CHRG_DUR_MIN
    ,SUM(ACTL_VOL) AS ACTL_VOL
    ,SUM(CHRG_VOL) AS CHRG_VOL
    ,SUM(ACTL_AMNT) AS ACTL_AMNT
    ,SUM(SDR_AMNT) AS SDR_AMNT
    ,SUM(BASE_AMNT) AS BASE_AMNT
FROM  DTPVTA.DAIL_IR_OUTBOUND_USG
WHERE REC_START_DT >= '${MONTH_FDATE}'::DATE
  AND REC_START_DT <= '${MONTH_LDATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22
);

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
/* Insert into ready to target */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    NTWK_ACTY_START_MNTH,
    SBSCRPN_ID,
    NTWK_ACTY_DIRCTN_CD,
    USG_SRVC_PROD_ID,
    SRVC_TYPE_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    OFFER_ID,
    ADD_OFFER_ID,
    ADD_PROD_ID,
    SRVC_PROD_ID,
    ORIGNG_NTWK_CD,
    ORIGNG_CNTRY_ID,
    TRMNG_CNTRY_ID,
    TRMNG_CONTINENT_ZONE_ID,
    CALL_DEST,
    R2M_IND,
    HAPP_GO_INTR_IND,
    PREP_CAML_IND,
    INFO_SRC,
    NCALL,
    ACTL_DUR_SEC,
    ACTL_DUR_MIN,
    CHRG_DUR_SEC,
    CHRG_DUR_MIN,
    ACTL_VOL,
    CHRG_VOL,
    ACTL_AMNT,
    SDR_AMNT,
    BASE_AMNT,
    CO_TYPE_CD,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    --INS_TXF_BATCHID,
    --UPD_PROC_NAME,
    --UPD_TXF_BATCHID,
   -- mnth_id,
    dw_last_update_time,
    business_date,
	IMSI_NUM
)
SELECT
    NTWK_ACTY_START_MNTH,
    SBSCRPN_ID,
    NTWK_ACTY_DIRCTN_CD,
    USG_SRVC_PROD_ID,
    SRVC_TYPE_CD,
    ACCT_TYPE_CD,
    ACCT_CLASS_CD,
    OFFER_ID,
    ADD_OFFER_ID,
    ADD_PROD_ID,
    SRVC_PROD_ID,
    CAST(ORIGNG_NTWK_CD AS VARCHAR(255)) AS ORIGNG_NTWK_CD,
    --CAST(ORIGNG_CNTRY_ID AS INT) AS ORIGNG_CNTRY_ID,
    --CAST(TRMNG_CNTRY_ID AS INT) AS TRMNG_CNTRY_ID,
    ORIGNG_CNTRY_ID,
    TRMNG_CNTRY_ID,
    TRMNG_CONTINENT_ZONE_ID,
    CALL_DEST,
    R2M_IND,
    HAPP_GO_INTR_IND,
    PREP_CAML_IND,
    INFO_SRC,
    NCALL,
    ACTL_DUR_SEC,
    ACTL_DUR_MIN,
    CHRG_DUR_SEC,
    CHRG_DUR_MIN,
    ACTL_VOL,
    CHRG_VOL,
    ACTL_AMNT,
    SDR_AMNT,
    BASE_AMNT,
    CO_TYPE_CD,
    CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT,
    CAST('9999-12-31 23:59:59'   AS TIMESTAMP) AS REC_END_DT,
    0                                          AS REC_DELETED_FLAG,
    CAST('0' AS VARCHAR(10))                   AS CTL_ID,
    CAST('${PROCESS_NAME}' AS VARCHAR(30))     AS INS_PROC_NAME ,
    --NULL AS INS_TXF_BATCHID ,
    --NULL AS UPD_PROC_NAME ,
    --NULL AS UPD_TXF_BATCHID,
    --CAST('${MONTH_LDATE}' as DATE)             AS MNTH_ID,
    now()::timestamp                           AS DW_LAST_UPDATE_TIME,
    CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE,
	IMSI_NUM
FROM ${DB_STAGE}.USAGE_MNTH_IR_OUTBOUND_USG_T01;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_MNTH_IR_OUTBOUND_USG_T01;

