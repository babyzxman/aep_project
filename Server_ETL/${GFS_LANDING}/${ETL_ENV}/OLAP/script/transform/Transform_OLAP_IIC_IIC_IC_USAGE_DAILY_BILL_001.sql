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
#  1.0       Chutima K.       2020-10-27         Initial Version
#  2.0       Watcharin Ko.    2021-10-18         Add REFRESH Statement
#  ---------------------------------------------------------------------
######################################################################## */
SET MEM_LIMIT=10gb;

DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_BILL;
CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_BILL (
  BUSINESS_DATE STRING
, SRVC_TYPE_CD  INT
, AIRTM_TYPE_CD STRING
, SBSCRPN_ID    DECIMAL(38,0) --INT
, ACCT_ID       DECIMAL(38,0) --BIGINT
, TRNST_INTRCONN_NTWK_CD        STRING
, NTWK_ACTY_DIRCTN_CD   INT
, ORIGNG_NTWK_CD        STRING
, ORIGNG_OPTR_ID        STRING
, TRMNG_OPTR_ID STRING
, TRMNG_VMSC_NTWK_CD    STRING
, CO_PARTY_ID   INT
, INTRCONN_PARTY_ID     STRING
, NET_ACTY_PATH_TYPE_CD INT
, NTWK_ACTY_INTRCONN_TYPE_CD    INT
, NET_ACTY_DUR_TM       DECIMAL(38,0)
, NTWK_ACTY_RAW_QTY     DECIMAL(38,0)
, NTWK_ACTY_ACTL_AMT    DECIMAL(38,4)
, NCALL  DECIMAL(38,0)
)
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.IC_USAGE_DAILY_BILL;
REFRESH DTPHTC.IC_POSTPAID_USAGE_MONTHLY;
REFRESH dtpv2htb.dwr_acct_bill_day_hist;

/*######################################################################################
  Interconnection Usage Daily
#######################################################################################*/

INSERT INTO ${DB_STAGE}.IC_USAGE_DAILY_BILL
(
  BUSINESS_DATE 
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
  '${DATE_DATE}' 
, NAIU.SRVC_TYPE_CD
, CAST(NAIU.AIRTM_TYPE_CD AS VARCHAR(10)) AS AIRTM_TYPE_CD
, NAIU.SBSCRPN_ID
, NAIU.ACCT_ID
, NAIU.TRNST_INTRCONN_NTWK_CD
, NTWK_ACTY_DIRCTN_CD  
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
, SUM(NCALL)
from DTPHTC.IC_POSTPAID_USAGE_MONTHLY NAIU
inner join dtpv2htb.dwr_acct_bill_day_hist BD 
ON BD.acct_id = NAIU.ACCT_ID
AND  BD.RCRD_END_DT  = '9999-12-31 23:59:59'
and ntwk_acty_start_dt BETWEEN   ADD_MONTHS(concat(SUBSTRING('${DATE_DATE}',1,8),lpad(CAST(bill_day_id as string),2,'0')),-1) + INTERVAL 1 DAY 
and concat(SUBSTRING('${DATE_DATE}',1,8),lpad(CAST(bill_day_id as string),2,'0'))
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15 ;

REFRESH ${DB_STAGE}.IC_USAGE_DAILY_BILL;
