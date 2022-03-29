/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_ACCT_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_ACCT
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan Chanchotiyan
#  Description     :  Truncate/Insert
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.ACCT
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
#  1.0		Kanokwan R.           02-10-2020	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.ACCT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,ACCT_NUM
,ACCT_TYPE_CD
,ACCT_DPOS_AMT 		
,SUB_ACCT_IND 		
,PMT_ACCT_IND
,UOM_CD 			
,ACCT_DUAL_BILL_IND 
,PREF_PMT_METH_CD	
,ACCT_SRC_ID 		
,ISSU_ORG_PARTY_ID
,PRIM_ACCS_METH_ID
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
SELECT ACCT_DAILY.ACCT_ID AS ACCT_ID
      ,NULL AS ACCT_NUM ----- waiting column
      ,ACCT_DAILY.ACCT_TYPE_CD ::integer AS ACCT_TYPE_CD
      ,NULL AS ACCT_DPOS_AMT ----- waiting column
      ,NULL AS SUB_ACCT_IND ----- waiting column
      ,ACCT_DAILY.PMNT_LEVL_FLAG AS PMT_ACCT_IND
      ,NULL AS UOM_CD ----- waiting column
      ,NULL AS ACCT_DUAL_BILL_IND ----- waiting column BUT TD HAVE DATA
      ,NULL AS PREF_PMT_METH_CD ----- waiting column
      ,NULL AS ACCT_SRC_ID ----- waiting column
      ,ACCT_DAILY.COMP_CD ::integer AS ISSU_ORG_PARTY_ID
      ,ACCT_DAILY.PRIM_ACCS_METH_ID AS PRIM_ACCS_METH_ID
      ,ACCT_DAILY.LAST_CHNG_DTTM AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 

FROM ${DB_TRG}.SUB_D_PROFILE_ACCOUNT_DAILY ACCT_DAILY
WHERE ACCT_DAILY.DAY_ID= '${DATE_DATE}'::DATE ;
