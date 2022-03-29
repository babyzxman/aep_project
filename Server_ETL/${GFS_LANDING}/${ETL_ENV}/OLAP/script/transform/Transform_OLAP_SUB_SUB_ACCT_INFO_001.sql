/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_ACCT_INFO_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_ACCT_INFO
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.ACCT_INFO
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
#  1.0		Nattawut K.	 27-08-2020	   Initial Version
#  1.1          Kanokwan R.      09-06-2021        Change Column CUST_TYPE_CD to ACCT_TYPE_CD,ADD Column,Rename Column         
#  ---------------------------------------------------------------------
########################################################################*/
/* -------------------------------------------------------------
 --CREATE TEMP TABLE => TEMP_SUB_ACCT_INFO 
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUB_ACCT_INFO ON COMMIT PRESERVE ROWS AS
SELECT  ACCT_ID
,CAST(ACCT_TYPE_CD AS INT) AS ACCT_TYPE_CD     
,ACCT_CLASS_CD
,BILL_DAY
,ACCT_STAT_CD
,ACCT_TITLE_NAME AS ACCT_TITLE_NM  
,ACCT_FIRST_NAME AS ACCT_FRST_NM  
,ACCT_LAST_NAME AS ACCT_LST_NM  
,ADDR_LINE1 AS ADDR_LN_1_TXT
,ADDR_LINE2 AS ADDR_LN_2_TXT
,ADDR_LINE3 AS ADDR_LN_3_TXT
,AMPHUR_CD AS AMPHUR_ID
,PROVINCE_CD AS PROVNC_ID
,SEG_NM AS ACCT_GRADE_ID
,ACCT_CLSE_DT AS ACCT_CLSE_DT
,COMP_CD
,COMP_SHRT_NM

FROM ${DB_COMMON}.SUB_D_PROFILE_ACCOUNT_DAILY
WHERE DAY_ID = '${DATE_DATE}'::DATE;

/*-----------------------------------
 --TRUNCATE/INSERT => ACCT_INFO_SUB
--------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,ACCT_TYPE_CD
,ACCT_CLASS_CD
,BILL_DAY
,ACCT_STAT_CD
,ACCT_TITLE_NM
,ACCT_FRST_NM
,ACCT_LST_NM
,ADDR_LN_1_TXT
,ADDR_LN_2_TXT
,ADDR_LN_3_TXT
,TMBN_ID
,AMPHUR_ID
,PROVNC_ID
,PSTL_ID
,LANG_TYPE_CD 
,ACCT_GRADE_ID
,ACCT_CLSE_DT
,COMP_CD
,COMP_SHRT_NM
,EDW_ACCT_GRADE_ID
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
SELECT ACCT_ID
,ACCT_TYPE_CD
,ACCT_CLASS_CD
,BILL_DAY
,ACCT_STAT_CD
,ACCT_TITLE_NM
,ACCT_FRST_NM
,ACCT_LST_NM
,ADDR_LN_1_TXT
,ADDR_LN_2_TXT
,ADDR_LN_3_TXT
,NULL AS TMBN_ID
,AMPHUR_ID
,PROVNC_ID
,NULL AS PSTL_ID
,NULL AS LANG_TYPE_CD
,ACCT_GRADE_ID
,ACCT_CLSE_DT
,COMP_CD
,COMP_SHRT_NM
,NULL AS EDW_ACCT_GRADE_ID
,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
,'9999-12-31 23:59:59' AS REC_END_DT
,0 AS REC_DELETED_FLAG
,0 AS CTL_ID
,null AS INS_PROC_NAME
,null AS INS_TXF_BATCHID
,null AS UPD_PROC_NAME
,null AS UPD_TXF_BATCHID
,'${DATE_DATE}'::DATE  AS BUSINESS_DATE

FROM TEMP_SUB_ACCT_INFO;