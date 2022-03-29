/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_USG_T_NTWK_ACTVTY_INBOUND_IDD_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_USG_T_NTWK_ACTVTY_INBOUND_IDD
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary semantic USG_T_NTWK_ACTVTY_INBOUND_IDD
#                          
#  Target Table         :  DTPVTC.USG_T_NTWK_ACTVTY_INBOUND_IDD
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
DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_NTWK_ACTVTY_INBOUND_IDD_TRX;
CREATE TABLE ${DB_STAGE}.USG_T_NTWK_ACTVTY_INBOUND_IDD_TRX -- VOL_NTWK_ACTY_INBND_IDD
AS (
SELECT 
   SUBR_NUMB,
   SUBR_IMSI,
   SERVICE_TYPE,
   RCRD_TYPE,
   STRT_CALL_DTTM,
   PLMN_IMSI,
   CHARGE_DURATION,
   IOT_AMOUNT,
   IDD_RATE,
   IDDCOST,
   MONTHX,
   CNTY_CODE,
   CNTY_NAME,
   OPTR_NAME,
   ACCESS_PREFIX,
   OPTR_CODE,
   CALLED_PARTY_NUMBER,
   CHARGING_ID,
   CHARGE_VOLUME,
   CALL_DURATION,
   CALL_VOLUME,
   FILE_ID,
   FILE_DATE,
   LOAD_USER,
   LOAD_DATE
FROM  DTPVTO.DWO_PRM_IR_IDD_RECORD
WHERE FILE_DATE = '${DATE_DATE}'::DATE + 1
)
SEGMENTED BY HASH(SUBR_NUMB,SUBR_IMSI,STRT_CALL_DTTM) ALL NODES KSAFE 1;

-- 2. Transform and load to table.
--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     START_DATE
    ,NTWK_ACTVTY_ID      
    ,NTWK_ACTVTY_DIRCTN_CD 
    ,NTWK_ACTVTY_DIRCTN_ID
    ,NTWK_ACTVTY_DIRCTN_NM
    ,NTWK_ACTVTY_START_DTTM 
    ,CHRGD_DURATION
    ,ACTL_DURATION
    ,DURATION_UOM_CD          
    ,CHRGD_DTA_VOLUME
    ,ACTL_DTA_VOLUME
    ,DTA_UOM_CD      
    ,MSISDN
    ,ACCT_ID
    ,DIALLED_SRVC_PRFX_NM_VAL 
    ,TRMNG_HM_NTWK_OPTR_ID
    ,CALLED_TO_HM_CNTRY_ID
    ,SRVC_TYPE_DSC
    ,SRVC_TYPE_CD
    ,ORIGNG_IMSI_NUM
    ,CALLED_PRTY_NUM
    ,GPRS_CHARGING_ID
    ,USG_SRVC_TYPE_CD
    ,NTWK_ACTVTY_IOT_AMT 
    ,NTWK_ACTVTY_IDD_AMT 
    ,NTWK_ACTVTY_IDD_COST 
    ,FILE_ID
    ,FILE_DATE
    ,LOAD_USER
    ,LOAD_DATE
   -- PROCESS_NAME
   -- EXECUTION_ID
   -- DW_LAST_UPDATE_TIME
 )
SELECT
     '${DATE_DATE}'::DATE AS START_DATE
    ,('IR_IDD_'||COALESCE(TRIM(PRM.SUBR_IMSI),'')||'_'||
      COALESCE(TRIM(PRM.SERVICE_TYPE),'') ||'_'||
      COALESCE(TRIM(PRM.RCRD_TYPE),'') ||'_'||
      COALESCE(TRIM(to_char(PRM.STRT_CALL_DTTM, 'YYYYMMDDHHMISS'))))::VARCHAR(100) AS NTWK_ACTVTY_ID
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
	 END)                         AS NTWK_ACTVTY_DIRCTN_ID
    ,(CASE 
	   WHEN PRM.RCRD_TYPE = 'CSCFW'   THEN 'CallForward call' 
	   WHEN PRM.RCRD_TYPE = 'GPRS'    THEN 'GPRS' 
	   WHEN PRM.RCRD_TYPE = 'GPRSLTE' THEN 'GPRS LTE'           
	   WHEN PRM.RCRD_TYPE = 'CSMTC'   THEN 'Incoming call' 
	   WHEN PRM.RCRD_TYPE = 'SMSMT'   THEN 'Incoming SMS' 
	   WHEN PRM.RCRD_TYPE = 'CSMOC'   THEN 'Outgoing call' 
	   WHEN PRM.RCRD_TYPE = 'SMSMO'   THEN 'Outgoing SMS' 
           WHEN PRM.RCRD_TYPE = 'sup'     THEN 'Suplimentary'
         END)                     AS NTWK_ACTVTY_DIRCTN_NM
    ,PRM.STRT_CALL_DTTM           AS NTWK_ACTVTY_START_DTTM 
    ,PRM.charge_duration          AS CHRGD_DURATION
    ,PRM.CALL_DURATION            AS ACTL_DURATION
    ,(CASE
        WHEN PRM.RCRD_TYPE = 'CSCFW' THEN 'Second' 
        WHEN PRM.RCRD_TYPE = 'CSMTC' THEN 'Second' 
        WHEN PRM.RCRD_TYPE = 'SMSMT' THEN 'Second' 
        WHEN PRM.RCRD_TYPE = 'CSMOC' THEN 'Second' 
      END)                        AS DURATION_UOM_CD          
    ,PRM.CHARGE_VOLUME            AS CHRGD_DTA_VOLUME
    ,PRM.CALL_VOLUME              AS ACTL_DTA_VOLUME
    ,(CASE 
        WHEN PRM.RCRD_TYPE = 'GPRS'    THEN 'Byte' 
        WHEN PRM.RCRD_TYPE = 'GPRSLTE' THEN 'Byte' 
      END)                        AS DTA_UOM_CD      
    ,PRM.SUBR_NUMB                AS MSISDN
    ,CAST(ACCT.ACCOUNTCODE AS DECIMAL(18,0)) AS ACCT_ID
    ,PRM.ACCESS_PREFIX            AS DIALLED_SRVC_PRFX_NM_VAL 
    ,PRM.OPTR_CODE                AS TRMNG_HM_NTWK_OPTR_ID
    ,PRM.CNTY_CODE                AS CALLED_TO_HM_CNTRY_ID
    ,(CASE
       WHEN PRM.RCRD_TYPE IN ('CSMOC','CSMTC','CSCFW') THEN 'Voice'
       WHEN PRM.RCRD_TYPE IN ('SMSMO','SMSMT')         THEN 'SMS'
       WHEN PRM.RCRD_TYPE IN ('GPRS','GPRSLTE')        THEN 'DATA'
      END)                        AS SRVC_TYPE_DSC
    ,(CASE
       WHEN PRM.RCRD_TYPE IN ('CSMOC','CSMTC','CSCFW') THEN '0'
       WHEN PRM.RCRD_TYPE IN ('SMSMO','SMSMT')         THEN '1'
       WHEN PRM.RCRD_TYPE IN ('GPRS','GPRSLTE')        THEN '2'
      END)                        AS SRVC_TYPE_CD
    ,PRM.SUBR_IMSI                AS ORIGNG_IMSI_NUM
    ,PRM.CALLED_PARTY_NUMBER      AS CALLED_PRTY_NUM
    ,PRM.CHARGING_ID              AS GPRS_CHARGING_ID
    ,(CASE 
        WHEN TRIM(PRM.ACCESS_PREFIX) = '001' THEN 1133 /*'Voice IDD-CAT 001' */
        WHEN TRIM(PRM.ACCESS_PREFIX) = '004' THEN 1134 /*'Voice IDD-DTAC/DTN 004' */
        WHEN TRIM(PRM.ACCESS_PREFIX) = '007' THEN 1112 /*'Voice IDD-TOT 007' */
        WHEN TRIM(PRM.ACCESS_PREFIX) = '008' THEN 1154 /*'Voice IDD-TOT 008' */
        WHEN TRIM(PRM.ACCESS_PREFIX) = '009' THEN 1156 /*'Voice IDD-CAT 009' */
        WHEN TRIM(PRM.ACCESS_PREFIX) = '+'   THEN 1158 /*'Voice IDD-DTAC/DTN +' */
       END)                       AS USG_SRVC_TYPE_CD
    ,PRM.IOT_AMOUNT               AS NTWK_ACTVTY_IOT_AMT 
    ,PRM.IDD_RATE                 AS NTWK_ACTVTY_IDD_AMT 
    ,PRM.IDDCOST                  AS NTWK_ACTVTY_IDD_COST 
    ,PRM.FILE_ID
    ,PRM.FILE_DATE
    ,PRM.LOAD_USER
    ,PRM.LOAD_DATE
FROM ${DB_STAGE}.USG_T_NTWK_ACTVTY_INBOUND_IDD_TRX AS PRM
LEFT JOIN DTPVTB.DWR_CBS_NUMSERVICE                AS NUM
 ON PRM.SUBR_NUMB=NUM.SERVICENUMBER
AND PRM.STRT_CALL_DTTM >= NUM.APPLYTIME 
AND PRM.STRT_CALL_DTTM <= NUM.EXPIRETIME
LEFT JOIN DTPVTB.DWR_CBS_BMP_CBE_SUBSCRIBER        AS CBCS
 ON NUM.SUBSCRIBERKEY = CBCS.SUBSCRIBERKEY
AND PRM.STRT_CALL_DTTM >= CBCS.APPLYTIME 
AND PRM.STRT_CALL_DTTM <= CBCS.EXPIRETIME
LEFT JOIN DTPVTB.DWR_CBS_ACCOUNT                   AS ACCT
 ON CBCS.USERMAINACCT = ACCT.ACCOUNTKEY
AND PRM.STRT_CALL_DTTM >= ACCT.APPLYTIME 
AND PRM.STRT_CALL_DTTM <= ACCT.EXPIRETIME 
;
