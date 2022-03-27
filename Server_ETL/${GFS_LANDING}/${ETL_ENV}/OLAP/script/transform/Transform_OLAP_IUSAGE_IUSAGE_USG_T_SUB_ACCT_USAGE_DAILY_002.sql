/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 : Part - SMS
#  Target Table         :  ${DB_COMMON}.USG_T_SUB_ACCT_USAGE_DAILY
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
#  1.0     Gun T.            2020-11-04        Initial Version
#  1.1     Ugrite H.         2021-06-13        modified transform condition for column NTWRK_ACTY_CHRG_AMT,SUB_ACCT_CHRG_AMT
#  ---------------------------------------------------------------------
########################################################################*/

-- --------------------------------------------------
-- 1 : Prepare transaction SMS.
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.SMS_USG_SB_ACCT_T01;

CREATE TABLE ${DB_STAGE}.SMS_USG_SB_ACCT_T01 
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
(
 SELECT SMS.*
 FROM 
 ( 
  SELECT 
     ntwrk_actvty_id          AS NTWK_ACTY_ID
    ,hr_key                   AS HR
    --,cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) AS NTWRK_ACTY_CHRG_AMT
    ,case when sb_acct_chrg_uom_cd is null and sb_acct_id in ('2000','2200','2500','2520','3000') then cast(ntwrk_acty_chrg_amt/10000 as decimal(38,4)) 
          else cast(coalesce(ntwrk_acty_chrg_amt,0) as decimal(38,4)) end AS NTWRK_ACTY_CHRG_AMT	
    ,sb_acct_id               AS DEFND_VAL_ID
    ,sb_acct_fee_typ_cd       AS DEFND_VAL_FEE_TYPE_CD
    ,sb_acct_fee_clss_cd      AS DEFND_VAL_FEE_CLASS_CD
    ,rated_tmstmp             AS NTWK_ACTY_START_DTTM
    ,ntwrk_actvty_chrg_seq_nm AS NTWK_ACTY_APPL_CHRG_SEQ_NUM
    --,cast(sb_acct_chrg as decimal(38,4)) AS SUB_ACCT_CHRG_AMT
    ,case when sb_acct_chrg_uom_cd is null and sb_acct_id in ('2000','2200','2500','2520','3000') then cast(sb_acct_chrg/10000 as decimal(38,4)) 
          else cast(sb_acct_chrg as decimal(38,4)) end AS SUB_ACCT_CHRG_AMT
    --,sb_acct_chrg_uom_cd      AS SUB_ACCT_CHRG_UOM_CD
    ,case when sb_acct_id in ('2000','2200','2500','2520','3000') then 'Baht' else sb_acct_chrg_uom_cd end AS SUB_ACCT_CHRG_UOM_CD
    ,usg_srvc_typ_cd          AS USG_SRVC_PROD_ID
    ,prmry_offr_id            AS MAIN_OFFER_ID
    ,chrgd_acct_id            AS CHRGD_ACCT_ID
    ,chrgd_sbscrpn_id         AS CHRGD_SBSCRPN_ID
    ,chrg_msisdn              AS CHRGD_ACCS_METH_ID
    ,chrg_dur_meas            AS DEFND_VAL_CHRG_DUR_MEAS
    ,chrg_dur_uom_cd          AS DEFND_VAL_CHRG_DUR_UOM_CD
    ,ntwrk_acty_rerated_ind   AS NTWRK_ACTY_RERATED_IND
    ,chrgd_subs_typ           AS PRE_PST_NOW_PMT_CD
    ,bll_cycl_id              AS BLL_CYCL_ID
    ,chrg_offr_id             AS CHRGD_PROD_ID
    --,cast(sb_acct_blnc as decimal(38,4)) AS NTWK_ACTY_BAL_AFT_AMT
    ,case when sb_acct_blnc_uom_cd is null and sb_acct_id in ('2000','2200','2500','2520','3000') then cast(sb_acct_blnc/10000 as decimal(38,4)) 
          else cast(sb_acct_blnc as decimal(38,4)) end AS NTWK_ACTY_BAL_AFT_AMT
    ,sb_acct_blnc_uom_cd      AS NTWK_ACTY_BAL_UOM_CD
    ,actvty_tmstmp            AS NTWK_ACTY_STAT_DTTM
    ,CAST('SMS' AS STRING)    AS USG_TYPE_CD
    ,process_name_p           AS PROCESS_NAME
    ,fle_dt                   AS FILE_DT
    ,data_date_p              AS DATA_DT
    ,rank() over (partition by ntwrk_actvty_id, rated_tmstmp, actvty_tmstmp,sb_acct_id,ntwrk_actvty_chrg_seq_nm order by actvty_tmstmp desc) as rank_no
  FROM  DTPHTB.DWB_NTWRK_SMS_USG_SB_ACCT 
  WHERE data_date_p = '${DATE_DATE}'
  ) AS SMS
 where SMS.rank_no = 1
 );
 

