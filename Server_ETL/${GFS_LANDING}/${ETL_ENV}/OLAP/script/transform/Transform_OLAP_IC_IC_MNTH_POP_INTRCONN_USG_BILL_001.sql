/*#######################################################################
# 
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_MNTH_POP_INTRCONN_USG_BILL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 

#  Target Table   :  DTPVTC.MNTH_POP_INTRCONN_USG_BILL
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
#  1.0        Chutima K.               14-10-2020       Initial Version
#  ---------------------------------------------------------------------

########################################################################*/
----------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.IC_USAGE_DAILY_BILL;
CREATE TABLE ${DB_STAGE}.IC_USAGE_DAILY_BILL (
 BUSINESS_DATE VARCHAR(10) --STRING
, SRVC_TYPE_CD INT
, AIRTM_TYPE_CD VARCHAR(5) -- STRING
, SBSCRPN_ID DECIMAL(38,0) --INT
, ACCT_ID DECIMAL(38,0) --BIGINT
, TRNST_INTRCONN_NTWK_CD VARCHAR(50) 
, NTWK_ACTY_DIRCTN_CD INT
, ORIGNG_NTWK_CD  VARCHAR(50)
, ORIGNG_OPTR_ID VARCHAR(50) 
, TRMNG_NTWK_CD VARCHAR(50)
, TRMNG_VMSC_NTWK_CD VARCHAR(50)
, CO_PARTY_ID INT
, INTRCONN_PARTY_ID VARCHAR(50) 
, NET_ACTY_PATH_TYPE_CD INT
, NTWK_ACTY_INTRCONN_TYPE_CD INT
, NET_ACTY_DUR_TM  DECIMAL(38,0)
, NTWK_ACTY_RAW_QTY  DECIMAL(38,0)
, NTWK_ACTY_ACTL_AMT DECIMAL(38,4)
, NCALL DECIMAL(38,0)
)
SEGMENTED BY (SBSCRPN_ID)	ALL NODES ;

COPY ${DB_STAGE}.IC_USAGE_DAILY_BILL FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/ic_usage_daily_bill/*.parq' PARQUET DIRECT;

