/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_MNTH_SNP_ACCOUNT_PRP_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.MNTH_SNP_ACCOUNT_PRP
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
#  1.0		Krailas S.	           28-09-2020	   Initial Version
#
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.MNTH_SNP_ACCOUNT_PRP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
MNTH_ID
,ACCT_ID
,COMP_CD
,COMP_SHRT_NM
,PARTY_ID
,ACCT_CLASS_CD
,ACCT_CLASS_NM
,ACCT_STAT_CD
,ACCT_STAT_NM
,ACCT_CLSE_DT
,MAIL_ADDR_ID
,BAL_MAIN_AMT
,BAL_LOAN_AMT
,BAL_BONUS_AMT
,BAL_BONUS_EXP_DT
,BAL_PUNCH_AMT
,BAL_PUNCH_EXP_DT
,SWTCH_ON_DT
,SEG_NM
,BAL_APP_AMT
,BAL_APP_EXP_DT
,BAL_DVC_AMT
,BAL_DVC_EXP_DT
,BAL_PRE_ACTVN_AMT
,BAL_PRE_ACTVN_EXP_DT
,BUSINESS_DATE
)
SELECT CAST('${MONTH_ID}' AS INT)  AS MNTH_ID
,ACC_DAILY.ACCT_ID AS ACCT_ID
,ACC_DAILY.COMP_CD AS COMP_CD
,ACC_DAILY.COMP_SHRT_NM AS COMP_SHRT_NM
,ACC_DAILY.PARTY_ID AS PARTY_ID
,ACC_DAILY.ACCT_CLASS_CD AS ACCT_CLASS_CD
,ACC_DAILY.ACCT_CLASS_NM AS ACCT_CLASS_NM
,ACC_DAILY.ACCT_STAT_CD AS ACCT_STAT_CD
,ACC_DAILY.ACCT_STAT_NM AS ACCT_STAT_NM
,ACC_DAILY.ACCT_CLSE_DT AS ACCT_CLSE_DT
,NULL AS MAIL_ADDR_ID
,ACC_DAILY.BAL_MAIN_AMT AS BAL_MAIN_AMT
,ACC_DAILY.BAL_LOAN_AMT AS BAL_LOAN_AMT
,ACC_DAILY.BAL_BONUS_AMT AS BAL_BONUS_AMT
,ACC_DAILY.BAL_BONUS_EXP_DT AS BAL_BONUS_EXP_DT
,ACC_DAILY.BAL_PUNCH_AMT AS BAL_PUNCH_AMT
,ACC_DAILY.BAL_PUNCH_EXP_DT AS BAL_PUNCH_EXP_DT
,ACC_DAILY.SWTCH_ON_DT AS SWTCH_ON_DT
,ACC_DAILY.SEG_NM AS SEG_NM
,ACC_DAILY.BAL_APP_AMT AS BAL_APP_AMT
,ACC_DAILY.BAL_APP_EXP_DT AS BAL_APP_EXP_DT
,ACC_DAILY.BAL_DVC_AMT AS BAL_DVC_AMT
,ACC_DAILY.BAL_DVC_EXP_DT AS BAL_DVC_EXP_DT
,ACC_DAILY.BAL_PRE_ACTVN_AMT AS BAL_PRE_ACTVN_AMT
,ACC_DAILY.BAL_PRE_ACTVN_EXP_DT AS BAL_PRE_ACTVN_EXP_DT
,'${MONTH_LDATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG}.SNP_ACCOUNT_PRP ACC_DAILY

where ACC_DAILY.DAY_ID = '${MONTH_LDATE}'::DATE;