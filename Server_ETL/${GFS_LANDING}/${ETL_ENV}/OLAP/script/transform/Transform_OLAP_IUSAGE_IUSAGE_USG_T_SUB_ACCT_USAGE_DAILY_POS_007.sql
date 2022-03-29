/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_POS_007.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - DATA.
#  Target Table         :  ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY_POS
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/*
ALTER TABLE DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY_NEW DROP IF EXISTS PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='0');

-- Insert part - Prepaid
INSERT INTO DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY_NEW PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='0')
SELECT
  NTWK_ACTY_ID
, HR
, NTWRK_ACTY_CHRG_AMT
, DEFND_VAL_ID
, DEFND_VAL_FEE_TYPE_CD
, DEFND_VAL_FEE_CLASS_CD
, NTWK_ACTY_START_DTTM
, NTWK_ACTY_APPL_CHRG_SEQ_NUM
, SUB_ACCT_CHRG_AMT
, SUB_ACCT_CHRG_UOM_CD
, USG_SRVC_PROD_ID
, MAIN_OFFER_ID
, CHRGD_ACCT_ID
, CHRGD_SBSCRPN_ID
, CHRGD_ACCS_METH_ID
, DEFND_VAL_CHRG_DUR_MEAS
, DEFND_VAL_CHRG_DUR_UOM_CD
, NTWRK_ACTY_RERATED_IND
, BLL_CYCL_ID
, CHRGD_PROD_ID
, NTWK_ACTY_BAL_AFT_AMT
, NTWK_ACTY_BAL_UOM_CD
, NTWK_ACTY_STAT_DTTM
, USG_TYPE_CD
, PROCESS_NAME
, FILE_DT
, ADJUSTMENT_FLAG
, EXECUTION_ID
FROM ${DB_STAGE}.${RTG_TABLE_NAME}
where DATA_DT = '${DATE_DATE}'
  and PRE_PST_NOW_PMT_CD = '0' -- 0: Prepaid
;
*/
--
-- Insert part - Postpaid
--
ALTER TABLE DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY_NEW DROP IF EXISTS PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='1');

INSERT INTO DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY_NEW PARTITION (DATA_DT='${DATE_DATE}',PRE_PST_NOW_PMT_CD='1')
SELECT
  NTWK_ACTY_ID
, HR
, NTWRK_ACTY_CHRG_AMT
, DEFND_VAL_ID
, DEFND_VAL_FEE_TYPE_CD
, DEFND_VAL_FEE_CLASS_CD
, NTWK_ACTY_START_DTTM
, NTWK_ACTY_APPL_CHRG_SEQ_NUM
, SUB_ACCT_CHRG_AMT
, SUB_ACCT_CHRG_UOM_CD
, USG_SRVC_PROD_ID
, MAIN_OFFER_ID
, CHRGD_ACCT_ID
, CHRGD_SBSCRPN_ID
, CHRGD_ACCS_METH_ID
, DEFND_VAL_CHRG_DUR_MEAS
, DEFND_VAL_CHRG_DUR_UOM_CD
, NTWRK_ACTY_RERATED_IND
, BLL_CYCL_ID
, CHRGD_PROD_ID
, NTWK_ACTY_BAL_AFT_AMT
, NTWK_ACTY_BAL_UOM_CD
, NTWK_ACTY_STAT_DTTM
, USG_TYPE_CD
, PROCESS_NAME
, FILE_DT
, adjustment_flag
, EXECUTION_ID
FROM ${DB_STAGE}.${RTG_TABLE_NAME}
where DATA_DT = '${DATE_DATE}'
  and PRE_PST_NOW_PMT_CD = '1' -- 1: Postpaid
;
