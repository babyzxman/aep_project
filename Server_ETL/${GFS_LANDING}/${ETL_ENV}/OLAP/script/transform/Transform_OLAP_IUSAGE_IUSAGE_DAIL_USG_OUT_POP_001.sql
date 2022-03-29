/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_POP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_DAIL_USG_OUT_POP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.DAIL_USG_OUT_POP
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
#  1.0     Gun T.            2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
set mem_limit=200gb;

--  --------------------------------------------------
--  0.1: Prepare data by BD_DATE (business_date)
--  --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
  SELECT 
       call_srvc_type_cd
      ,usg_srvc_prod_nm
      ,call_type_cat
      ,call_type_grp
      ,call_type_sub_grp
      ,data_chrg_meth
      ,ntwrk_acty_rerated_ind
      ,chrgd_sbscrpn_id
      ,cvrg_area_type_cd
      ,cvrg_area_type_dsc
      ,chrgd_accs_meth_id
      ,ntwk_acty_dirctn_cd
      ,ntwk_acty_dirctn_dsc
      ,ntwk_acty_path_type_cd
      ,ntwk_acty_path_type_dsc
      ,cllng_lac
      ,cllng_ci
      ,wrls_rmr_type_cd
      ,wrls_rmr_type_dsc
      ,trmntn_rsn_cd
      ,origng_srvc_num_val
      ,origng_cell_site_id
      ,trmng_cell_site_id
      ,origng_imsi_num
      ,trmng_imsi_num
      ,origng_imei_num
      ,trmng_imei_num
      ,calld_from_hm_cntry_id
      ,calld_to_hm_cntry_id
      ,origng_hm_ntwk_opr_id
      ,trmng_hm_ntwk_opr_id
      ,prim_offer_id
      ,prim_prod_id
      ,rtng_online_offline_ind
      ,chrgd_acct_id
      ,bll_cycl_id
      ,chrg_party_ind
      ,origng_roamg_ntwk_opr_id
      ,rmng_optr_id
      ,rmng_cntry_cd
      ,rmng_cntry_nm
      ,calld_from_roamg_cntry_id
      ,calld_from_roamg_cntry_nm
      ,prmry_sbscrbr_blnc
      ,scndry_sbscrbr_blnc
      ,scndry_subs_typ
      ,scndry_subs_bll_cycl_id
      ,scndry_acct_id
      ,prcng_zn_id
      ,call_type_cd
      ,ncall
      ,dur_meas
      ,dur_uom_cd
      ,chrg_dur_range
      ,chrg_dur_meas
      ,chrg_dur_uom_cd
      ,vas_ind_pock
      ,coalesce(ntwk_acty_chrg_debt_amt,0) as ntwk_acty_chrg_debt_amt
      ,coalesce(ntwk_acty_chrg_amt_main,0) as ntwk_acty_chrg_amt_main
      ,coalesce(ntwk_acty_chrg_amt_bonus,0) as ntwk_acty_chrg_amt_bonus
      ,coalesce(ntwk_acty_chrg_amt_bonus_happy,0) as ntwk_acty_chrg_amt_bonus_happy
      ,coalesce(ntwk_acty_chrg_amt_other,0) as ntwk_acty_chrg_amt_other
      ,coalesce(ntwk_acty_chrg_amt_loan,0) as ntwk_acty_chrg_amt_loan
      ,coalesce(ntwk_acty_ttl_disc_amt,0) as ntwk_acty_ttl_disc_amt
      ,coalesce(prmry_acct_ttl_chrg_amt,0) as prmry_acct_ttl_chrg_amt
      ,coalesce(prmry_acct_prepd_chrg_amt,0) as prmry_acct_prepd_chrg_amt
      ,coalesce(prmry_acct_pstpd_chrg_amt,0) as prmry_acct_pstpd_chrg_amt
      ,prmry_acct_free_call_qty
      ,prmry_acct_free_dur_sec
      ,coalesce(prmry_acct_fund_chrg_amt,0) as prmry_acct_fund_chrg_amt
      ,coalesce(scndry_acct_prepd_chrg_amt,0) as scndry_acct_prepd_chrg_amt
      ,scndry_acct_free_call_qty
      ,scndry_acct_free_dur_sec
      ,coalesce(scndry_acct_fund_chrg_amt,0) as scndry_acct_fund_chrg_amt
      ,call_frwd_ind
      ,calld_to_roamg_cntry_id
      ,calld_to_roamg_cntry_nm
      ,trmng_roamg_ntwk_opr_id
      ,atx_prod_id
      ,prim_defnd_val_id
      ,usg_srvc_prod_id
      ,idd_prefix
      ,diald_srvc_prefx_num_val
      ,dialld_nm
      ,coalesce(ntwk_acty_chrg_amt,0) as ntwk_acty_chrg_amt
      ,comp_cd
      ,process_name
      ,execution_id
      ,apn_id_val
      ,contnt_app_cd
      ,rat_type_cd
      ,rat_type_dsc
      ,ttl_data_vol_num
      ,ttl_data_vol_num_uom_cd
      ,contnt_item_prod_id
      ,cntnt_pymnt_ind
      ,gprs_chrg_id
      ,ggsn_ip_addr
      ,srvc_type_cd
      ,artm_type
      ,coalesce(ntwk_acty_chrg_amt_all_bonus,0) as ntwk_acty_chrg_amt_all_bonus
      ,coalesce(chrg_byte_other,0) as chrg_byte_other
      ,coalesce(chrg_byte,0) as chrg_byte
      ,coalesce(chrg_time_other,0) as chrg_time_other
      ,coalesce(chrg_time,0) as chrg_time
      ,trmng_accs_meth_id
      ,usg_type_cd
      ,ntwrk_actvty_id
      ,ntwk_acty_start_dttm
      ,call_nation
      ,data_connectivity
      ,trmng_sbscrpn_id
      ,actvty_tmstmp
      ,ntwk_acty_start_dt
      ,hr
      ,adjustment_flag
      ,ntwk_acty_roamg_prtnr_chrg_amt
      ,ntwk_acty_sub_seq_ref_num
      ,primary_acct_id
      ,data_dt
      ,pre_pst_now_pmt_cd  
  FROM ${DB_COMMON}.USG_A_USAGE_DAILY
  WHERE DATA_DT BETWEEN '${PREV_DATE_DATE}' AND '${NEXT_DATE_DATE}'
    AND NTWK_ACTY_START_DT BETWEEN '${PREV_DATE_DATE}' AND '${DATE_DATE}'
    AND PRE_PST_NOW_PMT_CD = '1' /* Postpaid */
);


REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01;

-- --------------------------------------------------
-- Create Temporary table combine all services.
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL;
CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL
(
/* voice */
     call_start_dt             varchar(50)
    ,ccb_sbscrpn_id            decimal(38,4)
    ,accs_meth_id              varchar(50)
    ,acct_id                   varchar(50)
    ,offer_id                  varchar(50)
    ,co_type_cd                varchar(50)
	,COMP_SHRT_NM			   varchar(50)
    ,vc_onet_cnt               bigint
    ,vc_onet_amt               decimal(38,4)
    ,vc_onet_mou               decimal(38,6)
    ,vc_onet_moc               decimal(38,6)
    ,vc_onet_durn              decimal(38,4)
    ,vc_ofnet_cnt              bigint
    ,vc_ofnet_amt              decimal(38,4)
    ,vc_ofnet_mou              decimal(38,6)
    ,vc_ofnet_moc              decimal(38,6)
    ,vc_ofnet_durn             decimal(38,4)
    ,vc_ais_cnt                bigint
    ,vc_ais_amt                decimal(38,4)
    ,vc_ais_mou                decimal(38,6)
    ,vc_ais_moc                decimal(38,6)
    ,vc_ais_durn               decimal(38,4)
    ,vc_dpc_cnt                bigint
    ,vc_dpc_amt                decimal(38,4)
    ,vc_dpc_mou                decimal(38,6)
    ,vc_dpc_moc                decimal(38,6)
    ,vc_dpc_durn               decimal(38,4)
    ,vc_dtac_cnt               bigint
    ,vc_dtac_amt               decimal(38,4)
    ,vc_dtac_mou               decimal(38,6)
    ,vc_dtac_moc               decimal(38,6)
    ,vc_dtac_durn              decimal(38,4)
    ,vc_trinet_cnt             bigint
    ,vc_trinet_amt             decimal(38,4)
    ,vc_trinet_mou             decimal(38,6)
    ,vc_trinet_moc             decimal(38,6)
    ,vc_trinet_durn            decimal(38,4)
    ,vc_dtn_cnt                bigint
    ,vc_dtn_amt                decimal(38,4)
    ,vc_dtn_mou                decimal(38,6)
    ,vc_dtn_moc                decimal(38,6)
    ,vc_dtn_durn               decimal(38,4)
    ,vc_hutch_cnt              bigint
    ,vc_hutch_amt              decimal(38,4)
    ,vc_hutch_mou              decimal(38,6)
    ,vc_hutch_moc              decimal(38,6)
    ,vc_hutch_durn             decimal(38,4)
    ,vc_true_cnt               bigint
    ,vc_true_amt               decimal(38,4)
    ,vc_true_mou               decimal(38,6)
    ,vc_true_moc               decimal(38,6)
    ,vc_true_durn              decimal(38,4)
    ,vc_ttt_cnt                bigint
    ,vc_ttt_amt                decimal(38,4)
    ,vc_ttt_mou                decimal(38,6)
    ,vc_ttt_moc                decimal(38,6)
    ,vc_ttt_durn               decimal(38,4)
    ,vc_onet_peak1822_cnt      bigint
    ,vc_onet_peak1822_amt      decimal(38,4)
    ,vc_onet_peak1822_mou      decimal(38,6)
    ,vc_onet_peak1822_moc      decimal(38,6)
    ,vc_onet_peak1822_durn     decimal(38,4)
    ,vc_ofnet_peak1822_cnt     bigint
    ,vc_ofnet_peak1822_amt     decimal(38,4)
    ,vc_ofnet_peak1822_mou     decimal(38,6)
    ,vc_ofnet_peak1822_moc     decimal(38,6)
    ,vc_ofnet_peak1822_durn    decimal(38,4)
    ,vc_onet_shrtcall1min_cnt  bigint
    ,vc_onet_shrtcall1min_amt  decimal(38,4)
    ,vc_onet_shrtcall1min_mou  decimal(38,6)
    ,vc_onet_shrtcall1min_moc  decimal(38,6)
    ,vc_onet_shrtcall1min_durn decimal(38,4)
    ,vc_ofnet_shrtcall1min_cnt bigint
    ,vc_ofnet_shrtcall1min_amt decimal(38,4)
    ,vc_ofnet_shrtcall1min_mou decimal(38,6)
    ,vc_ofnet_shrtcall1min_moc decimal(38,6)
    ,vc_ofnet_shrtcall1min_durn decimal(38,4)
    ,vc_onet_shrtcall3min_cnt  bigint
    ,vc_onet_shrtcall3min_amt  decimal(38,4)
    ,vc_onet_shrtcall3min_mou  decimal(38,6)
    ,vc_onet_shrtcall3min_moc  decimal(38,6)
    ,vc_onet_shrtcall3min_durn decimal(38,4)
    ,vc_ofnet_shrtcall3min_cnt bigint
    ,vc_ofnet_shrtcall3min_amt decimal(38,4)
    ,vc_ofnet_shrtcall3min_mou decimal(38,6)
    ,vc_ofnet_shrtcall3min_moc decimal(38,6)
    ,vc_ofnet_shrtcall3min_durn decimal(38,4)
    ,vc_freecall_cnt           bigint
    ,vc_freecall_mou           decimal(38,6)
    ,vc_freecall_moc           decimal(38,6)
    ,vc_freecall_durn          decimal(38,4)
    ,vc_freenumb_cnt           bigint
    ,vc_freenumb_mou           decimal(38,6)
    ,vc_freenumb_moc           decimal(38,6)
    ,vc_freenumb_durn          decimal(38,4)
    ,ir_vc_cnt                 bigint
    ,ir_vc_amt                 decimal(38,4)
    ,ir_vc_mou                 decimal(38,6)
    ,ir_vc_moc                 decimal(38,6)
    ,ir_vc_durn                decimal(38,4)
    ,idd_cat_cnt               bigint
    ,idd_cat_amt               decimal(38,4)
    ,idd_cat_mou               decimal(38,6)
    ,idd_cat_moc               decimal(38,6)
    ,idd_cat_durn              decimal(38,4)
    ,idd_tot_cnt               bigint
    ,idd_tot_amt               decimal(38,4)
    ,idd_tot_mou               decimal(38,6)
    ,idd_tot_moc               decimal(38,6)
    ,idd_tot_durn              decimal(38,4)
    ,idd_dtn_cnt               bigint
    ,idd_dtn_amt               decimal(38,4)
    ,idd_dtn_mou               decimal(38,6)
    ,idd_dtn_moc               decimal(38,6)
    ,idd_dtn_durn              decimal(38,4)
/* data */
    ,ir_gprs_cnt                bigint
    ,ir_gprs_amt                decimal(38,4)
    ,ir_gprs_nbyte              decimal(38,6)
    ,ir_gprs_durn               decimal(38,4)
    ,vas_cnt                    bigint
    ,vas_amt                    decimal(38,4)
    ,gprs_byte_cnt              bigint
    ,gprs_byte_actl_nbyte       decimal(38,6)
    ,gprs_byte_nbyte            decimal(38,6)
    ,gprs_byte_durn             decimal(38,4)
    ,gprs_byte_amt              decimal(38,4)
    ,gprs_tm_cnt                bigint
    ,gprs_tm_mou                decimal(38,6)
    ,gprs_tm_moc                decimal(38,6)
    ,gprs_tm_durn               decimal(38,4)
    ,gprs_tm_amt                decimal(38,4)
    ,gprs_tm_nbyte              decimal(38,6)
    ,cpa_wap_cnt                bigint
    ,cpa_wap_mou                decimal(38,6)
    ,cpa_wap_moc                decimal(38,6)
    ,cpa_wap_durn               decimal(38,4)
    ,cpa_wap_amt                decimal(38,4)
    ,wap_cnt                    bigint
    ,wap_mou                    decimal(38,6)
    ,wap_moc                    decimal(38,6)
    ,wap_durn                   decimal(38,4)
    ,wap_amt                    decimal(38,4)
    ,data_srvc_cnt              bigint
    ,data_srvc_amt              decimal(38,4)
    ,gprs3g_byte_cnt            bigint
    ,gprs3g_byte_kbyte          decimal(38,6)
    ,gprs3g_byte_actl_kbyte     decimal(38,6)
    ,gprs3g_byte_durn           decimal(38,4)
    ,gprs3g_byte_amt            decimal(38,4)
    ,gprs3g_tm_cnt              bigint
    ,gprs3g_tm_moc              decimal(38,6)
    ,gprs3g_tm_kbyte            decimal(38,6)
    ,gprs3g_tm_amt              decimal(38,4)
    ,gprs3g_tm_durn             decimal(38,4)
    ,gprs3g_850_byte_cnt        bigint
    ,gprs3g_850_byte_kbyte      decimal(38,6)
    ,gprs3g_850_byte_actl_kbyte decimal(38,6)
    ,gprs3g_850_byte_durn       decimal(38,4)
    ,gprs3g_850_byte_amt        decimal(38,4)
    ,gprs3g_850_tm_cnt          bigint
    ,gprs3g_850_tm_moc          decimal(38,6)
    ,gprs3g_850_tm_kbyte        decimal(38,6)
    ,gprs3g_850_tm_amt          decimal(38,4)
    ,gprs3g_850_tm_durn         decimal(38,4)
    ,gprs3g_2100_byte_cnt       bigint
    ,gprs3g_2100_byte_kbyte     decimal(38,6)
    ,gprs3g_2100_byte_actl_kbyte decimal(38,6)
    ,gprs3g_2100_byte_durn      decimal(38,4)
    ,gprs3g_2100_byte_amt       decimal(38,4)
    ,gprs3g_2100_tm_cnt         bigint
    ,gprs3g_2100_tm_moc         decimal(38,6)
    ,gprs3g_2100_tm_kbyte       decimal(38,6)
    ,gprs3g_2100_tm_amt         decimal(38,4)
    ,gprs3g_2100_tm_durn        decimal(38,4)
    ,gprs3g_unkn_byte_cnt       bigint
    ,gprs3g_unkn_byte_kbyte     decimal(38,6)
    ,gprs3g_unkn_byte_actl_kbyte decimal(38,6)
    ,gprs3g_unkn_byte_durn      decimal(38,4)
    ,gprs3g_unkn_byte_amt       decimal(38,4)
    ,gprs3g_unkn_tm_cnt         bigint
    ,gprs3g_unkn_tm_moc         decimal(38,6)
    ,gprs3g_unkn_tm_kbyte       decimal(38,6)
    ,gprs3g_unkn_tm_amt         decimal(38,4)
    ,gprs3g_unkn_tm_durn        decimal(38,4)
    ,gprs4g_byte_cnt            bigint
    ,gprs4g_byte_kbyte          decimal(38,6)
    ,gprs4g_byte_actl_kbyte     decimal(38,6)
    ,gprs4g_byte_durn           decimal(38,4)
    ,gprs4g_byte_amt            decimal(38,4)
    ,gprs4g_tm_cnt              bigint
    ,gprs4g_tm_moc              decimal(38,6)
    ,gprs4g_tm_kbyte            decimal(38,6)
    ,gprs4g_tm_amt              decimal(38,4)
    ,gprs4g_tm_durn             decimal(38,4)
    ,gprs4g_1800_byte_cnt       bigint
    ,gprs4g_1800_byte_kbyte     decimal(38,6)
    ,gprs4g_1800_byte_actl_kbyte decimal(38,6)
    ,gprs4g_1800_byte_durn      decimal(38,4)
    ,gprs4g_1800_byte_amt       decimal(38,4)
    ,gprs4g_1800_tm_cnt         bigint
    ,gprs4g_1800_tm_moc         decimal(38,6)
    ,gprs4g_1800_tm_kbyte       decimal(38,6)
    ,gprs4g_1800_tm_amt         decimal(38,4)
    ,gprs4g_1800_tm_durn        decimal(38,4)
    ,gprs4g_2100_byte_cnt       bigint
    ,gprs4g_2100_byte_kbyte     decimal(38,6)
    ,gprs4g_2100_byte_actl_kbyte decimal(38,6)
    ,gprs4g_2100_byte_durn      decimal(38,4)
    ,gprs4g_2100_byte_amt       decimal(38,4)
    ,gprs4g_2100_tm_cnt         bigint
    ,gprs4g_2100_tm_moc         decimal(38,6)
    ,gprs4g_2100_tm_kbyte       decimal(38,6)
    ,gprs4g_2100_tm_amt         decimal(38,4)
    ,gprs4g_2100_tm_durn        decimal(38,4)
    ,gprs4g_unkn_byte_cnt       bigint
    ,gprs4g_unkn_byte_kbyte     decimal(38,6)
    ,gprs4g_unkn_byte_actl_kbyte decimal(38,6)
    ,gprs4g_unkn_byte_durn      decimal(38,4)
    ,gprs4g_unkn_byte_amt       decimal(38,4)
    ,gprs4g_unkn_tm_cnt         bigint
    ,gprs4g_unkn_tm_moc         decimal(38,6)
    ,gprs4g_unkn_tm_kbyte       decimal(38,6)
    ,gprs4g_unkn_tm_amt         decimal(38,4)
    ,gprs4g_unkn_tm_durn        decimal(38,4)
    ,gprs4g_2300_byte_cnt       bigint
    ,gprs4g_2300_byte_kbyte     decimal(38,6)
    ,gprs4g_2300_byte_actl_kbyte decimal(38,6)
    ,gprs4g_2300_byte_durn      decimal(38,4)
    ,gprs4g_2300_byte_amt       decimal(38,4)
    ,gprs4g_2300_tm_cnt         bigint
    ,gprs4g_2300_tm_moc         decimal(38,6)
    ,gprs4g_2300_tm_kbyte       decimal(38,6)
    ,gprs4g_2300_tm_amt         decimal(38,4)
    ,gprs4g_2300_tm_durn        decimal(38,4)
/* vas */
    ,ir_sms_cnt                  bigint
    ,ir_sms_amt                  decimal(38,4)
    ,sms_onet_cnt                bigint
    ,sms_onet_amt                decimal(38,4)
    ,sms_onet_dr_cnt             bigint
    ,sms_onet_dr_amt             decimal(38,4)
    ,sms_onet_dom_cnt            bigint
    ,sms_onet_dom_amt            decimal(38,4)
    ,sms_onet_dom_dr_cnt         bigint
    ,sms_onet_dom_dr_amt         decimal(38,4)
    ,sms_ofnet_cnt               bigint
    ,sms_ofnet_amt               decimal(38,4)
    ,sms_ofnet_dom_cnt           bigint
    ,sms_ofnet_dom_amt           decimal(38,4)
    ,sms_ofnet_dr_cnt            bigint
    ,sms_ofnet_dr_amt            decimal(38,4)
    ,sms_ofnet_dom_dr_cnt        bigint
    ,sms_ofnet_dom_dr_amt        decimal(38,4)
    ,sms_ais_cnt                 bigint
    ,sms_ais_amt                 decimal(38,4)
    ,sms_ais_dr_cnt              bigint
    ,sms_ais_dr_amt              decimal(38,4)
    ,sms_dpc_cnt                 bigint
    ,sms_dpc_amt                 decimal(38,4)
    ,sms_dpc_dr_cnt              bigint
    ,sms_dpc_dr_amt              decimal(38,4)
    ,sms_hutch_cnt               bigint
    ,sms_hutch_amt               decimal(38,4)
    ,sms_hutch_dr_cnt            bigint
    ,sms_hutch_dr_amt            decimal(38,4)
    ,sms_true_cnt                bigint
    ,sms_true_amt                decimal(38,4)
    ,sms_true_dr_cnt             bigint
    ,sms_true_dr_amt             decimal(38,4)
    ,sms_inter_cnt               bigint
    ,sms_inter_amt               decimal(38,4)
    ,sms_inter_dr_cnt            bigint
    ,sms_inter_dr_amt            decimal(38,4)
    ,mms_onet_cnt                bigint
    ,mms_onet_amt                decimal(38,4)
    ,mms_onet_nbyte              decimal(38,4)
    ,mms_onet_dr_cnt             bigint
    ,mms_onet_dr_amt             decimal(38,4)
    ,mms_onet_dom_cnt            bigint
    ,mms_onet_dom_amt            decimal(38,4)
    ,mms_onet_dom_nbyte          int
    ,mms_onet_dom_dr_cnt         bigint
    ,mms_onet_dom_dr_amt         decimal(38,4)
    ,mms_ofnet_cnt               bigint
    ,mms_ofnet_amt               decimal(38,4)
    ,mms_ofnet_nbyte             decimal(38,4)
    ,mms_ofnet_dr_cnt            bigint
    ,mms_ofnet_dr_amt            decimal(38,4)
    ,mms_ofnet_dom_cnt           bigint
    ,mms_ofnet_dom_amt           decimal(38,4)
    ,mms_ofnet_dom_nbyte         int
    ,mms_ofnet_dom_dr_cnt        bigint
    ,mms_ofnet_dom_dr_amt        decimal(38,4)
    ,mms_ais_cnt                 bigint
    ,mms_ais_amt                 decimal(38,4)
    ,mms_ais_nbyte               int
    ,mms_ais_dr_cnt              bigint
    ,mms_ais_dr_amt              decimal(38,4)
    ,mms_dpc_cnt                 bigint
    ,mms_dpc_amt                 decimal(38,4)
    ,mms_dpc_nbyte               int
    ,mms_dpc_dr_cnt              bigint
    ,mms_dpc_dr_amt              decimal(38,4)
    ,mms_hutch_cnt               bigint
    ,mms_hutch_amt               decimal(38,4)
    ,mms_hutch_nbyte             int
    ,mms_hutch_dr_cnt            bigint
    ,mms_hutch_dr_amt            decimal(38,4)
    ,mms_true_cnt                bigint
    ,mms_true_amt                decimal(38,4)
    ,mms_true_nbyte              int
    ,mms_true_dr_cnt             bigint
    ,mms_true_dr_amt             decimal(38,4)
    ,mms_inter_cnt               bigint
    ,mms_inter_amt               decimal(38,4)
    ,mms_inter_nbyte             int
    ,mms_inter_dr_cnt            bigint
    ,mms_inter_dr_amt            decimal(38,4)
    ,cpa_sms_cnt                 bigint
    ,cpa_sms_amt                 decimal(38,4)
    ,cpa_mms_cnt                 bigint
    ,cpa_mms_amt                 decimal(38,4)
    ,cpa_mms_nbyte               int
    ,cpa_ivr_cnt                 bigint
    ,cpa_ivr_amt                 decimal(38,4)
    ,cpa_oth_cnt                 bigint
    ,cpa_oth_amt                 decimal(38,4)
    ,auditx_cnt                  bigint
    ,auditx_mou                  decimal(38,6)
    ,auditx_moc                  decimal(38,6)
    ,auditx_durn                 decimal(38,4)
    ,auditx_amt                  decimal(38,4)
    ,prem_auditx_cnt             bigint
    ,prem_auditx_mou             decimal(38,6)
    ,prem_auditx_moc             decimal(38,6)
    ,prem_auditx_durn            decimal(38,4)
    ,prem_auditx_amt             decimal(38,4)
    ,rng4u_cnt                   bigint
    ,rng4u_amt                   decimal(38,4)
    ,atm_sim_cnt                 bigint
    ,atm_sim_amt                 decimal(38,4)
    ,vc_mail_cnt                 bigint
    ,vc_mail_mou                 decimal(38,6)
    ,vc_mail_moc                 decimal(38,2)
    ,vc_mail_durn                decimal(38,4)
    ,vc_mail_amt                 decimal(38,4)
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET;

-- --------------------------------------------------
-- GROUP 1: VOICE, DATA
-- --------------------------------------------------
-- CREATE : Master CELL_SITE
DROP TABLE IF EXISTS ${DB_STAGE}.POP_MAST_CELL_SITE;

CREATE TABLE ${DB_STAGE}.POP_MAST_CELL_SITE
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET AS
(
 SELECT
    CELL_ID,
    SITE_ID,
    CAST(CASE
         WHEN SITE_ID LIKE '%U21' THEN '2100'
         WHEN SITE_ID LIKE '%U08' THEN '850'
         ELSE 'UNKNOW' END AS STRING) NTWK_3G_TYPE,
    CAST(CASE
         WHEN SITE_ID LIKE '%L21' THEN '4G 2100MHz'
         WHEN SITE_ID LIKE '%L18' THEN '4G 1800MHz'
         WHEN SITE_ID LIKE '%E18' THEN '4G 1800MHz'
         WHEN SITE_ID LIKE '%L23' THEN '4G 2300MHz'
         ELSE 'UNKNOW' END AS STRING) NTWK_4G_TYPE
    FROM ${DB_AGG}.MAST_CELL_SITE
    WHERE CELL_ID IS NOT NULL
 );
 
REFRESH ${DB_STAGE}.POP_MAST_CELL_SITE;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T03;
CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T03
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET AS
(
SELECT
   CAST(CDR.NTWK_ACTY_START_DT AS VARCHAR(50))   AS CALL_START_DT
  ,CDR.CHRGD_SBSCRPN_ID                          AS CCB_SBSCRPN_ID
  ,CAST(CDR.CHRGD_ACCS_METH_ID AS VARCHAR(50))   AS ACCS_METH_ID
  ,CAST(CDR.CHRGD_ACCT_ID AS VARCHAR(50))        AS ACCT_ID
  --,CAST(CDR.PRIM_OFFER_ID AS VARCHAR(50))        AS OFFER_ID
  --,CAST(CONCAT('02',CAST(SPKD.PACK_CODE AS VARCHAR(10))) AS VARCHAR(50)) AS OFFER_ID
  ,CAST(CDR.COMP_CD AS VARCHAR(50))              AS CO_TYPE_CD
  ,CAST(CO_TYPE.CO_TYPE_SHRT_NM AS VARCHAR(50))  AS COMP_SHRT_NM
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN 1 ELSE 0 END) AS VC_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_ONET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_ONET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_ONET_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN 1 ELSE 0 END) AS VC_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_OFNET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS VC_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN CDR.NTWK_ACTY_CHRG_AMT  ELSE 0 END) AS VC_AIS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_AIS_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_AIS_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_AIS_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS VC_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DPC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/  THEN ( CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0  THEN ZEROIFNULL(CDR.DUR_MEAS) / 60  ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_DPC_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC'  THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DPC_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DPC_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN 1 ELSE 0 END ) AS VC_DTN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DTN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DTN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DTN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS VC_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_HUTCH_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_HUTCH_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_HUTCH_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_HUTCH_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS VC_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TRUE_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRUE_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRUE_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TRUE_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN 1 ELSE 0 END) AS VC_TTT_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TTT_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TTT_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_TTT_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TTT_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN 1 ELSE 0 END) AS VC_ONET_PEAK1822_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_ONET_PEAK1822_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END ) AS VC_ONET_PEAK1822_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_ONET_PEAK1822_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_ONET_PEAK1822_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN 1 ELSE 0 END ) AS VC_OFNET_PEAK1822_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_OFNET_PEAK1822_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_PEAK1822_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' /*SECOND*/ AND CDR.HR  BETWEEN  18 AND 21 THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_PEAK1822_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_PEAK1822_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_ONET_SHRTCALL1MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_ONET_SHRTCALL1MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN 1 ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_ONET_SHRTCALL3MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN CDR.CHRG_TIME /60 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN 1 ELSE 0 END) VC_OFNET_SHRTCALL3MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN ZEROIFNULL(CDR.CHRG_TIME) / 60.00 ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 THEN 1 ELSE 0 END) AS VC_FREECALL_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_FREECALL_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREECALL_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_FREECALL_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' THEN 1 ELSE 0 END) AS VC_FREENUMB_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_FREENUMB_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREENUMB_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_FREENUMB_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_VC_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_VC_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IR_VC_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IR_VC_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IR_VC_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS'   AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_SMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS'   AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_SMS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_GPRS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_GPRS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN CDR.CHRG_BYTE / 1024 ELSE 0 END) AS IR_GPRS_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IR_GPRS_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155' )  THEN 1 ELSE 0 END) AS IDD_CAT_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_CAT_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_CAT_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IDD_CAT_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN DUR_MEAS ELSE 0 END) AS IDD_CAT_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN 1 ELSE 0 END) AS IDD_TOT_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_TOT_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_TOT_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60  ELSE 0 END) AS IDD_TOT_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IDD_TOT_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138') THEN 1 ELSE 0 END) AS IDD_DTN_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_DTN_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_DTN_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60  ELSE 0 END) AS IDD_DTN_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IDD_DTN_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT <> 'Voice' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS VAS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT <> 'Voice' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VAS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS SMS_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_ONET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS SMS_ONET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DOM_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN 1 ELSE 0 END) AS SMS_ONET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS SMS_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_OFNET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS SMS_OFNET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DOM_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN 1 ELSE 0 END) AS SMS_OFNET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS SMS_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_AIS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'AIS', 'AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_AIS_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'AIS', 'AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_AIS_DR_AMT 
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS SMS_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_DPC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'DPC') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_DPC_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'DPC') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_DPC_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS SMS_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_HUTCH_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_HUTCH_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_HUTCH_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS SMS_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_TRUE_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_TRUE_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_TRUE_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' THEN 1 ELSE 0 END) AS SMS_INTER_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_INTER_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_INTER' THEN 1 ELSE 0 END) AS SMS_INTER_DR_CNT 
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_INTER' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_INTER_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS MMS_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_AMT
  ,0 AS MMS_ONET_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_ONET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS MMS_ONET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DOM_AMT
  ,0 AS MMS_ONET_DOM_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_DOMES' THEN 1 ELSE 0 END) AS MMS_ONET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS MMS_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_AMT
  ,0 AS MMS_OFNET_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END)AS MMS_OFNET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END)AS MMS_OFNET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS MMS_OFNET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_DOM_AMT
  ,0 AS MMS_OFNET_DOM_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1356-DR_DOMES' THEN 1 ELSE 0 END) AS MMS_OFNET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1356-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS MMS_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_AIS_AMT
  ,0 AS MMS_AIS_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_AIS_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_AIS_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS MMS_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_DPC_AMT 
  ,0 AS MMS_DPC_NBYTE /*GAP*/ 
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_DPC_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_DPC_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS MMS_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_HUTCH_AMT
  ,0 AS MMS_HUTCH_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_HUTCH_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_HUTCH_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS MMS_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming'  /*BAHTT*/ AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_TRUE_AMT
  ,0 AS MMS_TRUE_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_TRUE_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_TRUE_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' THEN 1 ELSE 0 END) AS MMS_INTER_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_INTER_AMT
  ,0 AS MMS_INTER_NBYTE /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_INTER' THEN 1 ELSE 0 END) AS MMS_INTER_DR_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_INTER' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_INTER_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS GPRS_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS_BYTE_ACTL_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.CHRG_BYTE / 1024 ELSE 0 END) AS GPRS_BYTE_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic'  THEN 1 ELSE 0 END) AS GPRS_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS GPRS_TM_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60  ELSE 0 END) AS GPRS_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.TTL_DATA_VOL_NUM / 1024.0000 ELSE 0 END) AS GPRS_TM_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_SMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_SMS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_MMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_MMS_AMT
  ,0 AS CPA_MMS_NBYTE /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'IVR applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_IVR_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'IVR applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_IVR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_WAP_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS CPA_WAP_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS CPA_WAP_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS CPA_WAP_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_WAP_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP NOT IN ('DATA applications', 'SMS applications', 'MMS applications') AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_OTH_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP NOT IN ('DATA applications', 'SMS applications', 'MMS applications') AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_OTH_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS AUDITX_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END)AS AUDITX_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS AUDITX_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS AUDITX_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS AUDITX_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS PREM_AUDITX_CNT /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END)AS PREM_AUDITX_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS PREM_AUDITX_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS PREM_AUDITX_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS PREM_AUDITX_AMT /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'RBT' THEN 1 ELSE 0 END) AS RNG4U_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'RBT' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS RNG4U_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Mobile banking' THEN 1 ELSE 0 END) AS ATM_SIM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Mobile banking' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS ATM_SIM_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418'  THEN 1 ELSE 0 END) AS WAP_CNT /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418'  THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST((ZEROIFNULL(CDR.DUR_MEAS) / 60 ) +1 AS INTEGER) END) ELSE 0 END)AS WAP_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60  ELSE 0 END) AS WAP_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' AND CDR.DUR_UOM_CD = 'Second' THEN CDR.DUR_MEAS ELSE 0 END) AS WAP_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS WAP_AMT /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail'  THEN 1 ELSE 0 END) AS VC_MAIL_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN(CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_MAIL_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_MAIL_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_MAIL_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_MAIL_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP IN ('DATA','DATA applications') AND DCT.CALL_NATION = 'Domestic' AND ( (USG_SRVC_PROD_SRC_CD IN ('1419','1412','1414','1411','1413') AND CDR.CONTNT_APP_CD NOT IN ('0','1','2','9999')) OR USG_SRVC_PROD_SRC_CD IN ('1802','1103')) THEN 1 ELSE 0 END) AS DATA_SRVC_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP IN ('DATA','DATA applications') AND DCT.CALL_NATION = 'Domestic' AND ( (USG_SRVC_PROD_SRC_CD IN ('1419','1412','1414','1411','1413') AND CDR.CONTNT_APP_CD NOT IN ('0','1','2','9999')) OR USG_SRVC_PROD_SRC_CD IN ('1802','1103')) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS DATA_SRVC_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.TTL_DATA_VOL_NUM) /1024.0000 ELSE 0 END) AS GPRS3G_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN  ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS3G_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.TTL_DATA_VOL_NUM) /1024.0000 ELSE 0 END) AS GPRS4G_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_TM_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN 1 ELSE 0 END ) AS VC_DTAC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DTAC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTAC_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DTAC_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DTAC_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN 1 ELSE 0 END ) AS VC_TRINET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TRINET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRINET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRINET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TRINET_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN 1 ELSE 0 END) AS GPRS3G_850_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_850_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_850_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '10' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_850_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_850_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' /* 3G-850 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_850_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS GPRS3G_850_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_850_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_850_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_850_TM_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN 1 ELSE 0 END) AS GPRS3G_2100_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_2100_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_2100_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '20' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_2100_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_2100_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_2100_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS3G_2100_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_2100_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_2100_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' /* 3G-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_2100_TM_DURN
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN 1 ELSE 0 END) AS GPRS3G_UNKN_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_UNKN_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_UNKN_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_UNKN_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_UNKN_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_UNKN_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS GPRS3G_UNKN_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_UNKN_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_UNKN_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_UNKN_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_1800_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_1800_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_1800_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_1800_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_1800_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_1800_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_1800_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_1800_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_1800_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_1800_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2100_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_2100_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2100_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2100_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2100_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2100_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_2100_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2100_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2100_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /*LTE-2100*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2100_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_UNKN_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_UNKN_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_UNKN_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_UNKN_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_UNKN_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_UNKN_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_UNKN_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_UNKN_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_UNKN_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_UNKN_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2300_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_2300_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2300_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2300_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2300_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2300_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_2300_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2300_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2300_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2300_TM_DURN
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01 AS CDR
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE         AS DCT
   ON CDR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
LEFT JOIN /*+BROADCAST*/ ${DB_STAGE}.POP_MAST_CELL_SITE     AS CELL
   ON CDR.ORIGNG_CELL_SITE_ID = CELL.CELL_ID
  AND CDR.ORIGNG_CELL_SITE_ID IS NOT NULL
LEFT JOIN /*+BROADCAST*/ ${DB_AGG}.MAPP_OPTR AS ONH
   ON CDR.TRMNG_HM_NTWK_OPR_ID = ONH.NTWK_CD
  AND CDR.TRMNG_HM_NTWK_OPR_ID IS NOT NULL
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
ON CDR.COMP_CD = CO_TYPE.CO_TYPE_CD
WHERE DCT.SRC_FLAG = 'U' /*USAGE SERVICE PRODUCT TYPE*/
  AND ( CDR.USG_SRVC_PROD_ID <> '1413' OR CDR.CONTNT_APP_CD IN ('0','1','2','9999') ) 
  AND NTWK_ACTY_START_DT = '${PREV_DATE_DATE}'
--  AND CDR.CHRGD_SBSCRPN_ID = 609722105853735275
GROUP BY 1,2,3,4,5,6
);

INSERT INTO ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T03
SELECT
   CAST(CDR.NTWK_ACTY_START_DT AS VARCHAR(50))   AS CALL_START_DT
  ,CDR.CHRGD_SBSCRPN_ID                          AS CCB_SBSCRPN_ID
  ,CAST(CDR.CHRGD_ACCS_METH_ID AS VARCHAR(50))   AS ACCS_METH_ID
  ,CAST(CDR.CHRGD_ACCT_ID AS VARCHAR(50))        AS ACCT_ID
  --,CAST(CDR.PRIM_OFFER_ID AS VARCHAR(50))        AS OFFER_ID
  --,CAST(CONCAT('02',CAST(SPKD.PACK_CODE AS VARCHAR(10))) AS VARCHAR(50)) AS OFFER_ID
  ,CAST(CDR.COMP_CD AS VARCHAR(50))              AS CO_TYPE_CD
  ,CAST(CO_TYPE.CO_TYPE_SHRT_NM AS VARCHAR(50))  AS COMP_SHRT_NM
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN 1 ELSE 0 END) AS VC_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_ONET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_ONET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0  /*ON-NET*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_ONET_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN 1 ELSE 0 END) AS VC_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_OFNET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS VC_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN CDR.NTWK_ACTY_CHRG_AMT  ELSE 0 END) AS VC_AIS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_AIS_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_AIS_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_AIS_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS VC_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DPC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/  THEN ( CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0  THEN ZEROIFNULL(CDR.DUR_MEAS) / 60  ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_DPC_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC'  THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DPC_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DPC_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN 1 ELSE 0 END ) AS VC_DTN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DTN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DTN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DTN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS VC_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_HUTCH_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_HUTCH_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_HUTCH_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_HUTCH_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS VC_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TRUE_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRUE_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRUE_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TRUE_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN 1 ELSE 0 END) AS VC_TTT_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TTT_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TTT_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_TTT_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TTT_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN 1 ELSE 0 END) AS VC_ONET_PEAK1822_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_ONET_PEAK1822_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END ) AS VC_ONET_PEAK1822_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.CHRG_TIME / 60 ELSE 0 END) AS VC_ONET_PEAK1822_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_ONET_PEAK1822_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN 1 ELSE 0 END ) AS VC_OFNET_PEAK1822_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_OFNET_PEAK1822_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_PEAK1822_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' /*SECOND*/ AND CDR.HR  BETWEEN  18 AND 21 THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_PEAK1822_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_PEAK1822_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_ONET_SHRTCALL1MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END ) AS VC_ONET_SHRTCALL1MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN 1 ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END ) AS VC_OFNET_SHRTCALL1MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END ) AS VC_ONET_SHRTCALL3MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER)  END) ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN CDR.CHRG_TIME /60 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN 1 ELSE 0 END) VC_OFNET_SHRTCALL3MIN_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00)  THEN ZEROIFNULL(CDR.CHRG_TIME) / 60.00 ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 THEN 1 ELSE 0 END) AS VC_FREECALL_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_FREECALL_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREECALL_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD <> '1108' AND  CDR.NTWK_ACTY_CHRG_AMT <= 0 AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_FREECALL_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' THEN 1 ELSE 0 END) AS VC_FREENUMB_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_FREENUMB_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREENUMB_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_SRC_CD = '1108' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_FREENUMB_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_VC_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_VC_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IR_VC_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IR_VC_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IR_VC_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS'   AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_SMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS'   AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_SMS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_GPRS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IR_GPRS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' THEN CDR.CHRG_BYTE / 1024 ELSE 0 END) AS IR_GPRS_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  AND DCT.CALL_NATION = 'Roaming' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IR_GPRS_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155' )  THEN 1 ELSE 0 END) AS IDD_CAT_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_CAT_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_CAT_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IDD_CAT_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN DUR_MEAS ELSE 0 END) AS IDD_CAT_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN 1 ELSE 0 END) AS IDD_TOT_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_TOT_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_TOT_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60  ELSE 0 END) AS IDD_TOT_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IDD_TOT_DURN
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138') THEN 1 ELSE 0 END) AS IDD_DTN_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138' ) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS IDD_DTN_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS IDD_DTN_MOU
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60  ELSE 0 END) AS IDD_DTN_MOC
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158' ) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS IDD_DTN_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT <> 'Voice' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS VAS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_CAT <> 'Voice' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VAS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS SMS_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_ONET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS SMS_ONET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DOM_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN 1 ELSE 0 END) AS SMS_ONET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_ONET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS SMS_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_OFNET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS SMS_OFNET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DOM_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN 1 ELSE 0 END) AS SMS_OFNET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_OFNET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS SMS_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_AIS_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'AIS', 'AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_AIS_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'AIS', 'AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_AIS_DR_AMT 
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS SMS_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_DPC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'DPC') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_DPC_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'DPC') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_DPC_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS SMS_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_HUTCH_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_HUTCH_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_HUTCH_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS SMS_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_TRUE_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN 1 ELSE 0 END) AS SMS_TRUE_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1326-DR_DOMES' , '1326-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_TRUE_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' THEN 1 ELSE 0 END) AS SMS_INTER_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_INTER_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_INTER' THEN 1 ELSE 0 END) AS SMS_INTER_DR_CNT 
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD = '1326-DR_INTER' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS SMS_INTER_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS MMS_ONET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_AMT
  ,0 AS MMS_ONET_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_ONET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS MMS_ONET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DOM_AMT
  ,0 AS MMS_ONET_DOM_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_DOMES' THEN 1 ELSE 0 END) AS MMS_ONET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*ON-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_ONET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN 1 ELSE 0 END) AS MMS_OFNET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_AMT
  ,0 AS MMS_OFNET_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END)AS MMS_OFNET_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END)AS MMS_OFNET_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS MMS_OFNET_DOM_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_DOM_AMT
  ,0 AS MMS_OFNET_DOM_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1356-DR_DOMES' THEN 1 ELSE 0 END) AS MMS_OFNET_DOM_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_SRC_CD = '1356-DR_DOMES' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_OFNET_DOM_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS MMS_AIS_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_AIS_AMT
  ,0 AS MMS_AIS_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_AIS_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('AIS','AWN') AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_AIS_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) AS MMS_DPC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_DPC_AMT 
  ,0 AS MMS_DPC_NBYTE /*GAP*/ 
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_DPC_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'DPC' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_DPC_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS MMS_HUTCH_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_HUTCH_AMT
  ,0 AS MMS_HUTCH_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_HUTCH_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_HUTCH_DR_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS MMS_TRUE_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming'  /*BAHTT*/ AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_TRUE_AMT
  ,0 AS MMS_TRUE_NBYTE /*GAP*/
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN 1 ELSE 0 END) AS MMS_TRUE_DR_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*OFF-NET*/ AND DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION <> 'Roaming' AND ONH.NTWK_NM IN ( 'Truemove' , 'TUC' ) AND DCT.USG_SRVC_PROD_SRC_CD IN ( '1356-DR_DOMES' , '1356-DR_INTER') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_TRUE_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' THEN 1 ELSE 0 END) AS MMS_INTER_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_INTER_AMT
  ,0 AS MMS_INTER_NBYTE /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_INTER' THEN 1 ELSE 0 END) AS MMS_INTER_DR_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS' AND DCT.CALL_NATION = 'International' AND DCT.USG_SRVC_PROD_SRC_CD ='1356-DR_INTER' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS MMS_INTER_DR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN 1 ELSE 0 END) AS GPRS_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS_BYTE_ACTL_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.CHRG_BYTE / 1024 ELSE 0 END) AS GPRS_BYTE_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic'  THEN 1 ELSE 0 END) AS GPRS_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS GPRS_TM_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60  ELSE 0 END) AS GPRS_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.DATA_CONNECTIVITY = '2G' AND DCT.CALL_NATION = 'Domestic' THEN CDR.TTL_DATA_VOL_NUM / 1024.0000 ELSE 0 END) AS GPRS_TM_NBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_SMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'SMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_SMS_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_MMS_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'MMS applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_MMS_AMT
  ,0 AS CPA_MMS_NBYTE /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'IVR applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_IVR_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'IVR applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_IVR_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_WAP_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS CPA_WAP_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS CPA_WAP_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS CPA_WAP_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA applications' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_WAP_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP NOT IN ('DATA applications', 'SMS applications', 'MMS applications') AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS CPA_OTH_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP NOT IN ('DATA applications', 'SMS applications', 'MMS applications') AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS CPA_OTH_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS AUDITX_CNT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END)AS AUDITX_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS AUDITX_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS AUDITX_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS AUDITX_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN 1 ELSE 0 END) AS PREM_AUDITX_CNT /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END)AS PREM_AUDITX_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS PREM_AUDITX_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN CDR.DUR_MEAS ELSE 0 END) AS PREM_AUDITX_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD NOT IN ('1132-1678', '1500') AND DCT.CALL_TYPE_GRP = 'Audio text' AND DCT.CALL_TYPE_CAT = 'CPA applications' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS PREM_AUDITX_AMT /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'RBT' THEN 1 ELSE 0 END) AS RNG4U_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'RBT' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS RNG4U_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Mobile banking' THEN 1 ELSE 0 END) AS ATM_SIM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Mobile banking' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS ATM_SIM_AMT
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418'  THEN 1 ELSE 0 END) AS WAP_CNT /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418'  THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST((ZEROIFNULL(CDR.DUR_MEAS) / 60 ) +1 AS INTEGER) END) ELSE 0 END)AS WAP_MOU /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60  ELSE 0 END) AS WAP_MOC /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' AND CDR.DUR_UOM_CD = 'Second' THEN CDR.DUR_MEAS ELSE 0 END) AS WAP_DURN /*GAP*/
  ,SUM(CASE WHEN DCT.USG_SRVC_PROD_SRC_CD= '1418' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS WAP_AMT /*GAP*/
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail'  THEN 1 ELSE 0 END) AS VC_MAIL_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' AND CDR.DUR_UOM_CD = 'Second' /*SECOND*/ THEN(CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_MAIL_MOU
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_MAIL_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_MAIL_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'Voice mail' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_MAIL_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP IN ('DATA','DATA applications') AND DCT.CALL_NATION = 'Domestic' AND ( (USG_SRVC_PROD_SRC_CD IN ('1419','1412','1414','1411','1413') AND CDR.CONTNT_APP_CD NOT IN ('0','1','2','9999')) OR USG_SRVC_PROD_SRC_CD IN ('1802','1103')) THEN 1 ELSE 0 END) AS DATA_SRVC_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP IN ('DATA','DATA applications') AND DCT.CALL_NATION = 'Domestic' AND ( (USG_SRVC_PROD_SRC_CD IN ('1419','1412','1414','1411','1413') AND CDR.CONTNT_APP_CD NOT IN ('0','1','2','9999')) OR USG_SRVC_PROD_SRC_CD IN ('1802','1103')) THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS DATA_SRVC_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.TTL_DATA_VOL_NUM) /1024.0000 ELSE 0 END) AS GPRS3G_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN  ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS3G_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '3G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.TTL_DATA_VOL_NUM) /1024.0000 ELSE 0 END) AS GPRS4G_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA'  /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' AND DCT.DATA_CONNECTIVITY = '4G' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_TM_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN 1 ELSE 0 END ) AS VC_DTAC_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_DTAC_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTAC_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DTAC_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_DTAC_DURN
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN 1 ELSE 0 END ) AS VC_TRINET_CNT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS VC_TRINET_AMT
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN ZEROIFNULL(CDR.DUR_MEAS) % 60 = 0 THEN ZEROIFNULL(CDR.DUR_MEAS) / 60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRINET_MOU
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRINET_MOC
  ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS VC_TRINET_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN 1 ELSE 0 END) AS GPRS3G_850_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_850_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_850_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '10' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_850_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '10' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_850_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' /* 3G-850 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_850_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS GPRS3G_850_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_850_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_850_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '10' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_850_TM_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN 1 ELSE 0 END) AS GPRS3G_2100_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_2100_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_2100_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD = '20' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_2100_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD = '20' THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_2100_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_2100_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS3G_2100_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_2100_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_2100_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD = '20' /* 3G-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_2100_TM_DURN
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN 1 ELSE 0 END) AS GPRS3G_UNKN_BYTE_CNT
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS3G_UNKN_BYTE_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_UNKN_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_UNKN_BYTE_DURN
  ,SUM(CASE WHEN CDR.COMP_CD IS NULL /*UNKNOWN*/ THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_UNKN_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS3G_UNKN_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 60 ELSE 0 END) AS GPRS3G_UNKN_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS3G_UNKN_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS3G_UNKN_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '3G' AND CDR.COMP_CD IS NULL /*UNKNOWN*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS3G_UNKN_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_1800_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_1800_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_1800_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_1800_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_1800_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_1800_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_1800_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_1800_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_1800_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) in ('L18','E18') /* LTE-1800 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_1800_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2100_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_2100_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2100_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2100_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2100_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2100_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_2100_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2100_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /* LTE-2100 */ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2100_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L21' /*LTE-2100*/ AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2100_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_UNKN_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_UNKN_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_UNKN_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_UNKN_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_UNKN_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_UNKN_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_UNKN_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_UNKN_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_UNKN_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND NOT(nvl(substr(cell.site_id,length(site_id)-2),'NA') in ('E18','L18','L21','L23')) AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_UNKN_TM_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2300_BYTE_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_BYTE) / 1024 ELSE 0 END) AS GPRS4G_2300_BYTE_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2300_BYTE_ACTL_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2300_BYTE_DURN
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Volume-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2300_BYTE_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN 1 ELSE 0 END) AS GPRS4G_2300_TM_CNT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS GPRS4G_2300_TM_MOC
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.TTL_DATA_VOL_NUM /1024.0000 ELSE 0 END) AS GPRS4G_2300_TM_KBYTE
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') THEN CDR.NTWK_ACTY_CHRG_AMT ELSE 0 END) AS GPRS4G_2300_TM_AMT
  ,SUM(CASE WHEN DCT.CALL_TYPE_GRP = 'DATA' /*DATA*/ AND DCT.DATA_CONNECTIVITY = '4G' AND substr(cell.site_id,length(site_id)-2) = 'L23' AND DCT.DATA_CHRG_METH = 'Time-based charging' AND DCT.CALL_NATION = 'Domestic' AND CDR.CONTNT_APP_CD IN ('0','1','2','9999') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CDR.DUR_MEAS ELSE 0 END) AS GPRS4G_2300_TM_DURN
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T01 AS CDR
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE         AS DCT
   ON CDR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
LEFT JOIN /*+BROADCAST*/ ${DB_STAGE}.POP_MAST_CELL_SITE     AS CELL
   ON CDR.ORIGNG_CELL_SITE_ID = CELL.CELL_ID
  AND CDR.ORIGNG_CELL_SITE_ID IS NOT NULL
LEFT JOIN /*+BROADCAST*/ ${DB_AGG}.MAPP_OPTR AS ONH
   ON CDR.TRMNG_HM_NTWK_OPR_ID = ONH.NTWK_CD
  AND CDR.TRMNG_HM_NTWK_OPR_ID IS NOT NULL
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
ON CDR.COMP_CD = CO_TYPE.CO_TYPE_CD
WHERE DCT.SRC_FLAG = 'U' /*USAGE SERVICE PRODUCT TYPE*/
  AND ( CDR.USG_SRVC_PROD_ID <> '1413' OR CDR.CONTNT_APP_CD IN ('0','1','2','9999') ) 
  AND NTWK_ACTY_START_DT = '${DATE_DATE}'
--  AND CDR.CHRGD_SBSCRPN_ID = 609722105853735275
GROUP BY 1,2,3,4,5,6;

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T03;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT MAX(CONCAT(CAST(SPKD.PACK_STRT_DTTM AS VARCHAR(10)),CAST(SPKD.PACK_CODE AS VARCHAR(10)))) AS OFFER_ID
                ,CDR.CCB_SBSCRPN_ID
                ,CDR.CALL_START_DT
FROM DTPHTT.IUSAGE_DAIL_USG_OUT_POP_T03 AS CDR
INNER JOIN DTPHTB.DWR_CCB_CS_SPKD_PCN SPKD
ON CDR.CCB_SBSCRPN_ID = SPKD.SBSCRPN_ID
WHERE (CAST(CDR.CALL_START_DT AS TIMESTAMP) BETWEEN CAST(SPKD.PACK_STRT_DTTM AS TIMESTAMP) AND COALESCE(CAST(SPKD.PACK_END_DTTM AS TIMESTAMP ),'9999-12-31 23:59:59') )
AND SPKD.PACK_TYPE = '10'
GROUP BY CDR.CCB_SBSCRPN_ID,CDR.CALL_START_DT
);

REFRESH ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_01;

-- --------------------------------------------------
-- INSERT TEMP ALL (IUSAGE_DAIL_USG_OUT_POP_T02_ALL)
-- --------------------------------------------------
INSERT INTO ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL
(
   call_start_dt
  ,ccb_sbscrpn_id
  ,accs_meth_id
  ,acct_id
  ,offer_id
  ,co_type_cd
  ,COMP_SHRT_NM
  ,vc_onet_cnt
  ,vc_onet_amt
  ,vc_onet_mou
  ,vc_onet_moc
  ,vc_onet_durn
  ,vc_ofnet_cnt
  ,vc_ofnet_amt
  ,vc_ofnet_mou
  ,vc_ofnet_moc
  ,vc_ofnet_durn
  ,vc_ais_cnt
  ,vc_ais_amt
  ,vc_ais_mou
  ,vc_ais_moc
  ,vc_ais_durn
  ,vc_dpc_cnt
  ,vc_dpc_amt
  ,vc_dpc_mou
  ,vc_dpc_moc
  ,vc_dpc_durn
  ,vc_dtn_cnt
  ,vc_dtn_amt
  ,vc_dtn_mou
  ,vc_dtn_moc
  ,vc_dtn_durn
  ,vc_hutch_cnt
  ,vc_hutch_amt
  ,vc_hutch_mou
  ,vc_hutch_moc
  ,vc_hutch_durn
  ,vc_true_cnt
  ,vc_true_amt
  ,vc_true_mou
  ,vc_true_moc
  ,vc_true_durn
  ,vc_ttt_cnt
  ,vc_ttt_amt
  ,vc_ttt_mou
  ,vc_ttt_moc
  ,vc_ttt_durn
  ,vc_onet_peak1822_cnt
  ,vc_onet_peak1822_amt
  ,vc_onet_peak1822_mou
  ,vc_onet_peak1822_moc
  ,vc_onet_peak1822_durn
  ,vc_ofnet_peak1822_cnt
  ,vc_ofnet_peak1822_amt
  ,vc_ofnet_peak1822_mou
  ,vc_ofnet_peak1822_moc
  ,vc_ofnet_peak1822_durn
  ,vc_onet_shrtcall1min_cnt
  ,vc_onet_shrtcall1min_amt
  ,vc_onet_shrtcall1min_mou
  ,vc_onet_shrtcall1min_moc
  ,vc_onet_shrtcall1min_durn
  ,vc_ofnet_shrtcall1min_cnt
  ,vc_ofnet_shrtcall1min_amt
  ,vc_ofnet_shrtcall1min_mou
  ,vc_ofnet_shrtcall1min_moc
  ,vc_ofnet_shrtcall1min_durn
  ,vc_onet_shrtcall3min_cnt
  ,vc_onet_shrtcall3min_amt
  ,vc_onet_shrtcall3min_mou
  ,vc_onet_shrtcall3min_moc
  ,vc_onet_shrtcall3min_durn
  ,vc_ofnet_shrtcall3min_cnt
  ,vc_ofnet_shrtcall3min_amt
  ,vc_ofnet_shrtcall3min_mou
  ,vc_ofnet_shrtcall3min_moc
  ,vc_ofnet_shrtcall3min_durn
  ,vc_freecall_cnt
  ,vc_freecall_mou
  ,vc_freecall_moc
  ,vc_freecall_durn
  ,vc_freenumb_cnt
  ,vc_freenumb_mou
  ,vc_freenumb_moc
  ,vc_freenumb_durn
  ,ir_vc_cnt
  ,ir_vc_amt
  ,ir_vc_mou
  ,ir_vc_moc
  ,ir_vc_durn
  ,ir_sms_cnt
  ,ir_sms_amt
  ,ir_gprs_cnt
  ,ir_gprs_amt
  ,ir_gprs_nbyte
  ,ir_gprs_durn
  ,idd_cat_cnt
  ,idd_cat_amt
  ,idd_cat_mou
  ,idd_cat_moc
  ,idd_cat_durn
  ,idd_tot_cnt
  ,idd_tot_amt
  ,idd_tot_mou
  ,idd_tot_moc
  ,idd_tot_durn
  ,idd_dtn_cnt
  ,idd_dtn_amt
  ,idd_dtn_mou
  ,idd_dtn_moc
  ,idd_dtn_durn
  ,vas_cnt
  ,vas_amt
  ,sms_onet_cnt
  ,sms_onet_amt
  ,sms_onet_dr_cnt
  ,sms_onet_dr_amt
  ,sms_onet_dom_cnt
  ,sms_onet_dom_amt
  ,sms_onet_dom_dr_cnt
  ,sms_onet_dom_dr_amt
  ,sms_ofnet_cnt
  ,sms_ofnet_amt
  ,sms_ofnet_dr_cnt
  ,sms_ofnet_dr_amt
  ,sms_ofnet_dom_cnt
  ,sms_ofnet_dom_amt
  ,sms_ofnet_dom_dr_cnt
  ,sms_ofnet_dom_dr_amt
  ,sms_ais_cnt
  ,sms_ais_amt
  ,sms_ais_dr_cnt
  ,sms_ais_dr_amt
  ,sms_dpc_cnt
  ,sms_dpc_amt
  ,sms_dpc_dr_cnt
  ,sms_dpc_dr_amt
  ,sms_hutch_cnt
  ,sms_hutch_amt
  ,sms_hutch_dr_cnt
  ,sms_hutch_dr_amt
  ,sms_true_cnt
  ,sms_true_amt
  ,sms_true_dr_cnt
  ,sms_true_dr_amt
  ,sms_inter_cnt
  ,sms_inter_amt
  ,sms_inter_dr_cnt
  ,sms_inter_dr_amt
  ,mms_onet_cnt
  ,mms_onet_amt
  ,mms_onet_nbyte
  ,mms_onet_dr_cnt
  ,mms_onet_dr_amt
  ,mms_onet_dom_cnt
  ,mms_onet_dom_amt
  ,mms_onet_dom_nbyte
  ,mms_onet_dom_dr_cnt
  ,mms_onet_dom_dr_amt
  ,mms_ofnet_cnt
  ,mms_ofnet_amt
  ,mms_ofnet_nbyte
  ,mms_ofnet_dr_cnt
  ,mms_ofnet_dr_amt
  ,mms_ofnet_dom_cnt
  ,mms_ofnet_dom_amt
  ,mms_ofnet_dom_nbyte
  ,mms_ofnet_dom_dr_cnt
  ,mms_ofnet_dom_dr_amt
  ,mms_ais_cnt
  ,mms_ais_amt
  ,mms_ais_nbyte
  ,mms_ais_dr_cnt
  ,mms_ais_dr_amt
  ,mms_dpc_cnt
  ,mms_dpc_amt
  ,mms_dpc_nbyte
  ,mms_dpc_dr_cnt
  ,mms_dpc_dr_amt
  ,mms_hutch_cnt
  ,mms_hutch_amt
  ,mms_hutch_nbyte
  ,mms_hutch_dr_cnt
  ,mms_hutch_dr_amt
  ,mms_true_cnt
  ,mms_true_amt
  ,mms_true_nbyte
  ,mms_true_dr_cnt
  ,mms_true_dr_amt
  ,mms_inter_cnt
  ,mms_inter_amt
  ,mms_inter_nbyte
  ,mms_inter_dr_cnt
  ,mms_inter_dr_amt
  ,gprs_byte_cnt
  ,gprs_byte_actl_nbyte
  ,gprs_byte_nbyte
  ,gprs_byte_durn
  ,gprs_byte_amt
  ,gprs_tm_cnt
  ,gprs_tm_mou
  ,gprs_tm_moc
  ,gprs_tm_durn
  ,gprs_tm_amt
  ,gprs_tm_nbyte
  ,cpa_sms_cnt
  ,cpa_sms_amt
  ,cpa_mms_cnt
  ,cpa_mms_amt
  ,cpa_mms_nbyte
  ,cpa_ivr_cnt
  ,cpa_ivr_amt
  ,cpa_wap_cnt
  ,cpa_wap_mou
  ,cpa_wap_moc
  ,cpa_wap_durn
  ,cpa_wap_amt
  ,cpa_oth_cnt
  ,cpa_oth_amt
  ,auditx_cnt
  ,auditx_mou
  ,auditx_moc
  ,auditx_durn
  ,auditx_amt
  ,prem_auditx_cnt
  ,prem_auditx_mou
  ,prem_auditx_moc
  ,prem_auditx_durn
  ,prem_auditx_amt
  ,rng4u_cnt
  ,rng4u_amt
  ,atm_sim_cnt
  ,atm_sim_amt
  ,wap_cnt
  ,wap_mou
  ,wap_moc
  ,wap_durn
  ,wap_amt
  ,vc_mail_cnt
  ,vc_mail_mou
  ,vc_mail_moc
  ,vc_mail_durn
  ,vc_mail_amt
  ,data_srvc_cnt
  ,data_srvc_amt
  ,gprs3g_byte_cnt
  ,gprs3g_byte_kbyte
  ,gprs3g_byte_actl_kbyte
  ,gprs3g_byte_durn
  ,gprs3g_byte_amt
  ,gprs3g_tm_cnt
  ,gprs3g_tm_moc
  ,gprs3g_tm_kbyte
  ,gprs3g_tm_amt
  ,gprs3g_tm_durn
  ,gprs4g_byte_cnt
  ,gprs4g_byte_kbyte
  ,gprs4g_byte_actl_kbyte
  ,gprs4g_byte_durn
  ,gprs4g_byte_amt
  ,gprs4g_tm_cnt
  ,gprs4g_tm_moc
  ,gprs4g_tm_kbyte
  ,gprs4g_tm_amt
  ,gprs4g_tm_durn
  ,vc_dtac_cnt
  ,vc_dtac_amt
  ,vc_dtac_mou
  ,vc_dtac_moc
  ,vc_dtac_durn
  ,vc_trinet_cnt
  ,vc_trinet_amt
  ,vc_trinet_mou
  ,vc_trinet_moc
  ,vc_trinet_durn
  ,gprs3g_850_byte_cnt
  ,gprs3g_850_byte_kbyte
  ,gprs3g_850_byte_actl_kbyte
  ,gprs3g_850_byte_durn
  ,gprs3g_850_byte_amt
  ,gprs3g_850_tm_cnt
  ,gprs3g_850_tm_moc
  ,gprs3g_850_tm_kbyte
  ,gprs3g_850_tm_amt
  ,gprs3g_850_tm_durn
  ,gprs3g_2100_byte_cnt
  ,gprs3g_2100_byte_kbyte
  ,gprs3g_2100_byte_actl_kbyte
  ,gprs3g_2100_byte_durn
  ,gprs3g_2100_byte_amt
  ,gprs3g_2100_tm_cnt
  ,gprs3g_2100_tm_moc
  ,gprs3g_2100_tm_kbyte
  ,gprs3g_2100_tm_amt
  ,gprs3g_2100_tm_durn
  ,gprs3g_unkn_byte_cnt
  ,gprs3g_unkn_byte_kbyte
  ,gprs3g_unkn_byte_actl_kbyte
  ,gprs3g_unkn_byte_durn
  ,gprs3g_unkn_byte_amt
  ,gprs3g_unkn_tm_cnt
  ,gprs3g_unkn_tm_moc
  ,gprs3g_unkn_tm_kbyte
  ,gprs3g_unkn_tm_amt
  ,gprs3g_unkn_tm_durn
  ,gprs4g_1800_byte_cnt
  ,gprs4g_1800_byte_kbyte
  ,gprs4g_1800_byte_actl_kbyte
  ,gprs4g_1800_byte_durn
  ,gprs4g_1800_byte_amt
  ,gprs4g_1800_tm_cnt
  ,gprs4g_1800_tm_moc
  ,gprs4g_1800_tm_kbyte
  ,gprs4g_1800_tm_amt
  ,gprs4g_1800_tm_durn
  ,gprs4g_2100_byte_cnt
  ,gprs4g_2100_byte_kbyte
  ,gprs4g_2100_byte_actl_kbyte
  ,gprs4g_2100_byte_durn
  ,gprs4g_2100_byte_amt
  ,gprs4g_2100_tm_cnt
  ,gprs4g_2100_tm_moc
  ,gprs4g_2100_tm_kbyte
  ,gprs4g_2100_tm_amt
  ,gprs4g_2100_tm_durn
  ,gprs4g_unkn_byte_cnt
  ,gprs4g_unkn_byte_kbyte
  ,gprs4g_unkn_byte_actl_kbyte
  ,gprs4g_unkn_byte_durn
  ,gprs4g_unkn_byte_amt
  ,gprs4g_unkn_tm_cnt
  ,gprs4g_unkn_tm_moc
  ,gprs4g_unkn_tm_kbyte
  ,gprs4g_unkn_tm_amt
  ,gprs4g_unkn_tm_durn
  ,gprs4g_2300_byte_cnt
  ,gprs4g_2300_byte_kbyte
  ,gprs4g_2300_byte_actl_kbyte
  ,gprs4g_2300_byte_durn
  ,gprs4g_2300_byte_amt
  ,gprs4g_2300_tm_cnt
  ,gprs4g_2300_tm_moc
  ,gprs4g_2300_tm_kbyte
  ,gprs4g_2300_tm_amt
  ,gprs4g_2300_tm_durn
   )
SELECT
   a.call_start_dt
  ,a.ccb_sbscrpn_id
  ,accs_meth_id
  ,acct_id
  ,CAST(CONCAT('02',STRRIGHT(OFFER_ID, 8)) AS VARCHAR(50)) as offer_id
  ,co_type_cd
  ,COMP_SHRT_NM
  ,vc_onet_cnt
  ,vc_onet_amt
  ,CAST(vc_onet_mou  AS DECIMAL(38,6))
  ,CAST(vc_onet_moc  AS DECIMAL(38,6))
  ,vc_onet_durn
  ,vc_ofnet_cnt
  ,vc_ofnet_amt
  ,CAST(vc_ofnet_mou  AS DECIMAL(38,6))
  ,CAST(vc_ofnet_moc  AS DECIMAL(38,6))
  ,vc_ofnet_durn
  ,vc_ais_cnt
  ,vc_ais_amt
  ,CAST(vc_ais_mou  AS DECIMAL(38,6))
  ,CAST(vc_ais_moc  AS DECIMAL(38,6))
  ,vc_ais_durn
  ,vc_dpc_cnt
  ,vc_dpc_amt
  ,CAST(vc_dpc_mou  AS DECIMAL(38,6))
  ,CAST(vc_dpc_moc  AS DECIMAL(38,6))
  ,vc_dpc_durn
  ,vc_dtn_cnt
  ,vc_dtn_amt
  ,CAST(vc_dtn_mou  AS DECIMAL(38,6))
  ,CAST(vc_dtn_moc  AS DECIMAL(38,6))
  ,vc_dtn_durn
  ,vc_hutch_cnt
  ,vc_hutch_amt
  ,CAST(vc_hutch_mou  AS DECIMAL(38,6))
  ,CAST(vc_hutch_moc  AS DECIMAL(38,6))
  ,vc_hutch_durn
  ,vc_true_cnt
  ,vc_true_amt
  ,CAST(vc_true_mou  AS DECIMAL(38,6))
  ,CAST(vc_true_moc  AS DECIMAL(38,6))
  ,vc_true_durn
  ,vc_ttt_cnt
  ,vc_ttt_amt
  ,CAST(vc_ttt_mou  AS DECIMAL(38,6))
  ,CAST(vc_ttt_moc  AS DECIMAL(38,6))
  ,vc_ttt_durn
  ,vc_onet_peak1822_cnt
  ,vc_onet_peak1822_amt
  ,CAST(vc_onet_peak1822_mou  AS DECIMAL(38,6))
  ,CAST(vc_onet_peak1822_moc  AS DECIMAL(38,6))
  ,vc_onet_peak1822_durn
  ,vc_ofnet_peak1822_cnt
  ,vc_ofnet_peak1822_amt
  ,CAST(vc_ofnet_peak1822_mou  AS DECIMAL(38,6))
  ,CAST(vc_ofnet_peak1822_moc  AS DECIMAL(38,6))
  ,vc_ofnet_peak1822_durn
  ,vc_onet_shrtcall1min_cnt
  ,vc_onet_shrtcall1min_amt
  ,CAST(vc_onet_shrtcall1min_mou  AS DECIMAL(38,6))
  ,CAST(vc_onet_shrtcall1min_moc  AS DECIMAL(38,6))
  ,vc_onet_shrtcall1min_durn
  ,vc_ofnet_shrtcall1min_cnt
  ,vc_ofnet_shrtcall1min_amt
  ,CAST(vc_ofnet_shrtcall1min_mou  AS DECIMAL(38,6))
  ,CAST(vc_ofnet_shrtcall1min_moc  AS DECIMAL(38,6))
  ,vc_ofnet_shrtcall1min_durn
  ,vc_onet_shrtcall3min_cnt
  ,vc_onet_shrtcall3min_amt
  ,CAST(vc_onet_shrtcall3min_mou  AS DECIMAL(38,6))
  ,CAST(vc_onet_shrtcall3min_moc  AS DECIMAL(38,6))
  ,vc_onet_shrtcall3min_durn
  ,vc_ofnet_shrtcall3min_cnt
  ,vc_ofnet_shrtcall3min_amt
  ,CAST(vc_ofnet_shrtcall3min_mou  AS DECIMAL(38,6))
  ,CAST(vc_ofnet_shrtcall3min_moc  AS DECIMAL(38,6))
  ,vc_ofnet_shrtcall3min_durn
  ,vc_freecall_cnt
  ,CAST(vc_freecall_mou  AS DECIMAL(38,6))
  ,CAST(vc_freecall_moc  AS DECIMAL(38,6))
  ,vc_freecall_durn
  ,vc_freenumb_cnt
  ,CAST(vc_freenumb_mou  AS DECIMAL(38,6))
  ,CAST(vc_freenumb_moc  AS DECIMAL(38,6))
  ,vc_freenumb_durn
  ,ir_vc_cnt
  ,ir_vc_amt
  ,CAST(ir_vc_mou  AS DECIMAL(38,6))
  ,CAST(ir_vc_moc  AS DECIMAL(38,6))
  ,ir_vc_durn
  ,ir_sms_cnt
  ,ir_sms_amt
  ,ir_gprs_cnt
  ,ir_gprs_amt
  ,CAST(ir_gprs_nbyte  AS DECIMAL(38,6))
  ,ir_gprs_durn
  ,idd_cat_cnt
  ,idd_cat_amt
  ,CAST(idd_cat_mou  AS DECIMAL(38,6))
  ,CAST(idd_cat_moc  AS DECIMAL(38,6))
  ,idd_cat_durn
  ,idd_tot_cnt
  ,idd_tot_amt
  ,CAST(idd_tot_mou  AS DECIMAL(38,6))
  ,CAST(idd_tot_moc  AS DECIMAL(38,6))
  ,idd_tot_durn
  ,idd_dtn_cnt
  ,idd_dtn_amt
  ,CAST(idd_dtn_mou  AS DECIMAL(38,6))
  ,CAST(idd_dtn_moc  AS DECIMAL(38,6))
  ,idd_dtn_durn
  ,vas_cnt
  ,vas_amt
  ,sms_onet_cnt
  ,sms_onet_amt
  ,sms_onet_dr_cnt
  ,sms_onet_dr_amt
  ,sms_onet_dom_cnt
  ,sms_onet_dom_amt
  ,sms_onet_dom_dr_cnt
  ,sms_onet_dom_dr_amt
  ,sms_ofnet_cnt
  ,sms_ofnet_amt
  ,sms_ofnet_dr_cnt
  ,sms_ofnet_dr_amt
  ,sms_ofnet_dom_cnt
  ,sms_ofnet_dom_amt
  ,sms_ofnet_dom_dr_cnt
  ,sms_ofnet_dom_dr_amt
  ,sms_ais_cnt
  ,sms_ais_amt
  ,sms_ais_dr_cnt
  ,sms_ais_dr_amt
  ,sms_dpc_cnt
  ,sms_dpc_amt
  ,sms_dpc_dr_cnt
  ,sms_dpc_dr_amt
  ,sms_hutch_cnt
  ,sms_hutch_amt
  ,sms_hutch_dr_cnt
  ,sms_hutch_dr_amt
  ,sms_true_cnt
  ,sms_true_amt
  ,sms_true_dr_cnt
  ,sms_true_dr_amt
  ,sms_inter_cnt
  ,sms_inter_amt
  ,sms_inter_dr_cnt
  ,sms_inter_dr_amt
  ,mms_onet_cnt
  ,mms_onet_amt
  ,mms_onet_nbyte
  ,mms_onet_dr_cnt
  ,mms_onet_dr_amt
  ,mms_onet_dom_cnt
  ,mms_onet_dom_amt
  ,mms_onet_dom_nbyte
  ,mms_onet_dom_dr_cnt
  ,mms_onet_dom_dr_amt
  ,mms_ofnet_cnt
  ,mms_ofnet_amt
  ,mms_ofnet_nbyte
  ,mms_ofnet_dr_cnt
  ,mms_ofnet_dr_amt
  ,mms_ofnet_dom_cnt
  ,mms_ofnet_dom_amt
  ,mms_ofnet_dom_nbyte
  ,mms_ofnet_dom_dr_cnt
  ,mms_ofnet_dom_dr_amt
  ,mms_ais_cnt
  ,mms_ais_amt
  ,mms_ais_nbyte
  ,mms_ais_dr_cnt
  ,mms_ais_dr_amt
  ,mms_dpc_cnt
  ,mms_dpc_amt
  ,mms_dpc_nbyte
  ,mms_dpc_dr_cnt
  ,mms_dpc_dr_amt
  ,mms_hutch_cnt
  ,mms_hutch_amt
  ,mms_hutch_nbyte
  ,mms_hutch_dr_cnt
  ,mms_hutch_dr_amt
  ,mms_true_cnt
  ,mms_true_amt
  ,mms_true_nbyte
  ,mms_true_dr_cnt
  ,mms_true_dr_amt
  ,mms_inter_cnt
  ,mms_inter_amt
  ,mms_inter_nbyte
  ,mms_inter_dr_cnt
  ,mms_inter_dr_amt
  ,gprs_byte_cnt
  ,gprs_byte_actl_nbyte
  ,CAST(gprs_byte_nbyte  AS DECIMAL(38,6))
  ,gprs_byte_durn
  ,gprs_byte_amt
  ,gprs_tm_cnt
  ,CAST(gprs_tm_mou  AS DECIMAL(38,6))
  ,CAST(gprs_tm_moc  AS DECIMAL(38,6))
  ,gprs_tm_durn
  ,gprs_tm_amt
  ,gprs_tm_nbyte
  ,cpa_sms_cnt
  ,cpa_sms_amt
  ,cpa_mms_cnt
  ,cpa_mms_amt
  ,cpa_mms_nbyte
  ,cpa_ivr_cnt
  ,cpa_ivr_amt
  ,cpa_wap_cnt
  ,CAST(cpa_wap_mou  AS DECIMAL(38,6))
  ,CAST(cpa_wap_moc  AS DECIMAL(38,6))
  ,cpa_wap_durn
  ,cpa_wap_amt
  ,cpa_oth_cnt
  ,cpa_oth_amt
  ,auditx_cnt
  ,CAST(auditx_mou  AS DECIMAL(38,6))
  ,CAST(auditx_moc  AS DECIMAL(38,6))
  ,auditx_durn
  ,auditx_amt
  ,prem_auditx_cnt
  ,CAST(prem_auditx_mou  AS DECIMAL(38,6))
  ,CAST(prem_auditx_moc  AS DECIMAL(38,6))
  ,prem_auditx_durn
  ,prem_auditx_amt
  ,rng4u_cnt
  ,rng4u_amt
  ,atm_sim_cnt
  ,atm_sim_amt
  ,wap_cnt
  ,CAST(wap_mou  AS DECIMAL(38,6))
  ,CAST(wap_moc  AS DECIMAL(38,6))
  ,wap_durn
  ,wap_amt
  ,vc_mail_cnt
  ,CAST(vc_mail_mou  AS DECIMAL(38,6))
  ,CAST(vc_mail_moc  AS DECIMAL(38,2))
  ,vc_mail_durn
  ,vc_mail_amt
  ,data_srvc_cnt
  ,data_srvc_amt
  ,gprs3g_byte_cnt
  ,CAST(gprs3g_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_byte_actl_kbyte
  ,gprs3g_byte_durn
  ,gprs3g_byte_amt
  ,gprs3g_tm_cnt
  ,CAST(gprs3g_tm_moc  AS DECIMAL(38,6))
  ,gprs3g_tm_kbyte
  ,gprs3g_tm_amt
  ,gprs3g_tm_durn
  ,gprs4g_byte_cnt
  ,CAST(gprs4g_byte_kbyte  AS DECIMAL(38,6))
  ,gprs4g_byte_actl_kbyte
  ,gprs4g_byte_durn
  ,gprs4g_byte_amt
  ,gprs4g_tm_cnt
  ,CAST(gprs4g_tm_moc  AS DECIMAL(38,6))
  ,gprs4g_tm_kbyte
  ,gprs4g_tm_amt
  ,gprs4g_tm_durn
  ,vc_dtac_cnt
  ,vc_dtac_amt
  ,CAST(vc_dtac_mou  AS DECIMAL(38,6))
  ,CAST(vc_dtac_moc  AS DECIMAL(38,6))
  ,vc_dtac_durn
  ,vc_trinet_cnt
  ,vc_trinet_amt
  ,CAST(vc_trinet_mou  AS DECIMAL(38,6))
  ,CAST(vc_trinet_moc  AS DECIMAL(38,6))
  ,vc_trinet_durn
  ,gprs3g_850_byte_cnt
  ,CAST(gprs3g_850_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_850_byte_actl_kbyte
  ,gprs3g_850_byte_durn
  ,gprs3g_850_byte_amt
  ,gprs3g_850_tm_cnt
  ,CAST(gprs3g_850_tm_moc  AS DECIMAL(38,6))
  ,gprs3g_850_tm_kbyte
  ,gprs3g_850_tm_amt
  ,gprs3g_850_tm_durn
  ,gprs3g_2100_byte_cnt
  ,CAST(gprs3g_2100_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_2100_byte_actl_kbyte
  ,gprs3g_2100_byte_durn
  ,gprs3g_2100_byte_amt
  ,gprs3g_2100_tm_cnt
  ,CAST(gprs3g_2100_tm_moc  AS DECIMAL(38,6))
  ,gprs3g_2100_tm_kbyte
  ,gprs3g_2100_tm_amt
  ,gprs3g_2100_tm_durn
  ,gprs3g_unkn_byte_cnt
  ,CAST(gprs3g_unkn_byte_kbyte  AS DECIMAL(38,6))
  ,gprs3g_unkn_byte_actl_kbyte
  ,gprs3g_unkn_byte_durn
  ,gprs3g_unkn_byte_amt
  ,gprs3g_unkn_tm_cnt
  ,CAST(gprs3g_unkn_tm_moc  AS DECIMAL(38,6))
  ,gprs3g_unkn_tm_kbyte
  ,gprs3g_unkn_tm_amt
  ,gprs3g_unkn_tm_durn
  ,gprs4g_1800_byte_cnt
  ,CAST(gprs4g_1800_byte_kbyte  AS DECIMAL(38,6))
  ,gprs4g_1800_byte_actl_kbyte
  ,gprs4g_1800_byte_durn
  ,gprs4g_1800_byte_amt
  ,gprs4g_1800_tm_cnt
  ,CAST(gprs4g_1800_tm_moc  AS DECIMAL(38,6))
  ,gprs4g_1800_tm_kbyte
  ,gprs4g_1800_tm_amt
  ,gprs4g_1800_tm_durn
  ,gprs4g_2100_byte_cnt
  ,CAST(gprs4g_2100_byte_kbyte  AS DECIMAL(38,6))
  ,gprs4g_2100_byte_actl_kbyte
  ,gprs4g_2100_byte_durn
  ,gprs4g_2100_byte_amt
  ,gprs4g_2100_tm_cnt
  ,CAST(gprs4g_2100_tm_moc  AS DECIMAL(38,6))
  ,gprs4g_2100_tm_kbyte
  ,gprs4g_2100_tm_amt
  ,gprs4g_2100_tm_durn
  ,gprs4g_unkn_byte_cnt
  ,CAST(gprs4g_unkn_byte_kbyte  AS DECIMAL(38,6))
  ,gprs4g_unkn_byte_actl_kbyte
  ,gprs4g_unkn_byte_durn
  ,gprs4g_unkn_byte_amt
  ,gprs4g_unkn_tm_cnt
  ,CAST(gprs4g_unkn_tm_moc  AS DECIMAL(38,6))
  ,gprs4g_unkn_tm_kbyte
  ,gprs4g_unkn_tm_amt
  ,gprs4g_unkn_tm_durn
  ,gprs4g_2300_byte_cnt
  ,CAST(gprs4g_2300_byte_kbyte  AS DECIMAL(38,6))
  ,gprs4g_2300_byte_actl_kbyte
  ,gprs4g_2300_byte_durn
  ,gprs4g_2300_byte_amt
  ,gprs4g_2300_tm_cnt
  ,CAST(gprs4g_2300_tm_moc  AS DECIMAL(38,6))
  ,gprs4g_2300_tm_kbyte
  ,gprs4g_2300_tm_amt
  ,gprs4g_2300_tm_durn
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T03 A
LEFT JOIN ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_01 B
ON A.CCB_SBSCRPN_ID = B.CCB_SBSCRPN_ID
AND A.CALL_START_DT = B.CALL_START_DT
;


REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_POP_T02_ALL;

