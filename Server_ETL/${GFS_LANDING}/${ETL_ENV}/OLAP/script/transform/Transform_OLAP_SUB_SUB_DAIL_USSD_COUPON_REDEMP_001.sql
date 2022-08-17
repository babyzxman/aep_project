/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DAIL_USSD_COUPON_REDEMP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DAIL_USSD_COUPON_REDEMP
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan C.
#  Description     :  Daily Summary Key :: REDEMP_DT
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DAIL_USSD_COUPON_REDEMP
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.           02-10-2020   INITIAL VERSION
#  2.0          Watcharin KO.         23-07-2022   Change VoltageSecureAccess To SecureAccess
#  3.0          Nattawoot K.          17-08-2022   Change SecureAccess to VoltageSecureAccess
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DAIL_USSD_COUPON_REDEMP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELECT REDEMP.REDEMP_DT AS REDEMP_DT
      ,REDEMP.REDEMP_TM AS REDEMP_TM
      ,REDEMP.ACCT_ID AS ACCT_ID
      ,REDEMP.SBSCRPN_ID AS SBSCRPN_ID
      ,REDEMP.SUBR_ID AS SUBR_ID
      ,REDEMP.CMPGN_ID AS CMPGN_ID
      ,REDEMP.CNDTN_ID AS CNDTN_ID
      ,REDEMP.USSD_CMD AS USSD_CMD
      ,REDEMP.CHNL_CD AS CHNL_CD
      ,REDEMP.MSISDN AS MSISDN
      ,REDEMP.TEL_TYPE AS TEL_TYPE
      ,REDEMP.CUST_TYPE AS CUST_TYPE
      ,REDEMP.ATMPT_NO AS ATMPT_NO
      ,REDEMP.PROD_TYPE AS PROD_TYPE
      ,REDEMP.PROD_RSLT_TYPE AS PROD_RSLT_TYPE
      ,REDEMP.PROD_RSLT_VAL AS PROD_RSLT_VAL
      ,REDEMP.STAT AS STAT
      ,REDEMP.ERR_CD AS ERR_CD
      ,REDEMP.ERR_DESC AS ERR_DESC
      ,REDEMP.CRTRA AS CRTRA
      ,REDEMP.AOU_DAY AS AOU_DAY
      ,REDEMP.LAST_INV_AMT AS LAST_INV_AMT
      ,REDEMP.NTRN AS NTRN
      ,REDEMP.NTRN_SUCC AS NTRN_SUCC
      ,REDEMP.CO_TYPE_CD AS CO_TYPE_CD
      ,REDEMP.CMPGN_TYPE AS CMPGN_TYPE
      ,REDEMP.IMEI_NUM AS IMEI_NUM
      ,CASE WHEN REDEMP.IMEI_NUM IS NOT NULL THEN SUBSTR(public.VoltageSecureAccess(REDEMP.IMEI_NUM USING PARAMETERS config_dfs_path='/voltagesecure/conf', format='AlphaNumeric'),1,8) END AS IMEI_RNG
--      ,CASE WHEN REDEMP.IMEI_NUM IS NOT NULL THEN SUBSTR(${DB_BASE}.SECUREACCESS('Alphanumeric',REDEMP.IMEI_NUM),1,8) END AS IMEI_RNG
      ,REDEMP.SALE_CD AS SALE_CD
      ,REDEMP.SALE_GRP AS SALE_GRP
      ,REDEMP.DEVICE_BRAND AS DEVICE_BRAND
      ,REDEMP.DEVICE_MODEL AS DEVICE_MODEL
      ,REDEMP.DTAC_RWRD_FLAG AS DTAC_RWRD_FLAG  
      ,CAST(CAST('${DATE_ID}'::DATE  + INTERVAL '1' DAY AS DATE ) || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${DATE_ID}'::DATE  + INTERVAL '1' DAY AS DATE ) AS BUSINESS_DATE 

FROM ${DB_TRG}.SUB_A_USSD_COUPON_REDEMP REDEMP 
WHERE REDEMP.REDEMP_DT = '${DATE_DATE}'::DATE ) ;
