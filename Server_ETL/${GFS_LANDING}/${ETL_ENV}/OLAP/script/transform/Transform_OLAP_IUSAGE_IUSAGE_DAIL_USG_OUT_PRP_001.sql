/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_PRP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_DAIL_USG_OUT_PRP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPHTC.DAIL_USG_OUT_PRP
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
#  1.0     Gun T.            2020-09-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-- --------------------------------------------------
-- 0.1: Prepare data by BD_DATE (business_date)
-- --------------------------------------------------
REFRESH DTPHTA.DAIL_USG_OUT_PRP;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T01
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
    AND PRE_PST_NOW_PMT_CD = '0' /* 0:Prepaid */
);


REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T01;

-- --------------------------------------------------
-- Create Temporary table combine all services.
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T02_ALL;
CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T02_ALL
(
/* voice */
     call_start_dt              varchar(50)
    ,ccb_sbscrpn_id             decimal(38,0)
    ,accs_meth_id               varchar(50)
    ,acct_id                    varchar(50)
    ,offer_id                   varchar(50)
    ,co_type_cd                 varchar(50)
	,COMP_SHRT_NM				varchar(30)
    ,vc_onet_cnt                bigint
    ,vc_onet_amt                decimal(38,4)
    ,vc_onet_pckt_bons_amt      decimal(38,4)
    ,vc_onet_pckt_hpff_amt      decimal(38,4)
    ,vc_onet_mou                decimal(38,6)
    ,vc_onet_moc                decimal(38,6)
    ,vc_onet_durn               decimal(38,4)
    ,vc_ofnet_cnt               bigint
    ,vc_ofnet_amt               decimal(38,4)
    ,vc_ofnet_pckt_bons_amt     decimal(38,4)
    ,vc_ofnet_pckt_hpff_amt     decimal(38,4)
    ,vc_ofnet_mou               decimal(38,6)
    ,vc_ofnet_moc               decimal(38,6)
    ,vc_ofnet_durn              decimal(38,4)
    ,vc_ais_cnt                 bigint
    ,vc_ais_amt                 decimal(38,4)
    ,vc_ais_mou                 decimal(38,6)
    ,vc_ais_moc                 decimal(38,6)
    ,vc_ais_durn                decimal(38,4)
    ,vc_dpc_cnt                 bigint
    ,vc_dpc_amt                 decimal(38,4)
    ,vc_dpc_mou                 decimal(38,6)
    ,vc_dpc_moc                 decimal(38,6)
    ,vc_dpc_durn                decimal(38,4)
    ,vc_dtac_cnt                bigint
    ,vc_dtac_amt                decimal(38,4)
    ,vc_dtac_mou                decimal(38,6)
    ,vc_dtac_moc                decimal(38,6)
    ,vc_dtac_durn               decimal(38,4)
    ,vc_trinet_cnt              bigint
    ,vc_trinet_amt              decimal(38,4)
    ,vc_trinet_mou              decimal(38,6)
    ,vc_trinet_moc              decimal(38,6)
    ,vc_trinet_durn             decimal(38,4)
    ,vc_dtn_cnt                 bigint
    ,vc_dtn_amt                 decimal(38,4)
    ,vc_dtn_mou                 decimal(38,6)
    ,vc_dtn_moc                 decimal(38,6)
    ,vc_dtn_durn                decimal(38,4)
    ,vc_hutch_cnt               bigint
    ,vc_hutch_amt               decimal(38,4)
    ,vc_hutch_mou               decimal(38,6)
    ,vc_hutch_moc               decimal(38,6)
    ,vc_hutch_durn              decimal(38,4)
    ,vc_true_cnt                bigint
    ,vc_true_amt                decimal(38,4)
    ,vc_true_mou                decimal(38,6)
    ,vc_true_moc                decimal(38,6)
    ,vc_true_durn               decimal(38,4)
    ,vc_ttt_cnt                 bigint
    ,vc_ttt_amt                 decimal(38,4)
    ,vc_ttt_mou                 decimal(38,6)
    ,vc_ttt_moc                 decimal(38,6)
    ,vc_ttt_durn                decimal(38,4)
    ,vc_onet_peak1822_cnt       bigint
    ,vc_onet_peak1822_amt       decimal(38,4)
    ,vc_onet_peak1822_mou       decimal(38,6)
    ,vc_onet_peak1822_moc       decimal(38,6)
    ,vc_onet_peak1822_durn      decimal(38,4)
    ,vc_ofnet_peak1822_cnt      bigint
    ,vc_ofnet_peak1822_amt      decimal(38,4)
    ,vc_ofnet_peak1822_mou      decimal(38,6)
    ,vc_ofnet_peak1822_moc      decimal(38,6)
    ,vc_ofnet_peak1822_durn     decimal(38,4)
    ,vc_onet_shrtcall1min_cnt   bigint
    ,vc_onet_shrtcall1min_amt   decimal(38,4)
    ,vc_onet_shrtcall1min_mou   decimal(38,6)
    ,vc_onet_shrtcall1min_moc   decimal(38,6)
    ,vc_onet_shrtcall1min_durn  decimal(38,4)
    ,vc_ofnet_shrtcall1min_cnt  bigint
    ,vc_ofnet_shrtcall1min_amt  decimal(38,4)
    ,vc_ofnet_shrtcall1min_mou  decimal(38,6)
    ,vc_ofnet_shrtcall1min_moc  decimal(38,6)
    ,vc_ofnet_shrtcall1min_durn decimal(38,4)
    ,vc_onet_shrtcall3min_cnt   bigint
    ,vc_onet_shrtcall3min_amt   decimal(38,4)
    ,vc_onet_shrtcall3min_mou   decimal(38,6)
    ,vc_onet_shrtcall3min_moc   decimal(38,6)
    ,vc_onet_shrtcall3min_durn  decimal(38,4)
    ,vc_ofnet_shrtcall3min_cnt  bigint
    ,vc_ofnet_shrtcall3min_amt  decimal(38,4)
    ,vc_ofnet_shrtcall3min_mou  decimal(38,6)
    ,vc_ofnet_shrtcall3min_moc  decimal(38,6)
    ,vc_ofnet_shrtcall3min_durn decimal(38,4)
    ,vc_freecall_cnt            bigint
    ,vc_freecall_mou            decimal(38,6)
    ,vc_freecall_moc            decimal(38,6)
    ,vc_freecall_durn           decimal(38,4)
    ,vc_freenumb_cnt            bigint
    ,vc_freenumb_mou            decimal(38,6)
    ,vc_freenumb_moc            decimal(38,6)
    ,vc_freenumb_durn           decimal(38,4)
    ,ir_vc_cnt                  bigint
    ,ir_vc_amt                  decimal(38,4)
    ,ir_vc_mou                  decimal(38,6)
    ,ir_vc_moc                  decimal(38,6)
    ,ir_vc_durn                 decimal(38,4)
    ,idd_cat_cnt                bigint
    ,idd_cat_amt                decimal(38,4)
    ,idd_cat_mou                decimal(38,6)
    ,idd_cat_moc                decimal(38,6)
    ,idd_cat_durn               decimal(38,4)
    ,idd_tot_cnt                bigint
    ,idd_tot_amt                decimal(38,4)
    ,idd_tot_mou                decimal(38,6)
    ,idd_tot_moc                decimal(38,6)
    ,idd_tot_durn               decimal(38,4)
    ,idd_dtn_cnt                bigint
    ,idd_dtn_amt                decimal(38,4)
    ,idd_dtn_mou                decimal(38,6)
    ,idd_dtn_moc                decimal(38,6)
    ,idd_dtn_durn               decimal(38,4)
/* data */
    ,ir_gprs_cnt                bigint
    ,ir_gprs_amt                decimal(38,4)
    ,ir_gprs_nbyte              decimal(38,6)
    ,ir_gprs_durn               decimal(38,4)
    ,vas_cnt                    bigint
    ,vas_pckt_vas_cnt           bigint
    ,vas_bons_pckt_cnt          bigint
    ,vas_amt                    decimal(38,4)
    ,vas_bons_pckt_amt          decimal(38,4)
    ,vas_bons_pckt_hpff_amt     decimal(38,4)
    ,gprs_byte_cnt              bigint
    ,gprs_byte_pckt_vas_cnt     bigint
    ,gprs_byte_bons_pckt_cnt    bigint
    ,gprs_byte_actl_nbyte       decimal(38,6)
    ,gprs_byte_nbyte            decimal(38,6)
    ,gprs_byte_pckt_vas_nbyte   decimal(38,6)
    ,gprs_byte_bons_pckt_nbyte  decimal(38,6)
    ,gprs_byte_durn             decimal(38,4)
    ,gprs_byte_pckt_vas_durn    bigint
    ,gprs_byte_bons_pckt_durn   decimal(38,4)
    ,gprs_byte_amt              decimal(38,4)
    ,gprs_byte_bons_pckt_amt    decimal(38,4)
    ,gprs_byte_pckt_hpff_amt    decimal(38,4)
    ,gprs_tm_cnt                bigint
    ,gprs_tm_pckt_vas_cnt       bigint
    ,gprs_tm_bons_pckt_cnt      bigint
    ,gprs_tm_mou                decimal(38,6)
    ,gprs_tm_pckt_vas_mou       decimal(38,6)
    ,gprs_tm_bons_pckt_mou      decimal(38,6)
    ,gprs_tm_moc                decimal(38,6)
    ,gprs_tm_pckt_vas_moc       decimal(38,6)
    ,gprs_tm_bons_pckt_moc      decimal(38,6)
    ,gprs_tm_durn               decimal(38,4)
    ,gprs_tm_pckt_vas_durn      decimal(38,4)
    ,gprs_tm_bons_pckt_durn     decimal(38,4)
    ,gprs_tm_amt                decimal(38,4)
    ,gprs_tm_bons_pckt_amt      decimal(38,4)
    ,gprs_tm_pckt_hpff_amt      decimal(38,4)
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
    ,gprs3g_2100_byte_durn       decimal(38,4)
    ,gprs3g_2100_byte_amt        decimal(38,4)
    ,gprs3g_2100_tm_cnt          bigint
    ,gprs3g_2100_tm_moc          decimal(38,6)
    ,gprs3g_2100_tm_kbyte        decimal(38,6)
    ,gprs3g_2100_tm_amt          decimal(38,4)
    ,gprs3g_2100_tm_durn         decimal(38,4)
    ,gprs3g_unkn_byte_cnt        bigint
    ,gprs3g_unkn_byte_kbyte      decimal(38,6)
    ,gprs3g_unkn_byte_actl_kbyte decimal(38,6)
    ,gprs3g_unkn_byte_durn       decimal(38,4)
    ,gprs3g_unkn_byte_amt        decimal(38,4)
    ,gprs3g_unkn_tm_cnt          bigint
    ,gprs3g_unkn_tm_moc          decimal(38,6)
    ,gprs3g_unkn_tm_kbyte        decimal(38,6)
    ,gprs3g_unkn_tm_amt          decimal(38,4)
    ,gprs3g_unkn_tm_durn         decimal(38,4)
    ,gprs4g_byte_cnt             bigint
    ,gprs4g_byte_kbyte           decimal(38,6)
    ,gprs4g_byte_actl_kbyte      decimal(38,6)
    ,gprs4g_byte_durn            decimal(38,4)
    ,gprs4g_byte_amt             decimal(38,4)
    ,gprs4g_tm_cnt               bigint
    ,gprs4g_tm_moc               decimal(38,6)
    ,gprs4g_tm_kbyte             decimal(38,6)
    ,gprs4g_tm_amt               decimal(38,4)
    ,gprs4g_tm_durn              decimal(38,4)
    ,gprs4g_1800_byte_cnt        bigint
    ,gprs4g_1800_byte_kbyte      decimal(38,6)
    ,gprs4g_1800_byte_actl_kbyte decimal(38,6)
    ,gprs4g_1800_byte_durn       decimal(38,4)
    ,gprs4g_1800_byte_amt        decimal(38,4)
    ,gprs4g_1800_tm_cnt          bigint
    ,gprs4g_1800_tm_moc          decimal(38,6)
    ,gprs4g_1800_tm_kbyte        decimal(38,6)
    ,gprs4g_1800_tm_amt          decimal(38,4)
    ,gprs4g_1800_tm_durn         decimal(38,4)
    ,gprs4g_2100_byte_cnt        bigint
    ,gprs4g_2100_byte_kbyte      decimal(38,6)
    ,gprs4g_2100_byte_actl_kbyte decimal(38,6)
    ,gprs4g_2100_byte_durn       decimal(38,4)
    ,gprs4g_2100_byte_amt        decimal(38,4)
    ,gprs4g_2100_tm_cnt          bigint
    ,gprs4g_2100_tm_moc          decimal(38,6)
    ,gprs4g_2100_tm_kbyte        decimal(38,6)
    ,gprs4g_2100_tm_amt          decimal(38,4)
    ,gprs4g_2100_tm_durn         decimal(38,4)
    ,gprs4g_unkn_byte_cnt        bigint
    ,gprs4g_unkn_byte_kbyte      decimal(38,6)
    ,gprs4g_unkn_byte_actl_kbyte decimal(38,6)
    ,gprs4g_unkn_byte_durn       decimal(38,4)
    ,gprs4g_unkn_byte_amt        decimal(38,4)
    ,gprs4g_unkn_tm_cnt          bigint
    ,gprs4g_unkn_tm_moc          decimal(38,6)
    ,gprs4g_unkn_tm_kbyte        decimal(38,6)
    ,gprs4g_unkn_tm_amt          decimal(38,4)
    ,gprs4g_unkn_tm_durn         decimal(38,4)
    ,gprs4g_2300_byte_cnt        bigint
    ,gprs4g_2300_byte_kbyte      decimal(38,6)
    ,gprs4g_2300_byte_actl_kbyte decimal(38,6)
    ,gprs4g_2300_byte_durn       decimal(38,4)
    ,gprs4g_2300_byte_amt        decimal(38,4)
    ,gprs4g_2300_tm_cnt          bigint
    ,gprs4g_2300_tm_moc          decimal(38,6)
    ,gprs4g_2300_tm_kbyte        decimal(38,6)
    ,gprs4g_2300_tm_amt          decimal(38,4)
    ,gprs4g_2300_tm_durn         decimal(38,4)
/* vas */
    ,ir_sms_cnt                  bigint
    ,ir_sms_amt                  decimal(38,4)
    ,sms_onet_cnt                bigint
    ,sms_onet_pckt_vas_cnt       bigint
    ,sms_onet_bons_pckt_cnt      bigint
    ,sms_onet_amt                decimal(38,4)
    ,sms_onet_bons_pckt_amt      decimal(38,4)
    ,sms_onet_pckt_hpff_amt      decimal(38,4)
    ,sms_onet_dr_cnt             bigint
    ,sms_onet_dom_cnt            bigint
    ,sms_onet_dom_pckt_vas_cnt   bigint
    ,sms_onet_dom_amt            decimal(38,4)
    ,sms_onet_dom_dr_cnt         bigint
    ,sms_ofnet_cnt               bigint
    ,sms_ofnet_pckt_vas_cnt      bigint
    ,sms_ofnet_bons_pckt_cnt     bigint
    ,sms_ofnet_amt               decimal(38,4)
    ,sms_ofnet_bons_pckt_amt     decimal(38,4)
    ,sms_ofnet_pckt_hpff_amt     decimal(38,4)
    ,sms_ofnet_dr_cnt            bigint
    ,sms_ofnet_dom_cnt           bigint
    ,sms_ofnet_dom_pckt_vas_cnt  bigint
    ,sms_ofnet_dom_amt           decimal(38,4)
    ,sms_ofnet_dom_dr_cnt        bigint
    ,sms_ais_cnt                 bigint
    ,sms_ais_amt                 decimal(38,4)
    ,sms_ais_dr_cnt              bigint
    ,sms_dpc_cnt                 bigint
    ,sms_dpc_amt                 decimal(38,4)
    ,sms_dpc_dr_cnt              bigint
    ,sms_hutch_cnt               bigint
    ,sms_hutch_amt               decimal(38,4)
    ,sms_hutch_dr_cnt            bigint
    ,sms_true_cnt                bigint
    ,sms_true_amt                decimal(38,4)
    ,sms_true_dr_cnt             bigint
    ,sms_inter_cnt               bigint
    ,sms_inter_amt               decimal(38,4)
    ,sms_inter_dr_cnt            bigint
    ,mms_onet_cnt                bigint
    ,mms_onet_pckt_vas_cnt       bigint
    ,mms_onet_bons_pckt_cnt      bigint
    ,mms_onet_amt                decimal(38,4)
    ,mms_onet_bons_pckt_amt      decimal(38,4)
    ,mms_onet_pckt_hpff_amt      decimal(38,4)
    ,mms_onet_nbyte              int
    ,mms_onet_pckt_vas_nbyte     int
    ,mms_onet_dr_cnt             bigint
    ,mms_onet_dom_cnt            bigint
    ,mms_onet_dom_pckt_vas_cnt   bigint
    ,mms_onet_dom_amt            decimal(38,4)
    ,mms_onet_dom_nbyte          int
    ,mms_onet_dom_pckt_vas_nbyte int
    ,mms_onet_dom_dr_cnt         bigint
    ,mms_ofnet_cnt               bigint
    ,mms_ofnet_pckt_vas_cnt      bigint
    ,mms_ofnet_bons_pckt_cnt     bigint
    ,mms_ofnet_amt               decimal(38,4)
    ,mms_ofnet_bons_pckt_amt     decimal(38,4)
    ,mms_ofnet_pckt_hpff_amt     decimal(38,4)
    ,mms_ofnet_nbyte             int
    ,mms_ofnet_pckt_vas_nbyte    int
    ,mms_ofnet_dr_cnt            bigint
    ,mms_ofnet_dom_cnt           bigint
    ,mms_ofnet_dom_pckt_vas_cnt  bigint
    ,mms_ofnet_dom_amt           decimal(38,4)
    ,mms_ofnet_dom_nbyte         int
    ,mms_ofnet_dom_pckt_vas_nbyte int
    ,mms_ofnet_dom_dr_cnt        bigint
    ,mms_ais_cnt                 bigint
    ,mms_ais_amt                 decimal(38,4)
    ,mms_ais_nbyte               int
    ,mms_ais_dr_cnt              bigint
    ,mms_dpc_cnt                 bigint
    ,mms_dpc_amt                 decimal(38,4)
    ,mms_dpc_nbyte               int
    ,mms_dpc_dr_cnt              bigint
    ,mms_hutch_cnt               bigint
    ,mms_hutch_amt               decimal(38,4)
    ,mms_hutch_nbyte             int
    ,mms_hutch_dr_cnt            bigint
    ,mms_true_cnt                bigint
    ,mms_true_amt                decimal(38,4)
    ,mms_true_nbyte              int
    ,mms_true_dr_cnt             bigint
    ,mms_inter_cnt               bigint
    ,mms_inter_amt               decimal(38,4)
    ,mms_inter_nbyte             int
    ,mms_inter_dr_cnt            bigint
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
    ,vc_mail_moc                 decimal(38,6)
    ,vc_mail_durn                decimal(38,4)
    ,vc_mail_amt                 decimal(38,4)
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET;

-- --------------------------------------------------
-- GROUP 1: VOICE
-- --------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T03_VCE;

CREATE TABLE ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T03_VCE
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serializtion.format'='|')
STORED AS PARQUET AS
(
SELECT
         CDR.NTWK_ACTY_START_DT AS CALL_START_DT
        ,CDR.CHRGD_SBSCRPN_ID   AS CCB_SBSCRPN_ID
        ,CDR.CHRGD_ACCS_METH_ID AS ACCS_METH_ID
        ,CDR.CHRGD_ACCT_ID      AS ACCT_ID
        --,CDR.PRIM_OFFER_ID      AS OFFER_ID
		--,CAST(CONCAT('02',CAST(SPKD.PACK_CODE AS VARCHAR(10))) AS VARCHAR(50)) AS OFFER_ID
        ,CDR.COMP_CD            AS CO_TYPE_CD
		,CAST(CO_TYPE.CO_TYPE_SHRT_NM AS VARCHAR(30))  AS COMP_SHRT_NM
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN 1 ELSE 0 END) AS VC_ONET_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_ONET_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS ELSE 0 END) AS VC_ONET_PCKT_BONS_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY ELSE 0 END) AS VC_ONET_PCKT_HPFF_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60 = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ) + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_ONET_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-Net*/   AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_ONET_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN 1 ELSE 0 END) AS VC_OFNET_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_OFNET_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS ELSE 0 END) AS VC_OFNET_PCKT_BONS_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY ELSE 0 END) AS VC_OFNET_PCKT_HPFF_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND  CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ) + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND  CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_OFNET_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN 1 ELSE 0 END) AS VC_AIS_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) VC_AIS_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60 = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60)  + 1 AS INTEGER) END) ELSE 0 END) VC_AIS_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) VC_AIS_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('AIS' ,'AWN') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END ) AS VC_AIS_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN 1 ELSE 0 END) VC_DPC_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) VC_DPC_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN ( CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)%60 = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) VC_DPC_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DPC_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DPC' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_DPC_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN 1 ELSE 0 END) AS VC_DTAC_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_DTAC_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTAC_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_DTAC_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTAC%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_DTAC_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN 1 ELSE 0 END ) AS VC_TRINET_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_TRINET_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRINET_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRINET_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD = 0 /*On-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND ONH.NTWK_NM LIKE '%DTN%' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_TRINET_DURN
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN 1 ELSE 0 END ) AS VC_DTN_CNT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_DTN_AMT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)%60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_DTN_MOU
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME)/60 ELSE 0 END) AS VC_DTN_MOC
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'DTN' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_DTN_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN 1 ELSE 0 END) AS VC_HUTCH_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_HUTCH_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_HUTCH_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_HUTCH_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM = 'CAT-CDMA,CAT-HUTCH' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_HUTCH_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN 1 ELSE 0 END) AS VC_TRUE_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-Net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_TRUE_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_TRUE_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.CHRG_DUR_UOM_CD = 'Second'  /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TRUE_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('Truemove','TUC') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_TRUE_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM in ('TTT BB','TT&T','TTT Broadband') THEN 1 ELSE 0 END) AS VC_TTT_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM in ('TTT BB','TT&T','TTT Broadband') THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_TTT_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM in ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN (CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60) = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER)/60 ELSE CAST(CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 + 1 AS BIGINT) END) ELSE 0 END) AS VC_TTT_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM in ('TTT BB','TT&T','TTT Broadband') AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_TTT_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND ONH.NTWK_NM IN ('TTT BB','TT&T','TTT Broadband') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_TTT_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.HR  BETWEEN  18 AND 21 THEN 1  ELSE 0  END) AS VC_ONET_PEAK1822_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.HR  BETWEEN 18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN  ELSE 0  END) AS VC_ONET_PEAK1822_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second'  /*Seconds*/ AND CDR.HR  BETWEEN 18 AND 21 THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE  CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS VC_ONET_PEAK1822_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN  18 AND 21 THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_ONET_PEAK1822_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN 18 AND 21 THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_ONET_PEAK1822_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.HR  BETWEEN  18 AND 21 THEN 1 ELSE 0 END) AS VC_OFNET_PEAK1822_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.HR  BETWEEN 18 AND 21 THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_OFNET_PEAK1822_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN 18 AND 21 THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN  CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE  CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS VC_OFNET_PEAK1822_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Second*/ AND CDR.HR  BETWEEN 18 AND 21 THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_PEAK1822_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ AND CDR.HR  BETWEEN 18 AND 21 THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_OFNET_PEAK1822_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND  CDR.DUR_UOM_CD = 'Second'  /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0       THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE  0 END) AS VC_ONET_SHRTCALL1MIN_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_ONET_SHRTCALL1MIN_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN 1 ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN  CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 1.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_OFNET_SHRTCALL1MIN_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN 1 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0  THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD =  0 /*On-net*/  AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_ONET_SHRTCALL3MIN_DURN
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN 1 ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_CNT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_AMT
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ) + 1 AS INTEGER) END) ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOU
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_MOC
        ,SUM(CASE WHEN CDR.NTWK_ACTY_PATH_TYPE_CD <> 0 /*Off-net*/ AND DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND DCT.USG_SRVC_PROD_NM <> 'Voice Free Call' AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ AND (CAST(CDR.CHRG_TIME / 60.00 AS DECIMAL(18,2)) <= 3.00) AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_OFNET_SHRTCALL3MIN_DURN
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM <> 'Voice Free Call'  AND CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT <= 0 THEN 1 ELSE 0 END) AS VC_FREECALL_CNT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM <> 'Voice Free Call'  AND CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT <= 0 AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER) END) ELSE 0 END) AS VC_FREECALL_MOU
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM <> 'Voice Free Call'  AND CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT <= 0 AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREECALL_MOC
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM <> 'Voice Free Call'  AND CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT <= 0 AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_FREECALL_DURN
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM =  'Voice Free Call' THEN 1 ELSE 0 END) AS VC_FREENUMB_CNT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM =  'Voice Free Call'  AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS VC_FREENUMB_MOU
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM =  'Voice Free Call'  AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS VC_FREENUMB_MOC
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Domestic' AND  DCT.USG_SRVC_PROD_NM =  'Voice Free Call'  AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS VC_FREENUMB_DURN
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN 1 ELSE 0 END) AS IR_VC_CNT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming' THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) IR_VC_AMT
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming'  AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) IR_VC_MOU
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming'  AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IR_VC_MOC
        ,SUM(CASE WHEN DCT.CALL_TYPE_CAT = 'Voice' AND DCT.CALL_NATION = 'Roaming'  AND CDR.DUR_UOM_CD = 'Second'  /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS IR_VC_DURN
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-CAT 001','IDD-CAT 009') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155' ) THEN 1 ELSE 0 END) AS IDD_CAT_CNT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-CAT 001','IDD-CAT 009') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1133-001' , '1133-009' , '1133' , '1156' , '1155'  ) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS IDD_CAT_AMT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-CAT 001','IDD-CAT 009') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS IDD_CAT_MOU
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-CAT 001','IDD-CAT 009') AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IDD_CAT_MOC
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-CAT 001','IDD-CAT 009') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN DUR_MEAS ELSE 0 END) AS IDD_CAT_DURN
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-TOT 007','IDD-TOT 008') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN 1 ELSE 0 END) AS IDD_TOT_CNT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-TOT 007','IDD-TOT 008') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1112-007', '1112-008','1112','1154' ) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS IDD_TOT_AMT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-TOT 007','IDD-TOT 008') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN  CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS IDD_TOT_MOU
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-TOT 007','IDD-TOT 008') AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IDD_TOT_MOC
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-TOT 007','IDD-TOT 008') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS IDD_TOT_DURN
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-DTN 004','IDD-DTN 00400','IDD-DTN Plus','Voice FF IDD') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138' ) THEN 1 ELSE 0 END) AS IDD_DTN_CNT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-DTN 004','IDD-DTN 00400','IDD-DTN Plus','Voice FF IDD') OR DCT.USG_SRVC_PROD_SRC_CD IN ('1134-004' ,'1134-00400' ,'1134-000','1134','1157','1158','1138' ) THEN CDR.NTWK_ACTY_CHRG_AMT_BONUS + CDR.NTWK_ACTY_CHRG_AMT_BONUS_HAPPY  + CDR.NTWK_ACTY_CHRG_AMT_OTHER + CDR.NTWK_ACTY_CHRG_AMT_MAIN + CDR.NTWK_ACTY_CHRG_DEBT_AMT + CDR.NTWK_ACTY_CHRG_AMT_LOAN ELSE 0 END) AS IDD_DTN_AMT
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-DTN 004','IDD-DTN 00400','IDD-DTN Plus','Voice FF IDD') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN (CASE WHEN CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) % 60  = 0 THEN  CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 ELSE CAST((CAST(ZEROIFNULL(CDR.DUR_MEAS) AS INTEGER) / 60 )  + 1 AS INTEGER)  END) ELSE 0 END) AS IDD_DTN_MOU
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-DTN 004','IDD-DTN 00400','IDD-DTN Plus','Voice FF IDD') AND CDR.CHRG_DUR_UOM_CD = 'Second' /*Seconds*/ THEN ZEROIFNULL(CDR.CHRG_TIME) / 60 ELSE 0 END) AS IDD_DTN_MOC
        ,SUM(CASE WHEN DCT.USG_SRVC_PROD_NM IN ('IDD-DTN 004','IDD-DTN 00400','IDD-DTN Plus','Voice FF IDD') AND CDR.DUR_UOM_CD = 'Second' /*Seconds*/ THEN CAST(CDR.DUR_MEAS AS INTEGER) ELSE 0 END) AS IDD_DTN_DURN
FROM  ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T01 AS CDR
INNER JOIN ${DB_AGG}.DIM_CALL_TYPE          AS DCT
   ON CDR.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
LEFT OUTER JOIN ${DB_AGG}.MAPP_OPTR         AS ONH
   ON  CDR.TRMNG_HM_NTWK_OPR_ID = ONH.NTWK_CD
   --AND ONH.NTWK_TYPE_CD = 0
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
ON CDR.COMP_CD = CO_TYPE.CO_TYPE_CD   
--LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SPKD_PCN SPKD
--ON CDR.CHRGD_SBSCRPN_ID = SPKD.SBSCRPN_ID
--AND (CAST('${DATE_DATE}' AS TIMESTAMP) BETWEEN CAST(SPKD.PACK_STRT_DTTM AS TIMESTAMP) AND CAST(SPKD.PACK_END_DTTM AS TIMESTAMP ))
--AND SPKD.PACK_TYPE = '10'
WHERE CDR.CALL_TYPE_GRP = 'Voice'
--and chrgd_sbscrpn_id = 643574004476554473
GROUP BY 1,2,3,4,5,6
);

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_PRP_01;

CREATE TABLE ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_PRP_01
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
STORED AS PARQUET AS
(
SELECT MAX(CONCAT(CAST(SPKD.PACK_STRT_DTTM AS VARCHAR(10)),CAST(SPKD.PACK_CODE AS VARCHAR(10)))) AS OFFER_ID
                ,CDR.CCB_SBSCRPN_ID
                ,CDR.CALL_START_DT
FROM DTPHTT.IUSAGE_DAIL_USG_OUT_PRP_T03_VCE AS CDR
INNER JOIN DTPHTB.DWR_CCB_CS_SPKD_PCN SPKD
ON CDR.CCB_SBSCRPN_ID = SPKD.SBSCRPN_ID
WHERE (CAST(CDR.CALL_START_DT AS TIMESTAMP) BETWEEN CAST(SPKD.PACK_STRT_DTTM AS TIMESTAMP) AND COALESCE(CAST(SPKD.PACK_END_DTTM AS TIMESTAMP ),'9999-12-31 23:59:59') )
AND SPKD.PACK_TYPE = '10'
GROUP BY CDR.CCB_SBSCRPN_ID,CDR.CALL_START_DT
);

REFRESH ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_PRP_01;

-- --------------------------------------------------
-- INSERT TEMP ALL (IUSAGE_DAIL_USG_OUT_PRP_T02_ALL)
-- --------------------------------------------------
INSERT INTO ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T02_ALL
(
     CALL_START_DT
    ,CCB_SBSCRPN_ID
    ,ACCS_METH_ID
    ,ACCT_ID
    ,OFFER_ID
    ,CO_TYPE_CD
	,COMP_SHRT_NM
    ,VC_ONET_CNT
    ,VC_ONET_AMT
    ,VC_ONET_PCKT_BONS_AMT
    ,VC_ONET_PCKT_HPFF_AMT
    ,VC_ONET_MOU
    ,VC_ONET_MOC
    ,VC_ONET_DURN
    ,VC_OFNET_CNT
    ,VC_OFNET_AMT
    ,VC_OFNET_PCKT_BONS_AMT
    ,VC_OFNET_PCKT_HPFF_AMT
    ,VC_OFNET_MOU
    ,VC_OFNET_MOC
    ,VC_OFNET_DURN
    ,VC_AIS_CNT
    ,VC_AIS_AMT
    ,VC_AIS_MOU
    ,VC_AIS_MOC
    ,VC_AIS_DURN
    ,VC_DPC_CNT
    ,VC_DPC_AMT
    ,VC_DPC_MOU
    ,VC_DPC_MOC
    ,VC_DPC_DURN
    ,VC_DTAC_CNT
    ,VC_DTAC_AMT
    ,VC_DTAC_MOU
    ,VC_DTAC_MOC
    ,VC_DTAC_DURN
    ,VC_TRINET_CNT
    ,VC_TRINET_AMT
    ,VC_TRINET_MOU
    ,VC_TRINET_MOC
    ,VC_TRINET_DURN
    ,VC_DTN_CNT
    ,VC_DTN_AMT
    ,VC_DTN_MOU
    ,VC_DTN_MOC
    ,VC_DTN_DURN
    ,VC_HUTCH_CNT
    ,VC_HUTCH_AMT
    ,VC_HUTCH_MOU
    ,VC_HUTCH_MOC
    ,VC_HUTCH_DURN
    ,VC_TRUE_CNT
    ,VC_TRUE_AMT
    ,VC_TRUE_MOU
    ,VC_TRUE_MOC
    ,VC_TRUE_DURN
    ,VC_TTT_CNT
    ,VC_TTT_AMT
    ,VC_TTT_MOU
    ,VC_TTT_MOC
    ,VC_TTT_DURN
    ,VC_ONET_PEAK1822_CNT
    ,VC_ONET_PEAK1822_AMT
    ,VC_ONET_PEAK1822_MOU
    ,VC_ONET_PEAK1822_MOC
    ,VC_ONET_PEAK1822_DURN
    ,VC_OFNET_PEAK1822_CNT
    ,VC_OFNET_PEAK1822_AMT
    ,VC_OFNET_PEAK1822_MOU
    ,VC_OFNET_PEAK1822_MOC
    ,VC_OFNET_PEAK1822_DURN
    ,VC_ONET_SHRTCALL1MIN_CNT
    ,VC_ONET_SHRTCALL1MIN_AMT
    ,VC_ONET_SHRTCALL1MIN_MOU
    ,VC_ONET_SHRTCALL1MIN_MOC
    ,VC_ONET_SHRTCALL1MIN_DURN
    ,VC_OFNET_SHRTCALL1MIN_CNT
    ,VC_OFNET_SHRTCALL1MIN_AMT
    ,VC_OFNET_SHRTCALL1MIN_MOU
    ,VC_OFNET_SHRTCALL1MIN_MOC
    ,VC_OFNET_SHRTCALL1MIN_DURN
    ,VC_ONET_SHRTCALL3MIN_CNT
    ,VC_ONET_SHRTCALL3MIN_AMT
    ,VC_ONET_SHRTCALL3MIN_MOU
    ,VC_ONET_SHRTCALL3MIN_MOC
    ,VC_ONET_SHRTCALL3MIN_DURN
    ,VC_OFNET_SHRTCALL3MIN_CNT
    ,VC_OFNET_SHRTCALL3MIN_AMT
    ,VC_OFNET_SHRTCALL3MIN_MOU
    ,VC_OFNET_SHRTCALL3MIN_MOC
    ,VC_OFNET_SHRTCALL3MIN_DURN
    ,VC_FREECALL_CNT
    ,VC_FREECALL_MOU
    ,VC_FREECALL_MOC
    ,VC_FREECALL_DURN
    ,VC_FREENUMB_CNT
    ,VC_FREENUMB_MOU
    ,VC_FREENUMB_MOC
    ,VC_FREENUMB_DURN
    ,IR_VC_CNT
    ,IR_VC_AMT
    ,IR_VC_MOU
    ,IR_VC_MOC
    ,IR_VC_DURN
    ,IDD_CAT_CNT
    ,IDD_CAT_AMT
    ,IDD_CAT_MOU
    ,IDD_CAT_MOC
    ,IDD_CAT_DURN
    ,IDD_TOT_CNT
    ,IDD_TOT_AMT
    ,IDD_TOT_MOU
    ,IDD_TOT_MOC
    ,IDD_TOT_DURN
    ,IDD_DTN_CNT
    ,IDD_DTN_AMT
    ,IDD_DTN_MOU
    ,IDD_DTN_MOC
    ,IDD_DTN_DURN
   )
SELECT
     a.CALL_START_DT
    ,cast(a.CCB_SBSCRPN_ID as decimal(38,0))
    ,ACCS_METH_ID
    ,ACCT_ID
    ,CAST(CONCAT('02',STRRIGHT(OFFER_ID, 8)) AS VARCHAR(50)) AS OFFER_ID
    ,CO_TYPE_CD
	,COMP_SHRT_NM
    ,VC_ONET_CNT
    ,VC_ONET_AMT
    ,VC_ONET_PCKT_BONS_AMT
    ,VC_ONET_PCKT_HPFF_AMT
    ,cast(VC_ONET_MOU as decimal(38,6))
    ,cast(VC_ONET_MOC as decimal(38,6))
    ,VC_ONET_DURN
    ,VC_OFNET_CNT
    ,VC_OFNET_AMT
    ,VC_OFNET_PCKT_BONS_AMT
    ,VC_OFNET_PCKT_HPFF_AMT
    ,cast(VC_OFNET_MOU as decimal(38,6))
    ,cast(VC_OFNET_MOC as decimal(38,6))
    ,VC_OFNET_DURN
    ,VC_AIS_CNT
    ,VC_AIS_AMT
    ,cast(VC_AIS_MOU as decimal(38,6))
    ,cast(VC_AIS_MOC as decimal(38,6))
    ,VC_AIS_DURN
    ,VC_DPC_CNT
    ,VC_DPC_AMT
    ,cast(VC_DPC_MOU as decimal(38,6))
    ,cast(VC_DPC_MOC as decimal(38,6))
    ,VC_DPC_DURN
    ,VC_DTAC_CNT
    ,VC_DTAC_AMT
    ,cast(VC_DTAC_MOU as decimal(38,6))
    ,cast(VC_DTAC_MOC as decimal(38,6))
    ,VC_DTAC_DURN
    ,VC_TRINET_CNT
    ,VC_TRINET_AMT
    ,cast(VC_TRINET_MOU as decimal(38,6))
    ,cast(VC_TRINET_MOC as decimal(38,6))
    ,VC_TRINET_DURN
    ,VC_DTN_CNT
    ,VC_DTN_AMT
    ,cast(VC_DTN_MOU as decimal(38,6))
    ,cast(VC_DTN_MOC as decimal(38,6))
    ,VC_DTN_DURN
    ,VC_HUTCH_CNT
    ,VC_HUTCH_AMT
    ,cast(VC_HUTCH_MOU as decimal(38,6))
    ,cast(VC_HUTCH_MOC as decimal(38,6))
    ,VC_HUTCH_DURN
    ,VC_TRUE_CNT
    ,VC_TRUE_AMT
    ,cast(VC_TRUE_MOU as decimal(38,6))
    ,cast(VC_TRUE_MOC as decimal(38,6))
    ,VC_TRUE_DURN
    ,VC_TTT_CNT
    ,VC_TTT_AMT
    ,cast(VC_TTT_MOU as decimal(38,6))
    ,cast(VC_TTT_MOC as decimal(38,6))
    ,VC_TTT_DURN
    ,VC_ONET_PEAK1822_CNT
    ,VC_ONET_PEAK1822_AMT
    ,cast(VC_ONET_PEAK1822_MOU as decimal(38,6))
    ,cast(VC_ONET_PEAK1822_MOC as decimal(38,6))
    ,VC_ONET_PEAK1822_DURN
    ,VC_OFNET_PEAK1822_CNT
    ,VC_OFNET_PEAK1822_AMT
    ,cast(VC_OFNET_PEAK1822_MOU as decimal(38,6))
    ,cast(VC_OFNET_PEAK1822_MOC as decimal(38,6))
    ,VC_OFNET_PEAK1822_DURN
    ,VC_ONET_SHRTCALL1MIN_CNT
    ,VC_ONET_SHRTCALL1MIN_AMT
    ,cast(VC_ONET_SHRTCALL1MIN_MOU as decimal(38,6))
    ,cast(VC_ONET_SHRTCALL1MIN_MOC as decimal(38,6))
    ,VC_ONET_SHRTCALL1MIN_DURN
    ,VC_OFNET_SHRTCALL1MIN_CNT
    ,VC_OFNET_SHRTCALL1MIN_AMT
    ,cast(VC_OFNET_SHRTCALL1MIN_MOU as decimal(38,6))
    ,cast(VC_OFNET_SHRTCALL1MIN_MOC as decimal(38,6))
    ,VC_OFNET_SHRTCALL1MIN_DURN
    ,VC_ONET_SHRTCALL3MIN_CNT
    ,VC_ONET_SHRTCALL3MIN_AMT
    ,cast(VC_ONET_SHRTCALL3MIN_MOU as decimal(38,6))
    ,cast(VC_ONET_SHRTCALL3MIN_MOC as decimal(38,6))
    ,VC_ONET_SHRTCALL3MIN_DURN
    ,VC_OFNET_SHRTCALL3MIN_CNT
    ,VC_OFNET_SHRTCALL3MIN_AMT
    ,cast(VC_OFNET_SHRTCALL3MIN_MOU as decimal(38,6))
    ,cast(VC_OFNET_SHRTCALL3MIN_MOC as decimal(38,6))
    ,VC_OFNET_SHRTCALL3MIN_DURN
    ,VC_FREECALL_CNT
    ,cast(VC_FREECALL_MOU as decimal(38,6))
    ,cast(VC_FREECALL_MOC as decimal(38,6))
    ,VC_FREECALL_DURN
    ,VC_FREENUMB_CNT
    ,cast(VC_FREENUMB_MOU as decimal(38,6))
    ,cast(VC_FREENUMB_MOC as decimal(38,6))
    ,VC_FREENUMB_DURN
    ,IR_VC_CNT
    ,IR_VC_AMT
    ,cast(IR_VC_MOU as decimal(38,6))
    ,cast(IR_VC_MOC as decimal(38,6))
    ,IR_VC_DURN
    ,IDD_CAT_CNT
    ,IDD_CAT_AMT
    ,cast(IDD_CAT_MOU as decimal(38,6))
    ,cast(IDD_CAT_MOC as decimal(38,6))
    ,IDD_CAT_DURN
    ,IDD_TOT_CNT
    ,IDD_TOT_AMT
    ,cast(IDD_TOT_MOU as decimal(38,6))
    ,cast(IDD_TOT_MOC as decimal(38,6))
    ,IDD_TOT_DURN
    ,IDD_DTN_CNT
    ,IDD_DTN_AMT
    ,cast(IDD_DTN_MOU as decimal(38,6))
    ,cast(IDD_DTN_MOC as decimal(38,6))
    ,IDD_DTN_DURN
FROM ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T03_VCE A
LEFT JOIN ${DB_STAGE}.IUSAGE_DWR_CCB_CS_SPKD_PCN_01 B
ON A.CCB_SBSCRPN_ID = B.CCB_SBSCRPN_ID
AND A.CALL_START_DT = B.CALL_START_DT;

REFRESH ${DB_STAGE}.IUSAGE_DAIL_USG_OUT_PRP_T02_ALL;
