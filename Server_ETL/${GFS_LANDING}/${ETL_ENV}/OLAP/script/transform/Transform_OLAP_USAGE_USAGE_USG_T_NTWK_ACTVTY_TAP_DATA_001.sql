/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_USG_T_NTWK_ACTVTY_TAP_DATA_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_USG_T_NTWK_ACTVTY_TAP_DATA
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load Common - USG_T_NTWK_ACTVTY_TAP_DATA
#
#  Target Table         :  DTPVTC.USG_T_NTWK_ACTVTY_TAP_DATA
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
#  1.0     Gun T.            2020-11-25         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- 1. Create temp table in order to keep data only one day.
--
DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_NTWK_ACTVTY_TAP_DATA_TRX;
CREATE TABLE ${DB_STAGE}.USG_T_NTWK_ACTVTY_TAP_DATA_TRX
AS (
SELECT
 subr_numb,
 subr_imsi,
 service_type,
 rcrd_type,
 strt_call_dttm,
 plmn_imsi,
 caml_srvc_levl,
 utc_time_offs,
 tap_utc_code,
 tap_sdr_code,
 tap_sdr_cost,
 tap_sdr_rate,
 tap_tax_code,
 tap_tax_amnt,
 tap_tax_rate,
 tap_caml_cost,
 tap_caml_tax,
 chrg_item,
 chrg_unit,
 actl_unit,
 chrg_amnt,
 tap_seqn,
 rap_seqn,
 tap_file_name as tap_filename,
 monthx,
 cnty_code,
 cnty_name,
 optr_name,
 company_type,
 file_cutoff_date_time,
 optr_code,
 called_party_number,
 charging_id,
 file_date,
 file_id,
 load_date,
 load_user
FROM  DTPVTO.DWO_PRM_TAP_DATA_RECORD
WHERE FILE_DATE = '${DATE_DATE}'::DATE + 1
)
SEGMENTED BY HASH(SUBR_IMSI,STRT_CALL_DTTM) ALL NODES KSAFE 1;

-- 2. Transform and load to table.
--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    START_DATE
   ,NTWK_ACTVTY_ID
   ,NTWK_ACTVTY_DIRCTN_CD -- RCRD_TYPE
   ,NTWK_ACTVTY_DIRCTN_ID
   ,NTWK_ACTVTY_DIRCTN_NM
   ,NTWK_ACTVTY_START_DTTM
   ,NTWK_ACTVTY_STTLMNT_CUTOFF_DTTM
   ,ACTL_DURATION
   ,CHRGD_DURATION
   ,TAP_CHRG_ITEM_CD
   ,TAP_CHRG_ITEM_DSC
   ,ORIGNG_MSISDN
   ,TRMNG_MSISDN
   ,CHRGD_MSISDN  -- CHRGD_ACCS_METH_ID
-- Add new columns.
   ,CALLD_FROM_HM_CNTRY_ID
   ,CALLD_TO_HM_CNTRY_ID
   ,CALLD_FROM_ROAMG_CNTRY_ID
   ,CALLD_TO_ROAMG_CNTRY_ID
   ,ORIGNG_HM_NTWK_OPR_ID
   ,TRMNG_HM_NTWK_OPR_ID
   ,ORIGNG_ROAMG_NTWK_OPR_ID
   ,TRMNG_ROAMG_NTWK_OPR_ID
   ,ORIGNG_IMSI
   ,TRMNG_IMSI
   ,STTLMNT_FILE_SEQ_NUM
   ,SRVC_TYPE_CD
   ,SRVC_TYPE_DSC
   ,IMSI_NUM
   ,TAP_FILENAME
   ,CAMEL_SRVC_LVL_CD
   ,CAMEL_SRVC_LVL_DSC
   ,GMT_OFFSET_TIME
   ,ACCT_CO_PARTY_TYPE
   ,GPRS_CHARGING_ID
   ,NTWK_ACTVTY_CHRG_AMT
   ,NTWK_ACTVTY_TAX_AMT
   ,NTWK_ACTVTY_SDR_COST
   ,NTWK_ACTVTY_SDR_RATE
   ,NTWK_ACTVTY_CAMEL_COST
   ,NTWK_ACTVTY_CAMEL_TAX
   ,FILE_ID
   ,FILE_DATE
   ,LOAD_USER
   ,LOAD_DATE
-- processing columns.
   -- PROCESS_NAME
   -- EXECUTION_ID
   -- DW_LAST_UPDATE_TIME
 )
SELECT
    '${DATE_DATE}'::DATE AS START_DATE
   ,('TAP_DATA'||'_'||COALESCE(TRIM(PRM.TAP_SEQN),'') ||'_'||
     COALESCE(TRIM(PRM.SUBR_IMSI),'')||'_'||
     COALESCE(TRIM(PRM.SERVICE_TYPE),'')||'_'||
     COALESCE(TRIM(PRM.RCRD_TYPE),'')||'_'||
     COALESCE(TRIM(to_char(PRM.STRT_CALL_DTTM,'YYYYMMDDHHMISS'))))::VARCHAR(100) AS NTWK_ACTVTY_ID
   ,PRM.RCRD_TYPE AS NTWK_ACTVTY_DIRCTN_CD
   ,(CASE
	   WHEN PRM.RCRD_TYPE = 'CSCFW'   THEN 106
	   WHEN PRM.RCRD_TYPE = 'GPRS'    THEN 109
	   WHEN PRM.RCRD_TYPE = 'GPRSLTE' THEN 112
	   WHEN PRM.RCRD_TYPE = 'CSMTC'   THEN 105
	   WHEN PRM.RCRD_TYPE = 'SMSMT'   THEN 107
	   WHEN PRM.RCRD_TYPE = 'CSMOC'   THEN 104
	   WHEN PRM.RCRD_TYPE = 'SMSMO'   THEN 108
	   WHEN PRM.RCRD_TYPE = 'sup'     THEN 110
     END)                              AS NTWK_ACTVTY_DIRCTN_ID
   ,(CASE
       WHEN PRM.RCRD_TYPE = 'CSCFW'   THEN 'CallForward call'
       WHEN PRM.RCRD_TYPE = 'GPRS'    THEN 'GPRS'
       WHEN PRM.RCRD_TYPE = 'GPRSLTE' THEN 'GPRS LTE'
       WHEN PRM.RCRD_TYPE = 'CSMTC'   THEN 'Incoming call'
       WHEN PRM.RCRD_TYPE = 'SMSMT'   THEN 'Incoming SMS'
       WHEN PRM.RCRD_TYPE = 'CSMOC'   THEN 'Outgoing call'
       WHEN PRM.RCRD_TYPE = 'SMSMO'   THEN 'Outgoing SMS'
       WHEN PRM.RCRD_TYPE = 'sup'     THEN 'Suplimentary'
     END)                               AS NTWK_ACTVTY_DIRCTN_NM
   ,PRM.STRT_CALL_DTTM                  AS NTWK_ACTVTY_START_DTTM
   ,PRM.FILE_CUTOFF_DATE_TIME           AS NTWK_ACTVTY_STTLMNT_CUTOFF_DTTM
   ,PRM.ACTL_UNIT::INTEGER              AS ACTL_DURATION
   ,PRM.CHRG_UNIT::INTEGER              AS CHRGD_DURATION
   ,PRM.CHRG_ITEM                       AS TAP_CHRG_ITEM_CD
   ,(CASE
       WHEN PRM.CHRG_ITEM = 'A' THEN 'Call set up attempt'
       WHEN PRM.CHRG_ITEM = 'C' THEN 'Content'
       WHEN PRM.CHRG_ITEM = 'D' THEN 'Duration based charge'
       WHEN PRM.CHRG_ITEM = 'E' THEN 'Event based Charge'
       WHEN PRM.CHRG_ITEM = 'F' THEN 'Fixed (one-off) charge'
       WHEN PRM.CHRG_ITEM = 'L' THEN 'Calendar (e.g. daily usage charge)'
       WHEN PRM.CHRG_ITEM = 'V' THEN 'Volume (outgoing) based charge'
       WHEN PRM.CHRG_ITEM = 'W' THEN 'Volume (incoming) based charge'
       WHEN PRM.CHRG_ITEM = 'X' THEN 'Volume (total volume) based charge'
     END)                               AS TAP_CHRG_ITEM_DSC
   ,(CASE
      WHEN PRM.RCRD_TYPE IN ('CSMOC','SMSMO','GPRS','GPRSLTE') AND PRM.SUBR_NUMB IS NOT NULL AND PRM.SUBR_NUMB <> '-' THEN PRM.SUBR_NUMB
      WHEN PRM.RCRD_TYPE IN ('CSMTC','CSCFW','SMSMT') AND PRM.CALLED_PARTY_NUMBER IS NOT NULL AND PRM.CALLED_PARTY_NUMBER <> '-' THEN PRM.CALLED_PARTY_NUMBER
      ELSE IMSI.SUBR_NUMB
     END)                               AS ORIGNG_MSISDN
   ,(CASE
      WHEN PRM.RCRD_TYPE IN ('CSMTC','CSCFW','SMSMT') AND PRM.SUBR_NUMB IS NOT NULL AND PRM.SUBR_NUMB <> '-' THEN PRM.SUBR_NUMB
      WHEN PRM.RCRD_TYPE IN ('CSMOC','SMSMO','GPRS','GPRSLTE') AND PRM.CALLED_PARTY_NUMBER IS NOT NULL AND PRM.CALLED_PARTY_NUMBER <> '-' THEN PRM.CALLED_PARTY_NUMBER
      ELSE IMSI.SUBR_NUMB
     END)                               AS TRMNG_MSISDN
   ,PRM.SUBR_NUMB                       AS CHRGD_MSISDN
--
   ,(CASE WHEN PRM.RCRD_TYPE NOT IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME LIKE 'CDTHA%') THEN PRM.CNTY_CODE END)     AS CALLD_FROM_HM_CNTRY_ID
   ,(CASE WHEN PRM.RCRD_TYPE     IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME LIKE 'CDTHA%') THEN PRM.CNTY_CODE END)     AS CALLD_TO_HM_CNTRY_ID
   ,(CASE WHEN PRM.RCRD_TYPE NOT IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.CNTY_CODE END) AS CALLD_FROM_ROAMG_CNTRY_ID
   ,(CASE WHEN PRM.RCRD_TYPE     IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.CNTY_CODE END) AS CALLD_TO_ROAMG_CNTRY_ID
   ,(CASE WHEN PRM.RCRD_TYPE NOT IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME LIKE 'CDTHA%') THEN PRM.OPTR_CODE END)     AS ORIGNG_HM_NTWK_OPR_ID
   ,(CASE WHEN PRM.RCRD_TYPE     IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME LIKE 'CDTHA%') THEN PRM.OPTR_CODE END)     AS TRMNG_HM_NTWK_OPR_ID
   ,(CASE WHEN PRM.RCRD_TYPE NOT IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.OPTR_CODE END) AS ORIGNG_ROAMG_NTWK_OPR_ID
   ,(CASE WHEN PRM.RCRD_TYPE     IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.OPTR_CODE END) AS TRMNG_ROAMG_NTWK_OPR_ID
   ,(CASE WHEN PRM.RCRD_TYPE NOT IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.SUBR_IMSI END) AS ORIGNG_IMSI
   ,(CASE WHEN PRM.RCRD_TYPE     IN ('CSMTC','CSCFW','SMSMT') AND (PRM.TAP_FILENAME NOT LIKE 'CDTHA%') THEN PRM.SUBR_IMSI END) AS TRMNG_IMSI
   ,PRM.TAP_SEQN                        AS STTLMNT_FILE_SEQ_NUM
   ,(CASE
      WHEN PRM.RCRD_TYPE IN ('CSMOC','CSMTC','CSCFW') THEN '0'
      WHEN PRM.RCRD_TYPE IN ('SMSMO','SMSMT')         THEN '1'
      WHEN PRM.RCRD_TYPE IN ('GPRS','GPRSLTE')        THEN '2'
     END)                               AS SRVC_TYPE_CD
   ,(CASE
      WHEN PRM.RCRD_TYPE IN ('CSMOC','CSMTC','CSCFW') THEN 'Voice'
      WHEN PRM.RCRD_TYPE IN ('SMSMO','SMSMT')         THEN 'SMS'
      WHEN PRM.RCRD_TYPE IN ('GPRS','GPRSLTE')        THEN 'DATA'
     END)                               AS SRVC_TYPE_DSC
   ,PRM.SUBR_IMSI                       AS IMSI_NUM
   ,PRM.TAP_FILENAME
   ,PRM.CAML_SRVC_LEVL                  AS CAMEL_SRVC_LVL_CD
   ,(CASE
      WHEN PRM.CAML_SRVC_LEVL = 0 THEN 'basic'
      WHEN PRM.CAML_SRVC_LEVL = 1 THEN 'medium'
      WHEN PRM.CAML_SRVC_LEVL = 2 THEN 'high'
      WHEN PRM.CAML_SRVC_LEVL = 3 THEN 'maximum'
     END)                               AS CAMEL_SRVC_LVL_DSC
   ,PRM.UTC_TIME_OFFS                   AS GMT_OFFSET_TIME
   ,(CASE
      WHEN PRM.COMPANY_TYPE = '1' THEN 'DTAC'
      WHEN PRM.COMPANY_TYPE = '2' THEN 'DTN'
     END) AS ACCT_CO_PARTY_TYPE
   ,PRM.CHARGING_ID                     AS GPRS_CHARGING_ID
   ,PRM.CHRG_AMNT                       AS NTWK_ACTVTY_CHRG_AMT
   ,PRM.TAP_TAX_AMNT                    AS NTWK_ACTVTY_TAX_AMT
   ,PRM.TAP_SDR_COST                    AS NTWK_ACTVTY_SDR_COST
   ,PRM.TAP_SDR_RATE                    AS NTWK_ACTVTY_SDR_RATE
   ,PRM.TAP_CAML_COST                   AS NTWK_ACTVTY_CAMEL_COST
   ,PRM.TAP_CAML_TAX                    AS NTWK_ACTVTY_CAMEL_TAX
   ,PRM.FILE_ID
   ,PRM.FILE_DATE
   ,PRM.LOAD_USER
   ,PRM.LOAD_DATE
FROM ${DB_STAGE}.USG_T_NTWK_ACTVTY_TAP_DATA_TRX AS PRM
LEFT JOIN DTPVTB.DWR_CCB_CS_SUBR_IMSI           AS IMSI
  ON PRM.SUBR_IMSI = IMSI.IMSI_NUMB
 AND PRM.STRT_CALL_DTTM >= IMSI.STRT_DTTM
 AND PRM.STRT_CALL_DTTM <= COALESCE(IMSI.END_DTTM, CAST('9999-12-31 23:59:59' AS TIMESTAMP(0)))
 ;
