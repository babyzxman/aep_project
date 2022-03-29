/* #######################################################################
#  Script        :  Transform_OLAP_IIC_IIC_IC_USAGE_DAILY_BILL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :
#  Team          :  BI
#  Developer     :  Chutima K.
#  SA            :  Owat Sornprasom
#  Description   :  Transaction inter connection
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.IC_USAGE_DAILY_BILL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0      Chutima K.        2020-10-27         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */
SET MEM_LIMIT=10gb;

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  MONTH_ID
, NTWK_ACTY_START_DT
, SRVC_TYPE_CD
, AIRTM_TYPE_CD
, SBSCRPN_ID
, ACCT_ID
, TRNST_INTRCONN_NTWK_CD
, NTWK_ACTY_DIRCTN_CD
, ORIGNG_NTWK_CD
, ORIGNG_OPTR_ID
, TRMNG_OPTR_ID
, TRMNG_VMSC_NTWK_CD
, CO_PARTY_ID
, INTRCONN_PARTY_ID
, NET_ACTY_PATH_TYPE_CD
, NTWK_ACTY_INTRCONN_TYPE_CD
, NET_ACTY_DUR_TM
, NTWK_ACTY_RAW_QTY
, NTWK_ACTY_ACTL_AMT
, NCALL
)
SELECT
 '${MONTH_LDATE}'
, NAIU.NTWK_ACTY_START_DT
, NAIU.SRVC_TYPE_CD
, CAST(NAIU.AIRTM_TYPE_CD AS VARCHAR(10)) AS AIRTM_TYPE_CD
, NAIU.SBSCRPN_ID
, NAIU.ACCT_ID
, NAIU.TRNST_INTRCONN_NTWK_CD
, NAIU.NTWK_ACTY_DIRCTN_CD
, NAIU.ORIGNG_NTWK_CD
, NAIU.ORIGNG_OPTR_ID
, NAIU.TRMNG_OPTR_ID
, NAIU.TRMNG_VMSC_NTWK_CD
, NAIU.CO_PARTY_ID
, NAIU.INTRCONN_PARTY_ID
, NAIU.NET_ACTY_PATH_TYPE_CD
, NAIU.NTWK_ACTY_INTRCONN_TYPE_CD
, SUM(NAIU.NET_ACTY_DUR_TM)
, SUM(NAIU.NTWK_ACTY_RAW_QTY)
, SUM(NAIU.NTWK_ACTY_ACTL_AMT)
, SUM(NO_OF_EVENTS) AS NCALL
FROM ${DB_TRG}.IC_USAGE_DAILY NAIU
INNER JOIN dtpv2htb.dwr_ccb_cs_cust ACC
ON NAIU.ACCT_ID = ACC.cust_numb
WHERE
NAIU.NTWK_ACTY_START_DT BETWEEN '${MONTH_FDATE}'
AND    '${MONTH_LDATE} 23:59:59' 
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16 ;

