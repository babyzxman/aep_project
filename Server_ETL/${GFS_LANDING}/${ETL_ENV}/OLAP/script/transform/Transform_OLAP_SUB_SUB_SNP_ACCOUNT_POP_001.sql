/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SNP_ACCOUNT_POP_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.SNP_ACCOUNT_POP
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
#  1.0		Krailas S.	           21-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => SNP_ACCOUNT_POP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
DAY_ID
,ACCT_ID
,PARTY_ID
,ACCT_CLASS_CD
,ACCT_CLASS_NM
,BILL_DAY
,BILL_CYC
,ACCT_STAT_CD
,ACCT_STAT_NM
,ACCT_CLSE_DT
,MAIL_ADDR_ID
,SWTCH_ON_DT
,ACCT_CR_LMT_AMT
,ACCT_ADTN_CR_LMT_AMT
,ACCT_SGST_CR_LMT_AMT
,LAST_INV_DT
,BAL_AMT
,COMP_CD
,COMP_SHRT_NM
,CREDIT_CNTRL_FLAG
,NOT_BAR_FLAG
,PTP_FLAG
,AOD_FLAG
,TEMP_CREDIT_LIMIT_FLAG
,INV_STAT_FLAG
,DIRECT_DEBIT_FLAG
,DUNNING_GROUP
,BUSINESS_DATE
)
SELECT ACC_DAILY.DAY_ID        AS DAY_ID
      ,ACC_DAILY.ACCT_ID       AS ACCT_ID
      ,ACC_DAILY.PARTY_ID      AS PARTY_ID
      ,ACC_DAILY.ACCT_CLASS_CD AS ACCT_CLASS_CD
      ,ACC_DAILY.ACCT_CLASS_NM AS ACCT_CLASS_NM
      ,ACC_DAILY.BILL_DAY      AS BILL_DAY
      ,ACC_DAILY.BILL_CYC      AS BILL_CYC
      ,ACC_DAILY.ACCT_STAT_CD  AS ACCT_STAT_CD
      ,ACC_DAILY.ACCT_STAT_NM  AS ACCT_STAT_NM
      ,ACC_DAILY.ACCT_CLSE_DT  AS ACCT_CLSE_DT
      ,NULL  AS MAIL_ADDR_ID
      ,ACC_DAILY.SWTCH_ON_DT   AS SWTCH_ON_DT
      ,ACC_DAILY.ACCT_CR_LMT_AMT      AS ACCT_CR_LMT_AMT
      ,ACC_DAILY.ACCT_ADTN_CR_LMT_AMT AS ACCT_ADTN_CR_LMT_AMT
      ,ACC_DAILY.ACCT_SGST_CR_LMT_AMT AS ACCT_SGST_CR_LMT_AMT
      ,ACC_DAILY.LAST_INV_DT   AS LAST_INV_DT
      ,ACC_DAILY.BAL_AMT       AS BAL_AMT
      ,ACC_DAILY.COMP_CD       AS COMP_CD
      ,ACC_DAILY.COMP_SHRT_NM  AS COMP_SHRT_NM
      ,ACC_DAILY.CREDIT_CNTRL_FLAG AS CREDIT_CNTRL_FLAG
      ,ACC_DAILY.NOT_BAR_FLAG  AS NOT_BAR_FLAG
      ,ACC_DAILY.PTP_FLAG      AS PTP_FLAG
      ,ACC_DAILY.AOD_FLAG      AS AOD_FLAG
      ,ACC_DAILY.TEMP_CREDIT_LIMIT_FLAG AS TEMP_CREDIT_LIMIT_FLAG
      ,ACC_DAILY.INV_STAT_FLAG AS INV_STAT_FLAG
      ,ACC_DAILY.DIRECT_DEBIT_FLAG AS DIRECT_DEBIT_FLAG
      ,ACC_DAILY.DUNNING_GROUP AS DUNNING_GROUP
      ,'${DATE_DATE}'::DATE    AS BUSINESS_DATE

FROM ${DB_COMMON}.SUB_D_PROFILE_ACCOUNT_DAILY ACC_DAILY
WHERE DAY_ID = '${DATE_DATE}'::DATE AND ACCT_TYPE_CD = 1 ;