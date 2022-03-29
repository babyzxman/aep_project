/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DAIL_SUBR_CNST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DAIL_SUBR_CNST
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan C.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DAIL_SUBR_CNST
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
#  1.0		Kanokwan R.          2020-10-20	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DAIL_SUBR_CNST
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
CNST_DATE
,SBSCRPN_ID
,SUBR_ID
,ACCT_ID
,MSISDN
,UNCNST_DATE
,CNST_CHNL
,CNST_VERSION
,CNST_ACCEPT_TYPE_CD
,CNST_ACCEPT_TYPE_DESC
,CRTE_DTTM
,CRTE_BY
,LAST_CHRG_DTTM
,LAST_CHRG_BY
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
SELECT SUBR_CNST.CNST_DATE AS CNST_DATE
      ,SUBR_CNST.SBSCRPN_ID AS SBSCRPN_ID
      ,SUBR_CNST.SUBR_ID AS SUBR_ID
      ,SUBR_CNST.ACCT_ID AS ACCT_ID
      ,SUBR_CNST.MSISDN AS MSISDN
      ,SUBR_CNST.UNCNST_DATE AS UNCNST_DATE
      ,SUBR_CNST.CNST_CHNL AS CNST_CHNL
      ,SUBR_CNST.CNST_VERSION AS CNST_VERSION
      ,SUBR_CNST.CNST_ACCEPT_TYPE_CD AS CNST_ACCEPT_TYPE_CD
      ,SUBR_CNST.CNST_ACCEPT_TYPE_DESC AS CNST_ACCEPT_TYPE_DESC
      ,SUBR_CNST.CRTE_DTTM AS CRTE_DTTM
      ,SUBR_CNST.CRTE_BY AS CRTE_BY
      ,SUBR_CNST.LAST_CHNG_DTTM AS LAST_CHRG_DTTM
      ,SUBR_CNST.LAST_CHNG_BY AS LAST_CHRG_BY
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_COMMON}.SUB_A_SUBR_CNST_DAILY SUBR_CNST
WHERE SUBR_CNST.CNST_DATE = '${DATE_DATE}'::DATE
;